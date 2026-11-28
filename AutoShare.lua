-- ForeverDebugLog event tracing (names only; throttled).
local _fdAddon = ...
local _, A = ...
-- Push by the current log index, as Blizzard's QuestMapQuestOptions_ShareQuest does.
local queue, queued, members, offered = {}, {}, {}, {}
local elapsed = 0
local frame = CreateFrame("Frame")
A.autoShareFrame = frame
local function enabled()
 return A.db and A.db.autoShareDungeonQuests == true
end
local function party()
 return IsInGroup and IsInGroup() and not (IsInRaid and IsInRaid())
end
local function add(id)
 if enabled() and party() and (A.dungeonLogQuests or {})[id] and not queued[id] then
  queue[#queue+1] = id; queued[id] = true
 end
end
local function scan()
 for id in pairs(A.dungeonLogQuests or {}) do
  if C_QuestLog and C_QuestLog.GetLogIndexForQuestID and C_QuestLog.GetLogIndexForQuestID(id) then add(id) end
 end
 table.sort(queue)
end
local function roster()
 local current, added = {}, false
 if party() and UnitGUID then
  for i=1,4 do
   local guid=UnitGUID("party"..i)
   if guid then current[guid]=true; if not members[guid] then added=true end end
  end
 end
 for guid in pairs(offered) do if not current[guid] then offered[guid]=nil end end
 members=current
 if not party() then queue,queued={},{} end
 if added then scan() end
end
function A.SetAutoShareDungeonQuests(value)
 A.db.autoShareDungeonQuests = value == true
 queue,queued={},{}
 roster()
 if enabled() then scan() end
end
for _,event in ipairs({"PLAYER_ENTERING_WORLD","GROUP_ROSTER_UPDATE","QUEST_ACCEPTED"}) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent",function(_, event, first, second)
    if _G.ForeverDebugLog then _G.ForeverDebugLog.Event(_fdAddon, "AutoShare.lua", event) end

 if event=="QUEST_ACCEPTED" then add(second or first) else roster() end
end)
frame:SetScript("OnUpdate",function(_,delta)
 if #queue==0 then return end
 if not enabled() or not party() then queue,queued={},{}; return end
 elapsed=elapsed+delta
 if elapsed<5 or (IsShiftKeyDown and IsShiftKeyDown()) or (InCombatLockdown and InCombatLockdown()) then return end
 elapsed=0
 local id=table.remove(queue,1); queued[id]=nil
 if not (C_QuestLog and C_QuestLog.GetLogIndexForQuestID and C_QuestLog.IsPushableQuest and QuestLogPushQuest) then return end
 local index=C_QuestLog.GetLogIndexForQuestID(id)
 if not index or index<=0 or not C_QuestLog.IsPushableQuest(id) then return end
 local targets={}
 for i=1,4 do
  local unit="party"..i
  local guid=UnitGUID and UnitGUID(unit)
  if guid and not (offered[guid] and offered[guid][id])
   and not (C_QuestLog.IsUnitOnQuest and C_QuestLog.IsUnitOnQuest(unit,id)) then targets[#targets+1]=guid end
 end
 if #targets==0 then return end
 -- One attempt per quest/member this session, including declines and failures.
 for _,guid in ipairs(targets) do offered[guid]=offered[guid] or {}; offered[guid][id]=true end
 QuestLogPushQuest(index)
end)
