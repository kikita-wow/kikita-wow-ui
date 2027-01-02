local UI=KikitaUI
local ROW=28

-- A scrolling body with only as many row frames as fit: any number of items, bounded frames.
local function virtualRows(parent,width,height,create,update)
    local scroll=UI.Scroll(parent,width,height)
    local content=UI.Frame("Frame",nil,scroll.scroll)
    content:SetSize(width-26,1)
    scroll:SetContent(content)
    local rows,data={},{}
    local visible=math.ceil(height/ROW)+1
    local function render()
        local offset=math.max(0,scroll.scroll:GetVerticalScroll() or 0)
        local first=math.floor(offset/ROW)
        for i=1,visible do
            local index=first+i
            local item=data[index]
            local row=rows[i]
            if item then
                if not row then row=create(content,width-26);rows[i]=row end
                row:ClearAllPoints();row:SetPoint("TOPLEFT",content,"TOPLEFT",0,-(index-1)*ROW)
                update(row,item,index)
                row:Show()
            elseif row then row:Hide() end
        end
    end
    scroll.onScroll=render
    scroll.SetData=function(_,items)
        data=items
        content:SetSize(width-26,math.max(1,#data*ROW))
        scroll.scroll:UpdateScrollChildRect()
        scroll:ScrollTo(scroll.scroll:GetVerticalScroll() or 0)
        render()
    end
    scroll.Render=render
    scroll.Resize=function(_,w,h)
        width,height=w,h
        visible=math.ceil(h/ROW)+1
        scroll:SetSize(w,h)
        content:SetSize(w-26,math.max(1,#data*ROW))
        for i,row in ipairs(rows) do row:SetWidth(w-26);if i>visible then row:Hide() end end
        scroll.scroll:UpdateScrollChildRect()
        scroll:ScrollTo(scroll.scroll:GetVerticalScroll() or 0)
        render()
    end
    scroll.rows=rows
    return scroll
end

-- A row is a button that reports click, double click and right click.
local function newRow(content,width,events)
    local row=UI.Frame("Button",nil,content)
    row:SetSize(width,ROW-1)
    row:RegisterForClicks("LeftButtonUp","RightButtonUp")
    local s,paint=UI.Widget(row,"row")
    row.paint=paint
    row.label=UI.Overlay(row,2):CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    row.label.kuiObject="GameFontHighlightSmall"
    UI.Interactive(row,s,paint)
    UI.OnTheme(row,function()
        paint()
        if row.cells then for i=2,#row.cells do UI.Text(row.cells[i]) end end
    end)
    row:SetScript("OnClick",function(self,mouse) UI.CloseAllMenus();events(self,mouse=="RightButton" and "menu" or "select") end)
    row:SetScript("OnDoubleClick",function(self) events(self,"open") end)
    return row
end

-- items: {value,label,hint,disabled}. opts: onMenu(item,row), onOpen(item).
function UI.List(parent,width,height,items,onSelect,opts)
    opts=opts or {}
    local selected,data=opts.value,items or {}
    local list
    local function event(row,what)
        local item=row.item
        if item.disabled then return end
        selected=item.value;list:Render()
        if what=="select" and onSelect then onSelect(item.value,item)
        elseif what=="menu" and opts.onMenu then opts.onMenu(item,row)
        elseif what=="open" and opts.onOpen then opts.onOpen(item) end
    end
    list=virtualRows(parent,width,height,function(content,w)
        local row=newRow(content,w,event)
        row.label:SetPoint("LEFT",row,"LEFT",9,0);row.label:SetJustifyH("LEFT");row.label:SetHeight(14)
        row.hint=UI.Overlay(row,2):CreateFontString(nil,"OVERLAY","GameFontDisableSmall")
        row.hint.kuiObject="GameFontDisableSmall"
        row.hint:SetPoint("RIGHT",row,"RIGHT",-9,0)
        return row
    end,function(row,item)
        row.item=item
        row.hint:SetText(item.hint or "")
        row.label:SetText(item.label or "")
        row.label:SetWidth(math.max(20,row:GetWidth()-26-row.hint:GetStringWidth()))
        row.kui.selected=item.value==selected
        row.kui.disabled=item.disabled and true or false
        row.paint()
    end)
    list.SetItems=function(_,nodes) data=nodes or {};list:SetData(data) end
    list.SetValue=function(_,v) selected=v;list:Render() end
    list.GetValue=function() return selected end
    list:SetData(data)
    return list
end

-- columns: {key,title,width,align,grow,color=function(row) return {r,g,b} end}. grow: share of
-- the extra width after Resize (1 for columns without a width, 0 for the others). rows: {{id,<key>=value}}. Clicking a header sorts.
function UI.Table(parent,width,height,columns,rows,onSelect,opts)
    opts=opts or {}
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width,height)
    local source=rows or {}
    local sortKey,ascending,selected=opts.sortKey,opts.ascending~=false,nil
    local headers,body={},nil
    local fixed,flexible=0,0
    for _,c in ipairs(columns) do if c.width then fixed=fixed+c.width else flexible=flexible+1 end end
    local base,widths,grow,weight={},{},{},0
    for i,c in ipairs(columns) do
        base[i]=c.width or math.max(40,math.floor((width-26-fixed)/math.max(1,flexible)))
        widths[i],grow[i]=base[i],c.grow or (c.width and 0 or 1)
        weight=weight+grow[i]
    end
    local function place(row)
        local offset=0
        for i=1,#columns do
            local cell=row.cells[i]
            cell:SetPoint("LEFT",row,"LEFT",offset+8,0);cell:SetWidth(widths[i]-12)
            offset=offset+widths[i]
        end
    end
    local function sorted()
        local out={}
        for i,row in ipairs(source) do out[i]=row end
        if sortKey then
            table.sort(out,function(a,b)
                local x,y=a[sortKey],b[sortKey]
                if x==y then return tostring(a.id)<tostring(b.id) end
                if type(x)~=type(y) then x,y=tostring(x),tostring(y) end
                if ascending then return x<y end
                return y<x
            end)
        end
        return out
    end
    local function refresh()
        for i,h in ipairs(headers) do
            h.kui.sorted=columns[i].key==sortKey
            h.kui.ascending=ascending
            h.Refresh()
        end
        body:SetData(sorted())
    end
    local x=0
    for i,column in ipairs(columns) do
        local h=UI.Frame("Button",nil,frame)
        h:SetSize(widths[i],ROW);h:SetPoint("TOPLEFT",frame,"TOPLEFT",x,0)
        h.title=column.title
        local s,paint=UI.Widget(h,"header")
        h.label=UI.Overlay(h,2):CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        h.label.kuiObject="GameFontHighlightSmall"
        h.label:SetPoint("LEFT",h,"LEFT",8,0);h.label:SetWidth(widths[i]-22);h.label:SetHeight(14);h.label:SetJustifyH("LEFT")
        h.label:SetText(column.title)
        h.sort=UI.Frame("Frame",nil,h);h.sort:SetSize(10,10);h.sort:SetPoint("RIGHT",h,"RIGHT",-6,0)
        UI.Interactive(h,s,paint)
        h:SetScript("OnClick",function()
            if sortKey==column.key then ascending=not ascending else sortKey,ascending=column.key,true end
            refresh()
        end)
        UI.OnTheme(h,paint)
        headers[i]=h
        x=x+widths[i]
    end
    -- Data colors (a class, a quality) survive repaints and theme changes.
    local function tint(row)
        for i,column in ipairs(columns) do
            local c=column.color and row.item and column.color(row.item)
            if c then row.cells[i]:SetTextColor(c[1],c[2],c[3],1) end
        end
    end
    local function event(row,what)
        selected=row.item.id;body:Render()
        if what=="select" and onSelect then onSelect(row.item)
        elseif what=="menu" and opts.onMenu then opts.onMenu(row.item,row)
        elseif what=="open" and opts.onOpen then opts.onOpen(row.item) end
    end
    body=virtualRows(frame,width,height-ROW,function(content,w)
        local row=newRow(content,w,event)
        row.cells={row.label}
        for i,column in ipairs(columns) do
            local cell=row.cells[i]
            if not cell then
                cell=row.label:GetParent():CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
                cell.kuiObject="GameFontHighlightSmall"
                row.cells[i]=cell
            end
            cell:SetHeight(14)
            cell:SetJustifyH(column.align or "LEFT")
        end
        place(row)
        for _,event in ipairs({"OnEnter","OnLeave","OnMouseDown","OnMouseUp"}) do row:HookScript(event,tint) end
        UI.OnTheme(row,function() tint(row) end)
        return row
    end,function(row,item)
        row.item=item
        for i,column in ipairs(columns) do row.cells[i]:SetText(tostring(item[column.key] or "")) end
        row.kui.selected=item.id==selected
        row.paint()
        for i=2,#columns do UI.Text(row.cells[i],nil,row.label.kuiSize) end
        tint(row)
    end)
    body:SetPoint("TOPLEFT",frame,"TOPLEFT",0,-ROW)
    frame.body,frame.headers=body,headers
    local initial=width
    frame.Resize=function(_,w,h)
        frame:SetSize(w,h)
        local extra,at=math.max(0,w-initial),0
        for i,header in ipairs(headers) do
            widths[i]=base[i]+(weight>0 and math.floor(extra*grow[i]/weight) or 0)
            header:SetWidth(widths[i]);header:ClearAllPoints();header:SetPoint("TOPLEFT",frame,"TOPLEFT",at,0)
            header.label:SetWidth(widths[i]-22)
            header.Refresh()
            at=at+widths[i]
        end
        for _,row in ipairs(body.rows) do place(row) end
        body:Resize(w,h-ROW)
    end
    frame.SetRows=function(_,nodes) source=nodes or {};refresh() end
    frame.GetSelected=function() return selected end
    frame.SetSort=function(_,key,asc) sortKey,ascending=key,asc~=false;refresh() end
    refresh()
    return frame
end

-- Dresses an item button the game itself drives (bag slots), so using, equipping
-- and dragging stay the game's own. Only textures change: no script is replaced.
function UI.ItemFrame(b)
    local s,paint=UI.Widget(b,"itemframe",{empty=true})
    -- state: {empty,quality,selected,pinned}
    b.SetState=function(_,state)
        s.empty,s.quality,s.selected,s.pinned=state.empty,state.quality,state.selected,state.pinned
        paint()
    end
    b:HookScript("OnEnter",function() s.hover=true;paint() end)
    b:HookScript("OnLeave",function() s.hover=false;paint() end)
    b:HookScript("OnHide",function() s.hover=false end)
    UI.OnTheme(b,paint)
    return b
end

-- A bag sized item button. It only shows an item and reports clicks.
function UI.ItemSlot(parent,onClick,onMenu)
    local b=UI.Frame("Button",nil,parent)
    b:SetSize(37,37)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    local s,paint=UI.Widget(b,"itemslot",{empty=true})
    local over=UI.Overlay(b,2)
    local icon=over:CreateTexture(nil,"ARTWORK")
    icon:SetPoint("TOPLEFT",b,"TOPLEFT",3,-3);icon:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-3,3)
    local count=over:CreateFontString(nil,"OVERLAY","NumberFontNormalSmall")
    count:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-3,3)
    b.icon,b.count=icon,count
    UI.Interactive(b,s,paint)
    -- item: {texture,count,quality,link,locked,error} or nil for an empty slot
    b.SetItem=function(_,item)
        b.item=item
        s.empty=not item
        s.quality=item and item.quality
        s.locked=item and item.locked
        s.error=item and item.error
        if item and item.texture then icon:SetTexture(item.texture);icon:Show() else icon:Hide() end
        count:SetText(item and item.count and item.count>1 and tostring(item.count) or "")
        paint()
    end
    b.SetSelected=function(_,v) s.selected=v and true or false;paint() end
    b:HookScript("OnEnter",function(self)
        local item=self.item
        if item and item.link then
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(item.link)
            GameTooltip:Show()
        end
    end)
    b:HookScript("OnLeave",function() GameTooltip:Hide() end)
    b:SetScript("OnClick",function(self,mouse)
        UI.CloseAllMenus()
        if mouse=="RightButton" then if onMenu then onMenu(self.item,self) end
        elseif onClick then onClick(self.item,self) end
    end)
    b:SetItem(nil)
    UI.OnTheme(b,paint)
    return b
end
