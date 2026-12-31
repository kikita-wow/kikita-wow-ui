local UI=KikitaUI

-- The scroll child stays attached to the same ScrollFrame for every theme.
-- UIPanelScrollFrameTemplate supplies the native arrows, track and thumb.
function UI.Scroll(parent,width,height,trackWidth)
    trackWidth=trackWidth or 8
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width or 200,height or 100)
    local sf=UI.Frame("ScrollFrame",UI.NextName("Scroll"),frame,"UIPanelScrollFrameTemplate")
    local native=_G[sf:GetName().."ScrollBar"]
    local up=_G[sf:GetName().."ScrollBarScrollUpButton"]
    local dn=_G[sf:GetName().."ScrollBarScrollDownButton"]
    local track=UI.Frame("Frame",nil,frame)
    track:SetWidth(trackWidth);track:SetPoint("TOPRIGHT",0,-2);track:SetPoint("BOTTOMRIGHT",0,2)
    local thumb=UI.Frame("Button",nil,track)
    thumb:SetWidth(trackWidth);thumb:SetHeight(24)
    local syncing,mode=false,nil
    local function sync()
        if syncing then return end
        syncing=true
        local max=sf:GetVerticalScrollRange() or 0
        local cur=math.max(0,math.min(max,sf:GetVerticalScroll() or 0))
        local nativeMode=UI.IsNative()
        local overflow=max>1
        local nextMode=not overflow and "none" or nativeMode and "native" or "custom"
        if mode~=nextMode then
            mode=nextMode
            sf:ClearAllPoints();sf:SetPoint("TOPLEFT",frame,"TOPLEFT",0,0)
            sf:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",nextMode=="native" and -24 or nextMode=="custom" and -(trackWidth+4) or 0,0)
        end
        sf:EnableMouseWheel(overflow)
        if cur~=(sf:GetVerticalScroll() or 0) then sf:SetVerticalScroll(cur) end
        if native then
            if nextMode=="native" then
                native:Show();native:SetMinMaxValues(0,max);native:SetValueStep(14)
                if native:GetValue()~=cur then native:SetValue(cur) end
                if up then if cur<=0.5 then up:Disable() else up:Enable() end end
                if dn then if cur>=max-0.5 then dn:Disable() else dn:Enable() end end
            else native:Hide() end
        end
        if nextMode=="custom" then
            track:Show()
            local h=track:GetHeight() or 0
            local view=sf:GetHeight() or 0
            local th=math.max(20,math.min(h,h*view/math.max(1,view+max)))
            thumb:SetHeight(th);thumb:ClearAllPoints()
            thumb:SetPoint("TOP",track,"TOP",0,-(h-th)*math.max(0,math.min(1,cur/max)))
        else track:Hide() end
        syncing=false
    end
    if native then
        native:SetScript("OnValueChanged",function(_,v)
            if not syncing then sf:SetVerticalScroll(v or 0) end
        end)
    end
    local function paint()
        if not UI.IsNative() then
            local p=UI.Pal()
            UI.DrawVPill(track,p.bdSubtle,"BACKGROUND")
            UI.DrawVPill(thumb,p.bdStrong,"ARTWORK")
        end
        sync()
    end
    frame.scroll=sf;frame.track=track;frame._kuiNative=native
    frame.SetContent=function(_,child)
        sf:SetScrollChild(child);sf:UpdateScrollChildRect();sync()
    end
    frame.SyncScroll=sync
    sf:SetScript("OnScrollRangeChanged",sync)
    sf:SetScript("OnVerticalScroll",sync)
    sf:SetScript("OnMouseWheel",function(_,delta)
        sf:SetVerticalScroll(math.max(0,math.min(sf:GetVerticalScrollRange() or 0,(sf:GetVerticalScroll() or 0)-delta*28)))
        sync()
    end)
    track:EnableMouse(true)
    track:SetScript("OnMouseDown",function()
        local top=track:GetTop()
        local h=track:GetHeight()-thumb:GetHeight()
        if not top or h<=0 then return end
        local _,y=GetCursorPosition();y=y/track:GetEffectiveScale()
        sf:SetVerticalScroll(math.max(0,math.min(1,(top-y-thumb:GetHeight()/2)/h))*(sf:GetVerticalScrollRange() or 0))
    end)
    thumb:SetScript("OnMouseDown",function(self)
        local _,y=GetCursorPosition()
        local start=y/track:GetEffectiveScale()
        local scroll=sf:GetVerticalScroll() or 0
        self:SetScript("OnUpdate",function()
            local h=track:GetHeight()-thumb:GetHeight()
            if h<=0 then return end
            local _,now=GetCursorPosition()
            local value=scroll+(start-now/track:GetEffectiveScale())/h*(sf:GetVerticalScrollRange() or 0)
            sf:SetVerticalScroll(math.max(0,math.min(sf:GetVerticalScrollRange() or 0,value)))
        end)
    end)
    thumb:SetScript("OnMouseUp",function(self) self:SetScript("OnUpdate",nil) end)
    thumb:HookScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)
    UI.OnTheme(frame,paint)
    return frame
end

function UI.Input(parent,width,text,onChange,numeric,size)
    local box=UI.Frame("Frame",nil,parent)
    local h=UI.CtrlH(size)
    box:SetSize(width,h)
    local name=UI.NextName("Edit")
    local eb=UI.Frame("EditBox",name,box,"InputBoxTemplate")
    local pieces={_G[name.."Left"],_G[name.."Middle"],_G[name.."Right"]}
    local font,fs,flags=eb:GetFont()
    local r,g,b,a=eb:GetTextColor()
    local sx,sy=eb:GetShadowOffset()
    eb:SetAutoFocus(false)
    if numeric then eb:SetNumeric(true);eb:SetJustifyH("CENTER") end
    eb:SetText(text or "")
    local function paint()
        local native=UI.IsNative()
        for _,t in pairs(pieces) do if native then t:Show() else t:Hide() end end
        eb:ClearAllPoints()
        if native then
            box:SetBackdrop(nil);UI.BoxVisible(box,false)
            eb:SetSize(width,math.max(20,h-8));eb:SetPoint("CENTER",box,"CENTER",0,0)
            eb:SetTextInsets(6,6,0,0)
            eb:SetFont(font,fs,flags or "");eb:SetTextColor(r or 1,g or 1,b or 1,a or 1)
            eb:SetShadowOffset(sx or 0,sy or 0)
        else
            local p=UI.Pal()
            UI.Surface(box,7,p.bgInput,eb:HasFocus() and p.accentBd or p.bdStrong)
            eb:SetPoint("TOPLEFT",box,"TOPLEFT",9,-4);eb:SetPoint("BOTTOMRIGHT",box,"BOTTOMRIGHT",-9,4)
            eb:SetTextInsets(0,0,0,0);eb:SetFontObject("GameFontHighlightSmall")
            eb:SetTextColor(p.textMain[1],p.textMain[2],p.textMain[3],1);eb:SetShadowOffset(0,0)
        end
    end
    UI.OnTheme(box,paint)
    eb:SetScript("OnEditFocusGained",function(self) UI.State.activeEditBox=self;paint() end)
    eb:SetScript("OnEditFocusLost",function(self) if UI.State.activeEditBox==self then UI.State.activeEditBox=nil end;paint() end)
    eb:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    eb:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
    eb:SetScript("OnTextChanged",function(self,user) if user and onChange then onChange(self:GetText()) end end)
    box.editBox=eb
    for _,method in ipairs({"SetText","GetText","SetFocus","ClearFocus","SetMaxLetters","SetNumeric","HighlightText"}) do
        local name=method
        box[name]=function(_,...) return eb[name](eb,...) end
    end
    box:HookScript("OnHide",function() eb:ClearFocus() end)
    return box
end

function UI.TextArea(parent,width,minHeight,maxHeight,text,onChange)
    local box=UI.Frame("Frame",nil,parent)
    box:SetSize(width,minHeight)
    local scroll=UI.Scroll(box,width-16,minHeight-16,6)
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT",8,-8);scroll:SetPoint("BOTTOMRIGHT",-8,8)
    local eb=UI.Frame("EditBox",nil,scroll.scroll)
    eb:SetMultiLine(true);eb:SetAutoFocus(false)
    eb:SetFontObject("GameFontHighlightSmall")
    eb:SetWidth(width-22);eb:SetText(text or "");eb:SetMaxLetters(65536)
    local function resize()
        local raw=eb:GetText() or ""
        local lines=1
        for _ in raw:gmatch("\n") do lines=lines+1 end
        box:SetHeight(math.max(minHeight,math.min(maxHeight,lines*15+18)))
        eb:SetWidth(width-22)
        scroll.scroll:UpdateScrollChildRect();scroll:SyncScroll()
        if (scroll.scroll:GetVerticalScrollRange() or 0)>1 then
            eb:SetWidth(width-(UI.IsNative() and 46 or 33));scroll.scroll:UpdateScrollChildRect()
        end
    end
    local function paint()
        local p=UI.Pal()
        UI.Surface(box,7,p.bgInput,eb:HasFocus() and p.accentBd or p.bdStrong)
        if UI.IsNative() then
            eb:SetFontObject("GameFontHighlightSmall")
        else
            eb:SetFontObject("GameFontHighlightSmall")
            eb:SetTextColor(p.textMain[1],p.textMain[2],p.textMain[3],1);eb:SetShadowOffset(0,0)
        end
    end
    local ready=false
    UI.OnTheme(box,function() paint();if ready then resize() end end)
    eb:SetScript("OnEditFocusGained",function(self) UI.State.activeEditBox=self;paint() end)
    eb:SetScript("OnEditFocusLost",function(self) if UI.State.activeEditBox==self then UI.State.activeEditBox=nil end;paint() end)
    eb:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    eb:SetScript("OnTextChanged",function(self,user) if user and onChange then onChange(self:GetText()) end;resize() end)
    eb:SetScript("OnCursorChanged",function(_,_,y,_,h)
        if not y or not h then return end
        local sf=scroll.scroll
        local cur=sf:GetVerticalScroll() or 0
        if -y<cur then sf:SetVerticalScroll(math.max(0,-y))
        elseif -y+h>cur+(sf:GetHeight() or 0) then sf:SetVerticalScroll(-y+h-(sf:GetHeight() or 0)) end
    end)
    box.editBox=eb;box.scroll=scroll
    box:EnableMouse(true);box:SetScript("OnMouseDown",function() eb:SetFocus() end)
    box:HookScript("OnHide",function() eb:ClearFocus() end)
    scroll:SetContent(eb);ready=true;resize()
    return box
end
UI.UI_Input=UI.Input;UI.UI_TextArea=UI.TextArea
