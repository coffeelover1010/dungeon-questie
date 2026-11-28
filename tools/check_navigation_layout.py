from pathlib import Path
import runpy
root=Path(__file__).resolve().parents[1]
lua=runpy.run_path(str(root/'tools/check.py'))['lua']
for name in ('Navigation.lua','NavigationLayout.lua'):
    lua.execute((root/name).read_text(), 'DungeonGuideForever',lua.globals().A)
lua.execute(r'''
local f=A.window
f.GetChildren=function() return f.listScroll,f.detailScroll end
f.GetRegions=function() return f.headerTitle end
local width,height=f:GetWidth(),f:GetHeight()
A.Navigation.current={target={pin={map=1,x=50,y=50}},questID=1,kind="pickup"}
C_Map.GetMapArtLayers=function() return {{layerWidth=1000,layerHeight=800,tileWidth=500,tileHeight=400}} end
C_Map.GetMapArtLayerTextures=function() return {1,2,3,4} end
A.SetNavigationCompact(true)
assert(f.navigationCompact and f:GetWidth()==420 and f:GetHeight()==280)
assert(not f.listScroll:IsShown() and f.navigationControls:IsShown())
assert(f.destinationMarker:IsShown())
A.SetNavigationCompact(false)
assert(not f.navigationCompact and f:GetWidth()==width and f:GetHeight()==height)
assert(not f.navigationControls:IsShown())
A.DestinationBackground(f,nil)
assert(not f.destinationMarker:IsShown())
for _,t in pairs(f.destinationTiles) do assert(not t:IsShown()) end
print("PASS: actual journal compacts/restores; map tiles and marker clear for unmapped destinations")
''')

lua.execute(r'''
local original=A.UpdateTargetAction
local updates=0
local tracked
A.UpdateTargetAction=function(view) updates=updates+1; tracked=view end
A.Navigation.current={questID=1,kind="pickup"}
A.UpdateNavigationTarget(A.window.navigationControls,true)
local before=updates
assert(tracked.targetButton.OnUpdate and tracked.targetButton.OnHide)
tracked.targetButton.OnUpdate(); tracked.targetButton.OnUpdate()
assert(updates==before+2)
local hidden=false
tracked.targetAction={Hide=function() hidden=true end}
tracked.targetButton.OnHide(); assert(hidden)
A.UpdateTargetAction=original
print("PASS: navigation target overlay tracks every frame and hides with its slot")
''')

lua.execute(r'''
local f=A.window
f:Show(); f.navigationCompact=true
C_Map.GetPlayerMapPosition=function() return {x=0.5,y=0.5} end
A.DestinationBackground(f,{pin={map=1,x=50,y=50}})
assert(f.playerMarker:IsShown() and not f.playerLabel:IsShown())
C_Map.GetPlayerMapPosition=function() return nil end
A.UpdateDestinationPlayer(f); assert(not f.playerMarker:IsShown())
C_Map.GetPlayerMapPosition=function() return {x=5,y=5} end
A.UpdateDestinationPlayer(f); assert(not f.playerMarker:IsShown())
C_Map.GetPlayerMapPosition=function() return {x=0.5,y=0.5} end
A.DestinationBackground(f,nil); A.UpdateDestinationPlayer(f); assert(not f.playerMarker:IsShown())
print("PASS: live player marker, missing position, invalid coordinates and cleared map")
''')

lua.execute(r'''
local f=A.window
f.navigationCompact=false
A.DestinationBackground(f,{pin={map=1,x=50,y=50}})
A.UpdateDestinationPlayer(f)
assert(not f.destinationMarker:IsShown() and not f.playerMarker:IsShown())
assert(f.playerMapTransform==nil)
for _,tile in pairs(f.destinationTiles) do assert(not tile:IsShown(),"full journal map background hidden") end
print("PASS: full journal background never displays navigation dots or player markers")
''')

lua.execute(r'''
local f=CreateFrame("Frame")
C_MapExplorationInfo={GetExploredMapTextures=function() return {{textureWidth=300,textureHeight=200,offsetX=0,offsetY=0,fileDataIDs={123,124}}} end}
A.DrawExploredMap(f,1,{tileWidth=256,tileHeight=256},1,0,0,0,0,300,200,"ARTWORK",1)
assert(#f.exploredTiles==2 and f.exploredTiles[2]:IsShown())
local coords
f.exploredTiles[2].SetTexCoord=function(_,...) coords={...} end
A.DrawExploredMap(f,1,{tileWidth=256,tileHeight=256},1,0,0,0,0,300,200,"ARTWORK",1)
assert(coords[2]==44/64 and coords[4]==200/256)
A.DrawExploredMap(f,nil); assert(not f.exploredTiles[1]:IsShown() and not f.exploredTiles[2]:IsShown())
print("PASS: explored-area edge padding and stale-overlay clearing")
''')

lua.execute(r'''
local current=10
C_Map.GetBestMapForUnit=function() return current end
C_Map.GetMapInfo=function(id) return {name=id==20 and "Badlands" or "Other",parentMapID=id==21 and 20 or 0} end
assert(A.NavigationZoneHint({map=20})=="Travel to Badlands")
current=20; assert(not A.NavigationZoneHint({map=20}))
current=21; assert(not A.NavigationZoneHint({map=20}))
current=nil; assert(not A.NavigationZoneHint({map=20}))
assert(not A.NavigationZoneHint(nil))
print("PASS: zone guidance appears across zones, clears on arrival, ignores child maps and unknown position")
''')

lua.execute(r'''
local f=A.window
f.navigationCompact=true
A.Navigation.current={target={pin={map=1,x=50,y=50}}}
A.db.navigationMapZoom=nil
A.DestinationBackground(f,A.Navigation.current.target)
local before=f.playerMapTransform.width
A.ZoomNavigationMap(1); assert(f.playerMapTransform.width>before)
A.ZoomNavigationMap(-1); assert(math.abs(A.db.navigationMapZoom-1.3)<0.00001)
for i=1,100 do A.ZoomNavigationMap(1) end; assert(A.db.navigationMapZoom==4)
for i=1,100 do A.ZoomNavigationMap(-1) end; assert(A.db.navigationMapZoom==1)
f.navigationCompact=false; A.ZoomNavigationMap(1); assert(A.db.navigationMapZoom==1)
print("PASS: compact map wheel zoom, shared marker transform, bounds and full-view isolation")
''')

lua.execute(r'''
local f=A.window
f:Show(); f.navigationCompact=true
f.playerMapTransform={map=1,w=200,h=200,top=70,ox=0,oy=0,width=200,height=200}
A.quests={}
for i=1,6 do A.quests[i]={id=i,name="Pickup",minLevel=1,pin={map=1,x=50,y=50}} end
A.quests[2].minLevel=99
A.quests[3].pin.x=99
A.quests[4].pin.map=2
A.quests[5].phase="blocked"
A.log={[6]={}}
A.Restriction=function() return nil end
A.ChecklistVisible=function() return true end
A.Completed=function() return false end
A.WalkStep=function(q) return q,q.phase or "pickup" end
A.Availability=function() return false end
A.WalkRestriction=function() return nil end
A.MapLocation=function(q) return q end
A.LoadLocations=function() end
A.NearestQuest=nil
A.UpdateDestinationPickups(f)
local shown=0
for _,marker in ipairs(f.pickupMarkers) do if marker:IsShown() then shown=shown+1 end end
assert(shown==1,"only eligible visible uncollected pickups are marked")
A.log[1]={}; A.UpdateDestinationPickups(f)
for _,marker in ipairs(f.pickupMarkers) do assert(not marker:IsShown(),"accepted pickup clears") end
A.log={}; f.navigationCompact=false; A.UpdateDestinationPickups(f)
for _,marker in ipairs(f.pickupMarkers) do assert(not marker:IsShown(),"full view clears pickups") end
print("PASS: compact pickups filter level, prerequisites, accepted quests, map and viewport; stale markers clear")
''')

lua.execute(r'''
local f=A.window
f.navigationCompact=true; f:Show(); A.db.navigationDQ=true
A.Navigation.current={target={pin={map=1,x=50,y=50}}}
f.destinationMapKey=nil
local scans=0
local original=A.UpdateDestinationPickups
A.UpdateDestinationPickups=function(...) scans=scans+1; return original(...) end
A.DestinationBackground(f,A.Navigation.current.target)
for i=1,100 do A.DestinationBackground(f,A.Navigation.current.target) end
assert(scans==1,"unchanged timer ticks must not rescan quests or redraw map")
A.mapRevision=(A.mapRevision or 0)+1
A.DestinationBackground(f,A.Navigation.current.target); assert(scans==2)
assert(not f.navigationDQButton,"compact view must not have the DQ toggle")
A.EnsureWorldMapDQButton()
assert(A.worldMapDQButton:GetParent()==WorldMapFrame)
A.worldMapDQButton.OnClick(); assert(A.db.worldMapDQ==false)
A.worldMapDQButton.OnClick(); assert(A.db.worldMapDQ==true)
A.quests={ {id=7,name="Turn in",phase="ready",pin={map=1,x=50,y=50,kind="hand-in"}}, {id=8,name="Entrance",phase="inside",minLevel=1,pin={map=1,x=60,y=50,kind="entrance"}} }
A.log={[7]={complete=true}}
A.UpdateDestinationPickups(f)
local shown=0
for _,marker in ipairs(f.pickupMarkers) do if marker:IsShown() then shown=shown+1 end end
assert(shown==2,"ready hand-ins and eligible entrance approaches are shown")
print("PASS: 100 idle redraw requests perform one scan; state changes invalidate; DQ toggles; turn-ins and entrances appear")
local N=A.Navigation
N.current=nil; N.navigationExpanded=false
f.navigationCompact=true; f:Hide()
N.UpdateTomTomVisibility()
assert(f.navigationCompact and not f:IsShown(),"ending navigation must not expand or reopen a hidden map")
N.navigationExpanded=true; A.SetNavigationCompact(false)
N.UpdateTomTomVisibility()
assert(not f.navigationCompact,"manual journal choice must persist without a journey")
print("PASS: journey completion preserves compact mode, manual journal mode and hidden window state")
''')
