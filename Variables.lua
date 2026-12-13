-- Polypode Profil: Variables — réglages d'un addon quelconque, par écriture directe de ses SavedVariables (genre « addonvars »)

local _, ns = ...
local P = Polypode
local L = ns.L

-- Pour les addons sans export : on capture les tables de réglages d'un addon chargé, et on les
-- réécrit telles quelles en mémoire sur un autre compte ou personnage, puis on recharge : le jeu
-- enregistre alors ces tables (chacune dans son fichier, du compte ou du personnage joué, selon ce
-- que l'addon déclare) et l'addon les relit au démarrage.
--
-- Le jeu ne donne pas la liste des SavedVariables d'un addon (GetAddOnMetadata refuse le champ
-- « SavedVariables », vérifié en jeu, 3.18.0). Tables retenues : les globales dont le nom commence
-- par le nom du dossier de l'addon (lettres et chiffres, sans casse : EllesmereTargetMarkers →
-- EllesmereTargetMarkersDB), attribuées à l'addon au nom le plus long qui correspond
-- (EllesmereUI_WindToolsDB → EllesmereUI_WindTools, pas EllesmereUI), et qui ne contiennent ni
-- fonction ni cadre (une SavedVariable n'en contient jamais : écarte les fenêtres et le code).
--
-- L'addon doit être ACTIVÉ et chargé là où l'on applique : le jeu n'enregistre que les
-- SavedVariables des addons chargés (écrites pour un addon désactivé, elles seraient perdues).
-- Les tables sont remplacées sur place (vidées puis remplies) : l'addon, qui garde souvent une
-- référence vers elles, voit les nouvelles valeurs jusqu'au rechargement.
--
-- Chaîne (jamais traduite, relue à l'import) :
--   Polypode variables v2
--   addon=EllesmereTargetMarkers
--   # personnage : Nom-Royaume
--   EllesmereTargetMarkersDB={["locked"]=true,["scale"]=0.7,...}
-- Valeurs écrites et relues par ns.SerializeValue / ns.ParseValueText (Reglages.lua : sous-ensemble
-- de Lua, jamais exécuté).

local HEADER = "Polypode variables v2"
-- Au-delà, la chaîne ferait ramer la zone de texte et la synchro entre clients.
local MAX_TEXT = 512 * 1024
-- Nom de dossier normalisé plus court : ignoré (trop de globales lui correspondraient par hasard).
local MIN_NAME = 3
-- Nom plus court que celui-ci (3 lettres, ex. WIM) : la globale doit l'écrire tel quel au début, suivi
-- d'un chiffre, d'un « _ », d'une majuscule ou de rien (WIM3_Data oui, Wimble non).
local STRICT_NAME = 4
-- Tables d'historique, de cache ou de journal : pas des réglages, souvent volumineuses (historique des
-- messages de WIM). Écartées de la capture (motifs cherchés dans le nom en minuscules).
local SKIPPED_TABLES = { "history", "cache", "debuglog", "snapshot" }
-- Nombre de valeurs parcourues au plus pour vérifier une table (au-delà : écartée, trop grosse).
local MAX_NODES = 200000

local function IsLoaded(addon)
	local isLoaded = C_AddOns and C_AddOns.IsAddOnLoaded
	return isLoaded and isLoaded(addon) and true or false
end

local function GetMetadata(addon, field)
	local getMetadata = C_AddOns and C_AddOns.GetAddOnMetadata
	if not getMetadata then
		return nil
	end
	local ok, value = pcall(getMetadata, addon, field)
	return ok and value or nil
end

-- Nom réduit à ses lettres et chiffres, en minuscules (« EllesmereUI_WindTools » → « ellesmereuiwindtools »).
local function Normalize(name)
	return (name:gsub("[^%w]", "")):lower()
end

-- Addons exclus : Polypode et ses modules (genre « Polypode », qui écarte leurs données) et ceux de
-- Blizzard.
local function Excluded(addon)
	return addon:match("^Polypode") ~= nil or addon:match("^Blizzard_") ~= nil
end

-- Titre lisible d'un addon (sans codes de couleur ni textures), sinon son nom de dossier.
local function AddonTitle(addon)
	local title = GetMetadata(addon, "Title")
	if type(title) ~= "string" or title == "" then
		return addon
	end
	title = title:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("^%s+", ""):gsub("%s+$", "")
	return title ~= "" and title or addon
end

-- Vrai si la table ne contient que des chaînes, nombres, booléens et tables (comme une
-- SavedVariable) : ni fonction, ni cadre (userdata en [0], métatable de la table elle-même), ni
-- trop de valeurs.
local function IsPlainTable(root)
	if getmetatable(root) ~= nil then
		return false
	end
	local seen, stack, nodes = { [root] = true }, { root }, 0
	while #stack > 0 do
		local current = table.remove(stack)
		for key, value in pairs(current) do
			nodes = nodes + 1
			if nodes > MAX_NODES then
				return false
			end
			local keyKind, kind = type(key), type(value)
			if keyKind ~= "string" and keyKind ~= "number" and keyKind ~= "boolean" then
				return false
			end
			if kind == "table" then
				-- Pas de refus sur une métatable intérieure : AceDB en pose pour ses valeurs par
				-- défaut ; une fenêtre se trahit par son userdata en [0], refusé plus bas.
				if not seen[value] then
					seen[value] = true
					stack[#stack + 1] = value
				end
			elseif kind ~= "string" and kind ~= "number" and kind ~= "boolean" then
				return false
			end
		end
	end
	return true
end

-- Addons chargés (hors exclus), par nom normalisé : { [normalisé] = dossier }, et longueurs des
-- noms normalisés, de la plus grande à la plus petite.
local function LoadedAddons()
	local getNum = C_AddOns and C_AddOns.GetNumAddOns
	local getInfo = C_AddOns and C_AddOns.GetAddOnInfo
	local byName, lengths, seenLength = {}, {}, {}
	for index = 1, (getNum and getInfo and getNum() or 0) do
		local addon = getInfo(index)
		if type(addon) == "string" and not Excluded(addon) and IsLoaded(addon) then
			local key = Normalize(addon)
			if #key >= MIN_NAME then
				byName[key] = addon
				if not seenLength[#key] then
					seenLength[#key] = true
					lengths[#lengths + 1] = #key
				end
			end
		end
	end
	table.sort(lengths, function(a, b)
		return a > b
	end)
	return byName, lengths
end

-- Vrai si un nom court (moins de STRICT_NAME) est bien écrit tel quel au début de la globale et suivi
-- d'une frontière (chiffre, « _ », majuscule ou fin) : évite les mots qui commencent par hasard pareil.
local function ShortNameMatches(name, key)
	if name:sub(1, #key):lower() ~= key then
		return false
	end
	local nextChar = name:sub(#key + 1, #key + 1)
	return nextChar == "" or nextChar:match("[%d_%u]") ~= nil
end

-- Addon auquel revient une globale (nom le plus long qui en est le début), ou nil.
local function OwnerOf(name, byName, lengths)
	local key = Normalize(name)
	for _, length in ipairs(lengths) do
		if length <= #key then
			local prefix = key:sub(1, length)
			local addon = byName[prefix]
			if addon and (length >= STRICT_NAME or ShortNameMatches(name, prefix)) then
				return addon
			end
		end
	end
	return nil
end

-- Vrai si la table est un historique, un cache ou un journal (SKIPPED_TABLES) : pas capturée.
local function IsSkippedTable(name)
	local lower = name:lower()
	for _, pattern in ipairs(SKIPPED_TABLES) do
		if lower:find(pattern, 1, true) then
			return true
		end
	end
	return false
end

-- Tables de réglages de chaque addon chargé : { [dossier] = { noms triés } } (un seul passage sur
-- les globales). Seules les tables simples (IsPlainTable) sont gardées, hors historiques, caches et
-- journaux (IsSkippedTable).
local function SettingsTables()
	local byName, lengths = LoadedAddons()
	local result = {}
	for name, value in pairs(_G) do
		if type(value) == "table" and type(name) == "string" and name:match("^[%a_][%w_]*$") then
			local addon = not IsSkippedTable(name) and OwnerOf(name, byName, lengths)
			if addon and IsPlainTable(value) then
				result[addon] = result[addon] or {}
				table.insert(result[addon], name)
			end
		end
	end
	for _, names in pairs(result) do
		table.sort(names)
	end
	return result
end

-- Addons chargés qui ont des tables de réglages, triés par titre (menu « Nouveau ») :
-- { { addon = "EllesmereTargetMarkers", label = "Ellesmere Target Markers" }, ... }.
function ns.AddonVarsList()
	local list = {}
	for addon in pairs(SettingsTables()) do
		list[#list + 1] = { addon = addon, label = AddonTitle(addon) }
	end
	table.sort(list, function(a, b)
		return a.label:lower() < b.label:lower()
	end)
	return list
end

-- CAPTURE ------------------------------------------------------------------------------------

-- Réglages actuels de l'addon : texte et nom du profil, ou nil et la raison.
function ns.ExportAddonVars(addon)
	if not IsLoaded(addon) then
		return nil, L["%s n'est pas chargé."]:format(addon)
	end
	local names = SettingsTables()[addon] or {}
	local lines = { HEADER, "addon=" .. addon, "# personnage : " .. P.GetCharKey() }
	for _, name in ipairs(names) do
		local text = ns.SerializeValue(_G[name])
		if text then
			lines[#lines + 1] = name .. "=" .. text
		end
	end
	if #lines == 3 then
		return nil, L["Aucun réglage enregistré pour %s."]:format(AddonTitle(addon))
	end
	local text = table.concat(lines, "\n")
	if #text > MAX_TEXT then
		return nil, L["Réglages de %s trop volumineux (%d Ko) : passez par l'export de l'addon."]
			:format(AddonTitle(addon), math.floor(#text / 1024))
	end
	local day = date("%d/%m/%Y", GetServerTime())
	return text, AddonTitle(addon) .. " (" .. day .. ")"
end

-- LECTURE ------------------------------------------------------------------------------------

-- Chaîne relue : { addon, origin, entries = { { var, value } } } ; ou nil et la raison.
local function Parse(text)
	text = tostring(text or ""):gsub("\r", "")
	if text:match("^[^\n]*") ~= HEADER then
		return nil, L["Ce n'est pas un profil de réglages d'addon."]
	end
	local result = { entries = {} }
	for line in text:gmatch("[^\n]+") do
		local addon = line:match("^addon=(.+)$")
		local origin = line:match("^# personnage : (.+)$")
		if addon then
			result.addon = addon
		elseif origin then
			result.origin = origin
		elseif line ~= HEADER and not line:match("^#") then
			local var, rest = line:match("^([%a_][%w_]*)=(.*)$")
			local value = var and ns.ParseValueText(rest)
			if value ~= nil then
				result.entries[#result.entries + 1] = { var = var, value = value }
			end
		end
	end
	if not result.addon or not result.addon:match("^[%w_%-%.]+$") then
		return nil, L["Addon inconnu dans ce profil."]
	end
	if #result.entries == 0 then
		return nil, L["Aucun réglage lisible dans ce profil."]
	end
	return result
end

-- Addon du profil (icône de la ligne), ou nil.
function ns.AddonVarsAddon(text)
	return tostring(text or ""):match("\naddon=([^\n\r]+)")
end

local function VarNames(parsed)
	local names = {}
	for _, entry in ipairs(parsed.entries) do
		names[#names + 1] = entry.var
	end
	return names
end

-- Lignes de détail de l'infobulle.
function ns.AddonVarsDetails(text)
	local parsed = Parse(text)
	if not parsed then
		return nil
	end
	local lines = {
		L["Addon : %s"]:format(AddonTitle(parsed.addon)),
		L["Tables : %s"]:format(table.concat(VarNames(parsed), ", ")),
	}
	if parsed.origin then
		lines[#lines + 1] = L["Capturés sur %s"]:format(parsed.origin)
	end
	if not IsLoaded(parsed.addon) then
		lines[#lines + 1] = L["%s n'est pas chargé ici : activez-le avant d'appliquer."]:format(parsed.addon)
	end
	return lines
end

-- Texte de confirmation avant d'appliquer.
function ns.AddonVarsConfirm(profile)
	local parsed = Parse(profile.text)
	if not parsed then
		return L["Ce n'est pas un profil de réglages d'addon."]
	end
	return L["Les réglages de %s vont être remplacés : ceux du compte pour tous ses personnages, ceux propres à un personnage sur le personnage joué. L'addon doit rester activé ; l'interface sera rechargée ensuite."]
		:format(AddonTitle(parsed.addon))
end

-- APPLICATION --------------------------------------------------------------------------------

-- Remplace une table de réglages : sur place si l'ancienne et la nouvelle valeur sont des tables
-- (les références gardées par l'addon restent bonnes), sinon par affectation.
local function Replace(var, value)
	local current = _G[var]
	if type(current) == "table" and type(value) == "table" then
		wipe(current)
		for key, item in pairs(value) do
			current[key] = item
		end
	else
		_G[var] = value
	end
end

-- Écrit les réglages dans les tables de l'addon chargé : ok, message, rechargement nécessaire ; ou
-- nil et la raison. Une table n'est écrite que si son nom revient bien à cet addon ici et si sa
-- valeur actuelle est absente ou une table simple (jamais une fenêtre ni du code).
function ns.ApplyAddonVars(text)
	local parsed, reason = Parse(text)
	if not parsed then
		return nil, reason
	end
	if InCombatLockdown() then
		return nil, L["Impossible en combat."]
	end
	if Excluded(parsed.addon) then
		return nil, L["Les réglages de Polypode passent par le genre « Polypode (et ses addons) »."]
	end
	if not IsLoaded(parsed.addon) then
		return nil, L["%s n'est pas chargé ici : activez-le avant d'appliquer."]:format(parsed.addon)
	end
	local byName, lengths = LoadedAddons()
	local written, ignored = 0, {}
	for _, entry in ipairs(parsed.entries) do
		local current = _G[entry.var]
		local plain = current == nil or (type(current) == "table" and IsPlainTable(current))
		if OwnerOf(entry.var, byName, lengths) == parsed.addon and plain then
			Replace(entry.var, entry.value)
			written = written + 1
		else
			ignored[#ignored + 1] = entry.var
		end
	end
	if written == 0 then
		return nil, L["Aucune de ces tables n'appartient à %s ici : rien n'a été écrit."]:format(AddonTitle(parsed.addon))
	end
	local message = L["%d table(s) de réglages de %s écrite(s)."]:format(written, AddonTitle(parsed.addon))
	if #ignored > 0 then
		message = message .. " " .. L["Ignorées : %s."]:format(table.concat(ignored, ", "))
	end
	return true, message, true
end
