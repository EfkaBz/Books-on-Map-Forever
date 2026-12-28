-- Books on map (Forever): gamepad support, after the installed addons that do it on Forever's gamepad interface.
-- * Key bindings (Esc > Key Bindings > AddOns, also on the gamepad buttons).
-- * Windows (as Myslot and LFG Forever): only frames registered with the game's FrameControlsManager are navigated
--   (D-pad / stick: move, A: press, B: close). The addon's windows register while shown (popups through
--   HandlePopupShown, which hands the controller back when they close), never in combat (the manager's barrier
--   refuses an addon then: synced again when combat ends). A window leaves the manager BEFORE it hides: hiding the
--   focused frame from addon code would run the gamepad cursor's OnHide tainted. B goes through
--   SmartNavigationCloseHandler; the "(A) Select  (B) Close" legend shows under the focused window. The scroll
--   frame holding the selected control is handed to SmartNavigation, which scrolls it into view
--   (as Forever Dungeon Journal).
-- * World map (as Questie and ShortestPath Forever): the game's map cursor (SoftCursor) can't see the addon's pins,
--   so the nearest one within reach shows its tooltip, on a tooltip of the addon's own (GameTooltip from here would
--   taint the gamepad interface). A key binding opens the actions of that book.
local _, ns = ...
local L = ns.L
local S = ns.Skin

-- Gamepad interface ----------------------------------------------------------
local function gamepadUI()
  if InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled() then return true end
  local styles, api = Enum.InputDeviceInterfaceType, C_InputInterfaceStyle
  return styles ~= nil and api ~= nil and api.GetCurrentStyle ~= nil and api.GetCurrentStyle() == styles.Gamepad
end
ns.GamepadUI = gamepadUI

local function manager()
  if not gamepadUI() then return end
  local mode = _G.GamepadMode
  local m = type(mode) == "table" and mode.FrameControlsManager or nil
  return type(m) == "table" and m or nil
end

-- the combat restriction, during which the manager refuses an addon
local function restricted()
  local api, types = C_RestrictedActions, Enum.AddOnRestrictionType
  if api and api.IsAddOnRestrictionActive and types and types.Combat then
    return api.IsAddOnRestrictionActive(types.Combat) or InCombatLockdown()
  end
  return InCombatLockdown()
end

-- "(A) Select  (B) Close" under parent, drawn by the game (prompts only: no binding of its own)
local function legend(parent)
  local util = GamepadSharedUtility
  if not (util and util.CreatePromptedBindingFooter) then return end
  local ok, footer = pcall(function()
    local f = util.CreatePromptedBindingFooter(parent, "BooksOnMapForeverFooter")
    f:AddStandardSelectPrompt()
    f:AddStandardBackPrompt(CLOSE)
    f:Finalize()
    return f
  end)
  return ok and footer or nil
end

local syncs = {} -- every window's sync, run again when combat ends

-- a top-level window (or popup) of the addon: on the gamepad interface's list while shown.
-- onBack: what B does (default: hide)
function ns.GamepadWindow(f, popup, onBack)
  if f.bomGamepad then return end
  f.bomGamepad = true
  local registered = false

  local function sync()
    local shown = f:IsShown() and true or false
    if shown == registered then return end
    local m = manager()
    if not m then registered = false return end
    if restricted() then return end
    local ok
    if shown then
      if popup and m.HandlePopupShown then
        ok = pcall(m.HandlePopupShown, m, f)
      else
        ok = pcall(m.FrameShown, m, f)
      end
    else
      ok = pcall(m.FrameHidden, m, f)
    end
    registered = shown and ok or false
  end
  syncs[#syncs + 1] = sync
  f:HookScript("OnShow", sync)
  f:HookScript("OnHide", sync)

  -- leaves the manager before hiding (the cursor then hides through its protected call)
  local hide = f.Hide
  function f:Hide()
    if registered and self:IsShown() and not restricted() then
      local m = manager()
      if m then pcall(m.FrameHidden, m, self) end
      registered = false
    end
    hide(self)
  end

  -- B
  f.SmartNavigationCloseHandler = function()
    if onBack then onBack() else f:Hide() end
    return true
  end

  -- button legend under the focused window
  local footer
  local function setLegend(shown)
    footer = footer or (shown and legend(f))
    if not footer then return end
    if shown then
      pcall(footer.ShowAndActivateBindings, footer)
    else
      pcall(footer.HideAndDeactivateBindings, footer)
    end
  end
  function f:FocusGamepad() setLegend(true) end
  function f:UnfocusGamepad() setLegend(false) end
end

-- the scroll frame holding the selected control goes to SmartNavigation, which scrolls it into view
local handed = {} -- window -> scroll frame
local function within(frame, parent)
  while frame do
    if frame == parent then return true end
    frame = frame:GetParent()
  end
end

local function syncScroll()
  local nav = SmartNavigation
  if not (nav and nav.SetScrollFrameForFrame and nav.GetCurrentButton) then return end
  local ok, current = pcall(nav.GetCurrentButton, nav)
  if not ok or type(current) ~= "table" or not current.GetParent then return end
  for _, sf in ipairs(S.scrolls) do
    if sf:IsVisible() and within(current, sf) then
      -- the addon window holding it
      local w = sf
      while w:GetParent() and w:GetParent() ~= UIParent do w = w:GetParent() end
      if handed[w] ~= sf then
        handed[w] = sf
        pcall(nav.SetScrollFrameForFrame, nav, w, sf)
      end
      return
    end
  end
end

-- World map: the gamepad's map cursor ------------------------------------------
local REACH = 12 -- as the map's own pins (MIN_PIN_DISTANCE_SQUARED), plus the pin's half size
local hovered, tooltip

local function mapActive()
  -- (GamepadDisableTooltips is toggled with the right stick)
  return WorldMapFrame and WorldMapFrame:IsShown() and gamepadUI() and not GetCVarBool("GamepadDisableTooltips")
end

local function pinAtCursor()
  local cursor = _G.SoftCursor
  if not (cursor and cursor:IsShown() and ns.MapPins) then return end
  local left, bottom, w, h = cursor:GetRect()
  if not left then return end
  local cs = cursor:GetEffectiveScale()
  local cx, cy = (left + w / 2) * cs, (bottom + h / 2) * cs
  local best, bestD
  for _, p in ipairs(ns.MapPins()) do
    if p.book and p:IsVisible() then
      local x, y = p:GetCenter()
      if x then
        local sc = p:GetEffectiveScale()
        local dx, dy = x * sc - cx, y * sc - cy
        local d = dx * dx + dy * dy
        local reach = math.max(REACH * cs, p:GetWidth() * sc / 2)
        if d <= reach * reach and (not bestD or d < bestD) then best, bestD = p, d end
      end
    end
  end
  return best
end

local function setHovered(p)
  if p == hovered and (not p or p.book == hovered.shownBook) then return end
  hovered = p
  if not p then
    if tooltip then tooltip:Hide() end
    return
  end
  p.shownBook = p.book
  tooltip = tooltip or CreateFrame("GameTooltip", "BooksOnMapForeverGamepadTooltip", UIParent, "GameTooltipTemplate")
  tooltip:SetOwner(p, "ANCHOR_RIGHT")
  ns.FillPinTooltip(tooltip, p, true)
  tooltip:Show()
end

-- the book pin the map cursor points at
function ns.GamepadHoveredPin()
  return hovered and hovered:IsVisible() and hovered.book and hovered or nil
end

-- Key bindings ---------------------------------------------------------------
local ACTIONS = {
  TOGGLE = function() ns.ToggleOptions() end,
  ICONS = function()
    ns.db.hidden = not ns.db.hidden
    ns.Refresh()
    print(ns.PREFIX .. (ns.db.hidden and L["map icons hidden."] or L["map icons shown."]))
  end,
  NEAREST = function() ns.GoToNearest() end,
  ROUTE = function() ns.ToggleRoute() end,
  PINMENU = function()
    local p = ns.GamepadHoveredPin()
    if p then ns.BookMenu(p, p.book, p.loc) end
  end,
}

-- called by Bindings.xml
function BooksOnMapForever_Binding(action)
  local f = ACTIONS[action]
  if f and ns.db then f() end
end

-- names in the game's Key Bindings window (after the language is applied)
function ns.InitBindings()
  BINDING_HEADER_BOOKSONMAPFOREVER = "Books on map (Forever)"
  BINDING_NAME_BOOKSONMAPFOREVER_TOGGLE = L["Open / close the book list"]
  BINDING_NAME_BOOKSONMAPFOREVER_ICONS = L["Show / hide the map icons"]
  BINDING_NAME_BOOKSONMAPFOREVER_NEAREST = L["Go to the nearest book"]
  BINDING_NAME_BOOKSONMAPFOREVER_ROUTE = L["Start / stop the route"]
  BINDING_NAME_BOOKSONMAPFOREVER_PINMENU = L["Actions of the book under the map cursor"]
end

-- Driver ------------------------------------------------------------------------
local elapsed = 0
local function onUpdate(_, e)
  elapsed = elapsed + e
  if elapsed < 0.05 then return end
  if mapActive() then
    if not S.ActionMenuShown() then setHovered(pinAtCursor()) end
  elseif hovered then
    setHovered(nil)
  end
  if elapsed < 0.2 then return end
  elapsed = 0
  if gamepadUI() and not restricted() then syncScroll() end
end

function ns.InitGamepad()
  local f = CreateFrame("Frame")
  f:SetScript("OnUpdate", onUpdate)
  f:RegisterEvent("PLAYER_REGEN_ENABLED")
  f:SetScript("OnEvent", function()
    for _, sync in ipairs(syncs) do sync() end
  end)
end

-- Book actions ------------------------------------------------------------------
-- opens the world map on a book's zone. Not under the gamepad interface: the map shown from addon code runs the
-- gamepad manager's panel callbacks tainted, and the game then refuses SetPreferredGamepadInteractTarget (the
-- controls stop until /reload). The place is told in the chat instead.
function ns.OpenMapAt(loc)
  if not loc then return end
  if gamepadUI() then
    print(ns.PREFIX .. L["open your map to see it: %s (%.1f, %.1f)."]:format(loc[4], loc[2], loc[3]))
    return
  end
  if not WorldMapFrame:IsShown() then ToggleWorldMap() end
  WorldMapFrame:SetMapID(loc[1])
end

-- adds a window to the Escape list. Not under the gamepad interface: that shared list then taints the game menu
-- (Myslot); B closes the window there
function ns.CloseWithEscape(f)
  local name = f:GetName()
  _G[name] = f -- (a window built again: the game keeps the first one under that name)
  if not gamepadUI() and not tContains(UISpecialFrames, name) then tinsert(UISpecialFrames, name) end

  -- its own key too: works with both interfaces and on a window built again. The game refuses to change who gets the
  -- keys during a fight: the list above does the work then
  if not (f.SetPropagateKeyboardInput and f.EnableKeyboard) then return end
  local function listen()
    if InCombatLockdown() then f:EnableKeyboard(false) return end
    f:EnableKeyboard(true)
    f:SetPropagateKeyboardInput(true)
  end
  f:HookScript("OnKeyDown", function(self, key)
    if key ~= "ESCAPE" or InCombatLockdown() then return end
    self:SetPropagateKeyboardInput(false) -- (or the game menu would open)
    C_Timer.After(0, listen)
    if self.close then self.close:Click() else S.Close(self) end
  end)
  f:HookScript("OnShow", listen)
  listen()
end

-- actions of a book pin (map or minimap)
function ns.BookMenu(anchor, b, loc)
  local items = {}
  local provider = loc and ns.WaypointProvider()
  if provider then
    items[#items + 1] = { L["%s waypoint"]:format(provider), function() ns.Waypoint(loc, b.name) end }
  end
  if loc and not gamepadUI() and not (WorldMapFrame:IsShown() and WorldMapFrame:GetMapID() == loc[1]) then
    items[#items + 1] = { L["Open the map there"], function() ns.OpenMapAt(loc) end }
  end
  if not ns.IsDone(b) then
    items[#items + 1] = { L["Mark as collected"], function() ns.SetDone(b, true) end }
  end
  items[#items + 1] = { L["Close"] }
  S.ActionMenu(anchor, b.name, items)
end
