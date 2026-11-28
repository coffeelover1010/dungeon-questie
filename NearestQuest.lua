local CreateFrame = ForeverButtonControls and ForeverButtonControls:Factory("DungeonGuideForever","Dungeon Questie","NearestQuest",false) or function(...) return _G.CreateFrame(...) end
local _, A = ...
local N=A.Navigation
local Q={}; A.NearestQuest=Q
local function world(p)
 if not p or not C_Map or type(C_Map.GetWorldPosFromMapPos)~="function" then return end
 local vector=CreateVector2D and CreateVector2D(p.x,p.y) or {x=p.x,y=p.y}
 local ok,continent,pos=pcall(C_Map.GetWorldPosFromMapPos,p.map,vector)
 if ok and continent and pos and type(pos.x)=="number" and type(pos.y)=="number" then return continent,pos.x,pos.y end
end
local panel
local function label(parent,x,y,width,size)
 local t=parent:CreateFontString(nil,"OVERLAY","GameFontNormal")
 t:SetPoint("TOPLEFT",x,y); t:SetWidth(width); t:SetJustifyH("LEFT")
 t:SetFont("Fonts\\FRIZQT__.TTF",size or 12,"")
 t:SetTextColor(0.22,0.15,0.09)
 return t
end
local function button(parent,title,width,x,y,action)
 local b=CreateFrame("Button",nil,parent); b:SetSize(width,24); b:SetPoint("TOPLEFT",x,y)
 local caption=label(b,0,-4,width,12); caption:SetJustifyH("CENTER"); caption:SetText(title)
 local hover=b:CreateTexture(nil,"BACKGROUND"); hover:SetAllPoints(); hover:SetColorTexture(0.45,0.25,0.05,0.16); hover:Hide()
 b:SetScript("OnEnter",function() hover:Show() end)
 b:SetScript("OnLeave",function() hover:Hide() end)
 b:SetScript("OnClick",action)
 return b
end
function Q.Refresh()
 if not panel or not panel:IsShown() then return end
 if Q.mode=="turnin" then Q.entries,Q.note=Q.Find("turnin") end
 panel.note:SetText(Q.note or ""); panel.note:SetShown(not Q.entries or #Q.entries==0)
 for i,row in ipairs(panel.rows) do
  local e=Q.entries and Q.entries[i]; row.entry=e; row:SetShown(e~=nil)
  if e then
   local picked=A.log[e.step.id]~=nil
   local done=A.Completed(e.step.id)==true
   local level=e.step.level
   row.title:SetText("["..(level and level>0 and level or "?").."] "..e.step.name)
   row.subtitle:SetText((Q.mode=="turnin" and "Ready to hand in" or done and "Turned in" or picked and "Picked up" or "To pick up").."  |  "..e.destination.dungeon.."  |  "..(e.destination.target.pin.zone or ""))
   row.icon:SetTexture(Q.mode=="turnin" and "Interface\\GossipFrame\\ActiveQuestIcon" or "Interface\\GossipFrame\\AvailableQuestIcon")
   row.icon:SetDesaturated(not picked)
   row.icon:SetAlpha(picked and 1 or 0.4)
   row.tip=e.step.name..(e.step.minLevel and ("\nRequires level "..e.step.minLevel) or "").."\n"..(Q.mode=="turnin" and "Ready to hand in" or done and "Turned in" or picked and "Picked up" or "To pick up")
  end
 end
end
local function create()
 if panel then return end
 panel=CreateFrame("Frame","DungeonQuestieNearestQuests",UIParent,"BackdropTemplate"); A.nearestQuestWindow=panel
 panel:SetSize(700,600); panel:SetPoint("CENTER"); panel:SetFrameStrata("DIALOG"); panel:SetFrameLevel(210); panel:SetClampedToScreen(true)
 panel:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",tile=true,tileSize=32,edgeSize=32,insets={left=8,right=8,top=8,bottom=8}})
 local parchment=panel:CreateTexture(nil,"BACKGROUND",nil,1)
 parchment:SetPoint("TOPLEFT",12,-72); parchment:SetPoint("BOTTOMRIGHT",-12,12); parchment:SetAtlas("QuestBG-Parchment")
 local line=panel:CreateTexture(nil,"ARTWORK")
 line:SetPoint("TOPLEFT",12,-71); line:SetPoint("TOPRIGHT",-12,-71); line:SetHeight(1); line:SetColorTexture(0.65,0.44,0.16,0.85)
 panel:EnableMouse(true); panel:SetMovable(true); panel:RegisterForDrag("LeftButton")
 panel:SetScript("OnDragStart",function(self) self:StartMoving() end)
 panel:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
 local headerBase=panel:CreateTexture(nil,"BACKGROUND",nil,2)
 headerBase:SetPoint("TOPLEFT",12,-12); headerBase:SetPoint("TOPRIGHT",-12,-12); headerBase:SetHeight(58); headerBase:SetColorTexture(0.055,0.035,0.02,1)
 local header=panel:CreateTexture(nil,"BACKGROUND",nil,3)
 header:SetAllPoints(headerBase); header:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Background"); header:SetVertexColor(0.65,0.48,0.3,1)
 local title=label(panel,23,-27,620,15); panel.title=title; title:SetText("Closest quests"); title:SetTextColor(1,0.82,0.35); title:SetShadowOffset(1,-1)
 panel.note=label(panel,22,-48,635,11); panel.note:SetTextColor(0.82,0.77,0.65)
 panel.pickups=button(panel,"Pickups",90,22,-76,function() Q.Open(true,"pickup") end)
 panel.handins=button(panel,"Hand-ins",90,115,-76,function() Q.Open(true,"turnin") end)
 panel.legend=label(panel,215,-82,360,11)
 button(panel,"Refresh",100,578,-76,function() Q.Open(true) end)
 A.WindowClose(panel)
 panel.rows={}
 for i=1,8 do
  local row=CreateFrame("Button",nil,panel); row:SetSize(660,55); row:SetPoint("TOPLEFT",18,-105-(i-1)*59)
  row:RegisterForClicks("LeftButtonUp")
  local bg=row:CreateTexture(nil,"BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(1,0.88,0.56,i%2==0 and 0.22 or 0.4)
  local hover=row:CreateTexture(nil,"HIGHLIGHT"); hover:SetAllPoints(); hover:SetColorTexture(0.45,0.25,0.05,0.16)
  row.icon=row:CreateTexture(nil,"ARTWORK"); row.icon:SetSize(28,28); row.icon:SetPoint("LEFT",10,0)
  row.title=label(row,50,-7,545,13); row.title:SetHeight(19)
  row.subtitle=label(row,50,-30,545,10); row.subtitle:SetHeight(16)
  local arrow=label(row,610,-19,40,12); arrow:SetJustifyH("CENTER"); arrow:SetText(">")
  row:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:AddLine(self.tip or "",1,1,1,true); GameTooltip:Show() end)
  row:SetScript("OnLeave",function() GameTooltip:Hide() end)
  row:SetScript("OnClick",function()
   if not row.entry then return end
   panel:Hide(); GameTooltip:Hide()
   A.SelectQuest(row.entry.quest); A.ShowCompactQuestPage(true)
  end)
  panel.rows[i]=row
 end
 tinsert(UISpecialFrames,"DungeonQuestieNearestQuests")
 panel:Hide()
end
function Q.Open(recalculate,mode)
 mode=mode or Q.mode or "pickup"
 if mode~=Q.mode then recalculate=true end
 Q.mode=mode
 A.Scan(); create()
 panel.title:SetText(mode=="turnin" and "Closest hand-ins" or "Closest quests")
 panel.legend:SetText(mode=="turnin" and "Gold ? = ready to hand in" or "")
 -- Keep the eight results while collecting, so accepted quest icons turn gold.
 -- Reopening updates status; explicit refresh ranks from the new position.
 if recalculate or not Q.entries then Q.entries,Q.note=Q.Find(Q.mode) end
 panel.note:SetText(Q.note or ""); panel.note:SetShown(not Q.entries or #Q.entries==0)
 panel:Show(); Q.Refresh()
end
-- Missing client ranges are not evidence that a dungeon is outleveled.
function Q.Dungeon(q,level,ranges)
 for _,dungeon in ipairs(q.dungeons or {}) do
  if ranges[dungeon]==nil then
   local high
   if A.GroupActivities and A.recruit and C_LFGList then
    local ok,ids=pcall(A.GroupActivities,dungeon)
    if ok then
     local valid,low,maximum=pcall(A.recruit.SuggestedRange,A.recruit,ids)
     if valid then high=maximum end
    end
   end
   ranges[dungeon]=high or false
  end
  if not ranges[dungeon] or level<=ranges[dungeon] then return dungeon end
 end
end
function Q.Find(mode)
 local handins=mode=="turnin"
 local from=N.Position()
 if not from then return nil,"Your location is unavailable. Try again outdoors." end
 A.LoadLocations()
 local continent,x,y=world(from)
 local byStep={}
 local level=UnitLevel("player")
 local ranges={}
 for _,q in ipairs(A.quests) do
  local dungeon=handins and q.dungeons and q.dungeons[1] or Q.Dungeon(q,level,ranges)
  if dungeon and (handins or (not A.Restriction(q) and A.ChecklistVisible(q)))
   and A.Completed(q.id)==false then
   local step,phase=A.WalkStep(q)
   local picked=A.log[step.id]~=nil
   if (handins and picked and A.log[step.id].complete) or (not handins and (picked or (phase=="pickup" and (A.Availability(step.id)==true or (step.minLevel and step.minLevel<=level and not A.WalkRestriction(step)))))) then
    local target
    if handins then
     local record=(A.walkthroughs or {})[step.id] or step
     local known=A.byID[step.id] or step
     local pin=step.turninPin or record.turninPin or known.turninPin
     if pin then target={id=step.id,name=step.name,pin=pin} end
    elseif picked then
     -- Rank accepted quests by their pickup, never their current objective or hand-in.
     local record=(A.walkthroughs or {})[step.id] or step
     local known=A.byID[step.id] or step
     local pin=step.pin or record.pin or known.pin
     if pin and not (step.pickupInside or record.pickupInside or known.pickupInside) then
      target={id=step.id,name=step.name,pin=pin}
     end
    else target=A.MapLocation(q) end
    if target and target.id==step.id and (handins or target.pin.kind==nil or target.pin.kind=="pickup") then
     local locations={target.pin}
     local p=target.pin
     if p.entity and p.entityID then
      for _,pin in ipairs(A.EntityLocations(p.entity,p.entityID,p.kind)) do
       if pin.kind~="entrance" then locations[#locations+1]=pin end
      end
     end
     for _,pin in ipairs(locations) do
      local t={id=step.id,name=step.name,pin=pin,mapOnly=true,explicit=true}
      local d=N.Destination(t,dungeon)
      if d then
       local c,px,py=world(d)
       local value
       if continent and c==continent then value=(px-x)^2+(py-y)^2
       elseif not continent and d.map==from.map then value=(d.x-from.x)^2+(d.y-from.y)^2 end
       local best=byStep[step.id]
       if value and (not best or value<best.distance or (value==best.distance and q.id<best.quest.id)) then
        byStep[step.id]={quest=q,step=step,destination=d,localOnly=not continent,distance=value}
       end
      end
     end
    end
   end
  end
 end
 local results={}
 for _,entry in pairs(byStep) do results[#results+1]=entry end
 table.sort(results,function(a,b)
  if a.distance==b.distance then return a.step.id<b.step.id end
  return a.distance<b.distance
 end)
 while #results>8 do table.remove(results) end
 if handins then return results,#results==0 and "No ready hand-ins with known locations nearby." or "Nearby hand-ins" end
 return results,#results==0 and "No quest pickups found nearby." or (continent and "Nearby quest pickups" or "Quest pickups in this zone")
end
