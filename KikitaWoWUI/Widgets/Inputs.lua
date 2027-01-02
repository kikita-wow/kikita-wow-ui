local UI=KikitaUI

-- The face of the labels; InputBoxTemplate comes with the chat font.
local function labelFace(eb)
    local o=_G.GameFontHighlightSmall
    return (o and o.GetFont and o:GetFont()) or (eb:GetFont())
end

-- Behaviour shared by single and multi line edit boxes.
local function pressed() return IsMouseButtonDown("LeftButton") or IsMouseButtonDown("RightButton") end

local function focusable(box,eb,s,paint)
    -- The client keeps the keyboard in an edit box until Enter or Escape: a
    -- press anywhere else, the game world included, gives it back to the game.
    local held
    eb:SetScript("OnUpdate",function(self)
        if not s.focus then return end
        local down=pressed() and true or false
        if down and not held and not MouseIsOver(box) then self:ClearFocus() end
        held=down
    end)
    eb:SetScript("OnEditFocusGained",function(self) held=true;s.focus=true;UI.State.activeEditBox=self;paint() end)
    eb:SetScript("OnEditFocusLost",function(self)
        s.focus=false
        if UI.State.activeEditBox==self then UI.State.activeEditBox=nil end
        paint()
    end)
    eb:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    box:HookScript("OnHide",function() eb:ClearFocus() end)
end

function UI.ClearAllFocus()
    local eb=UI.State.activeEditBox
    UI.State.activeEditBox=nil
    if eb then eb:ClearFocus() end
end

function UI.Input(parent,width,text,onChange,numeric,size)
    local box=UI.Frame("Frame",nil,parent)
    local h=UI.CtrlH(size)
    box:SetSize(width,h)
    local name=UI.NextName("Edit")
    local eb=UI.Frame("EditBox",name,box,"InputBoxTemplate")
    local pieces={_G[name.."Left"],_G[name.."Middle"],_G[name.."Right"]}
    local font,fontSize,flags=eb:GetFont()
    local r,g,b,a=eb:GetTextColor()
    local s={}
    eb:SetAutoFocus(false)
    if numeric then eb:SetNumeric(true);eb:SetJustifyH("CENTER") end
    eb:SetText(text or "")
    local inset=0
    local function paint()
        local native=UI.IsNative()
        for _,piece in pairs(pieces) do if native then piece:Show() else piece:Hide() end end
        eb:ClearAllPoints()
        if native then
            UI.Isolate(box,"native")
            if box.kuiBackdrop then box:SetBackdrop(nil);box.kuiBackdrop=false end
            eb:SetSize(box:GetWidth()-inset,math.max(20,h-8));eb:SetPoint("LEFT",box,"LEFT",inset+4,0)
            eb:SetTextInsets(4,6,0,0)
            eb:SetFont(font,fontSize,flags or "");eb:SetTextColor(r or 1,g or 1,b or 1,s.error and .7 or a or 1)
            eb:SetShadowOffset(1,-1)
            box:SetAlpha(s.disabled and .5 or 1)
        else
            UI.Isolate(box,"kikita")
            UI.Skins.kikita.field(box,s)
            eb:SetPoint("TOPLEFT",box,"TOPLEFT",11+inset,-4);eb:SetPoint("BOTTOMRIGHT",box,"BOTTOMRIGHT",-11,4)
            eb:SetTextInsets(0,0,0,0);eb:SetFontObject("GameFontHighlightSmall")
            UI.Skins.kikita.font(eb,13,false,labelFace(eb))
            local c=UI.Pal().textMain
            eb:SetTextColor(c[1],c[2],c[3],1);eb:SetShadowOffset(0,0)
        end
    end
    box.Refresh=paint
    box:HookScript("OnSizeChanged",paint)
    focusable(box,eb,s,paint)
    eb:SetScript("OnEnterPressed",function(self) self:ClearFocus();if box.onEnter then box.onEnter(self:GetText()) end end)
    eb:SetScript("OnTextChanged",function(self,user)
        if user and onChange then onChange(self:GetText()) end
        if box.onText then box.onText(self:GetText()) end
    end)
    box.editBox=eb
    for _,method in ipairs({"SetText","GetText","SetFocus","ClearFocus","SetMaxLetters","SetNumeric","HighlightText"}) do
        local key=method
        box[key]=function(_,...) return eb[key](eb,...) end
    end
    box.SetError=function(_,v) s.error=v and true or false;paint() end
    box.SetEnabled=function(_,v)
        s.disabled=not v
        if v then eb:EnableMouse(true) else eb:ClearFocus();eb:EnableMouse(false) end
        paint()
    end
    box.SetLeftInset=function(_,v) inset=v;paint() end
    UI.OnTheme(box,paint)
    return box
end

-- Input with a magnifier, a placeholder and a clear button.
function UI.Search(parent,width,placeholder,onChange)
    local box
    box=UI.Input(parent,width,"",onChange)
    local over=UI.Overlay(box,4)
    local hint=UI.Label(over,placeholder or SEARCH,13,"textMuted","GameFontDisableSmall")
    hint:SetPoint("LEFT",box,"LEFT",35,0)
    local clear=UI.Button(over,{label="x",variant="ghost",width=24,height=22,onClick=function()
        box:SetText("");box:SetFocus()
        if onChange then onChange("") end
    end})
    clear:SetPoint("RIGHT",box,"RIGHT",-3,0)
    local function sync(text)
        if (text or box:GetText() or "")=="" then hint:Show();clear:Hide() else hint:Hide();clear:Show() end
    end
    local _,paint=UI.Widget(over,"search")
    box.onText=sync
    box.clear,box.hint=clear,hint
    box:SetLeftInset(24)
    UI.OnTheme(over,paint)
    sync("")
    return box
end

function UI.TextArea(parent,width,minHeight,maxHeight,text,onChange)
    local box=UI.Frame("Frame",nil,parent)
    box:SetSize(width,minHeight)
    local scroll=UI.Scroll(box,width-16,minHeight-16,6)
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT",11,-9);scroll:SetPoint("BOTTOMRIGHT",-11,9)
    local eb=UI.Frame("EditBox",nil,scroll.scroll)
    eb:SetMultiLine(true);eb:SetAutoFocus(false)
    eb:SetFontObject("GameFontHighlightSmall")
    eb:SetWidth(width-22);eb:SetText(text or "");eb:SetMaxLetters(65536)
    local function resize()
        local lines=1
        for _ in (eb:GetText() or ""):gmatch("\n") do lines=lines+1 end
        box:SetHeight(math.max(minHeight,math.min(maxHeight,lines*16+18)))
        eb:SetWidth(width-22)
        scroll.scroll:UpdateScrollChildRect();scroll:SyncScroll()
        if (scroll.scroll:GetVerticalScrollRange() or 0)>1 then
            eb:SetWidth(width-(UI.Skin().nativeScrollbar and 46 or 33));scroll.scroll:UpdateScrollChildRect()
        end
    end
    local s,paintField=UI.Widget(box,"field")
    local ready=false
    local function paint()
        paintField()
        UI.StockFont(eb,"GameFontHighlightSmall")
        if not UI.IsNative() then
            UI.Skins.kikita.font(eb,12,false,labelFace(eb))
            local c=UI.Pal().textMain
            eb:SetTextColor(c[1],c[2],c[3],1);eb:SetShadowOffset(0,0)
        end
        if ready then resize() end
    end
    focusable(box,eb,s,paint)
    eb:SetScript("OnTextChanged",function(self,user) if user and onChange then onChange(self:GetText()) end;resize() end)
    eb:SetScript("OnCursorChanged",function(_,_,y,_,h)
        if not y or not h then return end
        local sf=scroll.scroll
        local cur=sf:GetVerticalScroll() or 0
        if -y<cur then sf:SetVerticalScroll(math.max(0,-y))
        elseif -y+h>cur+(sf:GetHeight() or 0) then sf:SetVerticalScroll(-y+h-(sf:GetHeight() or 0)) end
    end)
    box.editBox,box.scroll=eb,scroll
    box:EnableMouse(true);box:SetScript("OnMouseDown",function() eb:SetFocus() end)
    scroll:SetContent(eb)
    UI.OnTheme(box,paint)
    ready=true;resize()
    return box
end
