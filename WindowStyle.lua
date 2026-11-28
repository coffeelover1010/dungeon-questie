local _, A = ...
function A.WindowClose(parent)
 local b=CreateFrame("Button",nil,parent); b:SetSize(30,28); b:SetPoint("TOPRIGHT",-20,-21)
 local hover=b:CreateTexture(nil,"BACKGROUND"); hover:SetAllPoints(); hover:SetColorTexture(1,0.82,0.35,0.12); hover:Hide()
 local mark=b:CreateFontString(nil,"OVERLAY","GameFontNormal")
 mark:SetFont("Fonts\\FRIZQT__.TTF",18,""); mark:SetPoint("CENTER",0,1); mark:SetText("×"); mark:SetTextColor(1,0.82,0.35)
 b:SetScript("OnClick",function() parent:Hide() end)
 b:SetScript("OnEnter",function(self) hover:Show(); GameTooltip:SetOwner(self,"ANCHOR_LEFT"); GameTooltip:AddLine("Close",1,0.82,0.35); GameTooltip:Show() end)
 b:SetScript("OnLeave",function() hover:Hide(); GameTooltip:Hide() end)
 return b
end
