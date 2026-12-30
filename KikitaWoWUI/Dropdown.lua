local UI=KikitaUI
-- A single implementation provides identical selection behavior in all themes.
function UI.Dropdown(parent,width,value,onSelect,items)
    local data=items or {}
    local selected=value
    local function findLabel(nodes,key)
        for _,item in ipairs(nodes) do
            if item.children then
                local found=findLabel(item.children,key)
                if found then return found end
            elseif item.value==key then return item.label end
        end
    end
    local native=UI.IsNative()
    local control,menu,submenu
    local mainRows,subRows={},{}
    if native then
        control=UI.Frame("Frame",UI.NextName("Dropdown"),parent,"UIDropDownMenuTemplate")
        UIDropDownMenu_SetWidth(control,width-32)
    else
        control=UI.Button(parent,{label="",width=width})
        local function popup()
            local frame=UI.Frame("Frame",nil,UIParent)
            frame:SetClampedToScreen(true)
            frame.scroll=UI.Frame("ScrollFrame",nil,frame)
            frame.scroll:SetPoint("TOPLEFT",4,-4)
            frame.scroll:SetPoint("BOTTOMRIGHT",-4,4)
            frame.content=UI.Frame("Frame",nil,frame.scroll)
            frame.scroll:SetScrollChild(frame.content)
            frame.scroll:EnableMouseWheel(true)
            frame.scroll:SetScript("OnMouseWheel",function(self,delta)
                self:SetVerticalScroll(math.max(0,math.min(self:GetVerticalScrollRange(),self:GetVerticalScroll()-delta*28)))
            end)
            return frame
        end
        menu=popup()
        submenu=popup()
        menu:SetFrameStrata("FULLSCREEN_DIALOG")
        submenu:SetFrameStrata("FULLSCREEN_DIALOG")
        submenu:SetFrameLevel(menu:GetFrameLevel()+2)
        local p=UI.Pal()
        UI.DrawRoundedBox(menu,7,p.bgDialog,p.bdStrong)
        UI.DrawRoundedBox(submenu,7,p.bgDialog,p.bdStrong)
        menu:Hide();submenu:Hide()
    end
    local function sync()
        local text=findLabel(data,selected) or tostring(selected or "Выберите")
        if native then UIDropDownMenu_SetText(control,text) else control:SetText(text.."  ▾") end
    end
    local function choose(key)
        selected=key
        sync()
        UI.CloseAllMenus()
        if menu then menu:Hide();submenu:Hide() end
        if onSelect then onSelect(key) end
    end
    if native then
        UIDropDownMenu_Initialize(control,function(_,level,list)
            level=level or 1
            if level>1 then list=list or UIDROPDOWNMENU_MENU_VALUE end
            for _,item in ipairs(level==1 and data or (list or {})) do
                local entry=item
                local info=UIDropDownMenu_CreateInfo()
                info.text=entry.label
                info.checked=entry.value==selected
                if entry.children then
                    info.hasArrow=true;info.notCheckable=true;info.menuList=entry.children;info.value=entry.children
                else info.func=function() choose(entry.value) end end
                UIDropDownMenu_AddButton(info,level)
            end
        end)
    else
        local render
        render=function(frame,pool,nodes,rowWidth)
            for _,row in ipairs(pool) do row:Hide() end
            frame:SetSize(rowWidth+8,math.min(math.max(80,UIParent:GetHeight()-80),#nodes*28)+8)
            frame.content:SetSize(rowWidth,#nodes*28)
            frame.scroll:SetVerticalScroll(0)
            for i=1,#nodes do
                local item=nodes[i]
                local row=pool[i]
                if not row then row=UI.Button(frame.content,{label="",width=rowWidth});pool[i]=row end
                row:SetSize(rowWidth,26)
                row:ClearAllPoints();row:SetPoint("TOPLEFT",4,-4-(i-1)*28)
                row:SetText(item.label..(item.children and "  >" or ""))
                row:SetScript("OnClick",function()
                    if item.children then
                        render(submenu,subRows,item.children,math.max(210,rowWidth))
                        submenu:ClearAllPoints()
                        if (row:GetRight() or 0)+submenu:GetWidth()>UIParent:GetWidth() then
                            submenu:SetPoint("TOPRIGHT",row,"TOPLEFT",-4,0)
                        else submenu:SetPoint("TOPLEFT",row,"TOPRIGHT",4,0) end
                        submenu:Show()
                    else choose(item.value) end
                end)
                row:Show()
            end
            frame.scroll:UpdateScrollChildRect()
        end
        control:SetScript("OnClick",function(self)
            if menu:IsShown() then menu:Hide();return end
            UI.CloseAllMenus()
            render(menu,mainRows,data,width-8)
            menu:ClearAllPoints()
            if (self:GetBottom() or 0)<menu:GetHeight()+8 then menu:SetPoint("BOTTOMLEFT",self,"TOPLEFT",0,4)
            else menu:SetPoint("TOPLEFT",self,"BOTTOMLEFT",0,-4) end
            menu:Show()
            UI.State.activePopover=menu
        end)
        menu:SetScript("OnHide",function() submenu:Hide() end)
        control:HookScript("OnHide",function() menu:Hide();submenu:Hide() end)
    end
    control.SetValue=function(_,key) selected=key;sync() end
    control.GetValue=function() return selected end
    control.SetItems=function(_,nodes) data=nodes or {};sync();if menu then menu:Hide() end end
    sync()
    return control
end
UI.UI_Dropdown=UI.Dropdown
