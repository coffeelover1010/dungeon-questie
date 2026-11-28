-- ForeverDebugLog event tracing (names only; throttled).
local _fdAddon = ...
local _, A = ...
-- Match the same dungeon/prerequisite IDs highlighted in the quest log.
local function enabled()
 return A.db and A.db.autoAcceptDungeonQuests == true
  and not (IsShiftKeyDown and IsShiftKeyDown())
end
local function needed(id)
 if type(id) ~= "number" or not (A.dungeonLogQuests or {})[id] then return false end
 if A.log[id] or A.Completed(id) == true then return false end
 if C_QuestLog and C_QuestLog.IsOnQuest and C_QuestLog.IsOnQuest(id) then return false end
 return true
end
local attempted = {}
local frame = CreateFrame("Frame")
A.autoAcceptFrame = frame
for _, event in ipairs({"GOSSIP_SHOW", "GOSSIP_CLOSED", "QUEST_GREETING", "QUEST_DETAIL", "QUEST_FINISHED"}) do
 frame:RegisterEvent(event)
end
frame:SetScript("OnEvent", function(_, event)
    if _G.ForeverDebugLog then _G.ForeverDebugLog.Event(_fdAddon, "AutoAccept.lua", event) end

 if event == "GOSSIP_CLOSED" or event == "QUEST_FINISHED" then attempted = {}; return end
 if not enabled() then return end
 if event == "GOSSIP_SHOW" then
  if not (C_GossipInfo and C_GossipInfo.GetAvailableQuests and C_GossipInfo.SelectAvailableQuest) then return end
  for _, offer in ipairs(C_GossipInfo.GetAvailableQuests() or {}) do
   if needed(offer.questID) and not attempted[offer.questID] then
    attempted[offer.questID] = true
    C_GossipInfo.SelectAvailableQuest(offer.questID)
    return
   end
  end
 elseif event == "QUEST_GREETING" then
  if not (GetNumAvailableQuests and GetAvailableQuestInfo and SelectAvailableQuest) then return end
  for index = 1, GetNumAvailableQuests() do
   local _, _, _, _, id = GetAvailableQuestInfo(index)
   if needed(id) and not attempted[id] then
    attempted[id] = true
    SelectAvailableQuest(index)
    return
   end
  end
 elseif event == "QUEST_DETAIL" then
  local id = GetQuestID and GetQuestID()
  if needed(id) and AcceptQuest and not (QuestGetAutoAccept and QuestGetAutoAccept()) then
   AcceptQuest()
  end
 end
end)
