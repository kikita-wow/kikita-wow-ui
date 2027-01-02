-- Kikita look: rounded boxes drawn from our textures. Needs the KikitaWoWUI addon,
-- so it is not part of the fallback bundled into other addons.
local UI=KikitaUI
local S={}
UI.Skins.kikita=S

local MEDIA=UI.MEDIA
local CLEAR={0,0,0,0}
S.thumbSize=16
S.nativeScrollbar=false

local function shade(c,k) return {math.min(1,c[1]*k),math.min(1,c[2]*k),math.min(1,c[3]*k),c[4] or 1} end
local function tint(texture,c) texture:SetVertexColor(c[1],c[2],c[3],c[4] or 1) end

-- Motion of the reference: 120ms colour changes, 200ms appearing, ease-out.
local FAST,SLOW=.12,.2
local tweens,driver={},nil
local function tween(key,duration,step)
    if not driver then
        driver=UI.Frame("Frame")
        driver:SetScript("OnUpdate",function(self,elapsed)
            local done={}
            for k,t in pairs(tweens) do
                t.time=t.time+elapsed
                local left=1-math.min(1,t.time/t.duration)
                t.step(1-left*left*left)
                if left<=0 then done[k]=t end
            end
            for k,t in pairs(done) do if tweens[k]==t then tweens[k]=nil end end
            if not next(tweens) then self:Hide() end
        end)
    end
    tweens[key]={time=0,duration=duration,step=step}
    driver:Show()
end
local function finish(key) tweens[key]=nil end

-- Fade in, optionally rising by a few pixels. Re-anchoring by someone else wins.
function S.appear(f,rise)
    local point,rel,relPoint,x,y
    if rise and f:GetNumPoints()==1 then point,rel,relPoint,x,y=f:GetPoint(1) end
    local lastY
    local function step(k)
        f:SetAlpha(k)
        if not point then return end
        local _,_,_,_,now=f:GetPoint(1)
        if lastY and math.abs((now or 0)-lastY)>.5 then point=nil;return end
        lastY=(y or 0)-rise*(1-k)
        f:ClearAllPoints();f:SetPoint(point,rel or UIParent,relPoint,x,lastY)
    end
    step(0)
    tween(f,SLOW,step)
end

-- Rounded box: four corner textures for the fill, four for the stroke, plus edges.
local FILL={"cTL","cTR","cBL","cBR","mid","top","bottom","left","right"}
local EDGE={"sTL","sTR","sBL","sBR","eTop","eBottom","eLeft","eRight"}
-- Each radius has its own corner image (tools/media.cjs): r of its 16 pixels.
local function cornerTexture(tex,kind,at,r)
    tex:SetTexture(MEDIA.."corner_"..kind.."_"..r)
    local u=r/16
    local left,right,top,bottom=0,u,0,u
    if at=="TR" or at=="BR" then left,right=u,0 end
    if at=="BL" or at=="BR" then top,bottom=u,0 end
    tex:SetTexCoord(left,right,top,bottom)
end
local function newBox(frame,layer)
    local t={}
    local fillLayer=layer=="BORDER" and "BORDER" or "BACKGROUND"
    local edgeLayer=layer=="BORDER" and "ARTWORK" or "BORDER"
    local function corner(key,at,drawLayer)
        local tex=frame:CreateTexture(nil,drawLayer)
        tex:SetPoint(at=="TL" and "TOPLEFT" or at=="TR" and "TOPRIGHT" or at=="BL" and "BOTTOMLEFT" or "BOTTOMRIGHT",0,0)
        t[key]=tex
    end
    for _,at in ipairs({"TL","TR","BL","BR"}) do
        corner("c"..at,at,fillLayer)
        corner("s"..at,at,edgeLayer)
    end
    for _,key in ipairs({"mid","top","bottom","left","right"}) do
        t[key]=frame:CreateTexture(nil,fillLayer);t[key]:SetTexture(UI.WHITE)
    end
    for _,key in ipairs({"eTop","eBottom","eLeft","eRight"}) do
        t[key]=frame:CreateTexture(nil,edgeLayer);t[key]:SetTexture(UI.WHITE)
    end
    local box={textures=t}
    local radius
    local function place(key,a,ax,ay,b,bx,by)
        local tex=t[key]
        tex:ClearAllPoints();tex:SetPoint(a,ax,ay);tex:SetPoint(b,bx,by)
    end
    -- flat: square bottom corners (tabs sit on the line).
    local flatNow
    local shown -- colours on screen now, for the state transition
    function box:Set(r,fill,border,flat)
        flat=flat and true or false
        if radius~=r or flatNow~=flat then
            radius,flatNow=r,flat
            local image=math.max(2,math.min(16,math.floor(r+.5)))
            for _,at in ipairs({"TL","TR","BL","BR"}) do
                local tex=t["c"..at]
                if flat and (at=="BL" or at=="BR") then tex:SetTexture(UI.WHITE);tex:SetTexCoord(0,1,0,1)
                else cornerTexture(tex,"fill",at,image) end
                cornerTexture(t["s"..at],"stroke",at,image)
            end
            for _,at in ipairs({"TL","TR","BL","BR"}) do t["c"..at]:SetSize(r,r);t["s"..at]:SetSize(r,r) end
            place("mid","TOPLEFT",r,-r,"BOTTOMRIGHT",-r,r)
            place("top","TOPLEFT",r,0,"TOPRIGHT",-r,0);t.top:SetHeight(r)
            place("bottom","BOTTOMLEFT",r,0,"BOTTOMRIGHT",-r,0);t.bottom:SetHeight(r)
            place("left","TOPLEFT",0,-r,"BOTTOMLEFT",0,r);t.left:SetWidth(r)
            place("right","TOPRIGHT",0,-r,"BOTTOMRIGHT",0,r);t.right:SetWidth(r)
            place("eTop","TOPLEFT",r,0,"TOPRIGHT",-r,0);t.eTop:SetHeight(1)
            place("eBottom","BOTTOMLEFT",r,0,"BOTTOMRIGHT",-r,0);t.eBottom:SetHeight(1)
            if flat then
                place("eBottom","BOTTOMLEFT",0,0,"BOTTOMRIGHT",0,0)
                place("eLeft","TOPLEFT",0,-r,"BOTTOMLEFT",0,0);place("eRight","TOPRIGHT",0,-r,"BOTTOMRIGHT",0,0)
            else
                place("eLeft","TOPLEFT",0,-r,"BOTTOMLEFT",0,r)
                place("eRight","TOPRIGHT",0,-r,"BOTTOMRIGHT",0,r)
            end
            t.eLeft:SetWidth(1);t.eRight:SetWidth(1)
        end
        local theme=UI.State.theme
        local toFill,toBorder=fill or CLEAR,border or CLEAR
        local from=shown and shown.theme==theme and frame:IsVisible() and shown
        -- a transparent end takes the colour of the other one, so nothing darkens midway
        local function opaque(c,other) if (c[4] or 1)>0 then return c end return {other[1],other[2],other[3],0} end
        local function mix(a,b,k)
            return {a[1]+(b[1]-a[1])*k,a[2]+(b[2]-a[2])*k,a[3]+(b[3]-a[3])*k,(a[4] or 1)+((b[4] or 1)-(a[4] or 1))*k}
        end
        local function draw(f,b)
            for _,key in ipairs(FILL) do tint(t[key],f) end
            for _,key in ipairs(EDGE) do tint(t[key],b) end
            shown={fill=f,border=b,theme=theme}
        end
        for _,key in ipairs(FILL) do t[key]:Show() end
        for _,key in ipairs(EDGE) do
            if border or (from and (from.border[4] or 1)>0) then t[key]:Show() else t[key]:Hide() end
        end
        if flat then t.sBL:Hide();t.sBR:Hide() end
        local same=from
        if from then
            for i=1,4 do
                if math.abs((from.fill[i] or 1)-(toFill[i] or 1))>.001 or math.abs((from.border[i] or 1)-(toBorder[i] or 1))>.001 then same=false end
            end
        end
        if not from or same then finish(box);draw(toFill,toBorder);return end
        local a,b=opaque(from.fill,toFill),opaque(toFill,from.fill)
        local c,d=opaque(from.border,toBorder),opaque(toBorder,from.border)
        tween(box,FAST,function(k) draw(mix(a,b,k),mix(c,d,k)) end)
    end
    function box:Hide() finish(box);shown=nil;for _,tex in pairs(t) do tex:Hide() end end
    return box
end

local function box(frame,radius,fill,border,layer,flat)
    local b=UI.Part(frame,"kikita","box",function() return newBox(frame,layer) end)
    b:Set(radius,fill,border,flat)
    return b
end
local function texture(frame,key,layer,file)
    local t=UI.Part(frame,"kikita",key,function()
        local tex=frame:CreateTexture(nil,layer)
        tex:SetTexture(file or UI.WHITE)
        return tex
    end)
    t:Show()
    return t
end

-- Soft shadow under a window or popup, offset down as in the reference.
local function shadow(frame,color,offset)
    local f=UI.Part(frame,"kikita","shadow",function()
        local holder=UI.Frame("Frame",nil,frame)
        holder.pieces={}
        for i=1,9 do
            holder.pieces[i]=holder:CreateTexture(nil,"BACKGROUND")
            holder.pieces[i]:SetTexture(MEDIA.."shadow")
        end
        return holder
    end)
    if frame:GetFrameLevel()<1 then frame:SetFrameLevel(1) end
    f:SetFrameLevel(frame:GetFrameLevel()-1)
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT",frame,"TOPLEFT",-40,40-offset)
    f:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",40,-40-offset)
    local function layout()
        local w,h=frame:GetWidth()+80,frame:GetHeight()+80
        local cw,ch=math.min(64,w/2),math.min(64,h/2)
        local u,v=cw/128,ch/128
        local xs={{0,cw,0,u},{cw,w-cw,.49,.51},{w-cw,w,1-u,1}}
        local ys={{0,ch,0,v},{ch,h-ch,.49,.51},{h-ch,h,1-v,1}}
        for row=1,3 do for col=1,3 do
            local t,x,y=f.pieces[(row-1)*3+col],xs[col],ys[row]
            t:ClearAllPoints();t:SetPoint("TOPLEFT",f,"TOPLEFT",x[1],-y[1])
            t:SetSize(math.max(.01,x[2]-x[1]),math.max(.01,y[2]-y[1]))
            t:SetTexCoord(x[3],x[4],y[3],y[4]);tint(t,color)
            if x[2]-x[1]>0 and y[2]-y[1]>0 then t:Show() else t:Hide() end
        end end
    end
    f:SetScript("OnSizeChanged",layout)
    layout()
    f:Show()
end

-- Roboto, the kit's second choice after Segoe UI (which may not be shipped).
-- Clients whose script it lacks, and a client started before the files were
-- copied, keep the game's own font.
local own=not ({koKR=true,zhCN=true,zhTW=true})[GetLocale and GetLocale() or ""]
function S.font(region,size,medium,stock)
    if own and region:SetFont(MEDIA..(medium and "Roboto-Medium.ttf" or "Roboto-Regular.ttf"),size,"") then return end
    region:SetFont(stock or region:GetFont(),size,"")
end

function S.text(fs)
    fs:SetFontObject(fs.kuiObject)
    local stock,size=fs:GetFont()
    S.font(fs,fs.kuiSize or size,fs.kuiObject:find("GameFontNormal",1,true),stock)
    local p=UI.Pal()
    local c=fs.kuiTone
    if type(c)=="string" then c=p[c] end
    c=c or (fs.kuiObject:find("GameFontNormal",1,true) and p.gold or p.textMain)
    fs:SetTextColor(c[1],c[2],c[3],c[4] or 1)
    fs:SetShadowOffset(0,0)
end

function S.surface(frame,radius,fill,border) box(frame,radius or 7,fill,border) end
function S.divider(line) UI.SetSolid(line,UI.Pal().bdSubtle) end

function S.dialog(f)
    local p=UI.Pal()
    box(f,10,p.bgDialog,p.bdStrong)
    shadow(f,p.shadowDialog,18)
end
function S.panel(f)
    local p=UI.Pal()
    box(f,7,p.bgPanel,p.bdSubtle)
end
-- The lit edge of a window that can be stretched.
function S.grip(f)
    local t=texture(f,"line","OVERLAY")
    t:ClearAllPoints();t:SetAllPoints(f)
    UI.SetSolid(t,UI.Pal().accent)
end
-- Two thin arcs, one inside the other: as thick as the straight lines.
function S.gripcorner(f,s)
    local at=(s.at:find("TOP") and "T" or "B")..(s.at:find("LEFT") and "L" or "R")
    local color=UI.Pal().accent
    for i=0,1 do
        local t=texture(f,"arc"..i,"OVERLAY")
        cornerTexture(t,"stroke",at,10-i)
        t:SetSize(10-i,10-i);t:ClearAllPoints()
        t:SetPoint(s.at,f,s.at,s.at:find("LEFT") and i or -i,s.at:find("TOP") and -i or i)
        tint(t,color)
    end
end
-- The focus glow follows the rounded corners: two thin rounded outlines.
local function halo(f,color)
    local visible=color[4] and color[4]>0
    for i=1,2 do
        local ring=UI.Part(f,"kikita","halo"..i,function()
            local holder=UI.Frame("Frame",nil,f)
            holder:SetPoint("TOPLEFT",f,"TOPLEFT",-i,i);holder:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",i,-i)
            return holder
        end)
        if visible then ring:Show();box(ring,7+i,CLEAR,color) else ring:Hide() end
    end
end
function S.field(f,s)
    local p=UI.Pal()
    halo(f,s.focus and p.accentSoft or CLEAR)
    box(f,7,p.bgInput,s.error and p.danger or s.focus and p.accentBd or s.hover and p.accentBd or p.bdStrong)
    f:SetAlpha(s.disabled and .45 or 1)
end

-- Buttons of every style share one painter.
local function buttonColors(s,p)
    local style,variant=s.style or "button",s.variant
    local fill,border,fg=p.bgElevated,p.bdStrong,p.textMain
    if style=="close" then variant="ghost" end
    if style=="dismiss" then
        return s.hover and p.bgElevated or CLEAR,nil,s.hover and p.textMain or p.textMuted
    end
    if style=="segment" or style=="tab" or style=="nav" then
        fill,border,fg=CLEAR,nil,p.textMuted
        if s.selected then fill,border,fg=p.accentSoft,p.accentBd,p.textMain
        elseif s.hover then fill,fg=p.bgElevated,p.textMain end
        if s.down and not s.selected then fill=p.accentSoft end
        return fill,border,fg
    end
    if variant=="primary" then fill,border,fg=p.accentFill,p.accentFill,{1,1,1}
    elseif variant=="danger" then fill,border=p.dangerSoft,p.danger
    elseif variant=="ghost" then fill,border,fg=CLEAR,nil,p.accentText end
    if s.hover then
        if variant=="ghost" then fill,fg=p.bgElevated,p.textMain
        elseif variant=="danger" then fill,border,fg=p.dangerFill,p.dangerFill,{1,1,1}
        elseif variant=="primary" then fill,border=shade(fill,.92),p.accentBd
        else fill,border=shade(fill,1.08),p.accentBd end
    end
    if s.down and variant~="ghost" then fill=shade(fill,.9) end
    -- A plain button switched on, as a mode that stays active.
    if s.selected and variant~="primary" then fill,border,fg=p.accentSoft,p.accentBd,p.textMain end
    if style=="key" and s.capturing then fill,border=p.accentSoft,p.accentBd end
    if s.error then border=p.danger end
    return fill,border,fg
end
function S.button(b,s)
    local p=UI.Pal()
    local fill,border,fg=buttonColors(s,p)
    box(b,(s.style=="segment" or s.style=="dismiss") and 4 or 7,fill,border)
    b.label:SetFontObject("GameFontHighlightSmall")
    S.font(b.label,(s.size=="sm" or s.style=="segment") and 12 or s.size=="lg" and 14 or 13,true)
    -- The native skin moves the caption onto its stock button: take it back.
    UI.HostCaption(b,b.textHost)
    local caption,drop=b.textHost,s.down and not s.disabled and -1 or 0
    caption:ClearAllPoints();caption:SetPoint("TOPLEFT",b,"TOPLEFT",0,drop);caption:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",0,drop)
    if b.hint then
        UI.Text(b.hint,s.capturing and "accentText" or "textMain",12)
        -- Without a caption the key is the button's own text.
        if b:GetText()=="" then S.font(b.hint,13,true) end
    end
    b.label:SetTextColor(fg[1],fg[2],fg[3],1)
    b.label:SetShadowOffset(0,0)
    if s.style=="close" or s.style=="dismiss" then
        local x=texture(b,"close","OVERLAY",MEDIA.."close_x")
        x:SetSize(16,16);x:ClearAllPoints();x:SetPoint("CENTER",0,s.down and -1 or 0);tint(x,fg)
    end
    if b.icon then tint(b.icon,fg);b.icon:Show() end
    b:SetAlpha(s.disabled and .45 or 1)
end

function S.segmented(f)
    local p=UI.Pal()
    box(f,7,p.bgInput,p.bdSubtle)
end
function S.tabbar() end

-- Check box, radio button and on/off switch.
function S.check(f,s)
    local p=UI.Pal()
    local mark=f.mark
    local kind=s.type
    mark:SetSize(kind=="switch" and 36 or 16,kind=="switch" and 20 or 16)
    local on=s.checked or s.partial
    local fill,border=p.bgInput,s.hover and p.accentBd or p.bdStrong
    if kind~="switch" then fill,border=p.checkBg,s.hover and shade(p.checkBd,1.2) or p.checkBd end
    if on then fill,border=p.accentFill,p.accentFill end
    if kind=="radio" then
        local ring=texture(mark,"ring","BACKGROUND",MEDIA.."circle")
        ring:SetAllPoints(mark);tint(ring,border)
        local hole=texture(mark,"hole","BORDER",MEDIA.."circle")
        hole:SetSize(14,14);hole:ClearAllPoints();hole:SetPoint("CENTER");tint(hole,fill)
    else
        box(mark,kind=="switch" and 10 or 4,fill,border)
    end
    local dot=texture(mark,"dot","ARTWORK",MEDIA..(kind=="check" and "check" or "circle"))
    dot:ClearAllPoints()
    if kind=="switch" then
        dot:SetSize(14,14)
        local to=s.checked and 19 or 3
        local from=mark.thumbX or to
        local function place(x) mark.thumbX=x;dot:ClearAllPoints();dot:SetPoint("LEFT",x,0) end
        if from~=to and f:IsVisible() then
            place(from)
            tween(dot,SLOW,function(k) place(from+(to-from)*k) end)
        else finish(dot);place(to) end
        tint(dot,s.checked and {1,1,1} or p.textMuted)
    else
        local n=kind=="radio" and 6 or 12
        dot:SetSize(n,n);dot:SetPoint("CENTER")
        tint(dot,{1,1,1})
        if s.partial then dot:SetTexture(UI.WHITE);dot:SetSize(8,2)
        elseif kind=="check" then dot:SetTexture(MEDIA.."check") end
        if not on then dot:Hide() end
    end
    UI.Text(f.label,"textMain",13)
    f:SetAlpha(s.disabled and .45 or 1)
end

-- Rounded capsule behind the slider value.
local function pill(f,anchor,p)
    local function layer(key,drawLayer,grow,color)
        local h,text=20+grow*2,anchor:GetStringWidth()
        local left=texture(f,key.."L",drawLayer,MEDIA.."circle")
        left:SetSize(h,h);left:ClearAllPoints();left:SetPoint("CENTER",anchor,"LEFT",2,0)
        local right=texture(f,key.."R",drawLayer,MEDIA.."circle")
        right:SetSize(h,h);right:ClearAllPoints();right:SetPoint("CENTER",anchor,"RIGHT",-2,0)
        local mid=texture(f,key.."M",drawLayer)
        mid:SetSize(math.max(1,text-4),h);mid:ClearAllPoints();mid:SetPoint("CENTER",anchor,"CENTER",0,0)
        for _,t in ipairs({left,right,mid}) do
            if t==mid then UI.SetSolid(t,color) else tint(t,color) end
        end
    end
    layer("pillEdge","BACKGROUND",1,p.bdSubtle)
    layer("pillFill","BORDER",0,p.bgDialog)
end

function S.slider(f,s)
    local p=UI.Pal()
    S.bar(f.bar,"track","BACKGROUND",f.bar:GetWidth(),p.bdSubtle,0,5,"LEFT")
    S.bar(f.bar,"fill","BORDER",math.max(1,s.to-s.from),p.accent,s.from,5,"LEFT")
    for _,t in ipairs(f.thumbs) do
        local ring=texture(t,"ring","BORDER",MEDIA.."circle")
        ring:SetAllPoints(t);tint(ring,p.bgDialog)
        local knob=texture(t,"knob","ARTWORK",MEDIA.."circle")
        knob:SetSize(12,12);knob:ClearAllPoints();knob:SetPoint("CENTER");tint(knob,p.accent)
    end
    f.value:ClearAllPoints();f.value:SetPoint("RIGHT",f,"TOPRIGHT",-9,-11)
    pill(f,f.value,p)
    f:SetAlpha(s.disabled and .45 or 1)
end

function S.dropdown(f,s)
    local p=UI.Pal()
    box(f,7,p.bgInput,s.hover and p.accentBd or p.bdStrong)
    local arrow=texture(f,"arrow","ARTWORK",MEDIA.."chevron_down")
    arrow:SetSize(16,16);arrow:ClearAllPoints();arrow:SetPoint("RIGHT",-12,0);tint(arrow,p.textMuted)
    UI.Text(f.label,"textMain",13)
    f.label:ClearAllPoints();f.label:SetPoint("LEFT",f,"LEFT",12,0)
    f:SetAlpha(s.disabled and .45 or 1)
end

-- Thin capsule scrollbar: two half circles and a middle.
local function capsule(frame,color)
    local w=frame:GetWidth() or 8
    local top=texture(frame,"capTop","ARTWORK",MEDIA.."circle")
    local mid=texture(frame,"capMid","ARTWORK")
    local bottom=texture(frame,"capBottom","ARTWORK",MEDIA.."circle")
    top:SetTexCoord(0,1,0,.5);bottom:SetTexCoord(0,1,.5,1)
    top:ClearAllPoints();top:SetPoint("TOPLEFT");top:SetPoint("TOPRIGHT");top:SetHeight(w/2)
    bottom:ClearAllPoints();bottom:SetPoint("BOTTOMLEFT");bottom:SetPoint("BOTTOMRIGHT");bottom:SetHeight(w/2)
    mid:ClearAllPoints();mid:SetPoint("TOPLEFT",0,-w/2);mid:SetPoint("BOTTOMRIGHT",0,w/2)
    tint(top,color);tint(mid,color);tint(bottom,color)
end
function S.scroll(f,s)
    local p=UI.Pal()
    capsule(f.track,CLEAR)
    capsule(f.thumb,s.hover and p.scrollThumbHover or p.scrollThumb)
end

function S.row(f,s)
    local p=UI.Pal()
    if s.selected then box(f,4,p.accentSoft,nil)
    elseif s.hover and not s.disabled then box(f,4,s.menu and p.accentSoft or p.bgElevated,nil)
    else box(f,4,CLEAR,nil) end
    UI.Text(f.label,s.gold and "goldText" or s.danger and "dangerText" or "textMain",13)
    if f.hint then UI.Text(f.hint,"textMuted",11) end
    if f.arrow then
        local a=texture(f.arrow,"arrow","ARTWORK",MEDIA.."arrow_right")
        a:SetAllPoints(f.arrow);tint(a,p.textMuted)
    end
    f:SetAlpha(s.disabled and .45 or 1)
end

function S.spinner(f)
    local t=texture(f,"ring","ARTWORK",MEDIA.."spinner")
    t:SetAllPoints(f);t:SetTexCoord(0,18/32,0,18/32);tint(t,UI.Pal().textMain)
end

function S.header(f,s)
    local bg=texture(f,"bg","BACKGROUND")
    bg:SetAllPoints(f)
    local p=UI.Pal()
    UI.SetSolid(bg,p.bgElevated)
    UI.Text(f.label,(s.sorted or s.hover) and "textMain" or "textMuted",12)
    if f.sort then
        if s.sorted then
            local a=texture(f.sort,"arrow","ARTWORK",MEDIA.."chevron_down")
            a:SetAllPoints(f.sort);tint(a,p.textMain)
            if s.ascending then a:SetTexCoord(0,1,1,0) else a:SetTexCoord(0,1,0,1) end
        else
            local a=f.sort.kuiParts and f.sort.kuiParts.kikita.arrow
            if a then a:Hide() end
        end
    end
end

local QUALITY={[2]={.12,1,0},[3]={0,.44,.87},[4]={.64,.21,.93},[5]={1,.5,0}}
function S.itemslot(f,s)
    local p=UI.Pal()
    local border=s.error and p.danger or s.selected and p.accent or s.hover and p.accentBd or QUALITY[s.quality] or p.bdStrong
    box(f,5,s.error and p.dangerSoft or s.empty and p.bgInput or p.bgElevated,border)
    f:SetAlpha(s.locked and .45 or 1)
end

-- A mark above the item and its cooldown.
local function pin(f,skin,path,color,shown)
    local mark=UI.Part(f,skin,"pin",function()
        local holder=UI.Frame("Frame",nil,f)
        holder:SetAllPoints(f);holder:SetFrameLevel(f:GetFrameLevel()+3)
        holder.icon=holder:CreateTexture(nil,"OVERLAY")
        holder.icon:SetSize(14,14);holder.icon:SetPoint("TOPLEFT",1,-1)
        return holder
    end)
    mark.icon:SetTexture(path);tint(mark.icon,color)
    if shown then mark:Show() else mark:Hide() end
end
function S.itemframe(f,s)
    local p=UI.Pal()
    local border=s.selected and p.accent or s.hover and p.accentBd or s.pinned and p.goldText or QUALITY[s.quality] or p.bdStrong
    box(f,5,s.empty and p.bgInput or p.bgElevated,border)
    for _,get in ipairs({"GetNormalTexture","GetPushedTexture","GetHighlightTexture"}) do
        local stock=f[get](f)
        if stock then stock:SetAlpha(0) end
    end
    local icon=_G[(f:GetName() or "").."IconTexture"]
    if icon then icon:ClearAllPoints();icon:SetPoint("TOPLEFT",f,"TOPLEFT",3,-3);icon:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-3,3) end
    pin(f,"kikita",MEDIA.."lock",p.goldText,s.pinned)
end

-- Capsule anchored at the left edge of the frame: at the bottom, or at point.
local function bar(f,key,layer,width,color,x,height,point)
    x,height,point=x or 0,height or 6,point or "BOTTOMLEFT"
    local cap=height/2
    local left=texture(f,key.."L",layer,MEDIA.."circle")
    left:SetTexCoord(0,.5,0,1);left:SetSize(cap,height);left:ClearAllPoints();left:SetPoint(point,x,0);tint(left,color)
    local mid=texture(f,key.."M",layer)
    mid:SetSize(math.max(1,width-height),height);mid:ClearAllPoints();mid:SetPoint(point,x+cap,0);UI.SetSolid(mid,color)
    local right=texture(f,key.."R",layer,MEDIA.."circle")
    right:SetTexCoord(.5,1,0,1);right:SetSize(cap,height);right:ClearAllPoints();right:SetPoint(point,x+math.max(cap,width-cap),0);tint(right,color)
    if width<1 then left:Hide();mid:Hide();right:Hide() end
end
S.bar=bar
function S.progress(f,s)
    local p=UI.Pal()
    local captioned=(f.label:GetText() or "")~=""
    f:SetHeight(captioned and 24 or 6)
    local width=f:GetWidth()
    bar(f,"back","BORDER",width,p.bdSubtle)
    local size,from=width*s.value,0
    if s.unknown then
        from=math.max(0,s.start*width)
        size=math.max(0,math.min(width,s.start*width+width*.4)-from)
    end
    bar(f,"fill","ARTWORK",size,p[s.variant or "accent"] or p.accent,from)
    f.label:ClearAllPoints();f.label:SetPoint("TOPLEFT",f,"TOPLEFT",0,0)
    UI.Text(f.label,"textMain",12)
end

local ICONS={ok="ok_circle",warn="warn",danger="x_circle",accent="info"}
local function variantIcon(f,v,size,point,x,y)
    local p=UI.Pal()
    local icon=texture(f,"icon","OVERLAY")
    icon:SetTexture(MEDIA..(ICONS[v] or "info"))
    icon:SetSize(size,size);icon:ClearAllPoints();icon:SetPoint(point,x,y)
    tint(icon,v=="accent" and p.accentText or p[v] or p.accentText)
end
function S.alert(f,s)
    local p=UI.Pal()
    local v=s.variant or "warn"
    box(f,7,p[v.."Soft"] or p.accentSoft,p[v.."Bd"] or p[v] or p.warn)
    variantIcon(f,v,16,"TOPLEFT",11,-10)
    local room=f:GetWidth()-46-(f.action and f.action:GetWidth()+8 or 0)
    f.label:ClearAllPoints();f.label:SetWidth(room)
    UI.Text(f.label,"textMain",12)
    if f.title then
        f.title:ClearAllPoints();f.title:SetPoint("TOPLEFT",f,"TOPLEFT",35,-11);f.title:SetWidth(room)
        UI.Text(f.title,"textMain",13)
        f.label:SetPoint("TOPLEFT",f,"TOPLEFT",35,-30)
    else f.label:SetPoint("LEFT",f,"LEFT",35,0) end
    f.label:SetSpacing(5)
end
function S.toast(f,s)
    local p=UI.Pal()
    box(f,7,p.bgDialog,p.bdStrong)
    shadow(f,p.shadowPopover,16)
    variantIcon(f,s.variant or "accent",16,"TOPLEFT",13,-12)
    f.label:ClearAllPoints();f.label:SetPoint("LEFT",f,"LEFT",37,0);f.label:SetWidth(f:GetWidth()-70)
    UI.Text(f.label,"textMain",13)
end
function S.pill(f,s)
    local p=UI.Pal()
    local v=s.variant
    box(f,12,v and p[v.."Soft"] or p.bgElevated,v and (p[v.."Bd"] or p[v]) or p.bdSubtle)
    UI.Text(f.label,v and "textMain" or "textMuted",12)
end
function S.badge(f,s)
    local p=UI.Pal()
    UI.Text(f.label,{1,1,1},12)
    -- Roboto digits sit low in the game's line box: lift them to the visual middle.
    f.label:ClearAllPoints();f.label:SetPoint("CENTER",f,"CENTER",0,1)
    local width=math.max(18,math.ceil(f.label:GetStringWidth())+(f.inline and 10 or 13))
    f:SetSize(width,18)
    local function capsule(key,layer,h,w,color)
        local left=texture(f,key.."L",layer,MEDIA.."circle")
        left:SetSize(h,h);left:ClearAllPoints();left:SetPoint("LEFT",(18-h)/2,0);tint(left,color)
        local right=texture(f,key.."R",layer,MEDIA.."circle")
        right:SetSize(h,h);right:ClearAllPoints();right:SetPoint("RIGHT",-(18-h)/2,0);tint(right,color)
        local mid=texture(f,key.."M",layer)
        mid:SetSize(math.max(1,w-18),h);mid:ClearAllPoints();mid:SetPoint("CENTER");UI.SetSolid(mid,color)
        if w<=18 then mid:Hide() end
        return left,right,mid
    end
    local l,r,m=capsule("ring","BACKGROUND",18,width,p.bgDialog)
    if f.inline then l:Hide();r:Hide();m:Hide() end
    capsule("fill","BORDER",f.inline and 18 or 15,width,s.variant and p[s.variant] or p.accentFill)
end

function S.search(f)
    local icon=texture(f,"icon","OVERLAY",MEDIA.."search")
    icon:SetSize(16,16);icon:ClearAllPoints();icon:SetPoint("LEFT",11,0);tint(icon,UI.Pal().textMuted)
end

-- The minimap has its own standard, shared by the addons of the game: a gold
-- ring over a dark disc. The kit follows it here and keeps only its colours for errors.
function S.minimap(b,s)
    local back=texture(b,"back","BACKGROUND","Interface\\Minimap\\UI-Minimap-Background")
    back:SetSize(25,25);back:ClearAllPoints();back:SetPoint("TOPLEFT",2,-4);back:SetAlpha(.6)
    b.icon:SetSize(18,18);b.icon:ClearAllPoints();b.icon:SetPoint("TOPLEFT",b,"TOPLEFT",s.down and 9 or 7,s.down and -8 or -6)
    -- The icon sits on a child frame, so the ring is drawn there to stay above it.
    -- It is registered on the button, so that a change of skin hides it.
    local ring=UI.Part(b,"kikita","ring",function() return b.icon:GetParent():CreateTexture(nil,"OVERLAY") end)
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder");ring:Show()
    ring:SetSize(54,54);ring:ClearAllPoints();ring:SetPoint("TOPLEFT",b,"TOPLEFT",0,0)
    if s.error then tint(ring,UI.Pal().danger) else ring:SetVertexColor(1,1,1,1) end
    local glow=texture(b,"glow","HIGHLIGHT","Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    glow:SetAllPoints(b);glow:SetBlendMode("ADD")
    b:SetAlpha(s.disabled and .45 or 1)
end

local tip,waiting
local function tipFrame()
    if tip then return tip end
    local f=UI.Frame("Frame",nil,UIParent)
    f:SetFrameStrata("TOOLTIP");f:SetClampedToScreen(true);f:Hide()
    UI.Scaled(f)
    f.title=f:CreateFontString(nil,"OVERLAY","GameFontNormal");f.title:SetPoint("TOPLEFT",13,-9);f.title:SetJustifyH("LEFT")
    f.body=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");f.body:SetJustifyH("LEFT")
    f.body:SetPoint("TOPLEFT",f.title,"BOTTOMLEFT",0,-4)
    f.title.kuiObject,f.body.kuiObject="GameFontNormal","GameFontHighlightSmall"
    tip=f
    return f
end
function S.showTooltip(target,title,text)
    local f=tipFrame()
    local p=UI.Pal()
    box(f,7,p.bgDialog,p.bdStrong)
    shadow(f,p.shadowPopover,16)
    UI.Text(f.title,"gold",13);UI.Text(f.body,"textMuted",12);f.body:SetSpacing(2)
    f.title:SetWidth(0);f.body:SetWidth(0)
    f.title:SetText(title or "");f.body:SetText(text or "")
    local width=math.min(234,math.max(f.title:GetStringWidth(),f.body:GetStringWidth()))
    f.title:SetWidth(width);f.body:SetWidth(width)
    f:SetSize(width+26,18+(f.title:GetStringHeight() or 13)+(text and 4+(f.body:GetStringHeight() or 12) or 0))
    f:ClearAllPoints();f:SetPoint("TOPLEFT",target,"BOTTOMLEFT",0,-6)
    -- appears after a short pause, as in the reference
    local left=.3
    f:SetAlpha(0);f:Show()
    f:SetScript("OnUpdate",function(self,elapsed)
        left=left-elapsed
        if left<=0 then self:SetScript("OnUpdate",nil);S.appear(self,6) end
    end)
end
function S.hideTooltip() if tip then tip:Hide() end end

-- Menus: a pool of popup frames, one per submenu depth, shared by every caller.
local ROW,PAD,SEP=30,4,5
local pool={}
local function popup(depth)
    if pool[depth] then return pool[depth] end
    local f=UI.Frame("Frame",nil,UIParent)
    f:SetFrameStrata("FULLSCREEN_DIALOG");f:SetClampedToScreen(true);f:EnableMouse(true);f:Hide()
    f:SetFrameLevel(10+depth*10)
    local scroll=UI.Scroll(f,200,100)
    scroll:ClearAllPoints();scroll:SetPoint("TOPLEFT",PAD,-PAD);scroll:SetPoint("BOTTOMRIGHT",-PAD,PAD)
    local content=UI.Frame("Frame",nil,scroll.scroll)
    scroll:SetContent(content)
    f.scroll,f.content,f.rows=scroll,content,{}
    UI.OnTheme(f,function()
        if UI.IsNative() then return end
        local p=UI.Pal()
        UI.Surface(f,7,p.bgDialog,p.bdStrong)
        shadow(f,p.shadowPopover,16)
    end)
    f:SetScript("OnHide",function()
        if pool[depth+1] then pool[depth+1]:Hide() end
        if UI.State.activePopover==f then
            UI.State.activePopover=nil
            if S.menuCatcher then S.menuCatcher:Hide() end
        end
    end)
    pool[depth]=f
    return f
end

-- How many UIParent units one unit of the frame takes.
local function ratio(frame) return frame:GetEffectiveScale()/UIParent:GetEffectiveScale() end

local function render(depth,items,spec,width)
    local f=popup(depth)
    UI.Scaled(f)
    local total,y=0,0
    for _,item in ipairs(items) do total=total+(item.separator and SEP or ROW) end
    local height=math.min(total+PAD*2,math.max(60,UIParent:GetHeight()/ratio(f)-24))
    f:SetSize(width,height)
    f.content:SetSize(width-PAD*2,total)
    f.scroll.scroll:SetVerticalScroll(0)
    for _,row in ipairs(f.rows) do row:Hide() end
    for i,item in ipairs(items) do
        local row=f.rows[i]
        if not row then
            row=UI.Frame("Button",nil,f.content)
            row.label=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
            row.label:SetPoint("LEFT",9,0);row.label:SetJustifyH("LEFT")
            row.arrow=UI.Frame("Frame",nil,row)
            row.arrow:SetSize(11,11);row.arrow:SetPoint("RIGHT",-8,0)
            row.line=row:CreateTexture(nil,"ARTWORK")
            row.line:SetPoint("LEFT",4,0);row.line:SetPoint("RIGHT",-4,0);row.line:SetHeight(1)
            row.icon=row:CreateTexture(nil,"ARTWORK")
            row.icon:SetSize(16,16);row.icon:SetPoint("LEFT",8,0)
            local s,paint=UI.Widget(row,"row",{menu=true})
            row.paint=paint
            UI.Interactive(row,s,paint)
            row:HookScript("OnEnter",function(self)
                if self.item.children and not self.item.disabled then
                    local child=render(depth+1,self.item.children,self.spec,210)
                    child:ClearAllPoints()
                    local right=self:GetRight()
                    if right and right*ratio(self)+(child:GetWidth()+4)*ratio(child)>UIParent:GetWidth() then
                        child:SetPoint("TOPRIGHT",self,"TOPLEFT",-4,PAD)
                    else child:SetPoint("TOPLEFT",self,"TOPRIGHT",4,PAD) end
                    child:Show()
                elseif pool[depth+1] then pool[depth+1]:Hide() end
            end)
            row:SetScript("OnClick",function(self)
                local it=self.item
                if it.children or it.disabled or it.title or it.separator then return end
                local sp=self.spec
                UI.CloseAllMenus()
                sp.onPick(it)
            end)
            f.rows[i]=row
        end
        row.item,row.spec=item,spec
        row:SetSize(width-PAD*2,item.separator and SEP-2 or ROW-2);row:ClearAllPoints();row:SetPoint("TOPLEFT",0,-y)
        y=y+(item.separator and SEP or ROW)
        local inset=item.icon and 32 or 9
        row.label:ClearAllPoints();row.label:SetPoint("LEFT",inset,0)
        row.label:SetWidth(width-PAD*2-inset-23);row.label:SetText(item.separator and "" or item.label or "")
        if item.icon then row.icon:SetTexture(MEDIA..item.icon);row.icon:Show() else row.icon:Hide() end
        if item.children then row.arrow:Show() else row.arrow:Hide() end
        local s=row.kui
        s.hover,s.down=false,false
        s.disabled=item.disabled and true or false
        s.danger=item.danger
        s.gold=item.title or (spec.selected~=nil and item.value==spec.selected)
        row:EnableMouse(not (item.title or item.separator))
        row.paint()
        if item.icon then tint(row.icon,s.danger and UI.Pal().dangerText or UI.Pal().textMain);row.icon:SetAlpha(s.disabled and .45 or 1) end
        if item.separator then UI.SetSolid(row.line,UI.Pal().bdSubtle);row.line:Show() else row.line:Hide() end
        row:Show()
    end
    f.scroll:SyncScroll()
    return f
end

-- A click anywhere outside the menu closes it: an invisible screen-wide button
-- under the popups (the dropdown that opened it is covered too).
local catcher
local function dismissOnClick()
    if not catcher then
        catcher=UI.Frame("Button",nil,UIParent)
        catcher:SetAllPoints(UIParent)
        catcher:SetFrameStrata("FULLSCREEN")
        catcher:RegisterForClicks("LeftButtonUp","RightButtonUp")
        catcher:SetScript("OnClick",function() UI.CloseAllMenus() end)
        S.menuCatcher=catcher
    end
    catcher:Show()
end
function S.openMenu(spec)
    local items=spec.items
    if spec.title then
        items={{label=spec.title,title=true}}
        for _,item in ipairs(spec.items) do items[#items+1]=item end
    end
    local width=math.max(spec.width or 200,200)
    width=math.min(width,UIParent:GetWidth()/UI.PixelScale()-24)
    local f=render(1,items,spec,width)
    f:ClearAllPoints()
    if spec.cursor then
        local x,y=GetCursorPosition()
        local scale=f:GetEffectiveScale()
        f:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",x/scale,y/scale)
    else
        local anchor=spec.anchor
        local up=UIParent:GetHeight()-(anchor:GetTop() or 0)*ratio(anchor)
        local down=(anchor:GetBottom() or 0)*ratio(anchor)
        local flip=down<(f:GetHeight()+5)*ratio(f) and up>down
        local right=(anchor:GetLeft() or 0)*ratio(anchor)+width*ratio(f)>UIParent:GetWidth()
        local side=right and "RIGHT" or "LEFT"
        if flip then f:SetPoint("BOTTOM"..side,anchor,"TOP"..side,0,4)
        else f:SetPoint("TOP"..side,anchor,"BOTTOM"..side,0,-4) end
    end
    f:Show()
    S.appear(f)
    UI.State.activePopover=f
    dismissOnClick()
end
function S.closeMenus()
    if catcher then catcher:Hide() end
    local menu=UI.State.activePopover
    UI.State.activePopover=nil
    if menu then menu:Hide() end
end
