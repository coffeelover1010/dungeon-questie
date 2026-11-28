local _,A=...
local N=A.Navigation
local playerMaps=setmetatable({},{__mode="k"})
function A.UpdateDestinationPickups(f)
 f.pickupMarkers=f.pickupMarkers or {}
 for _,marker in ipairs(f.pickupMarkers) do marker:Hide() end
 local t=f.playerMapTransform
 if not t or not f.navigationCompact or not f:IsShown() or not A.WalkStep or (A.db and A.db.navigationDQ==false) then return end
 A.LoadLocations()
 local level=UnitLevel("player")
 local seen,ranges,count={},{},0
 for _,q in ipairs(A.quests) do
  if not A.Restriction(q) and A.ChecklistVisible(q) and A.Completed(q.id)==false
   and (not A.NearestQuest or A.NearestQuest.Dungeon(q,level,ranges)) then
   local step,phase=A.WalkStep(q)
   local pickup=(phase=="pickup" or phase=="inside") and not A.log[step.id] and A.Completed(step.id)==false
    and (A.Availability(step.id)==true or (step.minLevel and step.minLevel<=level and not A.WalkRestriction(step)))
   local collected=A.log[step.id] and (phase=="ready" or phase=="active" or phase=="packed")
   if pickup or collected then
    local target=A.MapLocation(q)
    if target and target.id==step.id and target.pin then
     local pins={target.pin}
     local p=target.pin
     if p.entity and p.entityID then
      for _,pin in ipairs(A.EntityLocations(p.entity,p.entityID,p.kind)) do
       if pin.kind==p.kind then pins[#pins+1]=pin end
      end
     end
     for _,pin in ipairs(pins) do
      local d=N.Destination({id=step.id,name=step.name,pin=pin})
      if d and d.map==t.map then
       local x,y=t.ox+d.x*t.width,t.oy+d.y*t.height
       local key=d.map..":"..pin.x..":"..pin.y..":"..(pin.kind or "pickup")
       if not seen[key] and x>=8 and x<=t.w-8 and y>=8 and y<=t.h-8 then
        seen[key]=true; count=count+1
        local marker=f.pickupMarkers[count]
        if not marker then
         marker=f:CreateTexture(nil,"BACKGROUND",nil,4); f.pickupMarkers[count]=marker
         marker:SetSize(14,14); marker:SetDesaturated(true); marker:SetVertexColor(0.8,0.8,0.8,0.9)
        end
        marker:SetTexture(phase=="ready" and "Interface\\GossipFrame\\ActiveQuestIcon" or pin.kind=="entrance" and "Interface\\Minimap\\Tracking\\Dungeon" or collected and "Interface\\WorldMap\\WorldMapPartyIcon" or "Interface\\GossipFrame\\AvailableQuestIcon")
        marker:ClearAllPoints(); marker:SetPoint("CENTER",f,"TOPLEFT",12+x,-t.top-y); marker:Show()
       end
      end
     end
    end
   end
  end
 end
end
-- Clip the actual map tiles to the window body, centred on its destination.
function A.DestinationBackground(f,target)
 if not f then return end
 local p=target and target.pin
 local key=p and f.navigationCompact and table.concat({p.map,p.x,p.y,f:GetWidth(),f:GetHeight(),A.db and A.db.navigationMapZoom or 1.3,A.mapRevision or 0,tostring(A.db and A.db.navigationDQ)},":")
 if key and f.destinationMapKey==key and f.playerMapTransform and f.destinationMapShown==f:IsShown() then return end
 f.destinationMapKey=nil
 if A.DrawExploredMap then A.DrawExploredMap(f,nil) end
 f.playerMapTransform=nil
 for _,marker in ipairs(f.pickupMarkers or {}) do marker:Hide() end
 if f.playerMarker then f.playerMarker:Hide(); f.playerLabel:Hide() end
 f.destinationTiles=f.destinationTiles or {}
 for _,t in pairs(f.destinationTiles) do t:Hide() end
 if f.destinationMarker then f.destinationMarker:Hide() end
 -- Only the compact navigation window uses a map as its background.
 if f~=A.window or not f.navigationCompact then return end
 if not p then return end
 local layers=A.Safe(C_Map and C_Map.GetMapArtLayers,p.map)
 local layer=layers and layers[1]
 local files=layer and A.Safe(C_Map and C_Map.GetMapArtLayerTextures,p.map,1)
 if not layer or not files or not layer.layerWidth or not layer.layerHeight or not layer.tileWidth or not layer.tileHeight then return end
 local insetTop=f==A.window and 70 or 24
 local w,h=f:GetWidth()-24,f:GetHeight()-insetTop-12
 if w<=0 or h<=0 or layer.tileWidth<=0 or layer.tileHeight<=0 then return end
 local zoom=math.max(1,math.min(4,tonumber(A.db and A.db.navigationMapZoom) or 1.3))
 local scale=math.max(w/layer.layerWidth,h/layer.layerHeight)*zoom
 local ox=math.max(w-layer.layerWidth*scale,math.min(0,w/2-p.x/100*layer.layerWidth*scale))
 local oy=math.max(h-layer.layerHeight*scale,math.min(0,h/2-p.y/100*layer.layerHeight*scale))
 local cols=math.ceil(layer.layerWidth/layer.tileWidth)
 local rows=math.ceil(layer.layerHeight/layer.tileHeight)
 if cols*rows>64 then return end
 for i=1,cols*rows do if not files[i] or files[i]==0 then return end end
 for row=1,rows do for col=1,cols do
  local i=(row-1)*cols+col
  local x,y=(col-1)*layer.tileWidth,(row-1)*layer.tileHeight
  local tw,th=math.min(layer.tileWidth,layer.layerWidth-x),math.min(layer.tileHeight,layer.layerHeight-y)
  local left,top=ox+x*scale,oy+y*scale
  local l,t,r,b=math.max(0,left),math.max(0,top),math.min(w,left+tw*scale),math.min(h,top+th*scale)
  if r>l and b>t then
   local texture=f.destinationTiles[i] or f:CreateTexture(nil,"BACKGROUND",nil,2)
   f.destinationTiles[i]=texture
   texture:SetTexture(files[i]); texture:ClearAllPoints()
   texture:SetPoint("TOPLEFT",f,"TOPLEFT",12+l,-insetTop-t); texture:SetSize(r-l,b-t)
   texture:SetTexCoord((l-left)/(layer.tileWidth*scale),(r-left)/(layer.tileWidth*scale),(t-top)/(layer.tileHeight*scale),(b-top)/(layer.tileHeight*scale))
   texture:SetAlpha(f.navigationCompact and 0.9 or 0.4); texture:Show()
  end
 end end
 A.DrawExploredMap(f,p.map,layer,scale,ox,oy,12,insetTop,w,h,"BACKGROUND",3)
 -- The full journal uses map art as decoration; navigation markers belong
 -- only to the compact or floating navigation map.
 if f==A.window and not f.navigationCompact then return end
 if not f.destinationMarker then
  f.destinationMarker=f:CreateTexture(nil,"ARTWORK",nil,4)
  f.destinationMarker:SetTexture("Interface\\WorldMap\\WorldMapPartyIcon"); f.destinationMarker:SetSize(16,16)
 end
 f.destinationMarker:ClearAllPoints()
 f.destinationMarker:SetPoint("CENTER",f,"TOPLEFT",12+ox+p.x/100*layer.layerWidth*scale,-insetTop-oy-p.y/100*layer.layerHeight*scale)
 f.destinationMarker:Show()
 f.playerMapTransform={map=p.map,w=w,h=h,top=insetTop,ox=ox,oy=oy,width=layer.layerWidth*scale,height=layer.layerHeight*scale}
 playerMaps[f]=true
 A.UpdateDestinationPickups(f)
 A.UpdateDestinationPlayer(f)
 f.destinationMapKey=key
 f.destinationMapShown=f:IsShown()
end
function A.UpdateDestinationPlayer(f)
 if f.playerMarker then f.playerMarker:Hide(); f.playerLabel:Hide() end
 local transform=f.playerMapTransform
 if not transform or not f:IsShown() or (f==A.window and not f.navigationCompact) then return end
 local pos=A.Safe(C_Map and C_Map.GetPlayerMapPosition,transform.map,"player")
 if not pos then return end
 local x,y=pos.x,pos.y
 if type(pos.GetXY)=="function" then x,y=pos:GetXY() end
 if type(x)~="number" or type(y)~="number" or x~=x or y~=y or x<0 or x>1 or y<0 or y>1 then return end
 x=transform.ox+x*transform.width; y=transform.oy+y*transform.height
 -- Never clamp an off-map player onto a false location at the edge.
 if x<8 or x>transform.w-8 or y<8 or y>transform.h-8 then return end
 if not f.playerMarker then
  f.playerMarker=f:CreateTexture(nil,"ARTWORK",nil,5)
  f.playerMarker:SetTexture("Interface\\WorldMap\\WorldMapPartyIcon")
  f.playerMarker:SetSize(14,14); f.playerMarker:SetVertexColor(0.2,0.9,1)
  f.playerLabel=f:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
  f.playerLabel:SetText(""); f.playerLabel:SetTextColor(0.3,1,1); f.playerLabel:SetShadowOffset(1,-1)
 end
 f.playerMarker:ClearAllPoints(); f.playerMarker:SetPoint("CENTER",f,"TOPLEFT",12+x,-transform.top-y)
 f.playerLabel:ClearAllPoints(); f.playerLabel:SetPoint("BOTTOM",f.playerMarker,"TOP",0,2)
 f.playerMarker:Show(); f.playerLabel:Hide()
end
local playerWatcher=CreateFrame("Frame")
local playerElapsed=0
playerWatcher:SetScript("OnUpdate",function(_,elapsed)
 playerElapsed=playerElapsed+elapsed
 if playerElapsed<0.1 then return end
 playerElapsed=0
 for f in pairs(playerMaps) do A.UpdateDestinationPlayer(f) end
 if A.UpdateNavigationZoneHint then A.UpdateNavigationZoneHint() end
end)
function A.SetNavigationCompact(compact)
 local f=A.window
 if not f or f.navigationCompact==compact then return end
 if compact then
  f.navigationSaved={width=f:GetWidth(),height=f:GetHeight(),title=f.headerTitle:GetText(),titleWidth=f.headerTitle:GetWidth(),shown={}}
  for _,object in ipairs({f:GetChildren()}) do
   f.navigationSaved.shown[object]=object:IsShown(); object:Hide()
  end
  for _,object in ipairs({f:GetRegions()}) do
   f.navigationSaved.shown[object]=object:IsShown(); object:Hide()
  end
  f.navigationCompact=true
  f:SetSize(420,280)
  -- BackdropTemplate border/background regions and the title-bar textures
  -- are part of the window chrome, not quest content.
  if f.NineSlice then f.NineSlice:Show() end
  f:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",tile=true,tileSize=32,edgeSize=32,insets={left=8,right=8,top=8,bottom=8}})
  if f.backdropInfo and f.SetupTextureCoordinates then f:SetupTextureCoordinates() end
  for _,region in ipairs(f.navigationChrome or {}) do region:Show() end
  for _,key in ipairs({"TopLeftCorner","TopRightCorner","BottomLeftCorner","BottomRightCorner","TopEdge","BottomEdge","LeftEdge","RightEdge","Center"}) do
   if f[key] then f[key]:Show() end
  end
  f.headerTitle:Show(); f.close:Show()
  if not f.navigationControls then
   local controls=CreateFrame("Frame",nil,f); f.navigationControls=controls
   controls:SetAllPoints(); controls:EnableMouse(false)
   local mapScroll=CreateFrame("Frame",nil,controls)
   mapScroll:SetPoint("TOPLEFT",f,"TOPLEFT",12,-70)
   mapScroll:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-12,12)
   mapScroll:EnableMouse(false); mapScroll:EnableMouseWheel(true)
   mapScroll:SetScript("OnMouseWheel",function(_,delta) A.ZoomNavigationMap(delta) end)
   f.navigationMapScroll=mapScroll
   local function button(label,icon,x,action)
    local b=CreateFrame("Button",nil,controls)
    b:SetSize(32,32); b:SetPoint("TOPRIGHT",x,-19)
    b:SetNormalTexture(icon); b:SetPushedTexture(icon)
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    b:SetScript("OnClick",function() GameTooltip:Hide(); action() end)
    b:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_BOTTOM"); GameTooltip:AddLine(label,1,0.82,0.35); GameTooltip:Show() end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
   end
   button("Open quests","Interface\\Icons\\INV_Misc_Book_09",-55,function() N.navigationExpanded=true; A.SetNavigationCompact(false) end)
   button("Toggle separate TomTom arrow","Interface\\Buttons\\UI-Panel-ExpandButton-Up",-95,function() A.db.navigationArrowWindow=not A.db.navigationArrowWindow; N.tomtomVisible=false; N.UpdateTomTomVisibility() end)
  end
  f.navigationControls:Show()
  f:Show()
  A.DestinationBackground(f,N.current and N.current.target)
 else
  f.navigationCompact=false
  local saved=f.navigationSaved
  if saved then
   f:SetSize(saved.width,saved.height)
   f.headerTitle:SetText(saved.title or "Dungeon Questie"); f.headerTitle:SetWidth(saved.titleWidth)
   for object,shown in pairs(saved.shown) do object:SetShown(shown) end
  end
  if f.navigationControls then f.navigationControls:Hide() end
  f.navigationSaved=nil
  A.DestinationBackground(f,nil)
  A.Refresh()
 end
end

local targetViews={}
function A.UpdateNavigationTarget(host,active)
 if not host then return end
 local view=targetViews[host]
 if not view then
  local slot=CreateFrame("Button",nil,host)
  slot:SetSize(32,32); slot:SetPoint("TOPRIGHT",-135,-19)
  slot:SetNormalTexture("Interface\\Icons\\Ability_Hunter_SniperShot")
  slot:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
  slot:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_BOTTOM"); GameTooltip:AddLine(self.tip or "Target NPC",1,0.82,0.35); GameTooltip:Show() end)
  slot:SetScript("OnLeave",function() GameTooltip:Hide() end)
  view={targetButton=slot,detailScroll=host,IsShown=function() return host:IsShown() end,GetFrameLevel=function() return host:GetFrameLevel() end}
  targetViews[host]=view
  -- Match the journal's per-frame secure overlay positioning, not the slower
  -- navigation-state timer. The visible slot remains a real window child.
  slot:SetScript("OnUpdate",function() A.UpdateTargetAction(view) end)
  slot:SetScript("OnHide",function()
   if view.targetAction and not InCombatLockdown() then view.targetAction:Hide() end
  end)
 end
 for other,old in pairs(targetViews) do
  if other~=host or not active then
   old.targetButton:Hide()
   if old.targetAction and not InCombatLockdown() then old.targetAction:Hide() end
  end
 end
 local d=N.current
 local q=d and ((A.walkthroughs or {})[d.questID] or A.byID[d.questID])
 local phase=d and (d.kind=="turnin" and "ready" or d.kind=="pickup" and "pickup" or d.kind=="objective" and "active")
 local macro,tip=A.QuestGiverMacro(q,phase)
 view.targetMacro=active and macro or nil; view.targetTip=tip or "NPC targeting unavailable for this destination"
 view.targetButton.tip=view.targetTip
 view.targetButton:SetShown(active)
 view.targetButton:SetEnabled(active and macro~=nil and not InCombatLockdown())
 A.UpdateTargetAction(view)
end

local function insideMap(map,ancestor)
 local seen={}
 for _=1,16 do
  if map==ancestor then return true end
  if not map or seen[map] then return false end
  seen[map]=true
  local info=A.Safe(C_Map and C_Map.GetMapInfo,map)
  map=info and info.parentMapID
 end
 return false
end
function A.NavigationZoneHint(destination)
 if not destination then return end
 local current=A.Safe(C_Map and C_Map.GetBestMapForUnit,"player")
 if not current or insideMap(current,destination.map) or insideMap(destination.map,current) then return end
 local targetInfo=A.Safe(C_Map and C_Map.GetMapInfo,destination.map)
 local zone=targetInfo and targetInfo.name or (destination.target and destination.target.pin and destination.target.pin.zone)
 if not zone or zone=="" then return end
 return "Travel to "..zone
end
function A.UpdateNavigationZoneHint()
 local f=A.window
 if not f or not f.navigationControls then return end
 if not f.navigationCompact then
  if f.navigationZoneHint then f.navigationZoneHint:Hide() end
  return
 end
 local destination=N.current
 f.headerTitle:SetWidth(225)
 f.headerTitle:SetText(destination and (destination.quest or (destination.target and destination.target.name) or destination.title) or "Dungeon Questie")
 local message=A.NavigationZoneHint(destination)
 if not f.navigationZoneHint then
  local label=f.navigationControls:CreateFontString(nil,"OVERLAY","GameFontNormal")
  label:SetFont("Fonts\\FRIZQT__.TTF",13,"OUTLINE")
  label:SetPoint("TOP",f,"TOP",0,-80); label:SetWidth(370)
  label:SetTextColor(1,0.85,0.35); label:SetShadowOffset(1,-1)
  f.navigationZoneHint=label
 end
 f.navigationZoneHint:SetText(message or ""); f.navigationZoneHint:SetShown(message~=nil)
end

function A.ZoomNavigationMap(delta)
 local f=A.window
 if not f or not f.navigationCompact or not A.db or type(delta)~="number" or delta==0 then return end
 local zoom=tonumber(A.db.navigationMapZoom) or 1.3
 A.db.navigationMapZoom=math.max(1,math.min(4,zoom*1.15^(delta>0 and 1 or -1)))
 A.DestinationBackground(f,N.current and N.current.target)
end
