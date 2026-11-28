import runpy
from pathlib import Path
root=Path(__file__).resolve().parents[1]
lua=runpy.run_path(str(root/'tools/check.py'))['lua']
lua.execute(r'''
completed={}; A.db.confirmed={}; A.log={}; A.offers={}; A.walkthroughs={}
C_QuestLog.IsQuestFlaggedCompleted=function(id) return completed[id] or false end
for _,id in ipairs({2418,709,704,1360,2342,2922,2926}) do
 local q=A.byID[id]; assert(q)
 A.walkthroughs[id]={dungeonObjective=false}
 A.log[id]={complete=false}; assert(A.RunReadiness(q),id.." site objective")
 assert(A.DataWarning(q,q):find("Outside",1,true))
 local status,instruction=A.DungeonInstruction(q)
 assert(status=="Ready for dungeon" and instruction:find("outside the instance",1,true))
 A.log[id].complete=true; assert(not A.RunReadiness(q),id.." remote hand-in")
 A.log[id]=nil; assert(not A.RunReadiness(q),id.." still needs pickup")
 completed[id]=true; assert(not A.RunReadiness(q),id.." already turned in")
 completed[id]=nil
end
local q={id=2500,name="Badlands Reagent Run",dungeons={"Uldaman"}}
A.walkthroughs[q.id]={dungeonObjective=false}; A.log[q.id]={complete=false}
assert(not A.RunReadiness(q),"Badlands-wide precursor remains preparation")
print("PASS: Uldaman site objectives ready only while accepted and unfinished; outside preparation retained")
''')
