local UI=KikitaUI

-- Check box, radio button and switch: the whole row is clickable.
local function toggle(parent,label,checked,onChange,kind)
    local row=UI.Frame("Button",nil,parent)
    local gap=kind=="switch" and 44 or 24
    local s,paint=UI.Widget(row,"check",{type=kind,checked=checked and true or false})
    row.mark=UI.Frame("Frame",nil,row)
    row.mark:SetPoint("LEFT",row,"LEFT",0,0)
    row.label=UI.Overlay(row,3):CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    row.label.kuiObject="GameFontHighlightSmall"
    row.label:SetText(label or "")
    row.label:SetPoint("LEFT",row,"LEFT",gap,0)
    row:SetSize(gap+math.max(90,row.label:GetStringWidth()+8),24)
    UI.Interactive(row,s,paint)
    row:SetScript("OnClick",function()
        UI.CloseAllMenus()
        local v
        if kind=="radio" then v=true else v=not s.checked end
        if s.checked~=v or s.partial then s.partial=false;s.checked=v;paint();if onChange then onChange(v) end end
    end)
    row.SetChecked=function(_,v) s.checked=v and true or false;s.partial=false;paint() end
    row.SetPartial=function(_,v) s.partial=v and true or false;paint() end
    row.GetChecked=function() return s.checked end
    UI.OnTheme(row,function()
        paint()
        row:SetSize(gap+math.max(90,row.label:GetStringWidth()+8),24)
    end)
    return row
end
function UI.Check(parent,label,checked,onChange,radio) return toggle(parent,label,checked,onChange,radio and "radio" or "check") end
function UI.Radio(parent,label,checked,onChange) return toggle(parent,label,checked,onChange,"radio") end
function UI.Switch(parent,label,checked,onChange) return toggle(parent,label,checked,onChange,"switch") end

-- One and two thumb sliders share geometry; the skin only paints.
local function slider(parent,width,label,minV,maxV,step,lo,hi,onChange)
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width,56)
    local title=UI.Label(frame,label,13,"textMain","GameFontNormalSmall")
    title:SetPoint("LEFT",frame,"TOPLEFT",0,-11)
    local value=UI.Label(frame,"",12,"textMain","GameFontHighlightSmall")
    value:SetPoint("TOPRIGHT",frame,"TOPRIGHT",0,0)
    frame.value=value
    local bar=UI.Frame("Frame",nil,frame)
    bar:SetSize(width,28);bar:SetPoint("BOTTOMLEFT",frame,"BOTTOMLEFT",0,0)
    local s,paint=UI.Widget(frame,"slider",{from=0,to=0})
    frame.bar,frame.thumbs=bar,{}
    local function clamp(v)
        v=tonumber(v) or minV
        return math.max(minV,math.min(maxV,math.floor((v-minV)/step+.5)*step+minV))
    end
    lo=clamp(lo);if hi then hi=math.max(lo,clamp(hi)) end
    local function size() return UI.Skin().thumbSize end
    local function x(v) return (v-minV)/math.max(1,maxV-minV)*math.max(0,width-size()) end
    local function sync()
        local n=size()
        for i,t in ipairs(frame.thumbs) do
            t:SetSize(n,n);t:ClearAllPoints();t:SetPoint("LEFT",bar,"LEFT",x(i==1 and lo or hi),0)
        end
        s.from=hi and x(lo)+n/2 or 0
        s.to=(hi and x(hi) or x(lo))+n/2
        value:SetText(hi and (lo.."–"..hi) or tostring(lo))
        paint()
    end
    local function notify() if onChange then onChange(lo,hi) end end
    local dragging
    local function update(which)
        local left=bar:GetLeft()
        if not left or s.disabled then return end
        local n=size()
        local cx=GetCursorPosition()/bar:GetEffectiveScale()
        local v=clamp(minV+math.max(0,math.min(1,(cx-left-n/2)/math.max(1,width-n)))*(maxV-minV))
        local a,b=lo,hi
        -- Both thumbs on one value: the drag direction picks which one moves.
        if dragging=="either" then
            if v<lo then dragging=1 elseif v>hi then dragging=2 else return end
        end
        which=dragging or which
        if which==2 then hi=math.max(lo,v) else lo=hi and math.min(v,hi) or v end
        if lo~=a or hi~=b then sync();notify() end
    end
    local function release(self) dragging=nil;self:SetScript("OnUpdate",nil) end
    for i=1,hi and 2 or 1 do
        local t=UI.Frame("Button",nil,bar)
        t:SetFrameLevel(bar:GetFrameLevel()+3)
        t:HookScript("OnMouseDown",function(self)
            if s.disabled then return end
            dragging=(hi and lo==hi) and "either" or i
            update(i);self:SetScript("OnUpdate",function() update(i) end)
        end)
        t:SetScript("OnMouseUp",release)
        t:HookScript("OnHide",release)
        frame.thumbs[i]=t
    end
    bar:EnableMouse(true)
    bar:SetScript("OnMouseDown",function()
        local left=bar:GetLeft()
        if not left then return end
        local cx=GetCursorPosition()/bar:GetEffectiveScale()-left-size()/2
        update(hi and (math.abs(cx-x(lo))>=math.abs(cx-x(hi))) and 2 or 1)
    end)
    -- Mouse wheel moves a single slider by one step.
    if not hi then
        bar:EnableMouseWheel(true)
        bar:SetScript("OnMouseWheel",function(_,delta)
            if s.disabled then return end
            local v=clamp(lo+(delta>0 and step or -step))
            if v~=lo then lo=v;sync();notify() end
        end)
        frame.SetValue=function(_,v) lo=clamp(v);sync() end
        frame.GetValue=function() return lo end
    else
        frame.SetValues=function(_,a,b) lo=clamp(a);hi=math.max(lo,clamp(b));sync() end
        frame.GetValues=function() return lo,hi end
    end
    frame.SetEnabled=function(_,v) s.disabled=not v;paint() end
    UI.OnTheme(frame,sync)
    return frame
end
function UI.Slider(parent,width,label,minV,maxV,step,value,onChange)
    return slider(parent,width,label,minV,maxV,step,value,nil,onChange)
end
function UI.RangeSlider(parent,width,label,minV,maxV,lo,hi,onChange)
    return slider(parent,width,label,minV,maxV,1,lo,hi,onChange)
end
