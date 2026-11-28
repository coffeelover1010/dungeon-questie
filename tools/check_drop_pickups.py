import runpy
from pathlib import Path
root=Path(__file__).resolve().parents[1]
lua=runpy.run_path(str(root/'tools/check.py'))['lua']
for name in ('WalkthroughData.lua','Walkthrough.lua'):
 lua.execute((root/name).read_text(),'DungeonGuideForever',lua.globals().A)
lua.execute(r'''
completed={}; A.db.confirmed={}; A.log={}; A.offers={}; A.logAvailable=true
level=60; race="Human"; class="WARRIOR"
C_QuestLog.IsQuestFlaggedCompleted=function(id) return completed[id] or false end
for _,id in ipairs({2198,7761,6522,6922,5089}) do
 local q=A.byID[id]; faction=q.faction or "Alliance"
 if faction=="Horde" then race="Orc" else race="Human" end
 local n,phase=A.WalkStep(q)
 assert(n.id==id and (phase=="pickup" or phase=="inside"),id.." pickup resolver: "..phase)
 assert(A.RunReadiness(q),id.." pickup readiness")
 local status,text=A.DungeonInstruction(q)
 assert(status=="Ready for dungeon" and text:find("Right-click",1,true),id.." concise guidance")
 local warning=A.DataWarning(q,n,phase)
 assert((warning~=nil)==(id==2198 or id==7761),id.." outside classification")
 A.log[id]={complete=false}
 if id~=7761 then assert(not A.RunReadiness(q),id.." remote recipient") end
 assert(not A.DataWarning(q,q,"active"),id.." no stale pickup warning")
 A.log[id].complete=true
 if id~=7761 then assert(not A.RunReadiness(q),id.." remote hand-in") end
 A.log={};completed[id]=true;assert(not A.RunReadiness(q));completed={}
end
faction="Alliance";race="Human";level=1
assert(not A.RunReadiness(A.byID[2198]),"level gate")
level=60;faction="Horde";race="Orc"
assert(not A.RunReadiness(A.byID[2198]),"faction gate")
print("PASS: five item pickups ready, outside warnings scoped to pickup, remote hand-ins and eligibility preserved")
''')
