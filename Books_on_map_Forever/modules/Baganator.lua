-- Books on map (Forever): Baganator. A small book in a corner of the library books in the bags
-- (and the bank, the other characters' bags...): bright when it still has to be handed in to the
-- library, greyed out when that book was already handed in (a spare copy: give it away).
-- Baganator lists it in its icon corner settings ("Books on map: library book").
local _, ns = ...
local L = ns.L

local ID = "books_on_map_forever"
local isQuestDone = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted

local function onInit(button)
  local f = CreateFrame("Frame", nil, button)
  f:SetSize(15, 15)
  f.glow = f:CreateTexture(nil, "ARTWORK", nil, 1)
  f.glow:SetTexture(ns.Skin.MEDIA .. "Glow")
  f.glow:SetBlendMode("ADD")
  f.glow:SetPoint("CENTER")
  f.glow:SetSize(26, 26)
  f.glow:SetVertexColor(ns.Skin.C.glow[1], ns.Skin.C.glow[2], ns.Skin.C.glow[3], 0.55)
  f.icon = f:CreateTexture(nil, "OVERLAY")
  f.icon:SetAllPoints()
  f.icon:SetTexture(ns.ADDON_ICON)
  f.padding = 0
  return f
end

local function onUpdate(f, details)
  local b = details and details.itemID and ns.bookByItem and ns.bookByItem[details.itemID]
  if not b then return false end
  local handedIn = b.quest and isQuestDone and isQuestDone(b.quest)
  f.icon:SetDesaturated(handedIn and true or false)
  f.icon:SetAlpha(handedIn and 0.55 or 1)
  f.glow:SetShown(not handedIn)
  return true
end

local registered
local function register()
  if registered or not (Baganator and Baganator.API and Baganator.API.RegisterCornerWidget) then return end
  registered = true
  Baganator.API.RegisterCornerWidget(L["Books on map: library book"], ID, onUpdate, onInit,
    { corner = "top_left", priority = 1 })
end

-- a book handed in: its copies turn grey
local function refresh()
  if registered and Baganator.API.RequestItemButtonsRefresh then pcall(Baganator.API.RequestItemButtonsRefresh) end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(self, event, name)
  if event == "QUEST_TURNED_IN" then
    C_Timer.After(0.5, refresh)
  elseif event == "PLAYER_LOGIN" or name == "Baganator" then
    pcall(register)
    if registered then
      self:UnregisterEvent("PLAYER_LOGIN")
      self:UnregisterEvent("ADDON_LOADED")
      self:RegisterEvent("QUEST_TURNED_IN")
      C_Timer.After(1, refresh) -- (the book list is ready after the login)
    end
  end
end)
