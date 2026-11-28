from pathlib import Path
import runpy
root=Path(__file__).resolve().parents[1]
lua=runpy.run_path(str(root/'tools/check.py'))['lua']
for name in ('WalkthroughData.lua','Walkthrough.lua'):
 lua.execute((root/name).read_text(),'DungeonGuideForever',lua.globals().A)
lua.execute(r'''
C_QuestLog.IsQuestFlaggedCompleted=function(id) return completed[id] or false end
for _,pair in ipairs({{1200,1198},{2240,2398},{3525,3523},{7046,7044},{4322,4282},{5125,5122}}) do
 local q=A.byID[pair[1]]; local id=pair[2]
 completed={}; A.db.confirmed={}; A.log={}; A.offers={}; A.logAvailable=true
 faction=q.faction or "Alliance"; race="Human"; class="WARRIOR"; level=60
 A.log[id]={complete=false}
 local current,phase=A.WalkStep(q)
 assert(current.id==id,q.name.." resolver selected "..current.id)
 assert(A.RunReadiness(q),q.name.." active inside prerequisite")
 assert(A.DungeonInstruction(q)=="Ready for dungeon",q.name.." card wording")
 local supplies=A.MissingPreparationItems
 A.MissingPreparationItems=function(step) if step.id==id then return "Missing supplies" end end
 assert(not A.RunReadiness(q),q.name.." prerequisite supplies")
 A.MissingPreparationItems=supplies
 A.log[id].complete=true
 assert(A.RunReadiness(q),q.name.." inside hand-in")
 assert(A.DungeonInstruction(q)=="Ready for dungeon",q.name.." hand-in card wording")
 completed[q.id]=true; assert(not A.RunReadiness(q),q.name.." already complete")
 print("PASS: "..q.name.." via "..(A.walkthroughs[id].name or id))
end
-- A city hand-in must still block the next dungeon quest.
completed={}; A.db.confirmed={}; A.log={[2926]={complete=true}}; A.offers={}; faction="Alliance"
assert(not A.RunReadiness(A.byID[2962]))
print("PASS: remote hand-ins remain preparation")
''')
