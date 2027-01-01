local UI=KikitaUI
local function T(...) return KikitaLocale.Shared(...) end

function UI.CloseAllMenus()
    for _,skin in pairs(UI.Skins) do skin.closeMenus() end
end

-- items: {label, value, func, disabled, danger, separator, title, children}
-- Opens at the cursor when owner is nil. onPick(item) runs after item.func.
function UI.Menu(owner,title,items,onPick)
    UI.CloseAllMenus()
    UI.Skin().openMenu({
        anchor=owner,cursor=owner==nil,title=title,items=items,
        onPick=function(item)
            if item.func then item.func(item) end
            if onPick then onPick(item) end
        end,
    })
end

local function find(items,value)
    for _,item in ipairs(items) do
        if item.children then
            local label=find(item.children,value)
            if label then return label end
        elseif item.value==value then return item.label end
    end
end

function UI.Dropdown(parent,width,value,onSelect,items)
    local data,selected=items or {},value
    local trigger=UI.Frame("Button",nil,parent)
    trigger:SetSize(width,UI.CtrlH())
    local s,paint=UI.Widget(trigger,"dropdown")
    trigger.label=UI.Overlay(trigger,3):CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    trigger.label.kuiObject="GameFontHighlightSmall"
    trigger.label:SetPoint("LEFT",trigger,"LEFT",12,0)
    trigger.label:SetWidth(math.max(20,width-48));trigger.label:SetHeight(16);trigger.label:SetJustifyH("LEFT")
    local function sync() trigger.label:SetText(find(data,selected) or tostring(selected or T("ui.choose"))) end
    UI.Interactive(trigger,s,paint)
    local function pick(item)
        selected=item.value;sync()
        if onSelect then onSelect(item.value) end
    end
    trigger:SetScript("OnClick",function(self)
        local open=UI.State.activePopover and UI.State.popoverOwner==self
        UI.CloseAllMenus()
        if open then return end
        UI.State.popoverOwner=self
        UI.Skin().openMenu({anchor=self,items=data,selected=selected,width=width,onPick=pick})
    end)
    trigger:HookScript("OnHide",function() if UI.State.popoverOwner==trigger then UI.CloseAllMenus() end end)
    trigger.SetValue=function(_,v) selected=v;sync() end
    trigger.GetValue=function() return selected end
    trigger.SetItems=function(_,nodes) data=nodes or {};sync();UI.CloseAllMenus() end
    sync()
    UI.OnTheme(trigger,paint)
    return trigger
end
