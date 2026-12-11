-- Polypode Profil: Reglages — positions et options de Polypode et de ses modules (genre « Polypode »)

local _, ns = ...
local P = Polypode
local L = ns.L

-- Un profil « Polypode » garde les positions des fenêtres et les options de Polypode et de ses
-- modules, lues dans leurs SavedVariables, sans leurs données (roster, équipes, journal, relevés,
-- profils...). Appliquer réécrit ces réglages dans les tables en mémoire, puis demande un
-- rechargement : les modules ne relisent leurs réglages qu'au chargement, et le jeu écrit ces
-- tables à la déconnexion.
--
-- Chaîne (jamais traduite, relue à l'import) :
--   Polypode réglages v1
--   # personnage : Nom-Royaume
--   PolypodeDB.mainFrame={["width"]=600,["height"]=420}
--   PolypodeMapDB.x=-1.72
-- Une ligne par réglage : table.clé=valeur ; valeur = chaîne "...", nombre, true / false ou table
-- { [clé]=valeur, ... } (sous-ensemble de Lua relu par Parse, jamais exécuté).

local HEADER = "Polypode réglages v1"

-- Profondeur des tables écrites et relues (les réglages d'addons tiers, Variables.lua, peuvent être
-- plus imbriqués que ceux de Polypode).
local MAX_DEPTH = 40

-- Tables relues, dans l'ordre de la chaîne. char = table par personnage (appliquée au personnage
-- joué) ; skip = clés de données ou d'état interne, jamais capturées ; only = seules clés gardées.
-- Laissées de côté en entier : données (PolypodeHistoireData, PolypodeHistoireChar, PolypodeSuiviData,
-- PolypodeSuiviScan, PolypodeSuiviQuests, PolypodeSuiviCamp, PolypodeMapSharedDB : dispositions
-- partagées de Map, déjà synchronisées) et PolypodeSuiviGrid (réglages de la grille synchronisés et
-- versionnés entre clients : une version ancienne réappliquée serait aussitôt remplacée).
-- Un module qui ajoute une table ou une clé de données doit être reporté ici.
local SOURCES = {
	{ var = "PolypodeDB", module = "Polypode", skip = { "roster", "teams", "accountLabels", "trustedTokens",
		"duplicateIgnored", "syncChannel", "defaults233", "lastMerge" } },
	{ var = "PolypodeCharDB", module = "Polypode", char = true, skip = { "guid", "realm", "selectedTeam",
		"soloChosen", "barTipDone", "collapsedAccounts" } },
	{ var = "PolypodeDataDB", module = "Polypode_Data", skip = { "chars", "played" } },
	{ var = "PolypodeHistoireDB", module = "Polypode_Histoire", skip = { "open" } },
	{ var = "PolypodeMapDB", module = "Polypode_Map", char = true },
	{ var = "PolypodePhotoDB", module = "Polypode_Photo", char = true },
	{ var = "PolypodeProfilDB", module = "Polypode_Profil", only = { "window", "backupSelection" } },
	{ var = "PolypodeSuiviDB", module = "Polypode_Suivi", char = true, skip = { "dungeonEntries", "dynamicSeen",
		"mailScan", "gridCollapsed" } },
	{ var = "PolypodeTeleportDB", module = "Polypode_Teleport" },
}

local SOURCE_BY_VAR = {}
for _, source in ipairs(SOURCES) do
	local set = function(list)
		local result = {}
		for _, key in ipairs(list or {}) do
			result[key] = true
		end
		return result
	end
	source.skipSet, source.onlySet = set(source.skip), source.only and set(source.only) or nil
	SOURCE_BY_VAR[source.var] = source
end

-- Nom affiché d'un module (« Polypode Map »).
local function ModuleLabel(module)
	return (module:gsub("_", " "))
end

local function KeyAllowed(source, key)
	if type(key) ~= "string" or not key:match("^[%a_][%w_]*$") then
		return false
	end
	if source.onlySet then
		return source.onlySet[key] == true
	end
	return not source.skipSet[key]
end

-- ÉCRITURE ------------------------------------------------------------------------------------

local function Quote(text)
	return '"' .. text:gsub('[\\"%c]', function(c)
		if c == "\\" or c == '"' then
			return "\\" .. c
		end
		return string.format("\\%03d", c:byte())
	end) .. '"'
end

local function NumberText(value)
	if value == math.floor(value) and math.abs(value) < 2 ^ 53 then
		return string.format("%d", value)
	end
	return string.format("%.17g", value)
end

-- Valeur en texte, ou nil si elle ne s'écrit pas (fonction, cadre, nombre infini...).
local function Serialize(value, depth)
	local kind = type(value)
	if kind == "string" then
		return Quote(value)
	elseif kind == "number" then
		if value ~= value or value == math.huge or value == -math.huge then
			return nil
		end
		return NumberText(value)
	elseif kind == "boolean" then
		return value and "true" or "false"
	elseif kind == "table" and depth < MAX_DEPTH then
		local keys = {}
		for key in pairs(value) do
			local keyKind = type(key)
			if keyKind == "string" or (keyKind == "number" and key == key) then
				keys[#keys + 1] = key
			end
		end
		table.sort(keys, function(a, b)
			if type(a) ~= type(b) then
				return type(a) == "number"
			end
			return a < b
		end)
		local parts = {}
		for _, key in ipairs(keys) do
			local text = Serialize(value[key], depth + 1)
			if text then
				local keyText = type(key) == "string" and Quote(key) or NumberText(key)
				parts[#parts + 1] = "[" .. keyText .. "]=" .. text
			end
		end
		return "{" .. table.concat(parts, ",") .. "}"
	end
	return nil
end

-- Clés capturables d'une table de SOURCES, triées (vide si le module n'est pas chargé).
local function CapturableKeys(source)
	local db, keys = _G[source.var], {}
	if type(db) == "table" then
		for key in pairs(db) do
			if KeyAllowed(source, key) then
				keys[#keys + 1] = key
			end
		end
		table.sort(keys)
	end
	return keys
end

-- Modules chargés qui ont des réglages à capturer, dans l'ordre de SOURCES :
-- { { module = "Polypode_Map", label = "Polypode Map" }, ... } (menu « Nouveau », capture d'un seul).
function ns.PolypodeModules()
	local list, seen = {}, {}
	for _, source in ipairs(SOURCES) do
		if not seen[source.module] and #CapturableKeys(source) > 0 then
			seen[source.module] = true
			list[#list + 1] = { module = source.module, label = ModuleLabel(source.module) }
		end
	end
	return list
end

-- Capture de tous les modules (module nil) ou d'un seul (« Polypode_Map ») : texte et nom du
-- profil, ou nil et la raison.
function ns.ExportPolypode(module)
	local lines = { HEADER, "# personnage : " .. P.GetCharKey() }
	local count = 0
	for _, source in ipairs(SOURCES) do
		local db = _G[source.var]
		if type(db) == "table" and (not module or source.module == module) then
			local keys = {}
			for key in pairs(db) do
				if KeyAllowed(source, key) then
					keys[#keys + 1] = key
				end
			end
			table.sort(keys)
			for _, key in ipairs(keys) do
				local text = Serialize(db[key], 0)
				if text then
					lines[#lines + 1] = source.var .. "." .. key .. "=" .. text
					count = count + 1
				end
			end
		end
	end
	if count == 0 then
		return nil, L["Aucun réglage de Polypode à capturer."]
	end
	local day = date("%d/%m/%Y", GetServerTime())
	local name = module and (ModuleLabel(module) .. " (" .. day .. ")") or L["Polypode et ses addons (%s)"]:format(day)
	return table.concat(lines, "\n"), name
end

-- LECTURE -------------------------------------------------------------------------------------

-- Lit une valeur à partir de pos : valeur, position suivante ; ou nil.
local ParseValue

local function SkipSpaces(text, pos)
	return text:find("[^ \t]", pos) or #text + 1
end

-- Par morceaux entre guillemets et barres obliques inverses (rapide sur les longues chaînes des
-- réglages d'addons, Variables.lua).
local function ParseString(text, pos)
	local parts, i = {}, pos + 1
	while true do
		local special = text:find('["\\]', i)
		if not special then
			return nil
		end
		if special > i then
			parts[#parts + 1] = text:sub(i, special - 1)
		end
		if text:sub(special, special) == '"' then
			return table.concat(parts), special + 1
		end
		local digits = text:match("^%d%d%d", special + 1)
		if digits then
			local code = tonumber(digits) or 256
			if code > 255 then
				return nil
			end
			parts[#parts + 1] = string.char(code)
			i = special + 4
		else
			local nextChar = text:sub(special + 1, special + 1)
			if nextChar ~= "\\" and nextChar ~= '"' then
				return nil
			end
			parts[#parts + 1] = nextChar
			i = special + 2
		end
	end
end

function ParseValue(text, pos, depth)
	pos = SkipSpaces(text, pos)
	local c = text:sub(pos, pos)
	if c == '"' then
		return ParseString(text, pos)
	elseif c == "{" then
		if depth >= MAX_DEPTH then
			return nil
		end
		local result = {}
		pos = SkipSpaces(text, pos + 1)
		if text:sub(pos, pos) == "}" then
			return result, pos + 1
		end
		while true do
			if text:sub(pos, pos) ~= "[" then
				return nil
			end
			local key, value
			key, pos = ParseValue(text, pos + 1, depth + 1)
			if key == nil or type(key) == "table" or type(key) == "boolean" or text:sub(pos, pos + 1) ~= "]=" then
				return nil
			end
			value, pos = ParseValue(text, pos + 2, depth + 1)
			if value == nil then
				return nil
			end
			result[key] = value
			pos = SkipSpaces(text, pos)
			local sep = text:sub(pos, pos)
			if sep == "}" then
				return result, pos + 1
			elseif sep ~= "," then
				return nil
			end
			pos = SkipSpaces(text, pos + 1)
		end
	elseif text:sub(pos, pos + 3) == "true" then
		return true, pos + 4
	elseif text:sub(pos, pos + 4) == "false" then
		return false, pos + 5
	end
	local number = text:match("^-?[%d%.]+[eE]?[-+]?%d*", pos)
	if number and tonumber(number) then
		return tonumber(number), pos + #number
	end
	return nil
end

-- Partagés avec Variables.lua (réglages d'un addon quelconque) : valeur en texte (nil si elle ne
-- s'écrit pas) ; valeur relue d'un texte entier (nil s'il est illisible ou s'il reste des caractères).
function ns.SerializeValue(value)
	return Serialize(value, 0)
end

function ns.ParseValueText(text)
	local value, pos = ParseValue(text, 1, 0)
	if value ~= nil and SkipSpaces(text, pos) > #text then
		return value
	end
	return nil
end

-- Réglages de la chaîne : { { var, key, value } }, personnage d'origine ; ou nil et la raison.
local function Parse(text)
	text = tostring(text or ""):gsub("\r", "")
	local first = text:match("^[^\n]*")
	if first ~= HEADER then
		return nil, L["Ce n'est pas un profil de réglages de Polypode."]
	end
	local settings, origin = {}, nil
	for line in text:gmatch("[^\n]+") do
		local char = line:match("^# personnage : (.+)$")
		if char then
			origin = char
		elseif line ~= HEADER and not line:match("^#") then
			local var, key, rest = line:match("^([%w_]+)%.([%a_][%w_]*)=(.*)$")
			local source = var and SOURCE_BY_VAR[var]
			if source and KeyAllowed(source, key) then
				local value, pos = ParseValue(rest, 1, 0)
				if value ~= nil and SkipSpaces(rest, pos) > #rest then
					settings[#settings + 1] = { var = var, key = key, value = value }
				end
			end
		end
	end
	if #settings == 0 then
		return nil, L["Aucun réglage lisible dans ce profil."]
	end
	return settings, origin
end

-- Modules présents dans la chaîne, dans l'ordre de SOURCES : { « Polypode », « Polypode Map »... }.
local function Modules(settings)
	local seen, list = {}, {}
	for _, source in ipairs(SOURCES) do
		for _, setting in ipairs(settings) do
			if setting.var == source.var and not seen[source.module] then
				seen[source.module] = true
				list[#list + 1] = ModuleLabel(source.module)
			end
		end
	end
	return list
end

-- Lignes de détail de l'infobulle.
function ns.PolypodeDetails(text)
	local settings, origin = Parse(text)
	if not settings then
		return nil
	end
	local lines = { L["%d réglage(s) : %s"]:format(#settings, table.concat(Modules(settings), ", ")) }
	if origin then
		lines[#lines + 1] = L["Capturés sur %s"]:format(origin)
	end
	return lines
end

-- Texte de confirmation avant d'appliquer.
function ns.PolypodeConfirm(text)
	local settings = Parse(text)
	local modules = settings and table.concat(Modules(settings), ", ") or ""
	return L["Les positions et options de %s vont remplacer les vôtres (celles propres à un personnage : sur le personnage joué). Un rechargement suit."]
		:format(modules)
end

-- APPLICATION ---------------------------------------------------------------------------------

-- Applique les réglages dans les tables en mémoire des modules chargés : ok, message, rechargement
-- nécessaire ; ou nil et la raison.
function ns.ApplyPolypode(text)
	local settings, reason = Parse(text)
	if not settings then
		return nil, reason
	end
	if InCombatLockdown() then
		return nil, L["Impossible en combat."]
	end
	local applied, missing = 0, {}
	for _, setting in ipairs(settings) do
		local db = _G[setting.var]
		if type(db) == "table" then
			db[setting.key] = setting.value
			applied = applied + 1
		else
			missing[ModuleLabel(SOURCE_BY_VAR[setting.var].module)] = true
		end
	end
	if applied == 0 then
		return nil, L["Aucun des modules de ce profil n'est chargé."]
	end
	local message = L["%d réglage(s) de Polypode appliqué(s)."]:format(applied)
	local absent = {}
	for module in pairs(missing) do
		absent[#absent + 1] = module
	end
	if #absent > 0 then
		table.sort(absent)
		message = message .. " " .. L["Modules non chargés, ignorés : %s."]:format(table.concat(absent, ", "))
	end
	return true, message, true
end
