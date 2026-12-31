local UI=KikitaUI

function UI.Check(parent,label,checked,onChange,radio)
    local row=UI.Frame("Frame",nil,parent)
    row:SetSize(300,26)
    local btn=UI.Frame("Button",nil,row)
    btn:SetSize(18,18);btn:SetPoint("LEFT",2,0)
    local icon=btn:CreateTexture(nil,"OVERLAY")
    icon:SetSize(radio and 8 or 14,radio and 8 or 14);icon:SetPoint("CENTER")
    icon:SetTexture(radio and UI.MEDIA.."circle" or "Interface\\Buttons\\UI-CheckBox-Check")
    local text=UI.Label(row,label,12,nil,"GameFontHighlightSmall")
    text:SetPoint("LEFT",btn,"RIGHT",8,0)
    local value=checked and true or false
    local hover=false
    local function paint()
        local p=UI.Pal()
        UI.Surface(btn,radio and 9 or 4,value and p.accent or p.bgInput,hover and p.accentBd or p.bdStrong)
        if radio then icon:SetTexture(UI.IsNative() and UI.WHITE or UI.MEDIA.."circle") end
        if value then icon:Show() else icon:Hide() end
    end
    UI.OnTheme(btn,paint)
    btn:SetHitRectInsets(0,-math.max(80,(text:GetStringWidth() or 0)+14),-3,-3)
    btn:SetScript("OnEnter",function() hover=true;paint() end)
    btn:SetScript("OnLeave",function() hover=false;paint() end)
    btn:SetScript("OnClick",function()
        UI.CloseAllMenus()
        if not radio or not value then
            value=radio and true or not value;paint()
            if onChange then onChange(value) end
        end
    end)
    row.SetChecked=function(_,v) value=v and true or false;paint() end
    row.GetChecked=function() return value end
    return row
end
function UI.Radio(parent,label,checked,onChange)
    return UI.Check(parent,label,checked,onChange,true)
end

local function slider(parent,width,label,minV,maxV,step,lo,hi,onChange)
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width,48)
    local title=UI.Label(frame,label,13,nil,"GameFontHighlightSmall")
    title:SetPoint("TOPLEFT",0,0)
    local badge=UI.Frame("Frame",nil,frame)
    badge:SetSize(64,20);badge:SetPoint("TOPRIGHT",0,1)
    local value=UI.Label(badge,"",11,nil,"GameFontHighlightSmall")
    value:SetPoint("CENTER")
    local bar=UI.Frame("Frame",nil,frame)
    bar:SetSize(width,28);bar:SetPoint("BOTTOMLEFT",0,0)
    local track=bar:CreateTexture(nil,"BACKGROUND")
    track:SetHeight(5);track:SetPoint("LEFT",8,0);track:SetPoint("RIGHT",-8,0)
    local fill=bar:CreateTexture(nil,"BORDER")
    fill:SetHeight(5)
    local function thumb()
        local b=UI.Frame("Button",nil,bar)
        b:SetSize(16,16)
        local tex=b:CreateTexture(nil,"OVERLAY")
        tex:SetAllPoints();tex:SetTexture(UI.MEDIA.."circle")
        b.tex=tex
        return b
    end
    local lower=thumb()
    local upper=hi and thumb() or nil
    local function clamp(v)
        return math.max(minV,math.min(maxV,math.floor((v-minV)/step+0.5)*step+minV))
    end
    lo=clamp(lo or minV);if hi then hi=math.max(lo,clamp(hi)) end
    local function x(v) return (v-minV)/math.max(1,maxV-minV)*(width-16) end
    local function sync()
        local a=upper and x(lo) or 0
        local b=upper and x(hi) or x(lo)
        lower:ClearAllPoints();lower:SetPoint("LEFT",bar,"LEFT",x(lo),0)
        if upper then upper:ClearAllPoints();upper:SetPoint("LEFT",bar,"LEFT",x(hi),0) end
        fill:ClearAllPoints();fill:SetPoint("LEFT",bar,"LEFT",a+8,0);fill:SetWidth(math.max(1,b-a))
        value:SetText(upper and (tostring(lo).."-"..tostring(hi)) or tostring(lo))
    end
    local function paint()
        local p=UI.Pal()
        UI.Surface(badge,9,p.bgDialog,p.bdSubtle)
        UI.SetSolid(track,p.bdSubtle);UI.SetSolid(fill,p.accent)
        for _,b in ipairs(upper and {lower,upper} or {lower}) do
            b.tex:SetTexture(UI.IsNative() and "Interface\\Buttons\\UI-SliderBar-Button-Horizontal" or UI.MEDIA.."circle")
            b.tex:SetVertexColor(p.accent[1],p.accent[2],p.accent[3],1)
        end
    end
    local function update(which)
        local left=bar:GetLeft()
        if not left then return end
        local cx=GetCursorPosition()/bar:GetEffectiveScale()
        local pct=math.max(0,math.min(1,(cx-left-8)/math.max(1,width-16)))
        local v=clamp(minV+pct*(maxV-minV))
        local a,b=lo,hi
        if upper and lo==hi and v<lo then lo=v
        elseif upper and lo==hi and v>hi then hi=v
        elseif which==upper and upper then hi=math.max(lo,v)
        else lo=upper and math.min(v,hi) or v end
        if lo~=a or hi~=b then
            sync()
            if onChange then if upper then onChange(lo,hi) else onChange(lo) end end
        end
    end
    for _,b in ipairs(upper and {lower,upper} or {lower}) do
        b:SetScript("OnMouseDown",function(self) update(self);self:SetScript("OnUpdate",function() update(self) end) end)
        b:SetScript("OnMouseUp",function(self) self:SetScript("OnUpdate",nil) end)
        b:HookScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)
    end
    bar:EnableMouse(true)
    bar:SetScript("OnMouseDown",function()
        if not upper then update(lower)
        else
            local left=bar:GetLeft()
            if not left then return end
            local cx=GetCursorPosition()/bar:GetEffectiveScale()-left-8
            update(math.abs(cx-x(lo))<math.abs(cx-x(hi)) and lower or upper)
        end
    end)
    UI.OnTheme(frame,paint)
    sync()
    if upper then
        frame.SetValues=function(_,a,b) lo=clamp(a);hi=math.max(lo,clamp(b));sync() end
        frame.GetValues=function() return lo,hi end
    else
        frame.SetValue=function(_,v) lo=clamp(v);sync() end
        frame.GetValue=function() return lo end
    end
    return frame
end
function UI.Slider(parent,width,label,minV,maxV,step,value,onChange)
    return slider(parent,width,label,minV,maxV,step,value,nil,onChange)
end
function UI.RangeSlider(parent,width,label,minV,maxV,lo,hi,onChange)
    return slider(parent,width,label,minV,maxV,1,lo,hi,onChange)
end
UI.UI_Check=UI.Check;UI.UI_Slider=UI.Slider;UI.UI_RangeSlider=UI.RangeSlider
