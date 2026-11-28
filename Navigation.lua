local _, A = ...
A.Navigation={owner="DungeonGuideForever"}
local N=A.Navigation
function N.API()
 local api=ShortestPathForever and ShortestPathForever.API
 if type(api)=="table" and (api.version==1 or api.version==2) then return api end
end
function N.Call(method,...)
 local api=N.API()
 if not api or type(api[method])~="function" then return nil,"unsupported" end
 local ok,value,reason=pcall(api[method],...)
 if not ok then return nil,"API error" end
 return value,reason
end
function N.Destination(target,dungeon)
 local p=target and target.pin
 if not p or type(p.map)~="number" or p.map<=0 or p.map%1~=0 or type(p.x)~="number" or type(p.y)~="number"
  or p.x~=p.x or p.y~=p.y or p.x<0 or p.x>100 or p.y<0 or p.y>100 then return end
 local kind=target.destinationKind or p.kind or "pickup"
 kind=({["hand-in"]="turnin",entrance="dungeon",drop="objective"})[kind] or kind
 return {map=p.map,x=p.x/100,y=p.y/100,title=p.title or target.name,kind=kind,
  questID=target.id,npc=p.npcID,dungeon=dungeon,quest=target.name,target=target,
  key=kind..":"..p.map..":"..p.x..":"..p.y..":"..(target.id or 0)}
end
function N.Position()
 local map=A.Safe(C_Map and C_Map.GetBestMapForUnit,"player")
 local p=map and A.Safe(C_Map.GetPlayerMapPosition,map,"player")
 if not p then return end
 local x,y=p.x,p.y
 if type(p.GetXY)=="function" then local ok,a,b=pcall(p.GetXY,p); if ok then x,y=a,b end end
 if type(x)=="number" and type(y)=="number" then return {map=map,x=x,y=y} end
end
function N.Estimate(from,to)
 if not from or not to then return nil,"Player position unavailable" end
 -- SPF owns its five-second cache and character/transport restrictions.
 -- Do not retain estimates across progression, movement or transport changes.
 local seconds,reason=N.Call("Estimate",from.map,from.x,from.y,to.map,to.x,to.y)
 if type(seconds)=="number" and seconds>=0 and seconds<math.huge then return seconds end
 return nil,reason or "Estimate unavailable"
end
function N.Best(from,d,yieldWork)
 local best,cost,reason=d,N.Estimate(from,d)
 local api=N.API()
 if not api or type(api.Estimate)~="function" then return best,cost,reason end
 local p=d.target.pin
 if p.entity and p.entityID then
  for _,pin in ipairs(A.EntityLocations(p.entity,p.entityID,p.kind)) do
   if yieldWork then yieldWork() end
   local candidate=N.Destination({id=d.questID,name=d.quest,pin=pin,mapOnly=true,explicit=true,destinationKind=d.kind},d.dungeon)
   local seconds=N.Estimate(from,candidate)
   if seconds and (not cost or seconds<cost) then best,cost,reason=candidate,seconds,nil end
  end
 end
 best.roots=d.roots
 best.key=d.key
 best.origin=d.origin or d.target.origin
 return best,cost,reason
end
function N.Stop()
 N.Call("Cancel",N.owner)
 A.ClearWaypoint()
 N.current=nil
 A.locationTarget=nil; A.target=nil
end
function N.Go(d,held)
 if not d then A.Print("No recorded coordinates for this location."); return false end
 -- A destination click should hand straight to the user's TomTom arrow.
 if TomTom and type(TomTom.AddWaypoint)=="function" then
  N.Stop()
  local waypoint=A.Safe(TomTom.AddWaypoint,TomTom,d.map,d.x,d.y,{title=d.title,persistent=false,minimap=true,world=true,crazy=true,from=N.owner})
  if waypoint then
   A.tomtom=waypoint
   A.Safe(TomTom.SetCrazyArrow,TomTom,waypoint,15,d.title)
   N.current=d; N.provider="tomtom"; N.held=held
   return true
  end
  A.Print("TomTom could not set this destination."); return false
 end
 local api=N.API()
 if A.Safe(InCombatLockdown) then A.Print("This navigation provider requires leaving combat."); return false end
 if api and (type(api.NavigateRoute)=="function" or type(api.Navigate)=="function") then
  local ok
  if type(api.NavigateRoute)=="function" then
   local stop={map=d.map,x=d.x,y=d.y,title=d.title,kind=d.kind,npc=d.npc,
    questID=d.questID,hold=held or nil,tooltip=d.quest}
   if d.kind=="turnin" and d.questID then stop.handins={d.questID} end
   ok=N.Call("NavigateRoute",N.owner,{stop})
  else ok=N.Call("Navigate",N.owner,d.map,d.x,d.y,d.title,d.kind) end
  if ok~=true then A.Print("Shortest Path could not start this journey (loading, combat, disabled journeys or unavailable location). Try again."); return false end
  A.ClearWaypoint(); A.locationTarget=nil; A.target=nil; N.current=d; N.provider="spf"; N.held=held
  return true
 end
 N.current=d; N.provider="map"
 return A.NavigateMap(d.target)==true
end
function A.Navigate(q)
 if A.collection then A.collection.running=false end
 if q and q.mapOnly and q.origin then q=A.MapLocation(q.origin) end
 local d=N.Destination(q,A.db and A.db.dungeon)
 if d and not q.explicit then d=N.Best(N.Position(),d) end
 local started=N.Go(d)
 if started then
  N.navigationExpanded=false; N.tomtomVisible=false
  if A.SetNavigationCompact then A.SetNavigationCompact(true) end
  if GameTooltip then GameTooltip:Hide() end
 end
 return started
end
function N.Progress()
 local d=N.current
 if not d then return end
 if N.provider=="spf" then
  local reason=N.Call("Ended",N.owner)
  if reason=="replaced" or reason=="cleared" or reason=="arrived" then
   N.current=nil
   if A.collection then A.collection.running=false end
   return
  end
 end
 if A.collection and A.collection.running then return end
 if d.origin or d.target.origin then
  local target=A.MapLocation(d.origin or d.target.origin)
  local nextDestination=N.Destination(target,d.dungeon)
  if not nextDestination then N.Stop()
  elseif nextDestination.key~=d.key then N.Go(nextDestination) end
 end
end

-- Window mode is chosen by the player, not by distance or provider completion.
function N.UpdateTomTomVisibility()
 local navigating=N.current~=nil
 local compact=N.navigationExpanded==false
 if A.SetNavigationCompact then A.SetNavigationCompact(compact) end
 if compact and navigating and A.DestinationBackground then A.DestinationBackground(A.window,N.current.target) end
 if A.UpdateNavigationTarget and A.window and A.window.navigationControls then
  A.UpdateNavigationTarget(A.window.navigationControls,compact and navigating)
 end
 if not TomTom then return end
 local active=N.provider=="tomtom" and N.current~=nil and A.tomtom~=nil
 if active then
  local valid=A.Safe(TomTom.IsValidWaypoint,TomTom,A.tomtom)
  local empty=A.Safe(TomTom.IsCrazyArrowEmpty,TomTom)
  if valid==false or empty==true then
   N.Stop(); active=false
  end
 end
 local visible=active and A.db and A.db.navigationArrowWindow==true
 if visible and not N.tomtomVisible then
  -- Temporarily enable creation/display; retain the user's persisted preferences.
  local profile=TomTom.profile
  if profile and profile.block and TomTom.ShowHideCoordBlock then
   local enabled=profile.block.enable; profile.block.enable=true
   A.Safe(TomTom.ShowHideCoordBlock,TomTom); profile.block.enable=enabled
  end
  if profile and profile.arrow and TomTom.ShowHideCrazyArrow then
   local enabled=profile.arrow.enable; profile.arrow.enable=true
   A.Safe(TomTom.ShowHideCrazyArrow,TomTom); profile.arrow.enable=enabled
  end
 end
 if not visible then
  if TomTomCrazyArrow then TomTomCrazyArrow:Hide() end
  if TomTomBlock then TomTomBlock:Hide() end
 end
 if N.StyleTomTom then N.StyleTomTom(visible) end
 N.tomtomVisible=visible
end
local visibilityWatcher=CreateFrame("Frame")
local visibilityElapsed=0
visibilityWatcher:SetScript("OnUpdate",function(_,elapsed)
 visibilityElapsed=visibilityElapsed+elapsed
 if visibilityElapsed<0.2 then return end
 visibilityElapsed=0
 N.UpdateTomTomVisibility()
end)

-- Decorate the existing TomTom display; its arrow and distance logic stay intact.
local tomtomSkin
function N.StyleTomTom(active)
 local arrow=TomTomCrazyArrow
 if not arrow then return end
 if active and not tomtomSkin then
  local card=CreateFrame("Frame",nil,arrow,"BackdropTemplate")
  card:SetFrameLevel(math.max(0,arrow:GetFrameLevel()-1))
  card:SetPoint("TOPLEFT",arrow,"TOP",-95,22)
  card:SetPoint("BOTTOMRIGHT",arrow.tta or arrow,"BOTTOM",95,-20)
  card:EnableMouse(false)
  card:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=true,tileSize=32,edgeSize=16,insets={left=4,right=4,top=4,bottom=4}})
  card:SetBackdropColor(0.12,0.075,0.035,0.94)
  card:SetBackdropBorderColor(0.72,0.49,0.18,1)
  local heading=card:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
  heading:SetPoint("TOP",0,-8); heading:SetText("Dungeon Questie"); heading:SetTextColor(1,0.82,0.35)
  tomtomSkin={card=card,texts={}}
  local function action(text,x,callback)
   local b=CreateFrame("Button",nil,card)
   b:SetSize(20,20); b:SetPoint("TOPRIGHT",-x,-4)
   local label=b:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
   label:SetPoint("CENTER"); label:SetText(text); label:SetTextColor(1,0.82,0.35)
   b:SetScript("OnClick",callback)
   b:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:AddLine("Hide arrow window",1,0.82,0.35); GameTooltip:Show()
   end)
   b:SetScript("OnLeave",function() GameTooltip:Hide() end)
   return label
  end
  action("x",8,function()
   A.db.navigationArrowWindow=false; N.UpdateTomTomVisibility()
  end)
  local grip=CreateFrame("Button",nil,card)
  grip:SetSize(18,18); grip:SetPoint("BOTTOMRIGHT",-3,3)
  grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
  grip:SetScript("OnEnter",function(self)
   GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:AddLine("Drag to resize",1,0.82,0.35); GameTooltip:Show()
  end)
  grip:SetScript("OnLeave",function() GameTooltip:Hide() end)
  grip:SetScript("OnMouseDown",function(_,button)
   if button~="LeftButton" then return end
   local x,y=GetCursorPosition()
   tomtomSkin.drag={x=x,y=y,scale=arrow:GetScale()}
   GameTooltip:Hide()
  end)
  grip:SetScript("OnUpdate",function()
   local drag=tomtomSkin.drag
   if not drag then return end
   if not IsMouseButtonDown("LeftButton") then tomtomSkin.drag=nil; return end
   local x,y=GetCursorPosition()
   local base=tomtomSkin.scale or 1
   local scale=math.max(base*0.45,math.min(base*1.5,drag.scale+((x-drag.x)+(drag.y-y))/500))
   arrow:SetScale(scale)
   if A.db then A.db.navigationScale=scale/base end
  end)
  grip:SetScript("OnHide",function() tomtomSkin.drag=nil end)
 end
 if not tomtomSkin then return end
 local skin=tomtomSkin
 skin.card:SetShown(active)
 if active and not skin.applied then
  if arrow.GetScale then
   skin.scale=arrow:GetScale()
   local factor=tonumber(A.db and A.db.navigationScale) or 0.8
   arrow:SetScale(skin.scale*math.max(0.45,math.min(1.5,factor)))
  end
  for _,label in ipairs({arrow.title,arrow.status,arrow.tta,TomTomBlock and TomTomBlock.Text}) do
   if label then
    local font,size,flags=label:GetFont()
    skin.texts[#skin.texts+1]={label=label,font=font,size=size,flags=flags,color={label:GetTextColor()}}
    label:SetFont("Fonts\\FRIZQT__.TTF",size or 12,flags or "")
    label:SetTextColor(1,0.82,0.35,1)
   end
  end
  if TomTomBlock and TomTomBlock.GetBackdropColor then
   skin.block=TomTomBlock
   skin.background={TomTomBlock:GetBackdropColor()}
   skin.border={TomTomBlock:GetBackdropBorderColor()}
   TomTomBlock:SetBackdropColor(0.12,0.075,0.035,0.94)
   TomTomBlock:SetBackdropBorderColor(0.72,0.49,0.18,1)
  end
  skin.applied=true
  if arrow.title then
   skin.titleLayout={width=arrow.title:GetWidth(),height=arrow.title:GetHeight(),wrap=arrow.title:CanWordWrap()}
  end
 elseif not active and skin.applied then
  if skin.scale then arrow:SetScale(skin.scale) end
  for _,saved in ipairs(skin.texts) do
   saved.label:SetFont(saved.font,saved.size,saved.flags)
   saved.label:SetTextColor(unpack(saved.color))
  end
  if skin.block then
   skin.block:SetBackdropColor(unpack(skin.background))
   skin.block:SetBackdropBorderColor(unpack(skin.border))
  end
  skin.texts={}; skin.applied=false
  if skin.titleLayout and arrow.title then
   arrow.title:SetWidth(skin.titleLayout.width); arrow.title:SetHeight(skin.titleLayout.height)
   arrow.title:SetWordWrap(skin.titleLayout.wrap)
   skin.titleLayout=nil
  end
 end
 if active and arrow.title then
  arrow.title:SetWidth(160); arrow.title:SetHeight(0); arrow.title:SetWordWrap(true)
 end
end
