local CreateFrame = ForeverButtonControls and ForeverButtonControls:Factory("DungeonGuideForever","Dungeon Questie","Map",false) or function(...) return _G.CreateFrame(...) end
local _, A = ...
local pins={}
local function valid(p)
 local info=A.Safe(C_Map and C_Map.GetMapInfo,p.map)
 if not info then return false end
 local locale=GetLocale()
 return (locale~="enUS" and locale~="enGB") or info.name==p.zone
end
function A.ClearWaypoint()
 if A.tomtom and TomTom and TomTom.RemoveWaypoint then A.Safe(TomTom.RemoveWaypoint,TomTom,A.tomtom) end
 A.tomtom=nil
 -- Only clear the native waypoint if it still matches the one we placed.
 local now=A.Safe(C_Map and C_Map.GetUserWaypoint)
 if now and A.waypoint and now.uiMapID==A.waypoint.map and now.position then
  -- Forever can return a plain coordinate table without Vector2D methods.
  local x,y=now.position.x,now.position.y
  if type(now.position.GetXY)=="function" then
   local ok,vx,vy=pcall(now.position.GetXY,now.position)
   if ok then x,y=vx,vy end
  end
  if type(x)=="number" and type(y)=="number" and math.abs(x-A.waypoint.x/100)<0.00001 and math.abs(y-A.waypoint.y/100)<0.00001 then A.Safe(C_Map and C_Map.ClearUserWaypoint) end
 end
 A.waypoint=nil
end
function A.NavigateMap(q)
 if q.mapOnly and q.origin and A.MapLocation then
  local current=A.MapLocation(q.origin)
  if not current then A.ClearWaypoint(); A.locationTarget=nil; A.Print("Current destination is not mapped. Follow your quest log."); return end
  q=current
 end
 if not q.mapOnly and A.WalkStep then
  local step,phase=A.WalkStep(q)
  if step.id~=q.id or (phase~="pickup" and phase~="inside") then A.Print("No confirmed pickup action for this quest. See its current step."); return end
 end
 if not q.mapOnly and not A.NeedsPickup(q) then A.Print("You already have or completed "..q.name..". Open its quest log for the next destination."); return end
 local p=q.pin
 if not p then A.Print("No pickup pin for "..q.name..". See its pickup directions."); return end
 if InCombatLockdown() then A.Print("Set a waypoint after combat."); return end
 if not valid(p) then A.Print("Map does not match this client: "..p.zone.." "..p.x..", "..p.y); return end
 A.ClearWaypoint()
 local set=false
 if UiMapPoint and C_Map and A.Safe(C_Map.CanSetUserWaypointOnMap,p.map) then
  set=A.Safe(C_Map.SetUserWaypoint,UiMapPoint.CreateFromCoordinates(p.map,p.x/100,p.y/100))==true
  if set then A.waypoint=p end
 end
 if TomTom and TomTom.AddWaypoint then
  A.tomtom=A.Safe(TomTom.AddWaypoint,TomTom,p.map,p.x/100,p.y/100,{title=q.name.." - "..p.title..(p.reference and " (Classic reference)" or ""),persistent=false,minimap=true,world=true})
  set=set or A.tomtom~=nil
 end
 A.target=not q.mapOnly and q.id or nil
 A.locationTarget=q.mapOnly and q or nil
 if OpenWorldMap then OpenWorldMap(p.map)
 elseif WorldMapFrame then WorldMapFrame:Show() end
 if WorldMapFrame and WorldMapFrame:IsShown() then
  if WorldMapFrame.SetMapID then WorldMapFrame:SetMapID(p.map) end
 end
 local drawn=A.RefreshPins()
 A.Print(q.name..": "..p.title.." - "..p.zone.." "..p.x..", "..p.y..(set and " (waypoint set)" or (drawn and drawn>0 and " (marked on world map)" or " (coordinates; map marker unavailable)")))
 if p.reference then A.Print("Approximate pickup pin from Classic reference data.") end
 return true
end
-- Legacy callers share the provider layer once Navigation.lua has loaded.
A.Navigate=A.NavigateMap
function A.EnsureWorldMapDQButton()
 local map=WorldMapFrame
 if not map or A.worldMapDQButton then return end
   local dq=CreateFrame("Button",nil,map)
   dq:SetFrameLevel(map:GetFrameLevel()+40)
   dq:SetSize(31,31); dq:SetPoint("TOPRIGHT",map,"TOPRIGHT",-70,-34)
   dq:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
   dq.icon=dq:CreateTexture(nil,"ARTWORK")
   dq.icon:SetSize(54*26/64,54*26/64); dq.icon:SetPoint("CENTER")
   dq.icon:SetTexture("Interface\\LFGFrame\\LFGIcon-Dungeon")
   local mask=dq:CreateMaskTexture(nil,"ARTWORK")
   mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
   mask:SetAllPoints(dq.icon); dq.icon:AddMaskTexture(mask)
   dq.faceMask=mask
   dq.border=dq:CreateTexture(nil,"OVERLAY")
   dq.border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
   dq.border:SetSize(54,54)
   dq.border:SetPoint("TOPLEFT",dq,"CENTER",-54*20/64,54*19/64)
   A.worldMapDQButton=dq
   dq:SetScript("OnClick",function()
    A.db.worldMapDQ=A.db.worldMapDQ==false
    A.RefreshPins()
   end)
   dq:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_LEFT"); GameTooltip:AddLine("Dungeon Questie")
    GameTooltip:AddLine(A.db.worldMapDQ==false and "Click to show DQ map markers." or "Click to hide DQ map markers.",1,1,1,true)
    GameTooltip:AddLine("Show or hide Dungeon Questie navigation markers on the world map.",0.8,0.8,0.8,true); GameTooltip:Show()
   end)
   dq:SetScript("OnLeave",function() GameTooltip:Hide() end)
end
function A.RefreshPins()
 -- Re-resolve selected locations after acceptance, objective completion or hand-in.
 -- Never leave an old arrow pointing at a previous step.
 if A.locationTarget and A.locationTarget.origin and A.MapLocation then
  local previous=A.locationTarget
  local current=A.MapLocation(previous.origin)
  local old,new=previous.pin,current and current.pin
  if not current or current.id~=previous.id or old.map~=new.map or old.x~=new.x or old.y~=new.y then
   A.ClearWaypoint()
  end
  A.locationTarget=current
 end
 local map=WorldMapFrame
 if not A.db or not map or not map:IsShown() or not map.GetCanvas or not map.GetMapID then for _,p in ipairs(pins) do p:Hide() end; return 0 end
 A.EnsureWorldMapDQButton()
 if A.db.worldMapDQ==false then for _,p in ipairs(pins) do p:Hide() end; return 0 end
 local canvas=map:GetCanvas(); if not canvas then for _,p in ipairs(pins) do p:Hide() end; return 0 end
 local mapID=map:GetMapID(); local groups={}; local order={}
 local candidates={}
 -- Only mark the destination explicitly selected for navigation.
 local selected=A.target and A.byID[A.target]
 if selected then candidates[#candidates+1]=selected end
 if A.locationTarget then candidates[#candidates+1]=A.locationTarget end
 local step=A.walkthroughs and A.walkthroughs[A.target]
 if step and not A.byID[step.id] then candidates[#candidates+1]=step end
 for _,q in ipairs(candidates) do
  local p=q.pin; local s=A.state[q.id]
  if p and p.map==mapID and valid(p) and (q.mapOnly or (A.NeedsPickup(q) and (q.id==A.target or (A.Preparation(q)=="pickup" and A.Matches(q))))) then
   local key=p.x..":"..p.y
   if not groups[key] then groups[key]={p=p,quests={},seen={}}; order[#order+1]=key end
   local identity=q.id or ("location:"..key..":"..(p.title or ""))
   if not groups[key].seen[identity] then
    table.insert(groups[key].quests,q); groups[key].seen[identity]=true
   end
  end
 end
 for i,key in ipairs(order) do
  local group=groups[key]; local b=pins[i]
  if not b then
   b=CreateFrame("Button",nil,canvas); b:SetSize(24,24)
   b.icon=b:CreateTexture(nil,"OVERLAY"); b.icon:SetAllPoints(); b.icon:SetTexture("Interface\\GossipFrame\\AvailableQuestIcon")
   b.icon:SetDesaturated(true); b.icon:SetVertexColor(0.2,1,0.3)
   b:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:AddLine("Dungeon Questie - "..(self.group.p.kind or "pickup"),0.2,1,0.3)
    GameTooltip:AddLine(self.group.p.title,1,1,1)
    if self.group.p.kind=="entrance" then GameTooltip:AddLine("Entrance approach; not an interior quest location.",1,0.8,0.3,true) end
    if self.group.p.reference then GameTooltip:AddLine("Approximate Classic location.",1,0.8,0.3,true) end
    for i,q in ipairs(self.group.quests) do
     if i>3 then GameTooltip:AddLine("+"..(#self.group.quests-3).." more quests",0.8,0.9,1); break end
     GameTooltip:AddLine(q.name,0.8,0.9,1,true)
    end
    GameTooltip:AddLine(self.group.quests[1].id and "Click: quest details. Shift-click: navigate." or "Click to navigate.",0.7,0.7,0.7,true); GameTooltip:Show()
   end)
   b:SetScript("OnLeave",function() GameTooltip:Hide() end)
   b:SetScript("OnClick",function(self)
    local q=self.group.quests[1]
    if IsShiftKeyDown() or not q.id then A.Navigate(q) else A.SelectQuest(q.origin or A.byID[q.id] or q) end
   end)
   pins[i]=b
  end
  b:SetParent(canvas); b:SetFrameLevel(canvas:GetFrameLevel()+30); b.group=group
  b:ClearAllPoints(); b:SetPoint("CENTER",canvas,"TOPLEFT",canvas:GetWidth()*group.p.x/100,-canvas:GetHeight()*group.p.y/100); b:Show()
 end
 for i=#order+1,#pins do pins[i]:Hide() end
 return #order
end
local watcher=CreateFrame("Frame")
local elapsed=0
watcher:SetScript("OnUpdate",function(_,delta)
 elapsed=elapsed+delta; if elapsed<0.5 then return end; elapsed=0
 if WorldMapFrame and WorldMapFrame:IsShown() then A.RefreshPins() end
end)
