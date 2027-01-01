local UI=KikitaUI

-- The scroll child stays attached to the same ScrollFrame in every theme.
-- UIPanelScrollFrameTemplate supplies the native arrows, track and thumb.
function UI.Scroll(parent,width,height,trackWidth)
    trackWidth=trackWidth or 8
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width or 200,height or 100)
    local sf=UI.Frame("ScrollFrame",UI.NextName("Scroll"),frame,"UIPanelScrollFrameTemplate")
    local bar=_G[sf:GetName().."ScrollBar"]
    local up=_G[sf:GetName().."ScrollBarScrollUpButton"]
    local down=_G[sf:GetName().."ScrollBarScrollDownButton"]
    local track=UI.Frame("Frame",nil,frame)
    track:SetWidth(trackWidth);track:SetPoint("TOPRIGHT",0,-2);track:SetPoint("BOTTOMRIGHT",0,2)
    local thumb=UI.Frame("Button",nil,track)
    thumb:SetWidth(trackWidth);thumb:SetHeight(24)
    frame.scroll,frame.track,frame.thumb=sf,track,thumb
    local s,paint=UI.Widget(frame,"scroll")
    local syncing,mode=false,nil
    local function sync()
        if syncing then return end
        syncing=true
        local max=sf:GetVerticalScrollRange() or 0
        local cur=math.max(0,math.min(max,sf:GetVerticalScroll() or 0))
        local overflow=max>1
        local nextMode=not overflow and "none" or UI.Skin().nativeScrollbar and "native" or "custom"
        if mode~=nextMode then
            mode=nextMode
            sf:ClearAllPoints();sf:SetPoint("TOPLEFT",frame,"TOPLEFT",0,0)
            sf:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",nextMode=="native" and -24 or nextMode=="custom" and -(trackWidth+4) or 0,0)
        end
        sf:EnableMouseWheel(overflow)
        if cur~=(sf:GetVerticalScroll() or 0) then sf:SetVerticalScroll(cur) end
        if bar then
            if nextMode=="native" then
                bar:Show();bar:SetMinMaxValues(0,max);bar:SetValueStep(14)
                if bar:GetValue()~=cur then bar:SetValue(cur) end
                if up then if cur<=.5 then up:Disable() else up:Enable() end end
                if down then if cur>=max-.5 then down:Disable() else down:Enable() end end
            else bar:Hide() end
        end
        if nextMode=="custom" then
            track:Show()
            local h,view=track:GetHeight() or 0,sf:GetHeight() or 0
            local size=math.max(20,math.min(h,h*view/math.max(1,view+max)))
            thumb:SetHeight(size);thumb:ClearAllPoints()
            thumb:SetPoint("TOP",track,"TOP",0,-(h-size)*math.max(0,math.min(1,cur/max)))
        else track:Hide() end
        syncing=false
    end
    local function to(value) sf:SetVerticalScroll(math.max(0,math.min(sf:GetVerticalScrollRange() or 0,value))) end
    if bar then bar:SetScript("OnValueChanged",function(_,v) if not syncing then sf:SetVerticalScroll(v or 0) end end) end
    frame.SetContent=function(_,child) sf:SetScrollChild(child);sf:UpdateScrollChildRect();sync() end
    frame.SyncScroll=sync
    frame.ScrollTo=function(_,value) to(value);sync() end
    sf:SetScript("OnScrollRangeChanged",sync)
    sf:SetScript("OnVerticalScroll",function() sync();if frame.onScroll then frame.onScroll(sf:GetVerticalScroll()) end end)
    sf:SetScript("OnMouseWheel",function(_,delta) to((sf:GetVerticalScroll() or 0)-delta*28);sync() end)
    local function cursor() local _,y=GetCursorPosition();return y/track:GetEffectiveScale() end
    track:EnableMouse(true)
    track:SetScript("OnMouseDown",function()
        local top,h=track:GetTop(),track:GetHeight()-thumb:GetHeight()
        if not top or h<=0 then return end
        to((top-cursor()-thumb:GetHeight()/2)/h*(sf:GetVerticalScrollRange() or 0))
    end)
    local function release(self) self:SetScript("OnUpdate",nil) end
    thumb:HookScript("OnMouseDown",function(self)
        local start,from=cursor(),sf:GetVerticalScroll() or 0
        self:SetScript("OnUpdate",function()
            local h=track:GetHeight()-thumb:GetHeight()
            if h>0 then to(from+(start-cursor())/h*(sf:GetVerticalScrollRange() or 0)) end
        end)
    end)
    thumb:SetScript("OnMouseUp",release)
    thumb:HookScript("OnHide",release)
    thumb:HookScript("OnEnter",function() s.hover=true;paint() end)
    thumb:HookScript("OnLeave",function() s.hover=false;paint() end)
    UI.OnTheme(frame,function() paint();sync() end)
    return frame
end
