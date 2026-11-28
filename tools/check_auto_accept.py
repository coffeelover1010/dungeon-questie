"""Exercise quest interactions offline; no live-client actions."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

root = Path(__file__).resolve().parents[1]
lua = LuaRuntime()
lua.execute('''
A={db={},log={},dungeonLogQuests={[10]=true,[11]=true,[12]=true}}
done={}; onQuest={}; offers={}; accepted={}; selected={}; shift=false
A.Completed=function(id) return done[id] or false end
CreateFrame=function() return {RegisterEvent=function() end,SetScript=function(self,_,fn) self.event=fn end} end
IsShiftKeyDown=function() return shift end
C_QuestLog={IsOnQuest=function(id) return onQuest[id] end}
C_GossipInfo={GetAvailableQuests=function() return offers end,
 SelectAvailableQuest=function(id) table.insert(selected,id) end}
GetQuestID=function() return current end
AcceptQuest=function() table.insert(accepted,current); onQuest[current]=true end
QuestGetAutoAccept=function() return auto end
GetNumAvailableQuests=function() return #offers end
GetAvailableQuestInfo=function(i) return false,1,false,false,offers[i].questID end
SelectAvailableQuest=function(i) table.insert(selected,i) end
''')
lua.execute((root / 'AutoAccept.lua').read_text(), 'DungeonGuideForever', lua.globals().A)
lua.execute('''
local function fire(event) A.autoAcceptFrame.event(nil,event) end
offers={{questID=99},{questID=10},{questID=11}}
fire('GOSSIP_SHOW'); assert(#selected==0)
A.db.autoAcceptDungeonQuests=true
fire('GOSSIP_SHOW'); assert(selected[1]==10)
current=99; fire('QUEST_DETAIL'); assert(#accepted==0)
current=10; shift=true; fire('QUEST_DETAIL'); assert(#accepted==0)
shift=false; fire('QUEST_DETAIL'); assert(accepted[1]==10)
fire('QUEST_DETAIL'); assert(#accepted==1) -- live log check before cached scan
fire('QUEST_FINISHED'); fire('GOSSIP_SHOW'); assert(selected[2]==11)
current=11; done[11]=true; fire('QUEST_DETAIL'); assert(#accepted==1)
done[11]=nil; A.log[11]={}; fire('QUEST_DETAIL'); assert(#accepted==1)
A.log[11]=nil; auto=true; fire('QUEST_DETAIL'); assert(#accepted==1)
auto=false; fire('QUEST_DETAIL'); assert(accepted[2]==11)
offers={{questID=99},{questID=12}}; fire('QUEST_FINISHED')
fire('QUEST_GREETING'); assert(selected[3]==2) -- greeting takes an index
current=12; A.db.autoAcceptDungeonQuests=false; fire('QUEST_DETAIL'); assert(#accepted==2)
A.db.autoAcceptDungeonQuests=true; shift=true; fire('GOSSIP_SHOW'); assert(#selected==3)
shift=false; C_GossipInfo=nil; fire('GOSSIP_SHOW')
''')
print('PASS: auto-accept opt-in, ID matching, prerequisites, gossip/greeting, Shift, completed/current quests and server auto-accept.')
