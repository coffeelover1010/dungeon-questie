"""Nearest pickup selection contracts; no live-client claims."""
from pathlib import Path
import runpy
root=Path(__file__).resolve().parents[1]
lua=runpy.run_path(str(root/'tools/check.py'))['lua']
for name in ('WalkthroughData.lua','Walkthrough.lua','Locations.lua','Navigation.lua','NearestQuest.lua'):
    lua.execute((root/name).read_text(encoding='utf-8'), 'DungeonGuideForever', lua.globals().A)
lua.execute(r'''
level=30; A.log={}; completed={}; A.offers={}; A.logAvailable=true
A.db.confirmed={}; faction="Alliance"; class="MAGE"
C_QuestLog.IsQuestFlaggedCompleted=function(id) return completed[id] or false end
A.ProviderGate=function() end; A.providerError=nil
A.LoadLocations=function() end
A.ChecklistVisible=function() return true end
A.Navigation.Position=function() return {map=1,x=0,y=0} end
A.EntityLocations=function() return {} end
C_Map.GetWorldPosFromMapPos=function(map,p)
 return map==3 and 2 or 1,{x=p.x*1000,y=p.y*1000}
end
local function quest(id,x,map)
 return {id=id,name="Test "..id,level=30,minLevel=20,dungeons={"Test dungeon"},pin={map=map or 1,x=x,y=0,kind="pickup",title="Giver",zone="Test"}}
end
local far=quest(900001,50); local near=quest(900002,10,2)
A.quests={far,near}; A.byID={}
for id in pairs(A.walkthroughs) do A.walkthroughs[id]=nil end
for _,q in ipairs(A.quests) do A.byID[q.id]=q; A.walkthroughs[q.id]=q end
A.RebuildSuccessors()
assert(A.NearestQuest.Find()[1].quest==near) -- cross-zone comparable world positions
near.level=36; assert(A.NearestQuest.Find()[1].quest==near)
near.level=1; assert(A.NearestQuest.Find()[1].quest==near)
near.level=30; near.minLevel=31; assert(A.NearestQuest.Find()[1].quest==far)
near.minLevel=20; near.faction="Horde"; assert(A.NearestQuest.Find()[1].quest==far)
near.faction=nil; completed[near.id]=true; assert(A.NearestQuest.Find()[1].quest==far)
completed[near.id]=nil; A.log[near.id]={}; assert(A.NearestQuest.Find()[1].quest==near)
A.log={}; near.unverifiedChain=true; assert(A.NearestQuest.Find()[1].quest==far)
near.unverifiedChain=nil; near.pin.map=3; assert(A.NearestQuest.Find()[1].quest==far)
near.pin.map=2
local prep=quest(900003,5); prep.level=10
A.walkthroughs[prep.id]=prep; near.all={prep.id}; A.RebuildSuccessors()
local result=A.NearestQuest.Find()[1]; assert(result.quest==near and result.step==prep)
A.log[prep.id]={complete=false}; assert(A.NearestQuest.Find()[1].step==prep)
A.log={}; prep.pickupInside=true; assert(A.NearestQuest.Find()[1].quest==far)
prep.pickupInside=nil; prep.pin.kind="drop"; assert(A.NearestQuest.Find()[1].quest==far)
prep.pin.kind="pickup"
A.EntityLocations=function() return {{map=1,x=1,y=0,kind="pickup",title="Closer spawn",zone="Test"}} end
far.pin.entity="Npc"; far.pin.entityID=123
assert(A.NearestQuest.Find()[1].quest==far)
local selected,navigated,page
A.Scan=function() end
A.SelectQuest=function(q) selected=q end
A.ShowCompactQuestPage=function(show) page=show end
A.Navigation.Go=function(d) navigated=d; return true end
A.collection={running=true}
A.window.nearestQuest.OnClick()
assert(not selected and not navigated and A.collection.running)
assert(A.nearestQuestWindow:IsShown() and #A.NearestQuest.entries==2)
A.nearestQuestWindow.rows[1].OnClick()
assert(selected==far and page and not navigated and not A.nearestQuestWindow:IsShown())
A.log[far.id]={complete=false}; A.NearestQuest.Open()
assert(A.nearestQuestWindow.rows[1].subtitle:GetText():find("Picked up"))
assert(A.NearestQuest.entries[1].quest==far)
A.NearestQuest.entries=nil -- Reload loses the in-memory list, not the accepted quest.
A.NearestQuest.Open()
assert(A.NearestQuest.entries[1].quest==far)
assert(A.nearestQuestWindow.rows[1].subtitle:GetText():find("Picked up"))
far.objectivePin={map=3,x=99,y=99,kind="objective"}
A.log[far.id].complete=true
A.NearestQuest.Open(true)
assert(A.NearestQuest.entries[1].quest==far and A.NearestQuest.entries[1].destination.map==1)
completed[far.id]=true
A.NearestQuest.Open(true)
for _,e in ipairs(A.NearestQuest.entries) do assert(e.step.id~=far.id) end
completed[far.id]=nil
A.log={}
-- Shared prerequisites occupy one slot, and the list stops at eight.
local shared=quest(900004,90); shared.all={prep.id}
A.quests[#A.quests+1]=shared; A.walkthroughs[shared.id]=shared; A.byID[shared.id]=shared
for i=1,10 do
 local q=quest(900100+i,10+i); A.quests[#A.quests+1]=q; A.walkthroughs[q.id]=q; A.byID[q.id]=q
end
A.RebuildSuccessors()
local entries=A.NearestQuest.Find(); assert(#entries==8)
local seen={}
for i,e in ipairs(entries) do
 assert(not seen[e.step.id]); seen[e.step.id]=true
 if i>1 then assert(entries[i-1].distance<=e.distance) end
end
A.NearestQuest.Open(true); assert(#A.NearestQuest.entries==8)

-- Hide only dungeons whose known upper suggested level has been exceeded.
local oldActivities,oldRecruit,oldLFG=A.GroupActivities,A.recruit,C_LFGList
local calls=0
C_LFGList={}
A.GroupActivities=function(name) calls=calls+1; return {name} end
A.recruit={SuggestedRange=function(_,ids)
 if ids[1]=="Test dungeon" then return 20,30 end
 if ids[1]=="Higher dungeon" then return 40,50 end
end}
assert(#A.NearestQuest.Find()==8 and calls==1) -- inclusive upper bound, cached per search
level=31; assert(#A.NearestQuest.Find()==0)
near.dungeons={"Test dungeon","Higher dungeon"}
local compatible=A.NearestQuest.Find(); assert(#compatible==1 and compatible[1].destination.dungeon=="Higher dungeon")
near.dungeons={"Unknown dungeon"}; assert(#A.NearestQuest.Find()==1)
A.recruit.SuggestedRange=function() error("unavailable") end
assert(#A.NearestQuest.Find()==8)
A.GroupActivities,A.recruit,C_LFGList=oldActivities,oldRecruit,oldLFG
near.dungeons={"Test dungeon"}; level=30

C_Map.GetWorldPosFromMapPos=nil
assert(A.NearestQuest.Find()[1].localOnly)
A.Navigation.Position=function() return nil end
local result,reason=A.NearestQuest.Find(); assert(not result and reason:find("location"))
''')
print('Nearest quest selection checks passed')

lua.execute(r'''
A.Navigation.Position=function() return {map=1,x=0,y=0} end
C_Map.GetWorldPosFromMapPos=function(map,p) return map==3 and 2 or 1,{x=p.x,y=p.y} end
A.log={}; completed={}; A.offers={}; A.byID={}; A.quests={}
for id in pairs(A.walkthroughs) do A.walkthroughs[id]=nil end
local function ready(id,x)
 local q={id=id,name="Hand-in "..id,level=10,minLevel=1,dungeons={"Test dungeon"},pin={map=1,x=99-x,y=0,kind="pickup"},turninPin={map=1,x=x,y=0,kind="hand-in",zone="Test",title="Receiver"}}
 A.quests[#A.quests+1]=q; A.byID[id]=q; A.walkthroughs[id]=q; A.log[id]={complete=true}
 return q
end
local far=ready(990001,40); local near=ready(990002,5)
level=60
A.recruit={SuggestedRange=function() return 1,20 end}; A.GroupActivities=function() return {1} end
A.RebuildSuccessors()
local entries=A.NearestQuest.Find("turnin")
assert(#entries==2 and entries[1].step==near and entries[2].step==far)
A.log[near.id].complete=false; assert(#A.NearestQuest.Find("turnin")==1)
A.log[near.id].complete=true; near.turninPin.map=3; assert(#A.NearestQuest.Find("turnin")==1)
near.turninPin=nil; assert(#A.NearestQuest.Find("turnin")==1)
near.turninPin={map=1,x=5,y=0,kind="hand-in",zone="Test",title="Receiver"}
local root={id=990003,name="Later quest",all={near.id},dungeons={"Test dungeon"}}
A.byID[root.id]=root; A.walkthroughs[root.id]=root; A.quests={far,root}; A.RebuildSuccessors()
entries=A.NearestQuest.Find("turnin"); assert(#entries==2 and entries[1].step==near and entries[1].quest==root)
A.nearestQuestWindow.handins.OnClick()
assert(A.nearestQuestWindow.title:GetText()=="Closest hand-ins")
assert(A.nearestQuestWindow.rows[1].subtitle:GetText():find("Ready to hand in"))
completed[near.id]=true; A.log[near.id]=nil; A.NearestQuest.Refresh()
assert(#A.NearestQuest.entries==1 and A.NearestQuest.entries[1].step==far)
A.nearestQuestWindow.pickups.OnClick(); assert(A.NearestQuest.mode=="pickup")
''')
print('Nearest hand-in checks passed')
