local UI=KikitaUI
UI.State.activePopover=nil
function UI.CloseAllMenus()
    local menu=UI.State.activePopover
    UI.State.activePopover=nil
    if menu then menu:Hide() end
    if CloseDropDownMenus then CloseDropDownMenus() end
end
function UI.ClearAllFocus()
    local eb=UI.State.activeEditBox
    UI.State.activeEditBox=nil
    if eb then eb:ClearFocus() end
end

function UI.Dropdown(parent,width,value,onSelect,items)
    local data=items or {}
    local selected=value
    local trigger=UI.Frame("Button",nil,parent)
    trigger:SetSize(width,UI.CtrlH())
    local native=UI.Frame("Frame",UI.NextName("Dropdown"),trigger,"UIDropDownMenuTemplate")
    trigger._kuiNative=native
    UIDropDownMenu_SetWidth(native,math.max(20,width-32))
    native:SetPoint("CENTER",trigger,"CENTER",0,0)
    local label=UI.Label(trigger,"",12,nil,"GameFontHighlightSmall")
    label:SetPoint("LEFT",11,0);label:SetWidth(math.max(20,width-37));label:SetJustifyH("LEFT")
    local arrow=trigger:CreateTexture(nil,"OVERLAY")
    arrow:SetSize(12,12);arrow:SetPoint("RIGHT",-10,0)
    local hover=false
    local function paint()
        if UI.IsNative() then
            UI.BoxVisible(trigger,false);trigger:SetBackdrop(nil)
            label:Hide();arrow:Hide();native:Show()
            return
        end
        native:Hide();label:Show();arrow:Show()
        local p=UI.Pal()
        UI.Surface(trigger,7,p.bgInput,hover and p.accentBd or p.bdStrong)
        arrow:SetTexture(UI.MEDIA.."chevron_down")
        arrow:SetVertexColor(p.textMuted[1],p.textMuted[2],p.textMuted[3],1)
    end
    local function find(nodes,key)
        for _,item in ipairs(nodes) do
            if item.children then
                local result=find(item.children,key)
                if result then return result end
            elseif item.value==key then return item.label end
        end
    end
    local function sync()
        local text=find(data,selected) or tostring(selected or "Выберите")
        label:SetText(text);UIDropDownMenu_SetText(native,text)
    end
    local function choose(key)
        selected=key;sync();UI.CloseAllMenus()
        if onSelect then onSelect(key) end
    end
    UIDropDownMenu_Initialize(native,function(_,level,menuList)
        for _,item in ipairs((level or 1)==1 and data or menuList or {}) do
            local info=UIDropDownMenu_CreateInfo()
            info.text=item.label
            if item.children then
                info.hasArrow=true;info.notCheckable=true;info.menuList=item.children
            else
                info.checked=item.value==selected
                local key=item.value
                info.func=function() choose(key) end
            end
            UIDropDownMenu_AddButton(info,level)
        end
    end)
    local root=UI.Frame("Frame",nil,UIParent)
    root:SetFrameStrata("FULLSCREEN_DIALOG");root:SetClampedToScreen(true);root:Hide()
    local sub=UI.Frame("Frame",nil,UIParent)
    sub:SetFrameStrata("FULLSCREEN_DIALOG");sub:SetFrameLevel(root:GetFrameLevel()+5)
    sub:SetClampedToScreen(true);sub:Hide()
    local function setup(popup)
        local scroll=UI.Scroll(popup,200,100)
        scroll:ClearAllPoints();scroll:SetPoint("TOPLEFT",4,-4);scroll:SetPoint("BOTTOMRIGHT",-4,4)
        local content=UI.Frame("Frame",nil,scroll.scroll)
        scroll:SetContent(content)
        popup.scroll=scroll;popup.content=content;popup.rows={}
        UI.OnTheme(popup,function()
            if UI.IsNative() then UI.BoxVisible(popup,false);popup:SetBackdrop(nil)
            else local p=UI.Pal();UI.Surface(popup,7,p.bgDialog,p.bdStrong) end
        end)
    end
    setup(root);setup(sub)
    local function render(popup,nodes,w)
        popup:SetSize(w,math.min(#nodes*26+8,math.max(60,UIParent:GetHeight()-24)))
        popup.content:SetSize(w-8,#nodes*26)
        popup.scroll.scroll:SetVerticalScroll(0)
        for _,r in ipairs(popup.rows) do r:Hide() end
        for i,item in ipairs(nodes) do
            local row=popup.rows[i]
            if not row then
                row=UI.Frame("Button",nil,popup.content)
                row.label=UI.Label(row,"",12,nil,"GameFontHighlightSmall")
                row.label:SetPoint("LEFT",10,0);row.label:SetJustifyH("LEFT")
                row.arrow=row:CreateTexture(nil,"OVERLAY")
                row.arrow:SetSize(11,11);row.arrow:SetPoint("RIGHT",-8,0)
                row:SetScript("OnEnter",function(self)
                    local p=UI.Pal();UI.Surface(self,5,p.accentSoft,nil)
                    if popup==root then
                        if self.item.children then
                            render(sub,self.item.children,210)
                            sub:ClearAllPoints()
                            local right=self:GetRight()
                            if right and right+sub:GetWidth()+4>(UIParent:GetWidth() or 0) then
                                sub:SetPoint("TOPRIGHT",self,"TOPLEFT",-4,0)
                            else sub:SetPoint("TOPLEFT",self,"TOPRIGHT",4,0) end
                            sub:Show()
                        else sub:Hide() end
                    end
                end)
                row:SetScript("OnLeave",function(self) UI.BoxVisible(self,false) end)
                row:SetScript("OnClick",function(self)
                    if not self.item.children then choose(self.item.value) end
                end)
                popup.rows[i]=row
            end
            row.item=item
            row:SetSize(w-8,24);row:ClearAllPoints();row:SetPoint("TOPLEFT",0,-(i-1)*26)
            row.label:SetWidth(w-42);row.label:SetText(item.label)
            local p=UI.Pal()
            local c=item.value==selected and p.gold or p.textMain
            row.label:SetTextColor(c[1],c[2],c[3],1)
            UI.BoxVisible(row,false)
            if item.children then
                row.arrow:SetTexture(UI.IsNative() and "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up" or UI.MEDIA.."arrow_right")
                row.arrow:Show()
            else row.arrow:Hide() end
            row:Show()
        end
        popup.scroll:SyncScroll()
    end
    root:SetScript("OnHide",function() sub:Hide();if UI.State.activePopover==root then UI.State.activePopover=nil end end)
    trigger:SetScript("OnEnter",function() hover=true;paint() end)
    trigger:SetScript("OnLeave",function() hover=false;paint() end)
    trigger:SetScript("OnClick",function(self)
        if UI.IsNative() then return end
        if root:IsShown() then UI.CloseAllMenus();return end
        UI.CloseAllMenus()
        render(root,data,math.max(20,math.min(width,UIParent:GetWidth()-24)))
        root:ClearAllPoints()
        local up=UIParent:GetHeight()-(self:GetTop() or 0)
        local down=self:GetBottom() or 0
        local flip=down<root:GetHeight()+5 and up>down
        local right=(self:GetLeft() or 0)+root:GetWidth()>(UIParent:GetWidth() or 0)
        if flip then
            if right then root:SetPoint("BOTTOMRIGHT",self,"TOPRIGHT",0,4)
            else root:SetPoint("BOTTOMLEFT",self,"TOPLEFT",0,4) end
        else
            if right then root:SetPoint("TOPRIGHT",self,"BOTTOMRIGHT",0,-4)
            else root:SetPoint("TOPLEFT",self,"BOTTOMLEFT",0,-4) end
        end
        root:Show();UI.State.activePopover=root
    end)
    trigger:HookScript("OnHide",function() if UI.State.activePopover==root then UI.CloseAllMenus() end end)
    trigger.SetValue=function(_,v) selected=v;sync() end
    trigger.GetValue=function() return selected end
    trigger.SetItems=function(_,nodes) data=nodes or {};sync();if root:IsShown() then UI.CloseAllMenus() end end
    UI.OnTheme(trigger,paint);sync()
    return trigger
end
UI.UI_Dropdown=UI.Dropdown
