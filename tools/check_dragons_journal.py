"""Check journal routing against the installed provider; no live-client claims."""
from pathlib import Path
import runpy

root = Path(__file__).resolve().parents[1]
lua = runpy.run_path(str(root / 'tools/check_provider.py'))['lua']
lua.execute(r'''
completed={}; log={}; A.log={}; A.db.confirmed={}; A.offers={}
faction="Alliance"; level=60
A.LoadQuestData()
local q=assert(A.byID[96772])
A.db.dungeon="Alcaz Prison"
A.log[96772]={complete=false}
local target=assert(A.MapLocation(q),"Accepted journal must have a destination")
assert(target.pin.map==1445 and target.pin.kind=="entrance")
assert(target.pin.x==74.6 and target.pin.y==14.6)
local directions=A.RouteInstruction(q)
assert(directions:find("Blazeroar",1,true) and directions:find("not the journal",1,true))
local entrance=assert(A.DungeonEntrance("Alcaz Prison"))
assert(entrance.map==1445 and entrance.kind=="entrance")
A.log[96772]={complete=true}
local _,phase=A.WalkStep(q)
assert(phase=="ready")
assert(not A.RouteInstruction(q):find("defeat Blazeroar",1,true))
local turnin=A.MapLocation(q)
assert(not turnin or turnin.pin~=q.objectivePin)
print("PASS: Dragon's Journal active approach, directions and completed hand-in phase")
''')
