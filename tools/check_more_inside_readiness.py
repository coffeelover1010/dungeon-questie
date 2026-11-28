from pathlib import Path
import runpy
root=Path(__file__).resolve().parents[1]
lua=runpy.run_path(str(root/'tools/check.py'))['lua']
for name in ('WalkthroughData.lua','Walkthrough.lua'):
 lua.execute((root/name).read_text(),'DungeonGuideForever',lua.globals().A)
lua.execute(r'''
C_QuestLog.IsQuestFlaggedCompleted=function(id) return completed[id] or false end
completed={}; A.db.confirmed={}; A.log={}; A.offers={}; level=60; A.logAvailable=true
for _,id in ipairs({5722,4241,4264,3981,3982,3802,7046,5125}) do
 local q=A.byID[id] or A.walkthroughs[id]; assert(q)
 A.log={[id]={complete=false}}
 assert(A.RunReadiness(q),id.." accepted inside objective")
 A.log[id].complete=true
 assert(A.RunReadiness(q),id.." inside hand-in")
 assert(A.DungeonInstruction(q)=="Ready for dungeon",id.." direct card hand-in")
 completed[id]=true; assert(not A.RunReadiness(q)); completed[id]=nil
end
for _,id in ipairs({4262,3906}) do
 local q=A.byID[id]; A.log={[id]={complete=false}}
 assert(A.RunReadiness(q)); assert(A.DataWarning(q,q):find("Outside",1,true))
 A.log[id].complete=true; assert(not A.RunReadiness(q))
end
for _,id in ipairs({4242,5724,4001}) do
 local q=A.byID[id] or A.walkthroughs[id]; A.log={[id]={complete=true}}
 assert(not A.RunReadiness(q),id.." remote hand-in")
 assert(A.DungeonInstruction(q)=="Objectives finished")
end
print("PASS: eight inside hand-ins, two entrance objectives, direct-card wording and remote-return guards")
''')
