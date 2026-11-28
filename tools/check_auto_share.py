from pathlib import Path
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
lua.execute('''
A={db={},dungeonLogQuests={[10]=true,[11]=true,[12]=true}}
units={party1="a"}; indices={[10]=2,[11]=3,[12]=4}; pushed={}; known={}
CreateFrame=function() return {RegisterEvent=function() end,SetScript=function(self,k,v) self[k]=v end} end
IsInGroup=function() return grouped end
IsInRaid=function() return raid end
UnitGUID=function(u) return units[u] end
IsShiftKeyDown=function() return shift end
InCombatLockdown=function() return combat end
C_QuestLog={GetLogIndexForQuestID=function(id) return indices[id] end,
IsPushableQuest=function(id) return id~=12 end,IsUnitOnQuest=function(u,id) return known[id] end}
QuestLogPushQuest=function(i) pushed[#pushed+1]=i end
grouped=true
''')
lua.execute((Path(__file__).resolve().parents[1]/'AutoShare.lua').read_text(),'DungeonGuideForever',lua.globals().A)
lua.execute('''
local function event(e,a,b) A.autoShareFrame.OnEvent(nil,e,a,b) end
local function tick() A.autoShareFrame.OnUpdate(nil,5) end
event('GROUP_ROSTER_UPDATE'); tick(); assert(#pushed==0)
A.SetAutoShareDungeonQuests(true)
shift=true; tick(); assert(#pushed==0)
shift=false; combat=true; tick(); assert(#pushed==0)
combat=false; tick(); assert(pushed[1]==2)
indices[11]=9; tick(); assert(pushed[2]==9) -- resolve current index at send time
tick(); assert(#pushed==2) -- unshareable
for i=1,4 do event('GROUP_ROSTER_UPDATE'); tick() end
assert(#pushed==2)
event('QUEST_ACCEPTED',2,10); tick(); assert(#pushed==2)
event('QUEST_ACCEPTED',99); tick(); assert(#pushed==2)
units.party2='b'; known[11]=true; event('GROUP_ROSTER_UPDATE'); tick(); tick(); tick()
assert(#pushed==3 and pushed[3]==2)
units.party3='c'; event('GROUP_ROSTER_UPDATE'); indices[10]=nil; tick(); tick(); tick(); assert(#pushed==3)
indices[10]=2; event('QUEST_ACCEPTED',10); tick(); assert(#pushed==4)
units.party4='d'; event('GROUP_ROSTER_UPDATE'); A.SetAutoShareDungeonQuests(false); tick(); assert(#pushed==4)
A.SetAutoShareDungeonQuests(true); grouped=false; tick(); assert(#pushed==4)
grouped=true; raid=true; event('GROUP_ROSTER_UPDATE'); tick(); assert(#pushed==4)
raid=false; C_QuestLog=nil; A.SetAutoShareDungeonQuests(true); event('QUEST_ACCEPTED',10); tick()
''')
print('PASS: auto-share opt-in, party joins, acceptance signatures, deduplication, current index, removed/unshareable/known quests, Shift/combat, disabling, solo/raid and missing APIs')
