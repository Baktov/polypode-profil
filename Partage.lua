-- Polypode Profil: Partage — liste des addons du personnage, mise en forme pour Discord

local _, ns = ...
local L = ns.L

-- PARTAGE D'ADDONS (genre « addonshare ») : addons cochés pour le personnage joué (comme la liste
-- des AddOns de Blizzard), lus dans leur .toc :
--   titre et description : C_AddOns.GetAddOnInfo (description dans la langue du client) ;
--   version, catégorie (## Category, localisée par le jeu), groupe (## Group : modules d'un même
--   addon, comptés sous l'addon principal), lien (## X-Curse-Project-ID, sinon ## X-Wago-ID,
--   sinon ## X-Website) : C_AddOns.GetAddOnMetadata, chaque lecture sous pcall (le jeu refuse
--   certains champs, voir Variables.lua).
-- Deux formats de texte Discord : court (une ligne par catégorie) ou détaillé (une ligne par
-- addon : version, description raccourcie, lien entre < > pour éviter les aperçus). Découpé en
-- messages de MESSAGE_LIMIT caractères au plus (Discord : 2 000), séparés par une ligne
-- « ===== Message n/N ===== » à ne pas copier. Texte affiché seulement, jamais relu : traduit.

local MESSAGE_LIMIT = 1900
local NOTES_LIMIT = 90
local CURSE_URL = "https://www.curseforge.com/projects/%s"
local WAGO_URL = "https://addons.wago.io/addons/%s"
-- Catégorie des bibliothèques (Ace3, LibStub...) dans les langues livrées : comptées, pas listées.
local LIBRARY_CATEGORIES = {
	libraries = true, ["bibliothèques"] = true, bibliotheken = true, bibliotecas = true, librerie = true,
}

local function Meta(name, field)
	local ok, value = pcall(C_AddOns.GetAddOnMetadata, name, field)
	if ok and type(value) == "string" and value ~= "" then
		return value
	end
end

-- Sans codes de couleur, d'icône ni retours à la ligne.
local function Plain(text)
	text = tostring(text or "")
	text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("|A.-|a", "")
	text = text:gsub("|n", " "):gsub("[\r\n\t]+", " "):gsub("%s%s+", " ")
	return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Caractères de mise en forme de Discord neutralisés.
local function Escape(text)
	return (text:gsub("([%*_~`|>\\])", "\\%1"))
end

-- Coupe à limit octets sans casser un caractère UTF-8, avec « … ».
local function Shorten(text, limit)
	if #text <= limit then
		return text
	end
	local cut = text:sub(1, limit):gsub("[\192-\255][\128-\191]*$", "")
	return (cut:gsub("%s+%S*$", "")) .. "…"
end

local function Link(name)
	local curse = Meta(name, "X-Curse-Project-ID")
	if curse and curse:match("^%d+$") then
		return CURSE_URL:format(curse), "curse", curse
	end
	local wago = Meta(name, "X-Wago-ID")
	if wago and wago:match("^[%w_-]+$") then
		return WAGO_URL:format(wago), "wago", wago
	end
	local website = Meta(name, "X-Website")
	if website and website:match("^https?://%S+$") then
		return website, "web"
	end
end

local function Enabled(name)
	return (C_AddOns.GetAddOnEnableState(name, UnitGUID("player")) or 0) > 0
end

-- Addons cochés pour le personnage joué : liste triée par catégorie puis titre, nombre de
-- bibliothèques écartées. Chaque entrée : name, title, version, notes, category, link, linkKind,
-- linkID, modules (nombre de modules regroupés sous lui). loose : tout dossier « Addon_Xxx » est
-- regroupé, même publié à part (format court : « BigWigs (+11) »).
function ns.CollectAddonShare(loose)
	if not (C_AddOns and C_AddOns.GetNumAddOns and C_AddOns.GetAddOnInfo and C_AddOns.GetAddOnEnableState) then
		return nil
	end
	local byName, entries, libraries = {}, {}, 0
	local grouped = {} -- [nom] = groupe déclaré
	for index = 1, C_AddOns.GetNumAddOns() do
		local name, title, notes = C_AddOns.GetAddOnInfo(index)
		if name and not name:find("^Blizzard_") and Enabled(name) then
			local category = Plain(Meta(name, "Category"))
			if LIBRARY_CATEGORIES[category:lower()] then
				libraries = libraries + 1
			else
				local version = Plain(Meta(name, "Version"))
				if version:find("@") then -- version non remplie par l'empaquetage
					version = ""
				end
				local link, linkKind, linkID = Link(name)
				local entry = {
					name = name,
					title = Plain(title) ~= "" and Plain(title) or name,
					version = version,
					notes = Plain(notes),
					category = category,
					link = link,
					linkKind = linkKind,
					linkID = linkID,
					modules = 0,
				}
				byName[name] = entry
				grouped[name] = Meta(name, "Group")
			end
		end
	end
	-- Modules : ## Group = autre addon coché, sinon dossier « Addon_Xxx » / « Addon-Xxx » d'un addon
	-- coché (le plus long nom), sans lien propre ou avec le même (BigWigs, Altoholic, BtWQuests... ;
	-- pas les extensions publiées à part, comme celles de HandyNotes) : comptés sous l'addon principal.
	local function MainOf(name, entry)
		local group = grouped[name]
		if group and group ~= name and byName[group] then
			return byName[group]
		end
		local best
		for other, candidate in pairs(byName) do
			if other ~= name and #other >= 3 and (not best or #other > #best.name)
				and (name:sub(1, #other + 1) == other .. "_" or name:sub(1, #other + 1) == other .. "-") then
				best = candidate
			end
		end
		if best and (loose or not entry.linkID or entry.linkID == best.linkID) then
			return best
		end
		-- Format court seulement : titre « Addon: … », « Addon […] » ou « Addon - … » d'un addon coché
		-- (extensions de BtWQuests, dont le dossier ne suit pas le nom).
		if loose then
			for other, candidate in pairs(byName) do
				local title = candidate.title
				if other ~= name and #title >= 3 and (not best or #title > #best.title) then
					local rest = entry.title:sub(#title + 1)
					if entry.title:sub(1, #title) == title and (rest:find("^:") or rest:find("^ %[") or rest:find("^ %- ")) then
						best = candidate
					end
				end
			end
			return best
		end
	end
	for name, entry in pairs(byName) do
		local main = MainOf(name, entry)
		for _ = 1, 5 do -- module d'un module : compté sous l'addon de tête
			local upper = main and MainOf(main.name, main)
			if not upper then
				break
			end
			main = upper
		end
		if main then
			main.modules = main.modules + 1
		else
			entries[#entries + 1] = entry
		end
	end
	table.sort(entries, function(a, b)
		local ca, cb = a.category ~= "" and a.category:lower() or "\255", b.category ~= "" and b.category:lower() or "\255"
		if ca ~= cb then
			return ca < cb
		end
		return a.title:lower() < b.title:lower()
	end)
	return entries, libraries
end

local function GameLabel()
	local version, _, _, toc = GetBuildInfo()
	local game = (tonumber(toc) or 0) >= 100000 and "Retail" or "WoW Forever"
	return game .. " " .. tostring(version or "")
end

-- Lignes groupées en messages de MESSAGE_LIMIT octets au plus.
local function Messages(lines)
	local messages, current, size = {}, {}, 0
	for _, line in ipairs(lines) do
		if size > 0 and size + #line + 1 > MESSAGE_LIMIT then
			-- Titre de catégorie (et ligne vide qui le précède) passé au message suivant.
			local carried = {}
			while #current > 1 and (current[#current]:find("^__%*%*") or current[#current] == "") do
				table.insert(carried, 1, table.remove(current))
			end
			while carried[1] == "" do
				table.remove(carried, 1)
			end
			messages[#messages + 1] = table.concat(current, "\n")
			current, size = carried, 0
			for _, kept in ipairs(carried) do
				size = size + #kept + 1
			end
		end
		current[#current + 1] = line
		size = size + #line + 1
	end
	if #current > 0 then
		messages[#messages + 1] = table.concat(current, "\n")
	end
	if #messages <= 1 then
		return messages[1] or ""
	end
	local parts = {}
	for index, message in ipairs(messages) do
		parts[#parts + 1] = L["===== Message %d/%d (ne pas copier cette ligne) ====="]:format(index, #messages)
		parts[#parts + 1] = message
	end
	return table.concat(parts, "\n")
end

-- Texte Discord des addons cochés : detailed = une ligne par addon, sinon une ligne par catégorie.
-- Renvoie texte, nom du profil ; ou nil, raison.
function ns.ExportAddonShare(detailed)
	local entries, libraries = ns.CollectAddonShare(not detailed)
	if not entries then
		return nil, L["Liste des addons illisible sur ce client."]
	elseif #entries == 0 then
		return nil, L["Aucun addon coché pour ce personnage."]
	end
	local lines = {
		L["**Addons de %s** · %s · %d addon(s)"]:format(Escape(UnitName("player") or "?"), GameLabel(), #entries),
	}
	if libraries > 0 then
		lines[#lines + 1] = L["_(%d bibliothèque(s) non listée(s))_"]:format(libraries)
	end
	local category
	local names = {}
	local function FlushShort()
		if #names > 0 then
			lines[#lines + 1] = L["**%s** : %s"]:format(Escape(category ~= "" and category or L["Sans catégorie"]),
				table.concat(names, ", "))
			names = {}
		end
	end
	for _, entry in ipairs(entries) do
		if entry.category ~= category then
			if detailed then
				lines[#lines + 1] = ""
				lines[#lines + 1] = "__**" .. Escape(entry.category ~= "" and entry.category or L["Sans catégorie"]) .. "**__"
			else
				FlushShort()
			end
			category = entry.category
		end
		if detailed then
			local line = "- **" .. Escape(entry.title) .. "**"
			if entry.version ~= "" then
				line = line .. " `" .. entry.version:gsub("`", "") .. "`"
			end
			if entry.modules > 0 then
				line = line .. " " .. L["(+%d module(s))"]:format(entry.modules)
			end
			if entry.notes ~= "" then
				line = line .. " — " .. Escape(Shorten(entry.notes, NOTES_LIMIT))
			end
			if entry.link then
				line = line .. " <" .. entry.link .. ">"
			end
			lines[#lines + 1] = line
		else
			names[#names + 1] = Escape(entry.title) .. (entry.modules > 0 and (" (+" .. entry.modules .. ")") or "")
		end
	end
	if not detailed then
		FlushShort()
	end
	lines[#lines + 1] = ""
	lines[#lines + 1] = L["_Liste faite avec Polypode Profil_"]
	local name = (detailed and L["Partage d'addons détaillé (%s)"] or L["Partage d'addons court (%s)"])
		:format(date(L["%d/%m/%Y"]))
	return Messages(lines), name
end

-- CHAÎNE POUR LE SITE HISTOIRE (3.22.0), à coller sur sa page « Partager mes addons », qui en fait
-- une page publique temporaire. Format propre, relu par le site (jamais traduit) :
--   Polypode partage addons v1
--   personnage=<nom>   jeu=<Retail 12.1.7>   langue=<frFR>   bibliotheques=<n>
--   a=<dossier>;<titre>;<version>;<catégorie>;<genre du lien>;<n° ou adresse>;<modules>;<description>
-- Champs encodés %XX pour % ; | et retours à la ligne (SiteEnc). Regroupement strict (comme le
-- format détaillé), description entière.
local SITE_HEADER = "Polypode partage addons v1"

local function SiteEnc(value)
	return (tostring(value or ""):gsub("[%%;|\r\n]", function(c)
		return string.format("%%%02X", c:byte())
	end))
end

function ns.ExportAddonShareSite()
	local entries, libraries = ns.CollectAddonShare(false)
	if not entries then
		return nil, L["Liste des addons illisible sur ce client."]
	elseif #entries == 0 then
		return nil, L["Aucun addon coché pour ce personnage."]
	end
	local lines = {
		SITE_HEADER,
		"personnage=" .. SiteEnc(UnitName("player") or "?"),
		"jeu=" .. SiteEnc(GameLabel()),
		"langue=" .. SiteEnc(GetLocale and GetLocale() or ""),
		"bibliotheques=" .. libraries,
	}
	for _, entry in ipairs(entries) do
		local link = entry.linkKind == "web" and entry.link or entry.linkID
		lines[#lines + 1] = "a=" .. table.concat({
			SiteEnc(entry.name), SiteEnc(entry.title), SiteEnc(entry.version), SiteEnc(entry.category),
			SiteEnc(entry.linkKind), SiteEnc(link), tostring(entry.modules), SiteEnc(entry.notes),
		}, ";")
	end
	return table.concat(lines, "\n"), L["Partage d'addons pour le site (%s)"]:format(date(L["%d/%m/%Y"]))
end

-- Infobulle : nombre de lignes d'addons et de messages (texte Discord), ou d'addons (chaîne du site).
function ns.AddonShareDetails(text)
	text = tostring(text or "")
	if text:find("^%s*" .. SITE_HEADER) then
		local count = 0
		for _ in text:gmatch("\na=") do
			count = count + 1
		end
		return { L["%d addon(s)"]:format(count), L["À coller sur la page « Partager mes addons » du site Histoire"] }
	end
	local addons, messages = 0, 0
	for line in text:gmatch("[^\n]+") do
		if line:find("^%- %*%*") then
			addons = addons + 1
		elseif line:find("^===== ") then
			messages = messages + 1
		end
	end
	local details = {}
	if addons > 0 then
		details[#details + 1] = L["%d addon(s)"]:format(addons)
	end
	details[#details + 1] = L["%d message(s) Discord"]:format(math.max(messages, 1))
	details[#details + 1] = L["Copier chaque message à part dans Discord"]
	return details
end

-- ENVOI AU SITE HISTOIRE (3.23.0) : la chaîne du site confiée à Polypode Histoire
-- (P.HistoireAddonShare, Histoire 1.37.0), qui la range dans son fichier de compte, envoyé au site
-- par l'utilitaire d'envoi au prochain /reload ou à la fermeture du jeu. Réservé pour l'instant
-- au BattleTag du développeur, reconnu par son empreinte (djb2 du BattleTag en minuscules) pour
-- ne pas l'écrire en clair dans ce dépôt public.
local SITE_SEND_TAGS = { [147605021] = true }

local function TagPrint(tag)
	local h = 5381
	for i = 1, #tag do
		h = (h * 33 + tag:byte(i)) % 4294967296
	end
	return h
end

function ns.CanSendAddonShareToSite()
	local P = Polypode
	if not (P and P.HistoireAddonShare and BNGetInfo) then
		return false
	end
	local ok, _, battleTag = pcall(BNGetInfo)
	return ok and type(battleTag) == "string" and SITE_SEND_TAGS[TagPrint(battleTag:lower())] or false
end

-- Renvoie le message à afficher.
function ns.SendAddonShareToSite()
	local text, reason = ns.ExportAddonShareSite()
	if not text then
		return reason
	end
	if Polypode and Polypode.HistoireAddonShare and Polypode.HistoireAddonShare(text) then
		return L["Liste confiée à Polypode Histoire : sur le site au prochain /reload ou à la fermeture du jeu."]
	end
	return L["Polypode Histoire n'a pas pu garder la liste (addon absent ou trop ancien)."]
end
