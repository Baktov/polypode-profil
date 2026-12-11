-- Polypode Profil: Variables — réglages d'un addon quelconque, par écriture directe de ses SavedVariables (genre « addonvars »)

local _, ns = ...
local P = Polypode
local L = ns.L

-- Pour les addons sans export : on capture les tables que l'addon déclare dans son .toc
-- (## SavedVariables : réglages du compte ; ## SavedVariablesPerCharacter : réglages du personnage
-- joué), et on les réécrit telles quelles en mémoire sur un autre compte ou personnage, puis on
-- recharge : le jeu enregistre alors ces tables et l'addon les relit au démarrage.
--
-- L'addon doit être ACTIVÉ et chargé là où l'on applique : le jeu n'enregistre que les
-- SavedVariables des addons chargés (écrites pour un addon désactivé, elles seraient perdues).
-- Les tables sont remplacées sur place (vidées puis remplies) : l'addon, qui garde souvent une
-- référence vers elles, voit les nouvelles valeurs jusqu'au rechargement.
--
-- Chaîne (jamais traduite, relue à l'import) :
--   Polypode variables v1
--   addon=EllesmereTargetMarkers
--   # personnage : Nom-Royaume
--   compte.EllesmereTargetMarkersDB={["locked"]=true,["scale"]=0.7,...}
--   personnage.UneTableDuPersonnage={...}
-- Valeurs écrites et relues par ns.SerializeValue / ns.ParseValueText (Reglages.lua : sous-ensemble
-- de Lua, jamais exécuté).

local HEADER = "Polypode variables v1"
local SCOPE_ACCOUNT, SCOPE_CHAR = "compte", "personnage"
-- Au-delà, la chaîne ferait ramer la zone de texte et la synchro entre clients.
local MAX_TEXT = 512 * 1024

local function GetMetadata(addon, field)
	local getMetadata = C_AddOns and C_AddOns.GetAddOnMetadata
	if not getMetadata then
		return nil
	end
	local ok, value = pcall(getMetadata, addon, field)
	return ok and value or nil
end

local function IsLoaded(addon)
	local isLoaded = C_AddOns and C_AddOns.IsAddOnLoaded
	return isLoaded and isLoaded(addon) and true or false
end

-- Noms de variables d'une ligne du .toc (« A, B »), dans l'ordre.
local function SplitVars(value)
	local list = {}
	for name in tostring(value or ""):gmatch("[^,%s]+") do
		if name:match("^[%a_][%w_]*$") then
			list[#list + 1] = name
		end
	end
	return list
end

-- Tables déclarées par l'addon : { compte = { noms }, personnage = { noms } }.
local function DeclaredVars(addon)
	return {
		[SCOPE_ACCOUNT] = SplitVars(GetMetadata(addon, "SavedVariables")),
		[SCOPE_CHAR] = SplitVars(GetMetadata(addon, "SavedVariablesPerCharacter")),
	}
end

local function IsDeclared(declared, scope, var)
	for _, name in ipairs(declared[scope] or {}) do
		if name == var then
			return true
		end
	end
	return false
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

-- Addons chargés qui déclarent des SavedVariables, triés par titre (menu « Nouveau ») :
-- { { addon = "EllesmereTargetMarkers", label = "Ellesmere Target Markers" }, ... }.
function ns.AddonVarsList()
	local getNum = C_AddOns and C_AddOns.GetNumAddOns
	local getInfo = C_AddOns and C_AddOns.GetAddOnInfo
	local list = {}
	for index = 1, (getNum and getInfo and getNum() or 0) do
		local addon = getInfo(index)
		if type(addon) == "string" and not Excluded(addon) and IsLoaded(addon) then
			local declared = DeclaredVars(addon)
			if #declared[SCOPE_ACCOUNT] + #declared[SCOPE_CHAR] > 0 then
				list[#list + 1] = { addon = addon, label = AddonTitle(addon) }
			end
		end
	end
	table.sort(list, function(a, b)
		return a.label:lower() < b.label:lower()
	end)
	return list
end

-- CAPTURE ------------------------------------------------------------------------------------

-- Réglages actuels de l'addon (compte et personnage joué) : texte et nom du profil, ou nil et la raison.
function ns.ExportAddonVars(addon)
	if not IsLoaded(addon) then
		return nil, L["%s n'est pas chargé."]:format(addon)
	end
	local declared = DeclaredVars(addon)
	local lines = { HEADER, "addon=" .. addon, "# personnage : " .. P.GetCharKey() }
	local count = 0
	for _, scope in ipairs({ SCOPE_ACCOUNT, SCOPE_CHAR }) do
		for _, var in ipairs(declared[scope]) do
			local value = _G[var]
			local text = value ~= nil and ns.SerializeValue(value)
			if text then
				lines[#lines + 1] = scope .. "." .. var .. "=" .. text
				count = count + 1
			end
		end
	end
	if count == 0 then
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

-- Chaîne relue : { addon, origin, entries = { { scope, var, value } } } ; ou nil et la raison.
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
		elseif line ~= HEADER then
			local scope, var, rest = line:match("^(%a+)%.([%a_][%w_]*)=(.*)$")
			if scope == SCOPE_ACCOUNT or scope == SCOPE_CHAR then
				local value = ns.ParseValueText(rest)
				if value ~= nil then
					result.entries[#result.entries + 1] = { scope = scope, var = var, value = value }
				end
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

-- Noms des tables d'une portée, séparés par des virgules.
local function VarNames(parsed, scope)
	local names = {}
	for _, entry in ipairs(parsed.entries) do
		if entry.scope == scope then
			names[#names + 1] = entry.var
		end
	end
	return names
end

-- Lignes de détail de l'infobulle.
function ns.AddonVarsDetails(text)
	local parsed = Parse(text)
	if not parsed then
		return nil
	end
	local lines = { L["Addon : %s"]:format(AddonTitle(parsed.addon)) }
	local account, char = VarNames(parsed, SCOPE_ACCOUNT), VarNames(parsed, SCOPE_CHAR)
	if #account > 0 then
		lines[#lines + 1] = L["Compte : %s"]:format(table.concat(account, ", "))
	end
	if #char > 0 then
		lines[#lines + 1] = L["Personnage : %s"]:format(table.concat(char, ", "))
	end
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
	local account, char = #VarNames(parsed, SCOPE_ACCOUNT), #VarNames(parsed, SCOPE_CHAR)
	local scope
	if account > 0 and char > 0 then
		scope = L["ceux du compte (tous les personnages de ce compte) et ceux du personnage joué"]
	elseif account > 0 then
		scope = L["ceux du compte (tous les personnages de ce compte)"]
	else
		scope = L["ceux du personnage joué"]
	end
	return L["Les réglages de %s vont être remplacés : %s. L'addon doit rester activé ; l'interface sera rechargée ensuite."]
		:format(AddonTitle(parsed.addon), scope)
end

-- APPLICATION --------------------------------------------------------------------------------

-- Remplace une SavedVariable : sur place si l'ancienne et la nouvelle valeur sont des tables (les
-- références gardées par l'addon restent bonnes), sinon par affectation.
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
-- nil et la raison. Seules les tables que l'addon déclare encore, dans la même portée, sont écrites.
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
	local declared = DeclaredVars(parsed.addon)
	local written, ignored = 0, {}
	for _, entry in ipairs(parsed.entries) do
		if IsDeclared(declared, entry.scope, entry.var) then
			Replace(entry.var, entry.value)
			written = written + 1
		else
			ignored[#ignored + 1] = entry.var
		end
	end
	if written == 0 then
		return nil, L["%s ne déclare plus ces réglages : rien n'a été écrit."]:format(AddonTitle(parsed.addon))
	end
	local message = L["%d table(s) de réglages de %s écrite(s)."]:format(written, AddonTitle(parsed.addon))
	if #ignored > 0 then
		message = message .. " " .. L["Ignorées (plus déclarées par l'addon) : %s."]:format(table.concat(ignored, ", "))
	end
	return true, message, true
end
