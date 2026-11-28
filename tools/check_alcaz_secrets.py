"""Verify secret-route progression with installed QuestieDB, offline."""
from pathlib import Path
import runpy

root = Path(__file__).resolve().parents[1]
lua = runpy.run_path(str(root / 'tools/check_provider.py'))['lua']
lua.execute(r'''
completed={}; log={}; A.log={}; A.db.confirmed={}; A.offers={}
faction="Alliance"; level=60
A.LoadQuestData()
local q=assert(A.byID[96377])
local step,phase=A.WalkStep(q)
assert(step.id==96335, "Start with Mason, not Renzik or Shaw")
assert(step.pickupInside and step.pickup:find("before killing",1,true))
completed[96335]=true
step,phase=A.WalkStep(q)
assert(step.id==96337, "After freeing Mason, collect the treasure quest")
assert(step.pickupInside)
A.log[96337]={complete=false}
step,phase=A.WalkStep(q)
assert(step.id==96337 and phase=="active")
assert(step.turnin:find("43.4, 67.8",1,true))
A.log={}; completed[96337]=true
step,phase=A.WalkStep(q)
assert(step.id==96377 and phase=="pickup")
assert(step.pickup:find("Document Box",1,true))
assert(q.minLevel==48 and q.level==53)
completed={}; A.log[96377]={complete=false}
step,phase=A.WalkStep(q)
assert(step.id==96377 and phase=="packed", "Accepted quest overrides missing history")
print("PASS: Alcaz secret starts inside, advances through Moonbrook, and preserves accepted quests and levels")
completed={}; A.log={[95194]={complete=false}}; A.offers={}
local somber=assert(A.byID[95263])
step,phase=A.WalkStep(somber)
assert(step.id==95194 and phase=="active")
assert(A.QuestGiverMacro(step,phase)=="/targetexact Sully McCleary")
assert(A.QuestGiverMacro(step,"packed")=="/targetexact Sully McCleary")
assert(not A.QuestGiverMacro({id=999991,pickup="Wrong giver",pickupNPCs={"Wrong giver"}},"active"))
local oldObjectives=C_QuestLog.GetQuestObjectives
C_QuestLog.GetQuestObjectives=function() return {{text="0/1 Find Shaw's Agent in Theramore",finished=false}} end
local destination=assert(A.MapLocation(somber))
assert(destination.pin.map==1445 and destination.pin.x==66.2 and destination.pin.y==45.1)
assert(A.RouteInstruction(somber):find("inside Theramore's inn",1,true))
A.log[95194].complete=true
destination=assert(A.MapLocation(somber))
assert(destination.pin.kind=="hand-in" and destination.pin.x==66.2)
C_QuestLog.GetQuestObjectives=oldObjectives
print("PASS: Somber News routes its active Theramore prerequisite and completed hand-in to Sully at the inn")
completed={[95194]=true}; A.log={[95196]={complete=false}}
C_QuestLog.GetQuestObjectives=function() return {{text="0/1 Speak with Sully",finished=false}} end
step,phase=A.WalkStep(somber)
assert(step.id==95196 and phase=="active")
assert(A.QuestGiverMacro(step,phase)=="/targetexact Sully McCleary")
destination=assert(A.MapLocation(somber))
assert(destination.pin.map==1445 and destination.pin.x==63.5 and destination.pin.y==42.3)
assert(A.RouteInstruction(somber):find("behind the graveyard",1,true))
A.log[95196].complete=true
destination=assert(A.MapLocation(somber))
assert(destination.pin.kind=="hand-in" and destination.pin.x==63.5)
C_QuestLog.GetQuestObjectives=oldObjectives
print("PASS: Watch Yer Back targets Sully and routes to the graveyard meeting, not the inn")
completed={[95194]=true,[95196]=true}; A.log={[95198]={complete=false}}
step,phase=A.WalkStep(somber)
assert(step.id==95198 and phase=="active")
assert(A.QuestGiverMacro(step,phase)=="/targetexact Theramore Guard")
destination=assert(A.MapLocation(somber))
assert(destination.pin.x==66.3 and destination.pin.y==49.4)
log={{questID=95198,title="The Return of the King?",complete=false}}
A.SelectQuest(somber)
assert(A.window.detailText:GetText():find("Speak to the guard beside Archmage Tervosh",1,true))
A.log[95198]={complete=true}
destination=assert(A.MapLocation(somber))
assert(destination.pin.kind=="hand-in" and destination.pin.x==63.5)
print("PASS: disguised tower objective, visible mechanic instructions and return to Sully")
log={}; completed={}; A.log={}; A.offers={}
for _,side in ipairs({"Alliance","Horde"}) do
 faction=side; A.LoadQuestData()
 for _,q in ipairs(A.quests) do
  if A.InDungeon(q,"Alcaz Prison") and (not q.faction or q.faction==side) then
   A.log={[q.id]={complete=false}}
   local target=assert(A.MapLocation(q),"Missing active destination: "..q.id)
   assert(target.pin.map and target.pin.title)
   assert(A.RouteInstruction(q)~="")
   A.log[q.id].complete=true
   assert(A.MapLocation(q),"Missing hand-in destination: "..q.id)
  end
 end
end
for _,id in ipairs({95194,95196,95198,95264,95283,95284,95285}) do
 local q=assert(A.walkthroughs[id],"Missing chain step: "..id)
 faction=q.faction or "Alliance"; A.log={[id]={complete=false}}
 assert(A.MapLocation(q),"Missing prerequisite destination: "..id)
 assert(A.QuestGiverMacro(q,"packed"),"Missing prerequisite target: "..id)
end
print("PASS: all Alcaz catalogue quests have active and hand-in routes; seven outside chain steps have routes and NPC targets")
''')
