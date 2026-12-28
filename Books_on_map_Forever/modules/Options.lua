-- Books on map (Forever): options window (book list grouped by set)
local ADDON, ns = ...
local L = ns.L
local BOOKS = ns.BOOKS
local S = ns.Skin

local WIDTH, HEIGHT = 470, 660
local ROW_H, HEADER_H = 36, 26
ns.WINDOW_W, ns.WINDOW_H = WIDTH, HEIGHT -- (the intro shrinks to this size)
local GOAL_NECKLACE, GOAL_RING, GOAL_25, GOAL_35 = unpack(ns.GOALS)

local SETS = {
  { id = 1, label = "Starting set" },
  { id = 35, label = "Level 35 set" },
  { id = 45, label = "Level 45 set" },
  { id = 60, label = "Level 60 set" },
  { id = 0, level = 40, label = "Not confirmed (may not be lootable)" }, -- ns.EXTRA_BOOKS
}

local frame
local layoutList

-- our popups go above the welcome page (FULLSCREEN_DIALOG); the shared popup frame is put back after
local function raisePopup(self) self:SetFrameStrata("FULLSCREEN_DIALOG"); self:Raise() end
local function lowerPopup(self) self:SetFrameStrata("DIALOG") end

-- Language and theme (both reload the UI: names are localized and windows built at load);
-- data = the function that saves the new choice
StaticPopupDialogs.BOOKSONMAPFOREVER_RELOAD = {
  text = "", -- (set when shown: the saved language isn't known yet when this file loads)
  button1 = OKAY, button2 = CANCEL,
  OnAccept = function(_, save) save(); ReloadUI() end,
  OnShow = raisePopup, OnHide = lowerPopup,
  timeout = 0, whileDead = true, hideOnEscape = true,
}

-- Report a bug: the game can't open links, so the Discord invite is shown selected, ready to copy
ns.DISCORD = "https://discord.com/invite/2WXxyC84NJ"
StaticPopupDialogs.BOOKSONMAPFOREVER_BUG = {
  text = "",
  button1 = CLOSE,
  hasEditBox = true, editBoxWidth = 260,
  OnShow = function(self)
    raisePopup(self)
    local box = self.editBox or self.EditBox or (self.GetEditBox and self:GetEditBox())
    box:SetText(ns.DISCORD)
    box:HighlightText()
    box:SetFocus()
  end,
  OnHide = lowerPopup,
  -- typing can't change the link (through the dialog's own hook: the edit box is shared with the game's popups, a
  -- script set on it would break theirs, e.g. the word to type before deleting an item)
  EditBoxOnTextChanged = function(b)
    if b:GetText() ~= ns.DISCORD then b:SetText(ns.DISCORD); b:HighlightText() end
  end,
  EditBoxOnEnterPressed = function(self) self:GetParent():Hide() end,
  EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
  timeout = 0, whileDead = true, hideOnEscape = true,
}

function ns.ReportBug()
  StaticPopupDialogs.BOOKSONMAPFOREVER_BUG.text = L["Report a bug on Discord: press Ctrl+C to copy the link."]
  StaticPopup_Show("BOOKSONMAPFOREVER_BUG")
end

-- small title-bar button that opens the bug report popup
function ns.BugButton(parent)
  local b = S.Button(parent, L["Bug"], 34, 20, ns.ReportBug) -- narrow: the version text sits left of it
  b:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:AddLine(L["Report a bug"], 1, 1, 1)
    GameTooltip:AddLine(L["Copy the link of the Discord server"], 0.5, 1, 0.5)
    GameTooltip:Show()
  end)
  b:HookScript("OnLeave", function() GameTooltip:Hide() end)
  return b
end

-- language menu (Auto + every language); picking another language asks to reload
function ns.LanguageSelector(parent)
  local options = { { "auto", L["Auto"], L["Automatic (game language)"] } }
  for _, l in ipairs(ns.LANGS) do options[#options + 1] = { l[1], l[2], l[3], l[1] } end
  return S.Dropdown(parent, options, 52, 180, function() return ns.db.lang or "auto" end, function(value)
    if (ns.db.lang or "auto") ~= value then
      StaticPopupDialogs.BOOKSONMAPFOREVER_RELOAD.text = L["The interface will be reloaded to apply the language."]
      local d = StaticPopup_Show("BOOKSONMAPFOREVER_RELOAD")
      if d then d.data = function() ns.db.lang = value end end
    end
  end, L["Language"])
end

-- theme menu: the addon's own look or the game's (Forever) interface, for the whole account;
-- picking the other one asks to reload
function ns.ThemeSelector(parent)
  local options = {
    { "default", L["Default"], L["Default"] .. " (Books on map)" },
    { "forever", "Forever", "Forever (" .. L["game interface"] .. ")" },
  }
  return S.Dropdown(parent, options, 74, 200, function() return ns.global.theme or "default" end, function(value)
    if (ns.global.theme or "default") ~= value then
      StaticPopupDialogs.BOOKSONMAPFOREVER_RELOAD.text = L["The interface will be reloaded to apply the theme."]
      local d = StaticPopup_Show("BOOKSONMAPFOREVER_RELOAD")
      if d then d.data = function() ns.global.theme = value ~= "default" and value or nil end end
    end
  end, L["Theme"])
end

local function iconPath(b)
  return "Interface\\Icons\\" .. (b.icon or "INV_Misc_Book_09")
end

-- list layout: filtered rows are hidden, the rest stacked in their set's body, which is
-- squeezed by its fold animation (h.foldShown: 1 open, 0 folded)
layoutList = function()
  if frame.modern then frame:LayoutList() return end
  local level = UnitLevel("player")
  local y = 0
  for _, h in ipairs(frame.headers) do
    local visible = not ns.db.myLevelOnly or h.level <= level
    h:SetShown(visible)
    h.body:SetShown(visible)
    if visible then
      h:SetPoint("TOPLEFT", 0, -y)
      y = y + HEADER_H + 2
      local inner = 0
      for _, row in ipairs(h.rows) do
        local show = not (ns.db.hideCollected and ns.IsDone(row.book))
        row:SetShown(show)
        if show then
          row:SetPoint("TOPLEFT", 0, -inner)
          inner = inner + ROW_H
        end
      end
      local p = h.foldShown()
      h.body:SetPoint("TOPLEFT", 0, -y)
      h.body:SetHeight(math.max(0.01, inner * p))
      h.body:SetAlpha(p)
      if p < 0.01 then h.body:Hide() end
      y = y + inner * p + 8
    end
  end
  frame.content:SetHeight(math.max(y, 1))
end

function ns.RefreshOptions()
  if not frame or not frame:IsShown() then return end
  local done = ns.CountDone()

  if frame.modern then frame:RefreshHome(done) else frame.RefreshProgress(done) end

  frame.lang.Refresh()

  for _, h in ipairs(frame.headers) do
    local n, total = 0, 0
    for _, b in ipairs(ns.ALL_BOOKS) do
      if b.set == h.set then
        total = total + 1
        if ns.IsDone(b) then n = n + 1 end
      end
    end
    h.count:SetText(("%d / %d"):format(n, total))
  end

  frame.hideDone:SetChecked(ns.db.hideCollected)
  frame.myLevel:SetChecked(ns.db.myLevelOnly)

  layoutList()

  for _, row in ipairs(frame.rows) do
    local isDone = ns.IsDone(row.book)
    row.check:SetChecked(isDone)
    row.icon:SetDesaturated(isDone)
    row.icon:SetAlpha(isDone and 0.5 or 1)
    row.name:SetTextColor(S.Color(isDone and S.C.muted or S.C.text))
  end
  ns.RefreshSettings()
  ns.RefreshRewards()
  ns.RefreshGroupPanel()
  if ns.RefreshGuides then ns.RefreshGuides() end
end

-- Rows -------------------------------------------------------------------
local function rowTooltip(self)
  local b = self.book
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:AddLine(b.name, 1, 0.82, 0)
  for _, loc in ipairs(b.locs) do
    GameTooltip:AddLine(("%s (%.1f, %.1f)"):format(loc[4], loc[2], loc[3]), 1, 1, 1, true)
  end
  ns.AddWarning(b, GameTooltip)
  ns.AddGroupTooltip(b)
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(L["Click: open the map there"], 0.5, 1, 0.5)
  local hint = b.locs[1] and ns.WaypointHint()
  if hint then GameTooltip:AddLine(hint, 0.5, 1, 0.5) end
  GameTooltip:Show()
end

-- cardH: a card of that height instead of a line of the list (default theme, Home.lua)
local function createRow(parent, b, y, width, cardH)
  local row = CreateFrame("Button", nil, parent)
  row:SetSize(width, cardH or ROW_H)
  row:SetPoint("TOPLEFT", 0, -y)
  row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  row.book = b

  if cardH then S.Card(row, 8) end
  local icon = S.Icon(row, cardH and 34 or 26)
  icon:SetPoint("LEFT", 8, 0)
  icon.tex:SetTexture(iconPath(b))
  row.icon = icon.tex

  row.check = S.Check(row, nil, cardH and 20 or 16)
  row.check:SetPoint("RIGHT", -10, 0)
  row.check:SetScript("OnClick", function(self) ns.SetDone(b, self:GetChecked(), true) end)
  row.check:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L["Collected (hidden from the map)"])
    GameTooltip:Show()
  end)
  row.check:HookScript("OnLeave", function() GameTooltip:Hide() end)

  local l = b.locs[1]

  -- waypoint button: the right-click of the row, reachable with one plain click (gamepad)
  row.go = CreateFrame("Button", nil, row)
  row.go:SetSize(18, 18)
  row.go:SetPoint("RIGHT", row.check, "LEFT", -8, 0)
  row.go.icon = S.Icon(row.go, 18)
  row.go.icon:SetAllPoints()
  row.go.icon.tex:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
  row.go.icon:EnableMouse(false)
  row.go.icon:SetAlpha(0.75)
  row.go:SetScript("OnClick", function() ns.Waypoint(l, b.name) end)
  row.go:HookScript("OnEnter", function(self)
    S.FadeTo(self.icon, 1, 0.12)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L["%s waypoint"]:format(ns.WaypointProvider() or "?"))
    GameTooltip:Show()
  end)
  row.go:HookScript("OnLeave", function(self) GameTooltip:Hide(); S.FadeTo(self.icon, 0.75, 0.25) end)
  local function updateGo()
    local on = l and ns.WaypointProvider() ~= nil
    row.go:SetShown(on)
    if cardH then row.go:SetWidth(on and 18 or 0.01) end -- (hidden: its room goes to the name)
  end
  row:HookScript("OnShow", updateGo)
  updateGo()

  row.name = S.Text(row, 13)
  row.name:SetPoint("TOPLEFT", icon, "TOPRIGHT", 9, cardH and -3 or 0)
  row.name:SetPoint("RIGHT", row.go, "LEFT", -6, 0)
  row.name:SetWordWrap(false)
  row.name:SetText(b.name)

  row.where = S.Text(row, 11, "muted")
  row.where:SetPoint("BOTTOMLEFT", icon, "BOTTOMRIGHT", 9, cardH and 3 or 0)
  row.where:SetPoint("RIGHT", row.go, "LEFT", -6, 0)
  row.where:SetWordWrap(false)
  if cardH then row.where:SetText(l and l[4] or L["location unknown"]) -- (its coordinates are in the tooltip)
  else row.where:SetText(l and ("%s  |cff56647d%.1f, %.1f|r"):format(l[4], l[2], l[3]) or L["location unknown"]) end

  if ns.DangerMark then -- hardcore mode: skulls, one to three (Guides.lua)
    local mark = ns.DangerMark(row, b)
    if mark then
      mark:SetPoint("RIGHT", row.go, "LEFT", -6, 0)
      row.name:SetPoint("RIGHT", mark, "LEFT", -6, 0)
      row.where:SetPoint("RIGHT", mark, "LEFT", -6, 0)
    end
  end

  row:SetScript("OnClick", function(self, button)
    if button == "LeftButton" and ns.TryInsertBookLink(b) then return end
    if button == "RightButton" then
      ns.Waypoint(l, b.name)
    elseif ns.GamepadUI and ns.GamepadUI() then
      ns.BookMenu(self, b, l) -- (gamepad: A on a book, its actions; the map can't be opened from here)
    elseif l then
      ns.OpenMapAt(l)
    end
  end)
  row:SetScript("OnEnter", rowTooltip)
  row:SetScript("OnLeave", function() GameTooltip:Hide() end)
  if cardH then S.HoverFade(row, S.RoundLight(row, 8, S.C.spark, 0.16, 0.05)) else S.RowHighlight(row) end
  return row
end

local function createHeader(parent, set, y, width)
  local h = CreateFrame("Frame", nil, parent)
  h:SetSize(width, HEADER_H)
  h:SetPoint("TOPLEFT", 0, -y)
  h.set, h.level = set.id, set.level or set.id
  local wash = h:CreateTexture(nil, "BACKGROUND")
  wash:SetAllPoints()
  S.Gradient(wash, { S.C.wash[1], S.C.wash[2], S.C.wash[3], S.FOREVER and 0.22 or 0.1 }, { S.C.wash[1], S.C.wash[2], S.C.wash[3], 0 }, true)
  local line = h:CreateTexture(nil, "BORDER")
  line:SetPoint("BOTTOMLEFT"); line:SetPoint("BOTTOMRIGHT"); line:SetHeight(1)
  S.Gradient(line, { S.C.wash[1], S.C.wash[2], S.C.wash[3], 0.8 }, { S.C.wash[1], S.C.wash[2], S.C.wash[3], 0 }, true)

  local accent = h:CreateTexture(nil, "ARTWORK")
  accent:SetPoint("TOPLEFT"); accent:SetPoint("BOTTOMLEFT"); accent:SetWidth(2)
  accent:SetColorTexture(S.Color(S.C.accent))

  if not S.FOREVER then h.labelColor = S.C.text end
  h.label = S.Text(h, 13, S.FOREVER and "accent" or "text", "extrabold")
  h.label:SetPoint("LEFT", 10, 0)
  h.label:SetText(L[set.label])

  h.count = S.Text(h, 11, "muted")
  h.count:SetPoint("RIGHT", -10, 0)

  -- the set's books live in a clipped body that folds with the header
  h.body = CreateFrame("Frame", nil, parent)
  h.body:SetWidth(width)
  if h.body.SetClipsChildren then pcall(h.body.SetClipsChildren, h.body, true) end
  h.rows = {}
  ns.db.foldedSets = ns.db.foldedSets or {}
  S.Foldable(h, function() return not ns.db.foldedSets[set.id] end,
    function(open) ns.db.foldedSets[set.id] = not open or nil end,
    function() if frame and frame.headers then layoutList() end end, h.count)
  return h
end

-- Confirmation -------------------------------------------------------------
-- small window asking before the whole list is changed; built once, above the options
local CONFIRM_W = 380
local confirmBox
local function confirm(title, text, onAccept)
  local f = confirmBox
  if not f then
    f = S.Window("BooksOnMapForeverConfirm", UIParent, CONFIRM_W, 160, "")
    f:SetPoint("CENTER", 0, 60)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetToplevel(true)
    S.Draggable(f, f.titleBar)
    ns.CloseWithEscape(f)
    f.text = S.Text(f, 13, "text")
    f.text:SetPoint("TOPLEFT", 18, -54 - f.shift)
    f.text:SetWidth(CONFIRM_W - 36)
    f.text:SetWordWrap(true)
    local yes = S.Button(f, OKAY, 110, 26, function() S.Close(f); f.onAccept() end, true)
    yes:SetPoint("BOTTOMRIGHT", -16, 14)
    local no = S.Button(f, CANCEL, 110, 26, function() S.Close(f) end)
    no:SetPoint("RIGHT", yes, "LEFT", -8, 0)
    if f.inset then f.inset:SetPoint("BOTTOMRIGHT", -8, 48) end -- (as the windows above: buttons on the parchment)
    f:Hide()
    confirmBox = f
  end
  f.onAccept = onAccept
  f.title:SetText(title)
  f.text:SetText(text)
  f:SetHeight(54 + f.shift + math.ceil(f.text:GetStringHeight()) + 64)
  f:Show()
end

-- Settings tab --------------------------------------------------------------
-- (in this file, not in a new one: the game only sees new files once restarted, not after a /reload)
local SETTINGS_W = 300
local settingsPanel

-- the parts of the addon that can be turned off (ns.MODULES): label, what it does
local MODULE_TEXT = {
  explore = { "Exploration", "The areas you haven't discovered yet, zone by zone, shown on the map" },
  group = { "Group", "The books of your group members" },
  guild = { "Guild", "Your guild's leaderboard: the books of the guildmates who have the addon" },
  history = { "History", "When you collected each book, your sessions and your progress curve" },
  alts = { "Characters", "The books of all your characters" },
}

function ns.RefreshSettings()
  local p = settingsPanel
  if not p or not p:IsShown() then return end
  p.fx:SetChecked(not ns.global.noFx)
  p.showAll:SetChecked(not ns.db.hidden)
  p.size:SetValue(ns.db.pinSize or ns.DEFAULT_PIN_SIZE)
  p.showMinimap:SetChecked(not ns.db.hideMinimapPins)
  p.minimapSize:SetValue(ns.db.minimapPinSize or ns.DEFAULT_MINIMAP_PIN_SIZE)
  p.showButton:SetChecked(not ns.db.hideMinimap)
  p.toasts:SetChecked(not ns.db.noToasts)
  p.nearby:SetChecked(not ns.db.noNearby)
  p.newsPopup:SetChecked(ns.global.newsPopup)
  p.groupBooks:SetChecked(not ns.db.hideGroupBooks)
  local group = ns.ModuleOn("group")
  p.groupBooks:SetEnabled(group)
  p.groupBooks:SetAlpha(group and 1 or 0.4)
  for id, c in pairs(p.modules) do c:SetChecked(ns.ModuleOn(id)) end
end

function ns.CreateSettingsTab(f)
  local modern = ns.Modern and ns.Modern()
  if modern then SETTINGS_W = ns.PAGE_W end
  local p = ns.CreateSidePanel(f, L["Settings"], SETTINGS_W)
  settingsPanel = p
  local x, w = 14, SETTINGS_W - 28
  local y = 46 + p.shift
  -- default theme: two columns, each section on its own card
  local card, bottom
  local colX, colY = { 14, 14 + (w + 12) / 2 }, { y, y }
  local function column(i)
    x, w, y = colX[i] + 16, (SETTINGS_W - 28 - 12) / 2 - 32, colY[i]
    card = CreateFrame("Frame", nil, p)
    card:SetPoint("TOPLEFT", colX[i], -y)
    card:SetWidth(w + 32)
    S.Card(card, 10)
    bottom, y = i, y + 14
  end
  local function close()
    if not card then return end
    y = y + 6
    card:SetHeight(y - colY[bottom])
    colY[bottom] = y + 12
    card = nil
  end

  local function section(text)
    local h = S.Section(p, text)
    h:SetPoint("TOPLEFT", x, -y)
    h:SetWidth(w)
    y = y + 32
  end
  local function check(label, onClick)
    local c = S.Check(p, label)
    local extra = c:WrapLabel(w - 32) -- (a long translation goes on a second line)
    c:SetPoint("TOPLEFT", x, -y)
    c:SetScript("OnClick", onClick)
    y = y + 25 + extra
    return c
  end
  local function slider(min, max, label, key, default, refresh)
    y = y + 20 -- (its label is above it)
    local s = S.Slider(p, w, min, max, L[label], function(value)
      if (ns.db[key] or default) ~= value then
        ns.db[key] = value
        refresh()
      end
    end)
    s:SetPoint("TOPLEFT", x, -y)
    s.value:SetText(ns.db[key] or default)
    y = y + 28
    return s
  end

  if modern then column(1) end
  section(L["Game mode"])
  p.mode = S.Dropdown(p, {
    { "auto", L["Automatic"], L["Automatic"] .. " (" .. (ns.DetectedHardcore() and "Hardcore" or L["Normal"]) .. ")" },
    { "normal", L["Normal"], L["Normal"] .. " (" .. L["PvE, PvP, roleplay"] .. ")" },
    { "hardcore", L["Hardcore"], L["Hardcore"] },
  }, w, w, function() return ns.db.mode or "auto" end, function(value)
    if (ns.db.mode or "auto") == value then return end
    StaticPopupDialogs.BOOKSONMAPFOREVER_RELOAD.text = L["The interface will be reloaded to apply the mode."]
    local d = StaticPopup_Show("BOOKSONMAPFOREVER_RELOAD")
    if d then d.data = function() ns.db.mode = value ~= "auto" and value or nil end end
  end, L["Game mode"])
  p.mode:SetPoint("TOPLEFT", x, -y)
  y = y + 30
  p.fx = check(L["Particles and light effects"], function(self)
    ns.global.noFx = not self:GetChecked() or nil
    if S.RefreshFx then S.RefreshFx() end
  end)
  y = y + 8

  if modern then close(); column(2) end
  section(L["Modules"])
  p.modules = {}
  for _, id in ipairs(ns.MODULES) do
    local text = MODULE_TEXT[id]
    local c = check(L[text[1]], function(self) ns.SetModule(id, self:GetChecked()) end)
    c:HookScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:AddLine(L[text[1]])
      GameTooltip:AddLine(L[text[2]], 1, 1, 1, true)
      GameTooltip:Show()
    end)
    c:HookScript("OnLeave", function() GameTooltip:Hide() end)
    p.modules[id] = c
  end
  y = y + 8

  if modern then close(); column(1) end
  section(L["Map and minimap"])
  p.showAll = check(L["Show on the map"], function(self)
    ns.db.hidden = not self:GetChecked(); ns.Refresh()
  end)
  p.size = slider(10, 40, "Map icon size: %d", "pinSize", ns.DEFAULT_PIN_SIZE, function()
    ns.RefreshMap()
    ns.RefreshExploreMap() -- (its pins follow the same size)
  end)
  p.showMinimap = check(L["Show books on the minimap"], function(self)
    ns.db.hideMinimapPins = not self:GetChecked() or nil; ns.RefreshMinimapPins()
  end)
  p.minimapSize = slider(8, 30, "Minimap icon size: %d", "minimapPinSize", ns.DEFAULT_MINIMAP_PIN_SIZE,
    ns.RefreshMinimapPins)
  p.showButton = check(L["Show the minimap button"], function(self)
    ns.db.hideMinimap = not self:GetChecked() or nil; ns.UpdateMinimapButton()
  end)
  p.groupBooks = check(L["Also show the books my group is missing"], function(self)
    ns.db.hideGroupBooks = not self:GetChecked() or nil; ns.Refresh()
  end)
  y = y + 8

  if modern then close(); column(2) end
  section(L["Alerts"])
  p.toasts = check(L["Notify when a book is collected"], function(self)
    ns.db.noToasts = not self:GetChecked() or nil
  end)
  p.nearby = check(L["Alert when a book is nearby"], function(self)
    ns.db.noNearby = not self:GetChecked() or nil
  end)
  p.newsPopup = check(L["Open the What's new window after an update"], function(self)
    ns.global.newsPopup = self:GetChecked() or nil -- (account-wide)
  end)

  close()
  p:SetHeight(y + 24)
  p:HookScript("OnShow", ns.RefreshSettings)
  ns.AddSideTab(f, "settings", "Interface\\Icons\\INV_Misc_Gear_01",
    L["Settings"], L["Modules, map, minimap and alerts"], p)
end

-- Window -----------------------------------------------------------------
local PAD = 16

local function askDetect()
  confirm(L["Detect my books"], L["Check off the books you handed in to the library and those in your bags or bank, and uncheck all the others? Books you only checked by hand will be unchecked."], ns.Rescan)
end
local function askMarkAll()
  confirm(L["Mark all"], L["Mark every book as collected? They will all be hidden from the map."], function() ns.SetAll(true) end)
end

-- every page or side tab of the window
local function createTabs(f)
  if ns.CreateGuidesTab then ns.CreateGuidesTab(f) end
  ns.CreateRewardsTab(f)
  ns.CreateGroupTab(f)
  ns.CreateHistoryTab(f)
  ns.CreateAltsTab(f)
  ns.CreateGuildTab(f)
  ns.CreateExploreTab(f)
  ns.CreateSettingsTab(f) -- (always the last one)
  f:HookScript("OnShow", ns.RefreshOptions)
  f:Hide()
  return f
end

local function create()
  if ns.CreateHome and not S.FOREVER then -- default theme (Home.lua)
    return createTabs(ns.CreateHome({ sets = SETS, row = createRow, header = createHeader,
      detect = askDetect, markAll = askMarkAll }))
  end
  local f = S.Window("BooksOnMapForeverOptions", UIParent, WIDTH, HEIGHT, "Books on map")
  f:SetPoint("CENTER")
  f:SetFrameStrata("DIALOG")
  S.Draggable(f, f.titleBar)
  ns.CloseWithEscape(f) -- close with Escape (modules/Gamepad.lua)

  -- Title bar: addon icon, title, version, language (Forever theme: the icon is the window's
  -- portrait and the title its own, with the version)
  local getMeta = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
  local versionText = "v" .. (getMeta(ADDON, "Version") or "?")
  if S.FOREVER then
    f.title:SetText("Books on map " .. (S.HARDCORE and "Hardcore" or "Forever") .. "  |cffd0d0d0" .. versionText .. "|r")
  else
    local logo = f.titleBar:CreateTexture(nil, "ARTWORK")
    logo:SetSize(20, 20)
    logo:SetPoint("LEFT", 10, 0)
    logo:SetTexture(ns.ADDON_ICON)
    f.title:SetPoint("LEFT", logo, "RIGHT", 8, 0)

    local forever = S.Text(f.titleBar, 15, "accent")
    forever:SetPoint("LEFT", f.title, "RIGHT", 5, 0)
    forever:SetText(S.HARDCORE and "Hardcore" or "Forever")

    local version = S.Text(f.titleBar, 11, "muted")
    version:SetPoint("BOTTOMLEFT", forever, "BOTTOMRIGHT", 6, 1)
    version:SetText(versionText)
    if S.HARDCORE then -- (a longer word: a little smaller, the version keeps its room)
      S.FitText(f.title, 92, 16)
      S.FitText(forever, 60, 15)
    end
  end

  f.lang = ns.LanguageSelector(f.titleBar)
  f.lang:SetPoint("RIGHT", f.corner, "LEFT", -8, 0)
  local bug = ns.BugButton(f.titleBar)
  bug:SetPoint("RIGHT", f.lang, "LEFT", -6, 0)
  f.theme = ns.ThemeSelector(f.titleBar)
  f.theme:SetPoint("RIGHT", bug, "LEFT", -6, 0)

  -- Progress (every book, with the reward goals marked on the bar)
  local progress = S.Section(f, L["Progress"])
  progress:SetPoint("TOPLEFT", PAD, -48 - f.shift)
  progress:SetPoint("TOPRIGHT", -PAD, -48 - f.shift)
  f.barText = progress.right
  if ns.ModeBadge then -- normal or hardcore (Fx.lua)
    local badge = ns.ModeBadge(progress)
    badge:SetPoint("LEFT", progress.label, "RIGHT", 10, 0)
  end
  if S.Ambient then S.Ambient(f) end

  f.bar = S.ProgressBar(f, 12)
  f.bar:SetPoint("TOPLEFT", progress, "BOTTOMLEFT", 0, -10)
  f.bar:SetPoint("TOPRIGHT", progress, "BOTTOMRIGHT", 0, -10)
  f.bar:SetMinMaxValues(0, #BOOKS)
  -- reward goals on the bar (10, 20, 25) and the full collection at the end: a notch on the
  -- bar, its number under it (green once reached); placed by placeGoals, the total is only
  -- known once the other faction's books are removed
  f.goals = {}
  local function goalMark(goal, label)
    local m = { goal = goal, label = label }
    m.notch = f.bar:CreateTexture(nil, "OVERLAY", nil, 2)
    m.notch:SetSize(2, 12)
    m.notch:SetColorTexture(S.Color(S.C.bg))
    m.dot = f:CreateTexture(nil, "OVERLAY")
    m.dot:SetTexture(S.MEDIA .. "Dot")
    m.dot:SetSize(7, 7)
    m.text = S.Text(f, 11, "muted")
    m.text:SetPoint("TOP", m.dot, "BOTTOM", 0, -1)
    f.goals[#f.goals + 1] = m
    return m
  end
  goalMark(GOAL_NECKLACE, L["10 books: necklace"])
  goalMark(GOAL_RING, L["20 books: ring"])
  goalMark(GOAL_25, L["25 books: bow, crest or light"])
  goalMark(GOAL_35, L["35 books: necklace or shield"])
  f.endMark = goalMark(nil, nil)
  f.endMark.notch:Hide()
  f.placeGoals = function()
    local w = WIDTH - 2 * PAD
    for _, m in ipairs(f.goals) do
      local goal = m.goal or #BOOKS
      local x = w * goal / math.max(1, #BOOKS)
      m.notch:SetPoint("LEFT", f.bar, "LEFT", x - 1, 0)
      m.notch:SetShown(m.goal ~= nil and goal < #BOOKS)
      m.dot:SetPoint("TOP", f.bar, "BOTTOMLEFT", math.min(x, w - 4), -3)
      m.text:SetText(goal)
    end
    -- the last reward on the full collection: one mark at the end, not two on top of each other
    local last = f.goals[#f.goals - 1].goal
    f.endMark.dot:SetShown(last < #BOOKS)
    f.endMark.text:SetShown(last < #BOOKS)
  end
  f.placeGoals()

  -- hovering the bar lists the rewards
  local hover = CreateFrame("Frame", nil, f)
  hover:SetPoint("TOPLEFT", f.bar, -2, 4)
  hover:SetPoint("BOTTOMRIGHT", f.bar, 2, -24)
  hover:SetScript("OnEnter", function(self)
    local done = ns.CountDone()
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:AddLine(L["Rewards"], S.Color(S.C.accent))
    for _, m in ipairs(f.goals) do
      if m.label then
        local c = done >= m.goal and S.C.good or S.C.muted
        GameTooltip:AddLine(m.label, c[1], c[2], c[3])
      end
    end
    GameTooltip:AddLine(L["%d / %d books"]:format(done, #BOOKS), 1, 1, 1)
    GameTooltip:Show()
  end)
  hover:SetScript("OnLeave", function() GameTooltip:Hide() end)

  -- folding: each section body slides closed, the book list takes the room
  ns.db.folded = ns.db.folded or {}
  local function section(key, header, height)
    local body = CreateFrame("Frame", nil, f)
    body:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)
    body:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, 0)
    S.Collapsible(header, body, height,
      function() return not ns.db.folded[key] end,
      function(open) ns.db.folded[key] = not open or nil end)
    return body
  end

  -- Filters
  local filters = S.Section(f, L["Filters"])
  filters:SetPoint("TOPLEFT", PAD, -116 - f.shift)
  filters:SetPoint("TOPRIGHT", -PAD, -116 - f.shift)
  local filtersBody = section("filters", filters, 34)

  local function filterCheck(label, key, x, y, maxWidth)
    local c = S.Check(filtersBody, label)
    c:FitLabel(maxWidth)
    c:SetPoint("TOPLEFT", x, y)
    c:SetScript("OnClick", function(self) ns.db[key] = self:GetChecked() or nil; ns.RefreshOptions() end)
    return c
  end
  f.hideDone = filterCheck(L["Hide collected books"], "hideCollected", 0, -10, 182)
  f.myLevel = filterCheck(L["Only sets for my level"], "myLevelOnly", WIDTH / 2 - PAD, -10, 182)

  -- Book list (scrollable), right under the filters: grows when sections are folded
  local listBg = CreateFrame("Frame", nil, f)
  listBg:SetPoint("TOPLEFT", filtersBody, "BOTTOMLEFT", 0, -8)
  listBg:SetPoint("BOTTOMRIGHT", -PAD, 54)
  S.Box(listBg, { 0, 0, 0, 0.35 }, S.C.rule)

  local scroll, content = S.Scroll(listBg)
  scroll:SetPoint("TOPLEFT", 1, -1)
  scroll:SetPoint("BOTTOMRIGHT", -12, 1)

  local contentWidth = WIDTH - 2 * PAD - 13
  content:SetWidth(contentWidth)
  f.content = content

  -- positions are set by RefreshOptions (filters)
  f.headers, f.rows = {}, {}
  for _, set in ipairs(SETS) do
    local h = createHeader(content, set, 0, contentWidth)
    f.headers[#f.headers + 1] = h
    for _, b in ipairs(ns.ALL_BOOKS) do
      if b.set == set.id then
        local row = createRow(h.body, b, 0, contentWidth)
        f.rows[#f.rows + 1] = row
        h.rows[#h.rows + 1] = row
      end
    end
  end

  -- Footer
  local detect = S.Button(f, L["Detect my books"], 150, 26, askDetect)
  detect:SetPoint("BOTTOMLEFT", PAD, 14)
  local markAll = S.Button(f, L["Mark all"], 110, 26, askMarkAll)
  markAll:SetPoint("LEFT", detect, "RIGHT", 8, 0)
  local routeBtn = S.Button(f, L["Optimized route"], 150, 26, function() ns.ToggleRoute() end, true)
  routeBtn:SetPoint("BOTTOMRIGHT", -PAD, 14)
  -- Forever theme: the buttons stand on the parchment, under the dark box
  if f.inset then f.inset:SetPoint("BOTTOMRIGHT", -8, 48) end

  f.RefreshProgress = function(done)
    f.bar:SetMinMaxValues(0, #BOOKS)
    f.bar:SetValue(done)
    f.barText:SetText(L["%d / %d books"]:format(done, #BOOKS))
    f.placeGoals()
    for _, m in ipairs(f.goals) do
      local col = done >= (m.goal or #BOOKS) and S.C.good or S.C.muted
      m.text:SetTextColor(S.Color(col))
      m.dot:SetVertexColor(S.Color(col))
    end
  end
  return createTabs(f)
end

-- opens the window on the books, whatever page it was closed on (Forever theme: the books are always in sight, its
-- side tab stays as it was)
local function openOnBooks()
  frame = frame or create()
  if frame:IsShown() then return end
  if frame.modern then
    ns.db.sideTab = nil
    ns.RefreshSideTabs()
  end
  frame:Show()
end

function ns.ToggleOptions()
  if frame and frame:IsShown() then S.Close(frame) else openOnBooks() end
end

-- the window, built but not shown (the intro ends on it)
function ns.PrepareWindow()
  frame = frame or create()
  return frame
end

-- drops the window: the next opening builds it again, in the colors of the new mode
function ns.RebuildWindow()
  if not frame then return end
  S.StopTween(frame)
  frame:Hide()
  ns.ResetSideTabs()
  frame, settingsPanel = nil, nil
end

-- entry in the game's Settings > AddOns list: opens our window, so the minimap button can stay hidden
local function closeGameSettings()
  if ns.GamepadUI and ns.GamepadUI() then return end -- (HideUIPanel from addon code taints the gamepad manager)
  if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
  if InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then HideUIPanel(InterfaceOptionsFrame) end
  if GameMenuFrame and GameMenuFrame:IsShown() then HideUIPanel(GameMenuFrame) end
end

local function openFromSettings()
  closeGameSettings()
  openOnBooks()
end

local function buildSettingsPanel(panel)
  local icon = S.Icon(panel, 40)
  icon:SetPoint("TOPLEFT", 16, -16)
  icon.tex:SetTexture(ns.ADDON_ICON)
  icon.tex:SetTexCoord(0, 1, 0, 1)
  local title = S.Text(panel, 18, "gold", "extrabold")
  title:SetPoint("LEFT", icon, "RIGHT", 12, 4)
  title:SetText("Books on map (Forever)")
  local version = S.Text(panel, 12, "muted")
  version:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -3)
  version:SetText("v" .. (C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata)(ADDON, "Version"))

  local hint = S.Text(panel, 13, "text", "medium")
  hint:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -18)
  hint:SetPoint("RIGHT", panel, "RIGHT", -16, 0)
  hint:SetJustifyH("LEFT")
  hint:SetText(L["All settings are in the addon window. You can also open it with /bom."])

  local open = S.Button(panel, L["Open book list"], 200, 28, openFromSettings, true)
  open:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", 0, -14)
end

local function registerSettings()
  local panel = CreateFrame("Frame")
  panel.name = "Books on map (Forever)"
  panel:SetScript("OnShow", function(self)
    if not self.built then self.built = true; buildSettingsPanel(self) end -- built late: theme and language are loaded
  end)
  if Settings and Settings.RegisterCanvasLayoutCategory then
    local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(category)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
  end
end
registerSettings()

-- opens the addon on its rewards tab
-- the book list with one of its side tabs open ("history", "alts", "guild"...)
function ns.OpenTab(id)
  if ns.ModuleOffNotice(id) then id = "settings" end
  ns.OpenSideTab(id)
  frame = frame or create()
  if not frame:IsShown() then frame:Show() end
end

function ns.OpenHistory() ns.OpenTab("history") end

function ns.OpenRewards()
  ns.OpenSideTab("rewards")
  frame = frame or create()
  if not frame:IsShown() then frame:Show() end
end
