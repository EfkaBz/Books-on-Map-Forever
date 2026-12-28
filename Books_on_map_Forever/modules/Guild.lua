-- Books on map (Forever): guild leaderboard. Guildmates with the addon share their book count on the
-- guild addon channel: "P:<done>:<total>:<class>:<level>:<version>" at login, after each book (a few
-- seconds later, grouped) and in reply to "Q" (sent when the tab opens). The counts are kept for the
-- account, per guild, so offline members stay listed (forgotten after 60 days without news).
-- A guildmate reaching a reward goal (10, 20, 25, 35) gets a line in the chat (can be turned off).
local ADDON, ns = ...
local L = ns.L
local S = ns.Skin
local BOOKS = ns.BOOKS

local PREFIX = "BooksOnMapFEG"
local PANEL_W, PANEL_H = 300, 560
local ROW_H = 34
local SEND_DELAY = 5     -- seconds: several books in a row make one message
local QUERY_EVERY = 60   -- seconds between two "Q" from us
local FORGET_AFTER = 60 * 86400

local MEDALS = { { 1, 0.82, 0.2 }, { 0.78, 0.8, 0.86 }, { 0.85, 0.52, 0.25 } } -- gold, silver, bronze
local GOAL_REWARD = { [10] = "necklace", [20] = "ring", [25] = "bow, crest or light", [35] = "necklace or shield" }

local panel
local online = {}   -- names heard this session
local lastQuery = 0

local getMeta = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
local VERSION = getMeta(ADDON, "Version") or "?"

local function shortName(name) return (name:gsub("%-[^%-]*$", "")) end

local function guildName()
  local name = IsInGuild() and GetGuildInfo("player")
  return name
end

-- members of this guild: name -> { d, t, c (class file), l (level), v, seen }
local function roster()
  local g = guildName()
  if not g then return end
  ns.global.guilds = ns.global.guilds or {}
  ns.global.guilds[g] = ns.global.guilds[g] or {}
  return ns.global.guilds[g]
end

local function alertsOn() return not ns.global.noGuildAlerts end

-- Sending ------------------------------------------------------------------
local function send(msg)
  if not (IsInGuild() and C_ChatInfo and C_ChatInfo.SendAddonMessage) then return end
  pcall(C_ChatInfo.SendAddonMessage, PREFIX, msg, "GUILD")
end

local function myEntry()
  local _, class = UnitClass("player")
  return { d = ns.CountDone(), t = #BOOKS, c = class, l = UnitLevel("player"), v = VERSION, seen = time() }
end

local pending
function ns.SendGuildProgress()
  if pending or not IsInGuild() or not ns.ModuleOn("guild") then return end
  pending = true
  C_Timer.After(SEND_DELAY, function()
    pending = false
    if not ns.ModuleOn("guild") then return end
    local e = myEntry()
    send(("P:%d:%d:%s:%d:%s"):format(e.d, e.t, e.c or "", e.l or 0, e.v))
    local r = roster()
    if r then r[ns.PlayerFullName()] = e end
    ns.RefreshGuild()
  end)
end

local function query()
  if not ns.ModuleOn("guild") then return end
  if GetTime() - lastQuery < QUERY_EVERY and lastQuery > 0 then return end
  lastQuery = GetTime()
  send("Q")
end

ns.moduleHooks.guild = function(on)
  if not on then return end
  ns.SendGuildProgress()
  query()
end

-- Receiving ----------------------------------------------------------------
local function announce(name, class, goal)
  if not alertsOn() then return end
  local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  local who = c and ("|cff%02x%02x%02x%s|r"):format(c.r * 255, c.g * 255, c.b * 255, name) or name
  print(ns.PREFIX .. L["%s reached %d library books: %s unlocked!"]:format(who, goal, L[GOAL_REWARD[goal]]))
end

local function onMessage(msg, sender)
  if not ns.ModuleOn("guild") then return end
  local name = shortName(sender)
  if name == ns.PlayerFullName() then return end
  if msg == "Q" then
    -- everybody answers a little apart
    C_Timer.After(1 + math.random() * 5, function() ns.SendGuildProgress() end)
    return
  end
  local d, t, class, level, version = msg:match("^P:(%d+):(%d+):(%u*):(%d+):(.*)$")
  if not d then return end
  local r = roster()
  if not r then return end
  d, t = tonumber(d), tonumber(t)
  local before = r[name]
  -- a reward goal crossed since we last heard from them (not the first time we hear them)
  if before and before.d and d > before.d then
    for _, goal in ipairs(ns.GOALS) do
      if before.d < goal and d >= goal then announce(name, class ~= "" and class or nil, goal) end
    end
  end
  r[name] = { d = d, t = t, c = class ~= "" and class or nil, l = tonumber(level), v = version, seen = time() }
  online[name] = true
  ns.RefreshGuild()
end

-- Panel --------------------------------------------------------------------
local rows = {}
local function createRow(content, width)
  local row = CreateFrame("Frame", nil, content)
  row:SetSize(width, ROW_H)
  row:EnableMouse(true)

  row.wash = row:CreateTexture(nil, "BACKGROUND")
  row.wash:SetAllPoints()
  row.rank = S.Text(row, 15, "muted")
  row.rank:SetPoint("LEFT", 4, 0)
  row.rank:SetWidth(26)
  row.rank:SetJustifyH("CENTER")
  row.medal = row:CreateTexture(nil, "BACKGROUND", nil, 2)
  row.medal:SetTexture(S.MEDIA .. "Glow")
  row.medal:SetBlendMode("ADD")
  row.medal:SetSize(44, 44)
  row.medal:SetPoint("CENTER", row.rank)

  row.dot = row:CreateTexture(nil, "ARTWORK")
  row.dot:SetTexture(S.MEDIA .. "Dot")
  row.dot:SetSize(6, 6)
  row.dot:SetPoint("TOPLEFT", 36, -9)
  row.name = S.Text(row, 12)
  row.name:SetPoint("LEFT", row.dot, "RIGHT", 5, 0)
  row.name:SetPoint("RIGHT", -60, 0)
  row.name:SetWordWrap(false)
  row.count = S.Text(row, 12, "text")
  row.count:SetPoint("TOPRIGHT", -6, -6)

  -- progress bar under the name
  row.track = row:CreateTexture(nil, "ARTWORK")
  row.track:SetPoint("BOTTOMLEFT", 36, 7)
  row.track:SetPoint("BOTTOMRIGHT", -6, 7)
  row.track:SetHeight(4)
  row.track:SetColorTexture(0, 0, 0, 0.55)
  row.fill = row:CreateTexture(nil, "ARTWORK", nil, 1)
  row.fill:SetPoint("LEFT", row.track, "LEFT")
  row.fill:SetHeight(4)
  row.fill:SetTexture("Interface\\Buttons\\WHITE8x8")
  -- reward goals as ticks on the bar
  row.ticks = {}
  for i, goal in ipairs(ns.GOALS) do
    local tick = row:CreateTexture(nil, "ARTWORK", nil, 2)
    tick:SetSize(1, 6)
    tick:SetColorTexture(1, 1, 1, 0.35)
    row.ticks[i] = { tex = tick, goal = goal }
  end

  row:SetScript("OnEnter", function(self)
    if not self.entry then return end
    local e = self.entry
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(self.who)
    GameTooltip:AddLine(L["Level %d"]:format(e.l or 0), 1, 1, 1)
    GameTooltip:AddLine(L["Books: %d/%d"]:format(e.d or 0, e.t or #BOOKS), 1, 1, 1)
    for _, goal in ipairs(ns.GOALS) do
      if (e.d or 0) < goal then
        GameTooltip:AddLine(L["next reward: %s (%d)"]:format(L[GOAL_REWARD[goal]], goal), 0.6, 0.8, 1)
        break
      end
    end
    GameTooltip:AddLine(self.isOnline and L["online"] or L["Last news: %s"]:format(ns.FormatAgo(e.seen or 0)), 0.6, 0.6, 0.6)
    if e.v then GameTooltip:AddLine("v" .. e.v, 0.5, 0.5, 0.5) end
    GameTooltip:Show()
  end)
  row:SetScript("OnLeave", function() GameTooltip:Hide() end)
  S.RowHighlight(row)
  return row
end

local function fillRow(row, i, name, e, isMe)
  row.entry, row.isOnline = e, isMe or online[name]
  local medal = MEDALS[i]
  row.rank:SetText(i)
  if medal then
    row.rank:SetTextColor(medal[1], medal[2], medal[3])
    row.medal:SetVertexColor(medal[1], medal[2], medal[3], 0.35)
    row.medal:Show()
  else
    row.rank:SetTextColor(S.Color(S.C.muted))
    row.medal:Hide()
  end
  local c = e.c and RAID_CLASS_COLORS and RAID_CLASS_COLORS[e.c]
  local r, g, b = c and c.r or 1, c and c.g or 0.82, c and c.b or 0
  row.who = isMe and L["%s (you)"]:format(name) or name
  row.name:SetText(row.who)
  row.name:SetTextColor(r, g, b)
  row.dot:SetVertexColor(row.isOnline and 0.3 or 0.4, row.isOnline and 1 or 0.4, row.isOnline and 0.45 or 0.4, 1)
  local total = math.max(1, e.t or #BOOKS)
  local done = math.min(e.d or 0, total)
  row.count:SetText(("%d/%d"):format(done, total))
  row.count:SetTextColor(S.Color(done >= total and S.C.good or S.C.text))
  local w = row.track:GetWidth()
  if w <= 0 then w = row:GetWidth() - 42 end
  row.fill:SetWidth(math.max(0.01, w * done / total))
  local fr, fg, fb = S.Color(medal and S.C.gold1 or S.C.gold)
  S.Gradient(row.fill, { fr, fg, fb, 1 }, { fr * 0.6, fg * 0.6, fb * 0.6, 1 }, true)
  for _, t in ipairs(row.ticks) do
    t.tex:ClearAllPoints()
    t.tex:SetPoint("CENTER", row.track, "LEFT", w * math.min(1, t.goal / total), 0)
    t.tex:SetShown(t.goal < total)
  end
  S.Gradient(row.wash, isMe and { S.C.glow[1], S.C.glow[2], S.C.glow[3], 0.16 } or { 0, 0, 0, 0 },
    { S.C.glow[1], S.C.glow[2], S.C.glow[3], 0 }, true)
end

function ns.RefreshGuild()
  if not panel or not panel:IsShown() then return end
  local g = guildName()
  local r = roster()
  panel.guild:SetText(g or L["Guild"])
  local list = {}
  if r then
    local me = ns.PlayerFullName()
    r[me] = r[me] or myEntry()
    r[me].d, r[me].t = ns.CountDone(), #BOOKS
    for name, e in pairs(r) do
      if time() - (e.seen or 0) > FORGET_AFTER and name ~= me then r[name] = nil
      else list[#list + 1] = { name = name, e = e, me = name == me } end
    end
  end
  table.sort(list, function(a, b)
    if (a.e.d or 0) ~= (b.e.d or 0) then return (a.e.d or 0) > (b.e.d or 0) end
    return a.name < b.name
  end)

  local nOnline = 0
  for _, it in ipairs(list) do if it.me or online[it.name] then nOnline = nOnline + 1 end end
  panel.sub:SetText(r and L["%d players with the addon - %d online"]:format(#list, nOnline) or "")

  local content, y = panel.content, 0
  local message
  if not g then message = L["You are not in a guild."]
  elseif #list <= 1 then message = L["Nobody else in your guild shares their books yet. Tell them about the addon!"] end
  panel.empty:SetShown(message ~= nil)
  if message then
    panel.empty:SetText(message)
    panel.empty:SetPoint("TOPLEFT", 6, -y)
    y = y + panel.empty:GetStringHeight() + 12
  end
  local width = content:GetWidth()
  for i, it in ipairs(list) do
    local row = rows[i] or createRow(content, width)
    rows[i] = row
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", 0, -y)
    row:Show()
    fillRow(row, i, it.name, it.e, it.me)
    y = y + ROW_H + 2
  end
  for i = #list + 1, #rows do rows[i]:Hide() end
  content:SetHeight(math.max(1, y))
  panel.alerts:SetChecked(alertsOn())
end

function ns.CreateGuildTab(f)
  if ns.Modern and ns.Modern() then PANEL_W, PANEL_H = ns.PAGE_W, ns.PAGE_H end -- (default theme: a page of the window)
  rows = {} -- (the window can be built again)
  panel = ns.CreateSidePanel(f, L["Guild"], PANEL_W)
  panel:SetHeight(PANEL_H + panel.shift)
  local y = 46 + panel.shift

  -- guild crest-like header: name and members with the addon
  local head = CreateFrame("Frame", nil, panel)
  head:SetPoint("TOPLEFT", 14, -y)
  head:SetPoint("TOPRIGHT", -14, -y)
  head:SetHeight(46)
  S.Rounded(head, 8, { S.C.glow[1] * 0.2, S.C.glow[2] * 0.2, S.C.glow[3] * 0.2, 1 }, S.C.bg2, S.C.trim)
  local icon = head:CreateTexture(nil, "ARTWORK")
  icon:SetSize(30, 30)
  icon:SetPoint("LEFT", 10, 0)
  icon:SetTexture("Interface\\Icons\\INV_Shirt_GuildTabard_01")
  icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  panel.guild = S.Text(head, 14, "gold")
  panel.guild:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, 0)
  panel.guild:SetPoint("RIGHT", -10, 0)
  panel.guild:SetWordWrap(false)
  panel.sub = S.Text(head, 10, "muted")
  panel.sub:SetPoint("BOTTOMLEFT", icon, "BOTTOMRIGHT", 10, 0)
  y = y + 46 + 10

  -- bottom: alerts option and refresh
  panel.alerts = S.Check(panel, L["Announce reward goals in the chat"])
  panel.alerts:SetPoint("BOTTOMLEFT", 14, 16)
  if panel.alerts.FitLabel then panel.alerts:FitLabel(PANEL_W - 28 - 90) end
  panel.alerts:SetScript("OnClick", function(self)
    ns.global.noGuildAlerts = not self:GetChecked() or nil
  end)
  local refresh = S.Button(panel, L["Refresh"], 80, 22, function()
    lastQuery = 0
    query()
    ns.SendGuildProgress()
  end)
  refresh:SetPoint("BOTTOMRIGHT", -14, 14)

  local scroll, content = S.Scroll(panel)
  scroll:SetPoint("TOPLEFT", 14, -y)
  scroll:SetPoint("BOTTOMRIGHT", -24, 46)
  content:SetWidth(PANEL_W - 14 - 24)
  panel.content = content
  panel.empty = S.Text(content, 12, "muted")
  panel.empty:SetWidth(content:GetWidth() - 12)

  panel:HookScript("OnShow", function()
    query()
    ns.RefreshGuild()
  end)
  ns.AddSideTab(f, "guild", "Interface\\Icons\\INV_Shirt_GuildTabard_01",
    L["Guild"], L["Your guild's leaderboard: the books of the guildmates who have the addon"], panel)
end

function ns.InitGuild()
  if not (C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix) then return end
  C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
  local f = CreateFrame("Frame")
  f:RegisterEvent("CHAT_MSG_ADDON")
  f:SetScript("OnEvent", function(_, _, prefix, msg, channel, sender)
    if prefix ~= PREFIX or channel ~= "GUILD" or type(msg) ~= "string" or not sender then return end
    onMessage(msg, sender)
  end)
  -- the guild roster isn't ready right at login
  C_Timer.After(12, function()
    ns.SendGuildProgress()
    query()
  end)
end
