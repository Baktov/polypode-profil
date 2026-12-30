# Polypode Profiles (Polypode Profil)

*Version française : [README.md](README.md)*

**"Profiles"** window of [Polypode](https://github.com/Baktov/polypode), as a separate addon: a
library of **export strings** (WoW **Edit Mode** layout, **talents**, addon profiles
(**EllesmereUI**, **ElvUI**, **Baganator**, **MySlots**, **Simple Addon Manager**...), **action
bars**) kept once and for all and available on all your characters, to quickly set up a new
character or a new window.

When disabled, Polypode works normally, with no "Profiles" button or `/poly profil` command.

> **Languages**: French, English, German, Spanish, Italian and Brazilian Portuguese, following the
> language chosen in Polypode (option "Langue / Language"). The translations were made with the help
> of Claude, Anthropic's AI: feedback from native speakers is very welcome
> ([GitHub issue](https://github.com/Baktov/polypode-profil/issues)).

---

## Installation

1. Install **Polypode** first (required dependency).
2. Put the `Polypode_Profil` folder in `World of Warcraft/_retail_/Interface/AddOns/`
   (and, for **WoW Forever**, in `World of Warcraft/_forever_/Interface/AddOns/`).
3. Enable "Polypode Profiles" in the AddOns list.

---

## Usage

The **Profiles** button (title bar of the Polypode window) or `/poly profil` opens the window
(**double-click** its title bar: back to the default size). The **?** button, right of the title,
opens the **help**: all profile types (even those whose addon is not loaded, marked as such),
group by group, with the color codes, how to capture them, the list icon and what it does.

- **On the left**, the profiles filed **by season, then under their character**. A profile's
  season is the one of its **last save** ("Midnight, season 2"; "Unknown season" for saves older
  than 1.9.0 and on WoW Forever); the current season comes first, then the others from newest to
  oldest. The same character shows in every season where it has profiles. It is shown as in
  Polypode's "Available characters": name in class color, class, level, "(you)", logged-in
  first, logged-out faded, and the same tooltip (logged in or not, teams). Your current
  character always shows in the current season, even with no profile.
  - Season header: left-click = collapse / expand the season (state kept).
  - Character header: left-click = collapse / expand its profiles of that season (state kept);
    right-click = **New** menu for this character (profile saved in the current season).
  - **Collapse all** button (right of the "Characters" title): collapses every season to only
    see their names; it becomes **Expand all** when everything is collapsed.
  - Profile (type then name, e.g. "Talents · Arcane raid"): left-click = open in the editor;
    right-click = duplicate (like the **Duplicate** button) or delete; the profile opens read-only; on hover: type, character, date, **season and game
    version** of the save (for example "Midnight, season 2 (12.1.0)"; "unknown" for saves older
    than 1.9.0) and size.
  - **Transmogrification** profile: a small icon before its name **opens the dressing room** on the
    outfit (like the string pasted in the chat; out of combat). **At the transmogrifier** (window
    open), the same icon **loads the outfit** into its window: it goes through a custom set named
    after the profile (reused if it already exists with the same outfit, otherwise created; a free
    slot is needed), then Blizzard's **Apply** button confirms it and shows its cost.
  - **Title** profile: a small icon before its name makes the current character **wear this
    title** (if known; "No title" removes the title).
  - **Macro** profile: the icon before its name is **the macro's own**; a click **adds it to the
    macros** of the current character (general or character-specific, as when captured), out of
    combat. If a macro with the same name already exists, a confirmation is asked then its icon and
    text are replaced. The profile tooltip shows the icon, the type and the text.
  - **Action bars** profile: a small icon **applies** them to the current character, after
    confirmation (warning if the profile comes from another class); see "Action bars" below.
  - **Equipment set** profile: a small icon before its name **adds the set to the equipment
    sets** of the current character (see below); the profile tooltip gives its specialization and
    number of pieces.
  - **Addon list** profile: a small icon **applies** it to the current character (after
    confirmation), then offers to **reload the interface** ("Reload" button or Enter key; on WoW
    Forever, type /reload).
  - **Simple Addon Manager** profile: a small icon **imports** it into Simple Addon Manager (after
    confirmation), then opens its own "load the profile and reload" box.
  - **ElvUI** profile: a small icon (ElvUI's) **imports** it into ElvUI, after confirmation. A
    profile becomes a **new profile** there (its name, suffixed "(2)"... if taken), activated;
    character (*private*), account (*global*) or aura filter settings **replace** the current
    ones (ElvUI offers to reload for the character's).
  - **EllesmereUI** profile: a small icon (EllesmereUI's) opens **EllesmereUI's import page** on
    the string: a profile arrives there under a **new name**; a **full export** replaces the
    account's settings (EllesmereUI asks for confirmation and reloads).
  - **Baganator**, **Chattynator**, **Platynator** profiles: a small icon (the addon's) **imports**
    it into the addon (through its import function), after confirmation: a profile becomes a **new
    profile** there (the profile's name without "Addon — ", suffixed "(2)"... if taken), activated;
    other content (Baganator categories, Platynator style) is imported.
  - **Details!** profile: a small icon **imports** it into Details! as a **new profile** (free
    name), activated.
  - **TalentLoadoutManager** profile: a small icon **adds** the talent loadout to
    TalentLoadoutManager, **without applying it** (you then load it from TLM); Blizzard's talent
    window is not touched, so no risk of blocked actions (unlike the beta talent import).
  - **Naowh Forever** profile (WoW Forever only, "[Forever]" in the help): a small icon **imports**
    it as a **new** Naowh Forever **profile** (free name: your profiles are never overwritten),
    activated for the whole account, after confirmation; then `/reload`. The string holds the
    module settings and positions, macros, talent builds, BiS lists, saved quest rewards and the
    appearance; not Naowh's action bar sets (its API does not share them: Profil's "Action bars"
    kind covers them).
  - **WoW options**, **Key bindings** and **Chat windows** profiles: a small icon before their name
    **applies** them to the current character, after confirmation (they replace the current
    setup); a report is shown.
- **On the right**, the editor. Header: on the left the **type** and the open profile (or "New
  profile"), on the right its **character**; neither can be changed. The type is chosen in the
  **New** menu (see "Creating a profile"); the character is the one the profile was created
  under, or, for a new profile, the current character (the header's one after a right-click on a
  character of the list). Below: the name and the string itself, in a scrolling box.
  - A **saved profile opens read-only** ("read-only" in the header): the name shows as plain
    text, type and string cannot be changed (the string stays selectable for Ctrl+C) and **Save** is greyed out. Only a new
    profile can be saved.
  - **Duplicate** (under the character list, or right-click on the profile) opens a copy of the
    profile for your **current character**, shown at the top right (name followed by "(copy)" if
    the profile was already theirs): **Save** keeps it under them. To change a profile: duplicate
    it, edit the copy, save it, then delete the old one.

### Deleting all the profiles of a season

The **Delete a season** button (under the character list, right of "Delete") lists the seasons
during which your profiles were saved (with their count, "Unknown season" for saves older than
1.9.0 and WoW Forever saves). Picking one deletes, after confirmation, every profile of that season, on all your clients.

### Polypode (and its addons)

A separate section, at the top of the **New** menu and of the list (orange label): **All: Polypode
and its addons** captures in one profile the window positions and the options of Polypode and its
installed modules; under **A single addon**, each loaded module with settings is captured on its
own (profile "Polypode Map (date)"...). Modules: Data, History, Map, Photo, Profiles, Tracker,
Teleports, Quests. Settings taken: size and place of the windows, team bar, map, theme, window placement, panel checkboxes... Character-specific options are
those of the current character. The **data** is not taken: characters, teams, accounts, History
journal, Data and Tracker records, profiles, shared map layouts; nor the Tracker grid, already shared
between your clients.

The row icon **applies** these settings (after confirmation, out of combat): the account settings,
and the character settings on the current character; a missing module is skipped. As the modules
only read their settings when loading, a window offers to reload the interface (**Reload** /
**Later**, also on WoW Forever). The type
is also part of the **backup of several types** (checked by default) and of its "Apply all": a single orange box, at the top of the panel (above "WoW settings"), for
Polypode and all its addons.

#### Send to group

The red **Send to group** button (right of "Backup…") immediately sends the **current** settings
and positions of Polypode and its addons, without going through a profile:

- the recipients are the characters **of the group** known to Polypode (your accounts and authorised
  accounts); a character without Polypode Profiles 3.19 does not answer;
- a confirmation names them first: "Warning: the Polypode settings of … will be overwritten";
- each applies the settings at once (when combat ends if in combat), like the icon of a "Polypode"
  profile: account settings, and character settings on the receiving character; the data is not
  touched;
- then each is offered to **reload** their interface;
- the sender sees who applied them ("Polypode settings applied on …").

A send that does not come from a group member is refused. Everyone needs Polypode Profiles 3.19.0
or later.

Shortcut: **Shift + right-click** on Polypode's **Profiles** button (title bar or the floating
bar's column) does the same send, with the same confirmation, without opening the window. A plain
right-click opens the window, like a left-click. With the gamepad interface, right-click opens a
small menu (open profiles, send to group).

### Addon settings (direct write)

For an addon **without export** (no string, no profile management): in **New**, the type
**Addon settings (direct write)** lists the loaded addons that keep settings (except Polypode and
Blizzard). Picking one captures its settings as they are:

- the **account** ones, shared by all characters of the account;
- those of the **current character**.

The game does not give the list of an addon's settings. Profiles therefore takes the tables whose
name starts with the addon's folder name (`EllesmereTargetMarkers` → `EllesmereTargetMarkersDB`),
with no window or code. For a 3-letter folder name (`WIM`), the table must spell it exactly,
followed by a digit, a `_` or a capital letter (`WIM3_Data`). Histories, caches and logs (name
containing `History`, `Cache`, `DebugLog` or `Snapshot`) are left out: they are not settings, and
WIM's message history would be too large. The profile tooltip lists the tables taken. An addon that
names its settings differently is not found.

The profile is filed under the current character. An addon with settings that are too large (over
512 KB) is refused: use its own export instead.

The row icon (the addon's) **writes** these settings, after confirmation and out of combat, on the
account or character you are playing:

- the account ones apply to **all characters of that account**;
- the character ones, to the **current character** only: log in on each of the others.

Then a window offers to reload the interface: the game then saves the new settings, and the addon
reads them when it starts.

- The addon must be **enabled and loaded** where you apply: the game only saves the settings of
  loaded addons. For a disabled addon, the write would be lost: Profiles refuses.
- Only the tables that really belong to this addon are written, never a window or code. The others
  are reported and left aside.
- The profiles of addons that manage them (AceDB for example) are filed by character name: on
  another account, the profiles arrive, but you may have to pick the profile in the addon.
- An addon that rewrites its settings when leaving the game could undo the write: try it once
  before relying on it.

### Backing up several types at once

> Third-party addons: going through Polypode Profiles is **always less good than the addon's own
> profile management**, the most complete and the safest (red reminder in the **New** menu and in
> the backup panel). Prefer it when it exists.

The **Backup…** button (bottom of the editor) replaces the editor with the list of types that can
be captured in one click, checked or not, in two sections:

- **WoW settings**: action bars, WoW options (all categories), key bindings, chat windows, addon
  list, title, all macros (checked at first), current appearance, active Edit Mode layout, active
  talent loadout;
- **Addons**: Simple Addon Manager (all its profiles), ElvUI (active profile and character
  settings), EllesmereUI (full export), active profile of Details!, Naowh Forever, Baganator,
  Chattynator, Platynator (beta), specialization loadouts in TalentLoadoutManager. An addon that
  is not loaded is greyed out.

**Click** a line: check / uncheck; **Check all**, **Uncheck all**. The boxes are remembered from
one time to the next. **Back up** captures the checked types on your current character and saves
each string as a profile, all grouped in a dated backup, "Backup of 12/02/2026 14:30". A box tells
how many profiles were saved. If a type could not be captured (for example: talents, talent
window never opened), nothing is saved yet: a box lists what is missing and offers **Save without
them** (the backup is saved without the missing types, listed in the report) or **Cancel**
(nothing is saved). **Back** returns to the editor without saving anything. Equipment sets stay in the
**New** menu.

In the list, the backup is a **collapsible node** under the character (collapsed at first, newest
on top), followed by its profiles. **Right-click** on the backup:

- **Apply all…**: after confirmation, applies at once to the current character, in order, the
  options, key bindings, chat, title, macros, action bars, then the addon list (reload offered
  afterwards). A report gives the result of each type. The other profiles of the backup (Edit
  Mode, talents, addons, appearance) are applied one by one, with the icon of their line. Out of
  combat;
- **Delete the backup**: deletes, after confirmation, the backup and all its profiles, on all
  your clients.

### Creating a profile

The **New** button (bottom of the editor, or right-click on a character of the list) opens the
menu of types, in three groups. In the menu as in the profile list, each type has a color, and
types are sorted by color: **blue** for WoW's essential settings (Action bars, WoW options, Key
bindings, Edit Mode), **green** for the other client settings (Transmogrification, Title, Macro,
Equipment set, Chat windows, Addon list, Addon sharing, Talents), **purple** for addons, **white** for "Other". An
addon not loaded on the current character does not show in the menu; in the list, its profiles'
icon is greyed out (a click says so):

1. **Capture and apply in game**: Transmogrification, Title, Macro, Equipment set, Action bars,
   WoW options, Key bindings, Chat windows, Addon list, Simple Addon Manager, EllesmereUI, ElvUI,
   Baganator, Chattynator, Platynator, Details!, TalentLoadoutManager, Naowh Forever [Forever].
   The string is read
   in game; in the list, the icon in front of the profile applies it (transmogrification is tried
   on in the dressing room, or applied at the transmogrifier).
2. **Capture / paste, then copy the string**: Edit Mode, Talents, Addon sharing (Discord), MySlots,
   Other, Addon settings (direct write).
   - Edit Mode, Talents: the string is read in game, then copied (Select all, Ctrl+C) into the
     game's import window. **Beta**: the profile's icon opens that import window already filled in
     (string and name, the part after the last "—"); all that is left is to click "Import". Edit
     Mode, or the talent window (N), must first be opened by you (the addon never opens them, so
     as not to risk tainting them and getting actions blocked by the game); a **/reload**
     afterwards is advised.
   - MySlots, Other: the string is pasted from the addon's **Export** button, then copied back into
     its import (MySlots offers no export or import usable by another addon).
   - Addon settings: see "Addon settings (direct write)" above.

Baganator, Chattynator and Platynator (same author) have no export usable by another addon. Their
submenu therefore offers **Capture (beta)**: their profiles (the active one is marked), exported by
copying how their "Export" button works; if an addon update changes that format, the captured string
might no longer import. **Paste a string (reliable)** stays the safe way (the addon's "Export"
button: profile, categories or style). Either way, the list icon **imports** it.

Details! (its profile export), TalentLoadoutManager (the loadouts of the current specialization,
Blizzard talent string) and Naowh Forever (its public API `NaowhForever_API`) are captured through
their own functions.

The name of an addon profile (EllesmereUI, ElvUI, Baganator, MySlots) starts with the addon's
("ElvUI — …", suggested to complete when pasting a string, added on saving if missing).

A type of groups 1 and 2 opens a submenu: its captures (layouts, macros, sets...), then **Paste a
string** (a string from elsewhere, for example talents found on a website); a long menu (macros...) scrolls, limited to half the screen. A type of group 3
directly opens an empty profile. Either way, the editor gets a **new profile** of that type:
give a name (or keep the suggested one), paste the string if needed (Ctrl+V), then **Save**.

Captures read the string directly in game, without going through the clipboard:

- Edit Mode: a menu lists your layouts (the active layout is marked);
- Talents: the active talent loadout. The talent window (N) must have been opened at least once in
  the session (the addon does not load it itself, so as not to risk blocking talent changes
  later).
- Transmogrification: a menu offers the current character's **current appearance** and each of
  your **custom sets**. The string is Blizzard's (`/customset v1 ...`, like "Copy to clipboard" in
  the dressing room): to use it again, paste it in the **chat** and confirm; the dressing room opens
  with the outfit (to save or apply afterwards at the transmogrifier).
- Equipment set: a menu lists the sets of the current character's equipment manager (with their
  specialization). The profile keeps, for each slot, the exact piece (enchantment, gems, upgrades),
  the ignored slots and the specialization. Blizzard has no export string for sets: the text is
  specific to Polypode Profiles (not meant to be pasted in the chat).
- WoW options: a menu offers each category of the Options panel (Graphics, Audio, Interface,
  Combat...) or all of them. Only settings that are game variables (CVars) are kept; computed
  settings and addon settings are left out. Graphics and audio are specific to each PC: that is
  where the profile helps most.
- Key bindings: every binding of the active binding set (account or character). Applied, they
  **replace** the current bindings (keys bound otherwise are freed); commands of a missing addon
  are counted as "unknown".
- Chat windows: open windows (name, font, color, transparency, lock, docking, position if
  undocked), message types and channels of each, message type colors and chat settings (style,
  whispers, timestamps...). Applied, the profile closes the extra windows and opens the missing
  ones; the main window stays placed by Edit Mode. A **/reload** is advised afterwards.
- Addon list: each installed addon, enabled (`+`) or disabled (`-`) for the current character.
  Applied, it enables / disables the addons of the list for the current character; those not in
  the list do not change, those missing from this PC are counted, and Polypode and Polypode
  Profiles are never disabled. Takes effect on reload.
- Addon sharing (Discord): text ready to paste into Discord, with the addons enabled for the
  current character, sorted by category (`## Category` of their `.toc`, in the game's language).
  **Short format**: one line per category, modules and expansions grouped under the main addon
  ("BigWigs (+21)"). **Detailed format**: one line per addon, with its version, its shortened
  description and its link (CurseForge page if the `.toc` gives its number, otherwise Wago,
  otherwise the author's site; link between `< >` so that Discord shows no preview). Libraries
  (Ace3...) are counted, not listed. A text longer than 1,900 characters is split into messages,
  separated by a "===== Message n/N =====" line: copy each message separately, without that
  line. Nothing is applied: manual copy (Select all, Ctrl+C).
  **For the History site**: string to paste on the "Share my addons" page of the Polypode History
  site, which turns it into a temporary public page (a link to give in Discord, with a preview).
  **Send to the History site** (trial, reserved for the developer for now; Polypode History 1.37.0
  or later): the same list is handed to Polypode History, then sent to the site with the journal
  by the upload utility, after the next `/reload` or when the game closes; it shows up under
  "Lists received from the addon" on the "Share my addons" page.
- Simple Addon Manager: a menu lists its profiles; each one is captured by Simple Addon Manager's
  own export (the string of its "Export" button, dependent profiles included). "All profiles" saves
  them all at once, one Polypode profile each. Simple Addon Manager must be loaded.
- ElvUI: a menu lists its **profiles** (the active one is marked), then the **character settings**
  (*private*, filed under the current character), the **account settings** (*global*) and the
  **aura filters**. Each string is the one of ElvUI's "Export" button (through its export
  function); the profile's tooltip recalls its content.
- EllesmereUI: a menu lists its **profiles** (the active one is marked), then the **full export**
  (account settings and active profile, like its "Full Export" tab). The profile's tooltip tells
  whether it is a profile or a full export.
- Title: the title worn by the current character, as a Blizzard `/settitle Name` string (pasted in
  the chat, it changes the title; without a name, it removes it). Beware, Blizzard's command takes
  the first known title that *starts* with this name; the list icon looks for the exact name.
- Action bars: the 180 slots of bars 1 to 15 of the current character (form / stance bars
  included) and the text of the macros placed on them; filed under the current character, named
  after the specialization.
- Macro: menu of your macros (general, then the current character's, with their icon); the
  profile keeps the macro's name, icon, type and text: `Polypode macro v1`, `nom=`, `icone=`,
  `type=generale|personnage`, `---`, then the text as is ("|" and "%" written `%7C` and `%25`).
  A character-specific macro is filed under the current character.

Each capture opens a **new profile** (the open profile is never overwritten), named after the
layout, the talent loadout or the custom set; the current appearance is named "Current appearance
(date time)". You can thus keep several outfits, layouts or loadouts side by side. Talents and
current appearance are filed under the current character. All that is left is to **Save** (the
name can be changed first).

### Reusing a string

Open the profile, **Select all**, Ctrl+C, then Ctrl+V in the addon's import window (Edit Mode:
"Import" in the layouts menu; talents: "Import" in the loadouts menu). A WoW addon can neither read
nor write the clipboard: copying always goes through Ctrl+C / Ctrl+V.

An unsaved change is marked "(not saved)" in the editor header; opening another profile or creating
a new one then asks for confirmation.

---

### Re-creating an equipment set

The icon before a set profile creates it on the **current character**, under the **profile's
name**. WoW only saves a set from what the character **wears**; the addon:

1. checks (out of combat) that each piece is in the bags or already equipped, that no set already
   has this name and that the maximum number of sets is not reached; otherwise nothing moves;
2. equips the pieces one by one (the exact piece if it exists, otherwise the same item, for example
   upgraded since);
3. creates the set (same ignored slots, same icon) and assigns it the specialization (if it is the
   same class);
4. **puts back the outfit worn before**.

Limits: pieces in the bank are not taken; slots the set left **empty** are ignored by the re-created
set; a swap between a two-handed weapon and weapon + off-hand can prevent putting back exactly the
outfit worn before (a message says so).

### Action bars

The **Action bars** type applies the bars without the MySlot addon, but takes back less (no key
bindings, no pet bar, no click bindings, no Cooldown Manager): the **MySlots** type stays there to
keep MySlot strings as they are. The text is specific to Polypode Profiles (`Polypode barres v1`,
one line per slot: `12=spell:133:Fireball`, `13=macro:My macro`, `14=item:6948:...`, then one
`macro=` line per macro placed). Handled: spells (base spell; the talent upgrade follows), items,
macros, spell flyouts (portals...), mounts (including the random favorite mount), pets, equipment
sets and transmog outfits.

Applied (list icon, out of combat), the profile **puts each action back** on its slot and **clears
the others**. Macros are found by their name, otherwise created from the profile (if there is room
left). An unlearned spell, a missing item or a mount not owned leaves the slot empty; the report
counts them and names a few. Not taken back: pet bar, click casting, cooldown manager.

With Polypode 2.29 and later, the window follows Polypode's **Window placement** option: as a **drawer** (default), it opens against the Polypode window and follows it; with the **magnet**, it sticks to it when dragged against an edge; as a **single window**, it opens in place of the module shown, with the column of modules on the side.

## Sharing between characters and clients

Profiles are kept in the **account** file (`PolypodeProfilDB`): shared by all characters. They are
also **exchanged between your logged-in clients** (multibox), like Polypode teams: at each login,
each client announces the version of its profiles and fetches those that are more recent
elsewhere; a profile saved or deleted goes out at once to the logged-in clients. The most recent
version wins; a deletion is passed on too. A profile open in the editor and changed elsewhere is
reloaded, unless it is being edited.

Long strings (full ElvUI or EllesmereUI profiles) travel in many messages: their arrival on the
other clients can take a few seconds.

This addon has no options.

---

## Ideas for later

- Direct import (without Ctrl+V) into the addons that expose an API for it, and into Edit Mode.
- Search in the list, if it gets long.

---

## License

Polypode Profiles is free software, under the **GNU GPL version 3** ([`LICENSE`](LICENSE)
file): you may take it, modify it and redistribute it, as long as you keep this license and
credit the author. Copyright (C) 2026 Baktov.

## Languages

Polypode Profiles follows the language chosen in Polypode ("Langue / Language" option,
`/poly language`), by default the game's: French, English, German, Spanish, Italian or Brazilian
Portuguese (English for any other language). Choosing the language requires Polypode 2.9; with an
older Polypode, the module stays in French. The `/poly profil` command keeps its name. Export
strings specific to Polypode Profiles keep their French field names (`nom=`, `icone=`...), so that
they can be read back whatever the language.

---

## Versions

The full version history is in the [French README](README.md#version).
