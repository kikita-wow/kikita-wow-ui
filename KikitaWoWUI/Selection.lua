local UI=KikitaUI

function UI.Check(parent,label,checked,onChange,radio)
    local row=UI.Frame("Frame",nil,parent)
    row:SetSize(300,24)
    local native=UI.Frame("CheckButton",UI.NextName("Check"),row,radio and "UIRadioButtonTemplate" or "UICheckButtonTemplate")
    native._kuiStock=true
    native:SetSize(24,24);native:SetPoint("LEFT",row,"LEFT",0,0)
    local btn=UI.Frame("Button",nil,row)
    btn:SetSize(18,18);btn:SetPoint("LEFT",row,"LEFT",2,0)
    local icon=btn:CreateTexture(nil,"OVERLAY")
    icon:SetSize(radio and 8 or 16,radio and 8 or 16)
    icon:SetPoint("CENTER",btn,"CENTER",0,0)
    local text=UI.Label(row,label,12,nil,"GameFontHighlightSmall")
    text:SetPoint("LEFT",row,"LEFT",28,0)
    local value=checked and true or false
    local hover,down=false,false
    local function paint()
        text:ClearAllPoints();text:SetPoint("LEFT",row,"LEFT",UI.IsNative() and 30 or 28,0)
        native:SetChecked(value)
        local hit=math.max(120,(text:GetStringWidth() or 0)+16)
        native:SetHitRectInsets(0,-hit,0,0)
        btn:SetHitRectInsets(0,-hit,-3,-3)
        if UI.IsNative() then
            native:Show();btn:Hide()
            return
        end
        native:Hide();btn:Show()
        local p=UI.Pal()
        local fill=value and p.accent or hover and p.bgElevated or p.bgInput
        UI.DrawRoundedBox(btn,5,fill,value and p.accent or hover and p.accentBd or p.bdStrong)
        UI.BoxVisible(btn,true)
        if icon then
            icon:SetTexture(radio and UI.MEDIA.."circle" or "Interface\\Buttons\\UI-CheckBox-Check")
            if not radio then icon:SetDesaturated(true) end
            icon:SetVertexColor(1,1,1,1)
            if value then icon:Show() else icon:Hide() end
        end
        btn:SetAlpha(down and 0.76 or hover and value and 0.90 or 1)
    end
    local function change(v)
        UI.CloseAllMenus()
        if radio then v=true end
        if value~=v then value=v;paint();if onChange then onChange(value) end end
    end
    native:SetScript("OnClick",function(self)
        if radio and value then self:SetChecked(true);return end
        change(self:GetChecked() and true or false)
    end)
    btn:SetScript("OnClick",function() change(not value) end)
    btn:HookScript("OnEnter",function() hover=true;paint() end)
    btn:HookScript("OnLeave",function() hover=false;down=false;paint() end)
    btn:HookScript("OnMouseDown",function() down=true;paint() end)
    btn:HookScript("OnMouseUp",function() down=false;paint() end)
    row.SetChecked=function(_,v) value=v and true or false;paint() end
    row.GetChecked=function() return value end
    UI.OnTheme(row,paint)
    return row
end
function UI.Radio(parent,label,checked,onChange) return UI.Check(parent,label,checked,onChange,true) end

local function slider(parent,width,label,minV,maxV,step,lo,hi,onChange)
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width,46)
    local title=UI.Label(frame,label,12,"textMain","GameFontNormalSmall")
    title:SetPoint("TOPLEFT",frame,"TOPLEFT",0,0)
    local value=UI.Label(frame,"",12,"textMain","GameFontHighlightSmall")
    value:SetPoint("TOPRIGHT",frame,"TOPRIGHT",0,0)
    local bar=UI.Frame("Frame",nil,frame)
    bar:SetSize(width,24);bar:SetPoint("BOTTOMLEFT",frame,"BOTTOMLEFT",0,0)
    local track=bar:CreateTexture(nil,"BACKGROUND")
    local fill=bar:CreateTexture(nil,"BORDER")
    local nativeBar=UI.Frame("Frame",nil,bar)
    nativeBar:SetAllPoints(bar)
    local nativeSlider
    if hi==nil then
        local name=UI.NextName("Slider")
        nativeSlider=UI.Frame("Slider",name,bar,"OptionsSliderTemplate")
        nativeSlider:SetSize(width,24);nativeSlider:SetPoint("CENTER",bar,"CENTER",0,0)
        nativeSlider:SetMinMaxValues(minV,maxV);nativeSlider:SetValueStep(step)
        for _,suffix in ipairs({"Low","High","Text"}) do
            local region=_G[name..suffix]
            if region then region:Hide() end
        end
        nativeSlider:Hide()
    end
    local stockBackdrop={
        bgFile="Interface\\Buttons\\UI-SliderBar-Background",
        edgeFile="Interface\\Buttons\\UI-SliderBar-Border",
        tile=true,tileSize=8,edgeSize=8,insets={left=3,right=3,top=7,bottom=7}
    }
    local function thumb()
        local b=UI.Frame("Button",nil,bar)
        local stock=b:CreateTexture(nil,"OVERLAY")
        stock:SetAllPoints(b);stock:SetTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
        local custom=b:CreateTexture(nil,"ARTWORK")
        custom:SetAllPoints(b)
        b.stock=stock;b.custom=custom
        return b
    end
    local lower=thumb()
    local upper=hi and thumb() or nil
    local function clamp(v)
        v=tonumber(v) or minV
        return math.max(minV,math.min(maxV,math.floor((v-minV)/step+0.5)*step+minV))
    end
    lo=clamp(lo);if hi then hi=math.max(lo,clamp(hi)) end
    local function thumbSize() return UI.IsNative() and 24 or 16 end
    local function x(v)
        local n=thumbSize()
        return (v-minV)/math.max(1,maxV-minV)*math.max(0,width-n)
    end
    local settingNative=false
    local function sync()
        local n=thumbSize()
        local function place(b,v)
            b:SetSize(n,n);b:ClearAllPoints();b:SetPoint("LEFT",bar,"LEFT",x(v),0)
        end
        place(lower,lo);if upper then place(upper,hi) end
        local a=upper and x(lo)+n/2 or 4
        local b=upper and x(hi)+n/2 or x(lo)+n/2
        fill:ClearAllPoints();fill:SetPoint("LEFT",bar,"LEFT",a,0);fill:SetWidth(math.max(1,b-a))
        value:SetText(upper and (tostring(lo).."-"..tostring(hi)) or tostring(lo))
        if nativeSlider then
            settingNative=true;nativeSlider:SetValue(lo);settingNative=false
        end
    end
    local function paint()
        if UI.IsNative() then
            if nativeSlider then nativeSlider:Show();nativeBar:Hide()
            else nativeBar:SetBackdrop(stockBackdrop);nativeBar:Show() end
            if track then track:Hide() end
            fill:Hide()
        else
            local p=UI.Pal()
            nativeBar:Hide();if nativeSlider then nativeSlider:Hide() end
            track:Show();track:SetHeight(5)
            track:ClearAllPoints();track:SetPoint("LEFT",bar,"LEFT",0,0);track:SetPoint("RIGHT",bar,"RIGHT",0,0)
            UI.SetSolid(track,p.bdSubtle)
            fill:Show();fill:SetHeight(5);UI.SetSolid(fill,p.accent)
        end
        for _,b in ipairs(upper and {lower,upper} or {lower}) do
            if UI.IsNative() and nativeSlider then
                b:Hide()
            elseif UI.IsNative() then
                b:Show()
                b.stock:Show();if b.custom then b.custom:Hide() end
            else
                b:Show()
                b.stock:Hide();b.custom:SetTexture(UI.MEDIA.."circle");b.custom:Show()
                local p=UI.Pal().accent;b.custom:SetVertexColor(p[1],p[2],p[3],1)
            end
        end
        sync()
    end
    if nativeSlider then
        nativeSlider:SetScript("OnValueChanged",function(_,v)
            if settingNative or not UI.IsNative() then return end
            local nextValue=clamp(v)
            if lo~=nextValue then lo=nextValue;sync();if onChange then onChange(lo) end end
        end)
        frame._kuiNative=nativeSlider
    end
    local dragging,dragWhich=false,nil
    local function update(which)
        local left=bar:GetLeft()
        if not left then return end
        local n=thumbSize()
        local cx=GetCursorPosition()/bar:GetEffectiveScale()
        local pct=math.max(0,math.min(1,(cx-left-n/2)/math.max(1,width-n)))
        local v=clamp(minV+pct*(maxV-minV))
        local a,b=lo,hi
        if dragging then
            which=dragWhich
            if not which and upper then
                which=v<lo and lower or v>hi and upper or nil
                dragWhich=which
            end
            if not which then return end
        end
        if which==upper and upper then hi=math.max(lo,v)
        else lo=upper and math.min(v,hi) or v end
        if lo~=a or hi~=b then
            sync()
            if onChange then if upper then onChange(lo,hi) else onChange(lo) end end
        end
    end
    for _,b in ipairs(upper and {lower,upper} or {lower}) do
        b:SetScript("OnMouseDown",function(self)
            dragging=true;dragWhich=self
            if upper and lo==hi then dragWhich=nil end
            update(self);self:SetScript("OnUpdate",function() update(self) end)
        end)
        b:SetScript("OnMouseUp",function(self) dragging=false;dragWhich=nil;self:SetScript("OnUpdate",nil) end)
        b:HookScript("OnHide",function(self) dragging=false;dragWhich=nil;self:SetScript("OnUpdate",nil) end)
    end
    bar:EnableMouse(true)
    bar:SetScript("OnMouseDown",function()
        local left=bar:GetLeft()
        if not left then return end
        local cx=GetCursorPosition()/bar:GetEffectiveScale()-left-thumbSize()/2
        update(upper and (math.abs(cx-x(lo))<math.abs(cx-x(hi)) and lower or upper) or lower)
    end)
    if upper then
        frame.SetValues=function(_,a,b) lo=clamp(a);hi=math.max(lo,clamp(b));sync() end
        frame.GetValues=function() return lo,hi end
    else
        frame.SetValue=function(_,v) lo=clamp(v);sync() end
        frame.GetValue=function() return lo end
    end
    UI.OnTheme(frame,paint)
    return frame
end
function UI.Slider(parent,width,label,minV,maxV,step,value,onChange)
    return slider(parent,width,label,minV,maxV,step,value,nil,onChange)
end
function UI.RangeSlider(parent,width,label,minV,maxV,lo,hi,onChange)
    return slider(parent,width,label,minV,maxV,1,lo,hi,onChange)
end
UI.UI_Check=UI.Check;UI.UI_Slider=UI.Slider;UI.UI_RangeSlider=UI.RangeSlider
