-- Books on map (Forever): book links in the chat.
-- The game only sends its own links, so a book goes out as plain text "[Book name]". Players with the
-- addon see every "[Book name]" (in any of the 10 languages) as a link of ours: click = the book's
-- place, whether they have it, and a waypoint button; Ctrl-click = the map there. Players without the
-- addon just read "[Book name]".
-- Shift-click on a book (list, map pin, history, group, alts) with the chat box open puts it there.
local _, ns = ...
local L = ns.L
local BOOKS = ns.BOOKS

local LINK_TYPE = "bomf"

local function norm(s)
  return ((s or ""):gsub("’", "'"):gsub("\194\160", ""):gsub("\226\128\175", ""):lower():gsub("[%s%p]", ""))
end

-- normalized name (any language) -> book; built at login (the other faction's books are gone then)
local byNorm, byKey = {}, {}
local function buildIndex()
  wipe(byNorm); wipe(byKey)
  for _, b in ipairs(BOOKS) do
    byKey[b.key] = b
    byNorm[norm(b.name)] = b
    for _, n in ipairs(b.norms or {}) do byNorm[n] = b end
  end
end

-- Sending ------------------------------------------------------------------
function ns.BookChatText(b) return "[" .. b.name .. "]" end

local function activeBox()
  return (ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow())
    or (ChatFrameUtil and ChatFrameUtil.GetActiveWindow and ChatFrameUtil.GetActiveWindow())
end

-- shift-click with the chat box open: the book goes in it (returns true when done)
function ns.TryInsertBookLink(b)
  if not (b and IsModifiedClick("CHATLINK")) then return end
  local box = activeBox()
  if not box then return end
  box:Insert(ns.BookChatText(b))
  return true
end

-- Receiving ----------------------------------------------------------------
local function link(b)
  return ("|cff5cc8ff|H%s:%s|h[%s]|h|r"):format(LINK_TYPE, b.key, b.name)
end

-- "[name]" outside the game's own links becomes our link
local function linkify(msg)
  if not msg:find("[", 1, true) then return msg end
  -- the game's links are set aside first: "[...]" inside them stays as it is
  local saved = {}
  local text = msg:gsub("|H.-|h.-|h", function(l)
    saved[#saved + 1] = l
    return "\001" .. #saved .. "\001"
  end)
  local changed
  text = text:gsub("%[([^%[%]\001]+)%]", function(name)
    local b = byNorm[norm(name)]
    if b then changed = true return link(b) end
  end)
  if not changed then return msg end
  return (text:gsub("\001(%d+)\001", function(i) return saved[tonumber(i)] end))
end

local function isSecret(v) return issecretvalue and issecretvalue(v) end

local function filter(_, _, msg, ...)
  if type(msg) ~= "string" or isSecret(msg) then return false, msg, ... end
  return false, linkify(msg), ...
end

-- What a click on our link shows ------------------------------------------
local function fillTooltip(tip, b)
  tip:ClearLines()
  tip:AddLine(b.name, 0.36, 0.78, 1)
  tip:AddLine(L["Library book"], 0.7, 0.7, 0.7)
  for _, l in ipairs(b.locs) do
    tip:AddLine(("%s  |cff999999(%.1f, %.1f)|r"):format(l[4], l[2], l[3]), 1, 1, 1, true)
  end
  tip:AddLine(" ")
  if ns.IsDone(b) then tip:AddLine(L["You have it"], 0.1, 1, 0.1)
  else tip:AddLine(L["You still need it"], 1, 0.4, 0.4) end
  if ns.AddAltsTooltip then ns.AddAltsTooltip(b, tip) end
  tip:AddLine(" ")
  tip:AddLine(L["Ctrl-click the link: open the map there"], 0.5, 1, 0.5)
  if ns.WaypointHint and ns.WaypointHint() then tip:AddLine(L["Alt-click the link: waypoint"], 0.5, 1, 0.5) end
  tip:Show()
end

local function openMap(b)
  local l = b.locs[1]
  if not l then return end
  if not WorldMapFrame:IsShown() then ToggleWorldMap() end
  WorldMapFrame:SetMapID(l[1])
end

local function install()
  local add = (ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter) or ChatFrame_AddMessageEventFilter
  if add then
    for _, event in ipairs({ "PARTY", "PARTY_LEADER", "RAID", "RAID_LEADER", "RAID_WARNING",
      "INSTANCE_CHAT", "INSTANCE_CHAT_LEADER", "GUILD", "OFFICER", "WHISPER", "WHISPER_INFORM",
      "CHANNEL", "SAY", "YELL", "BN_WHISPER", "BN_WHISPER_INFORM" }) do
      add("CHAT_MSG_" .. event, filter)
    end
  end

  -- click: the game hands unknown link types to this tooltip
  local shown
  local setHyperlink = ItemRefTooltip.SetHyperlink
  function ItemRefTooltip:SetHyperlink(hl, ...)
    local key = type(hl) == "string" and hl:match("^" .. LINK_TYPE .. ":(.+)$")
    local b = key and byKey[key]
    if not b then
      shown = nil
      return setHyperlink(self, hl, ...)
    end
    if IsControlKeyDown() then openMap(b) return end
    if IsAltKeyDown() and b.locs[1] then ns.Waypoint(b.locs[1], b.name) return end
    if shown == key then -- second click on the same link closes it
      shown = nil
      self:Hide()
      return
    end
    shown = key
    if not self:IsShown() then
      ShowUIPanel(self)
      if not self:IsShown() then self:SetOwner(UIParent, "ANCHOR_PRESERVE") end
    end
    fillTooltip(self, b)
  end
  ItemRefTooltip:HookScript("OnHide", function() shown = nil end)

  -- shift-click on our link: the game would put it in the chat box, where it can't be sent:
  -- the plain text goes there instead
  local function onClick(hl)
    local key = type(hl) == "string" and hl:match("^" .. LINK_TYPE .. ":(.+)$")
    local b = key and byKey[key]
    local box = b and activeBox()
    if not box or not IsModifiedClick("CHATLINK") then return end
    local text = box:GetText():gsub("|c%x+|H" .. LINK_TYPE .. ":" .. key:gsub("%p", "%%%0") .. "|h.-|h|r",
      function() return ns.BookChatText(b) end)
    box:SetText(text)
  end
  if ChatFrameMixin and ChatFrameMixin.OnHyperlinkClick then
    for i = 1, NUM_CHAT_WINDOWS or 10 do
      local cf = _G["ChatFrame" .. i]
      if cf then cf:HookScript("OnHyperlinkClick", function(_, hl) onClick(hl) end) end
    end
  elseif ChatFrame_OnHyperlinkShow then
    hooksecurefunc("ChatFrame_OnHyperlinkShow", function(_, hl) onClick(hl) end)
  end
end

function ns.InitChatLinks()
  buildIndex()
  pcall(install)
end
