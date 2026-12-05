-- Polypode Profil: Sauvegarde — capture datée de plusieurs genres d'un coup

local _, ns = ...
local P = Polypode
local L = ns.L

-- Une sauvegarde capture d'un coup les genres cochés dans le panneau « Sauvegarde » (UI.lua) et
-- enregistre chaque chaîne comme un profil ordinaire, rangé sous le personnage joué, avec
-- profile.backup = id de la sauvegarde et profile.backupName = « Sauvegarde du jj/mm/aaaa hh:mm »
-- (ns.Save, synchro PROFBACK : Profil.lua). La liste les regroupe sous un nœud repliable, d'où
-- « Tout appliquer » et « Supprimer la sauvegarde » (UI.lua).
--
-- ns.BACKUP_ITEMS : { key, kind, label, default, capture(done) } dans l'ordre du panneau ;
-- capture appelle done(résultats) avec résultats = { { text, name }, ... } (vide : rien à
-- capturer), ou done(nil, raison) ; une seule fois, tout de suite ou plus tard (apparence).
-- Ensembles d'équipement exclus : ils restent dans le menu « Nouveau ».

-- Capture d'une seule chaîne par une fonction d'export qui renvoie texte, nom ou nil, raison.
local function One(export, ...)
	local count, args = select("#", ...), { ... }
	return function(done)
		local text, nameOrReason = export(unpack(args, 1, count))
		if text then
			done({ { text = text, name = nameOrReason } })
		else
			done(nil, nameOrReason)
		end
	end
end

-- Profil actif d'un addon (GetXProfiles renvoie noms, actif), exporté par export(actif).
local function Active(getProfiles, export)
	return function(done)
		local _, active = getProfiles()
		if not active then
			done(nil, L["Aucun profil actif."])
			return
		end
		One(export, active)(done)
	end
end

local function Now()
	return date("%d/%m/%Y %H:%M", GetServerTime())
end

ns.BACKUP_ITEMS = {
	{ key = "polypode", kind = "polypode", default = true, label = L["Polypode et ses addons (positions et options)"],
		capture = One(function()
			return ns.ExportPolypode()
		end) },
	{ key = "actionbars", kind = "actionbars", default = true, capture = One(function()
		return ns.ExportActionBars()
	end) },
	{ key = "options", kind = "options", default = true, label = L["Options de WoW (toutes les catégories)"],
		capture = One(function()
			return ns.ExportOptions(nil)
		end) },
	{ key = "bindings", kind = "bindings", default = true, capture = One(function()
		return ns.ExportBindings()
	end) },
	{ key = "chat", kind = "chat", default = true, capture = One(function()
		return ns.ExportChat()
	end) },
	{ key = "addons", kind = "addons", default = true, capture = One(function()
		return ns.ExportAddons()
	end) },
	{ key = "title", kind = "title", default = true, capture = One(function()
		return ns.ExportTitle()
	end) },
	-- Toutes les macros, générales et propres au personnage : un profil chacune.
	{ key = "macro", kind = "macro", default = true, label = L["Toutes les macros"], capture = function(done)
		local results = {}
		for _, macro in ipairs(ns.GetMacros()) do
			local text, name = ns.ExportMacro(macro.index)
			if text then
				results[#results + 1] = { text = text, name = name }
			end
		end
		done(results)
	end },
	{ key = "transmog", kind = "transmog", label = L["Apparence actuelle"], capture = function(done)
		ns.ExportCurrentAppearance(function(text, reason)
			if text then
				done({ { text = text, name = L["Apparence actuelle (%s)"]:format(Now()) } })
			else
				done(nil, reason)
			end
		end)
	end },
	{ key = "editmode", kind = "editmode", label = L["Mode Édition (disposition active)"], capture = function(done)
		for _, entry in ipairs(ns.GetEditModeLayouts()) do
			if entry.active then
				local text, reason = ns.ExportEditModeLayout(entry.layout)
				if text then
					done({ { text = text, name = L["Mode Édition — %s"]:format(entry.name) } })
				else
					done(nil, reason)
				end
				return
			end
		end
		done(nil, L["Aucune disposition du mode Édition disponible."])
	end },
	{ key = "talents", kind = "talents", label = L["Talents (configuration active)"], capture = One(function()
		return ns.ExportTalents()
	end) },
	-- Addons.
	{ key = "simpleaddonmanager", kind = "simpleaddonmanager", label = L["%s (tous les profils)"]:format("Simple Addon Manager"),
		capture = function(done)
			local results = {}
			for _, name in ipairs(ns.GetSAMProfiles()) do
				local text = ns.ExportSAMProfile(name)
				if text then
					results[#results + 1] = { text = text, name = name }
				end
			end
			done(results)
		end },
	{ key = "elvui", kind = "elvui", label = L["%s (profil actif et réglages du personnage)"]:format("ElvUI"),
		capture = function(done)
			local results = {}
			local _, active = ns.GetElvUIProfiles()
			local text, name = nil, nil
			if active then
				text, name = ns.ExportElvUI("profile", active)
				if text then
					results[#results + 1] = { text = text, name = name }
				end
			end
			text, name = ns.ExportElvUI("private")
			if text then
				results[#results + 1] = { text = text, name = name }
			end
			if #results == 0 then
				done(nil, name)
			else
				done(results)
			end
		end },
	{ key = "ellesmereui", kind = "ellesmereui", label = L["%s (export complet)"]:format("EllesmereUI"),
		capture = One(function()
			return ns.ExportEllesmereUIFull()
		end) },
	{ key = "details", kind = "details", label = L["%s (profil actif)"]:format("Details!"),
		capture = Active(function()
			return ns.GetDetailsProfiles()
		end, function(name)
			return ns.ExportDetails(name)
		end) },
	{ key = "naowhforever", kind = "naowhforever", label = L["%s (profil actif)"]:format("Naowh Forever"),
		capture = Active(function()
			return ns.GetNaowhForeverProfiles()
		end, function(name)
			return ns.ExportNaowhForever(name)
		end) },
	{ key = "tlm", kind = "tlm", label = L["%s (configurations de la spécialisation)"]:format("TalentLoadoutManager"),
		capture = function(done)
			local results = {}
			for _, loadout in ipairs(ns.GetTLMLoadouts()) do
				local text, name = ns.ExportTLM(loadout.id, loadout.name)
				if text then
					results[#results + 1] = { text = text, name = name }
				end
			end
			done(results)
		end },
}

-- Baganator, Chattynator, Platynator : profil actif, capture bêta (format recopié).
for _, kind in ipairs({ "baganator", "chattynator", "platynator" }) do
	table.insert(ns.BACKUP_ITEMS, {
		key = kind,
		kind = kind,
		label = L["%s (profil actif, bêta)"]:format(ns.KindLabel(kind)),
		capture = Active(function()
			return ns.GetPlusmouseProfiles(kind)
		end, function(name)
			return ns.ExportPlusmouse(kind, name)
		end),
	})
end

-- Libellé par défaut : celui du genre ; addon = section « Addons » du panneau (profils d'addons).
for _, item in ipairs(ns.BACKUP_ITEMS) do
	item.label = item.label or ns.KindLabel(item.kind)
	item.addon = ns.KindNamePrefix(item.kind) ~= nil or item.kind == "simpleaddonmanager"
end

local running = false

-- Capture les genres pour lesquels isSelected(item) est vrai (et dont l'addon est chargé), un
-- par un, en mémoire : rien n'est enregistré tant que pending.Commit() n'est pas appelé (UI.lua
-- le demande au joueur si une capture a échoué, pour ne pas laisser croire la sauvegarde complète).
-- finish(pending, échecs) : pending = { backup = { id, name }, count = chaînes capturées,
-- Commit() → enregistrés, échecs d'enregistrement } et lignes « genre : raison » ; ou
-- finish(nil, raison) si rien n'est lancé.
function ns.RunBackup(isSelected, finish)
	if running then
		finish(nil, L["Une sauvegarde est déjà en cours."])
		return
	end
	local items = {}
	for _, item in ipairs(ns.BACKUP_ITEMS) do
		if isSelected(item) and ns.KindAvailable(item.kind) then
			items[#items + 1] = item
		end
	end
	if #items == 0 then
		finish(nil, L["Rien à sauvegarder : cochez au moins un genre."])
		return
	end
	local backup = {
		id = string.format("%x%04x", GetServerTime(), math.random(0, 0xffff)),
		name = L["Sauvegarde du %s"]:format(Now()),
	}
	local char = P.GetCharKey()
	local captured, failures, index = {}, {}, 0
	local committed = false
	local pending = { backup = backup, count = 0 }
	-- Enregistre les chaînes capturées (une seule fois) : enregistrés, échecs.
	function pending.Commit()
		local saved, saveFailures = 0, {}
		if committed then
			return saved, saveFailures
		end
		committed = true
		for _, entry in ipairs(captured) do
			local id, why = ns.Save(nil, entry.result.name, entry.item.kind, entry.result.text, char, backup)
			if id then
				saved = saved + 1
			else
				saveFailures[#saveFailures + 1] = entry.item.label .. " : " .. tostring(why or "?")
			end
		end
		return saved, saveFailures
	end
	running = true
	local function Next()
		index = index + 1
		local item = items[index]
		if not item then
			running = false
			pending.count = #captured
			finish(pending, failures)
			return
		end
		local called = false
		local function Done(results, reason)
			if called then
				return
			end
			called = true
			if not results then
				failures[#failures + 1] = item.label .. " : " .. tostring(reason or "?")
			elseif #results == 0 then
				failures[#failures + 1] = item.label .. " : " .. L["rien à capturer"]
			else
				for _, result in ipairs(results) do
					captured[#captured + 1] = { item = item, result = result }
				end
			end
			Next()
		end
		if not pcall(item.capture, Done) then
			Done(nil, L["Capture indisponible sur ce client."])
		end
	end
	Next()
end
