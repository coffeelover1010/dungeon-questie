from pathlib import Path
import runpy
root=Path(__file__).resolve().parents[1]
lua=runpy.run_path(str(root/'tools/check.py'))['lua']
for name in ('WalkthroughData.lua','Walkthrough.lua'):
 lua.execute((root/name).read_text(),'DungeonGuideForever',lua.globals().A)
lua.execute(r'''
completed={}; A.db.confirmed={}; A.log={}; A.offers={}; A.logAvailable=true
level=60; faction="Alliance"; class="WARRIOR"
C_QuestLog.IsQuestFlaggedCompleted=function(id) return completed[id] or false end
local q=A.byID[2240]
assert(not A.RunReadiness(q),"unaccepted prerequisite still needed")
A.log[2398]={complete=false}
assert(A.RunReadiness(q),"Baelog objective is inside")
assert(A.DungeonInstruction(q)=="Ready for dungeon")
A.log[2398].complete=true
assert(A.RunReadiness(q),"Baelog hand-in is inside")
assert(A.DungeonInstruction(q)=="Ready for dungeon")
A.log={}; completed[2398]=true
assert(A.RunReadiness(q),"follow-up picked up inside")
print("PASS: Lost Dwarves active and hand-in phases keep Hidden Chamber chain ready")
''')
