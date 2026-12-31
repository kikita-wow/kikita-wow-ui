local UI=KikitaUI

-- A scroll area without Blizzard's arrows or reserved gutter when it fits.
function UI.Scroll(parent,width,height)
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width or 200,height or 100)
    local sf=UI.Frame("ScrollFrame",nil,frame)
    sf:SetPoint("TOPLEFT",0,0);sf:SetPoint("BOTTOMRIGHT",0,0)
    local track=UI.Frame("Frame",nil,frame)
    track:SetWidth(7);track:SetPoint("TOPRIGHT",0,-2);track:SetPoint("BOTTOMRIGHT",0,2)
    local thumb=UI.Frame("Button",nil,track)
    thumb:SetWidth(7);thumb:SetHeight(24)
    local content
    local function paint()
        local p=UI.Pal()
        UI.DrawVPill(track,UI.IsNative() and {0.15,0.15,0.15,1} or p.bdSubtle,"BACKGROUND")
        UI.DrawVPill(thumb,UI.IsNative() and {0.65,0.56,0.34,1} or p.bdStrong,"ARTWORK")
    end
    local function sync()
        local max=sf:GetVerticalScrollRange() or 0
        local cur=sf:GetVerticalScroll() or 0
        if max<=1 then
            track:Hide();sf:ClearAllPoints()
            sf:SetPoint("TOPLEFT",0,0);sf:SetPoint("BOTTOMRIGHT",0,0)
            sf:EnableMouseWheel(false)
            if cur>0 then sf:SetVerticalScroll(0) end
        else
            sf:ClearAllPoints()
            sf:SetPoint("TOPLEFT",0,0);sf:SetPoint("BOTTOMRIGHT",-11,0)
            sf:EnableMouseWheel(true);track:Show()
            local h=track:GetHeight() or 0
            local view=sf:GetHeight() or 0
            local th=math.max(20,math.min(h,h*view/(view+max)))
            thumb:SetHeight(th)
            thumb:ClearAllPoints()
            thumb:SetPoint("TOP",track,"TOP",0,-(h-th)*math.max(0,math.min(1,cur/max)))
        end
    end
    frame.scroll=sf;frame.track=track
    frame.SetContent=function(_,child)
        content=child;sf:SetScrollChild(child);sf:UpdateScrollChildRect();sync()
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
    track:Hide()
    return frame
end

function UI.Input(parent,width,text,onChange,numeric,size)
    local box=UI.Frame("Frame",nil,parent)
    box:SetSize(width,UI.CtrlH(size))
    local eb=UI.Frame("EditBox",nil,box)
    eb:SetPoint("TOPLEFT",10,-4);eb:SetPoint("BOTTOMRIGHT",-10,4)
    eb:SetFontObject("GameFontHighlightSmall")
    eb:SetAutoFocus(false)
    if numeric then eb:SetNumeric(true);eb:SetJustifyH("CENTER") end
    eb:SetText(text or "")
    local function paint()
        local p=UI.Pal()
        UI.Surface(box,7,p.bgInput,eb:HasFocus() and p.accentBd or p.bdStrong)
        local c=UI.IsNative() and {1,1,1} or p.textMain
        eb:SetTextColor(c[1],c[2],c[3],1)
        eb:SetShadowOffset(0,0)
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
    local scroll=UI.Scroll(box,width-16,minHeight-16)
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
        scroll.scroll:UpdateScrollChildRect()
        scroll:SyncScroll()
        if scroll.track:IsShown() then
            eb:SetWidth(width-33)
            scroll.scroll:UpdateScrollChildRect()
        end
    end
    UI.OnTheme(box,function()
        local p=UI.Pal()
        UI.Surface(box,7,p.bgInput,eb:HasFocus() and p.accentBd or p.bdStrong)
        local c=UI.IsNative() and {1,1,1} or p.textMain
        eb:SetTextColor(c[1],c[2],c[3],1);eb:SetShadowOffset(0,0)
    end)
    eb:SetScript("OnEditFocusGained",function(self)
        UI.State.activeEditBox=self
        local p=UI.Pal();UI.Surface(box,7,p.bgInput,p.accentBd)
    end)
    eb:SetScript("OnEditFocusLost",function(self)
        if UI.State.activeEditBox==self then UI.State.activeEditBox=nil end
        local p=UI.Pal();UI.Surface(box,7,p.bgInput,p.bdStrong)
    end)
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
    box:EnableMouse(true)
    box:SetScript("OnMouseDown",function() eb:SetFocus() end)
    box:HookScript("OnHide",function() eb:ClearFocus() end)
    scroll:SetContent(eb);resize()
    return box
end
UI.UI_Input=UI.Input
UI.UI_TextArea=UI.TextArea
