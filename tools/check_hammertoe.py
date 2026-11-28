from pathlib import Path
import runpy
root=Path(__file__).resolve().parents[1]
lua=runpy.run_path(str(root/'tools/check.py'))['lua']
for name in ('WalkthroughData.lua','Walkthrough.lua'):
 lua.execute((root/name).read_text(),'DungeonGuideForever',lua.globals().A)
lua.execute(r'''
completed={}; A.db.confirmed={}; A.log={}; A.offers={}; A.logAvailable=true
level=60; faction="Alliance"; race="Human"; class="WARRIOR"
C_QuestLog.IsQuestFlaggedCompleted=function(id) return completed[id] or false end
local root=A.byID[1139]
for _,id in ipairs({721,722}) do
 A.log={[id]={complete=false}}
 local n=A.WalkStep(root); assert(n.id==id)
 assert(A.RunReadiness(root)); assert(A.DataWarning(root,n):find("Outside",1,true))
 assert(A.DungeonInstruction(root)=="Ready for dungeon")
 A.log[id].complete=true; assert(A.RunReadiness(root))
end
A.log={[723]={complete=false}}; assert(not A.RunReadiness(root),"Ryedol return remains preparation")
A.log={[762]={complete=false}}; assert(not A.RunReadiness(root),"Angor mission remains preparation")
print("PASS: Hammertoe site stages and hand-ins ready; later remote stages blocked")
''')
