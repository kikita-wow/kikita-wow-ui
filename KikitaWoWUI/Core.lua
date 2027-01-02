-- Kikita WoW UI. WoW 3.3.5a, Lua 5.1.
--
-- Components (Widgets\*.lua) own behaviour and layout and never look at the theme.
-- Skins (Skins\*.lua) own looks: one painter per role. A new component is one widget
-- file plus one painter in each skin.
local wasFallback=KikitaUI and KikitaUI.hasMedia==false
KikitaUI=KikitaUI or {}
local UI=KikitaUI
UI.apiVersion=1
UI.revision=6
UI.hasMedia=true

UI.ADDON="KikitaWoWUI"
UI.MEDIA="Interface\\AddOns\\"..UI.ADDON.."\\Media\\"
UI.WHITE="Interface\\Buttons\\WHITE8X8"

UI.State=UI.State or {theme="dark",density="normal"}
if wasFallback then UI.State.theme="dark" end
UI.Skins=UI.Skins or {}

-- Control heights of the design system. Density is stored for export compatibility only.
UI.SIZE={sm=28,md=34,lg=40}

UI.PALETTES={
    dark={
        bgDialog={29/255,32/255,40/255,1},bgPanel={24/255,27/255,34/255,1},
        bgElevated={37/255,41/255,52/255,1},bgInput={21/255,24/255,32/255,1},
        bdStrong={67/255,73/255,90/255,1},bdSubtle={44/255,49/255,63/255,1},
        textMain={238/255,241/255,247/255},textMuted={154/255,163/255,181/255},
        gold={.941,.753,.353},
        accent={.231,.510,.965,1},accentSoft={.231,.510,.965,.16},accentBd={.376,.647,.980,1},
        ok={.133,.773,.369,1},okSoft={.133,.773,.369,.15},
        warn={.961,.620,.043,1},warnSoft={.961,.620,.043,.16},
        danger={.937,.267,.267,1},dangerSoft={.937,.267,.267,.16},
        accentFill={.145,.388,.922,1},accentText={.376,.647,.980,1},
        dangerFill={.788,.165,.165,1},dangerText={1,.541,.541,1},goldText={.941,.753,.353,1},
        shadowPopover={0,0,0,.42},shadowDialog={0,0,0,.28},checkBg={.231,.231,.231,1},checkBd={.522,.522,.522,1},scrollThumb={.227,.251,.314,1},scrollThumbHover={.345,.376,.459,1},
    },
    light={
        bgDialog={1,1,1,1},bgPanel={.953,.957,.965,1},
        bgElevated={.945,.953,.969,1},bgInput={.973,.976,.988,1},
        bdStrong={.612,.639,.686,1},bdSubtle={.886,.898,.925,1},
        textMain={.067,.094,.153},textMuted={.373,.400,.459},
        gold={.604,.404,0},
        accent={.145,.388,.922,1},accentSoft={.145,.388,.922,.12},accentBd={.231,.510,.965,1},
        ok={.082,.502,.239,1},okSoft={.082,.502,.239,.11},
        warn={.706,.325,.035,1},warnSoft={.706,.325,.035,.11},
        danger={.725,.110,.110,1},dangerSoft={.725,.110,.110,.10},
        accentFill={.145,.388,.922,1},accentText={.114,.306,.847,1},
        dangerFill={.725,.110,.110,1},dangerText={.647,.090,.090,1},goldText={.486,.325,0,1},
        shadowPopover={.067,.094,.153,.16},shadowDialog={.067,.094,.153,.18},checkBg={1,1,1,1},checkBd={.463,.463,.463,1},scrollThumb={.773,.792,.831,1},scrollThumbHover={.553,.584,.647,1},
    },
}

function UI.CtrlH(size) return UI.SIZE[size or "md"] or UI.SIZE.md end

-- The size chosen in /kui. The factor scales whole windows, so controls,
-- spacing and text grow together: md 34 becomes sm 28 or lg 40.
UI.DENSITY={compact=28/34,normal=1,large=40/34}
-- One kit unit is one screen pixel at size M, as in the program and on the site: the game
-- stretches 768 units over the screen height. Screens taller than 1440 pixels
-- grow in proportion. The plain game look uses the same unit, so a window is
-- the same size with and without the kit.
function UI.PixelScale()
    local size=GetCVar and GetCVar("gxResolution")
    local height=size and tonumber(size:match("x(%d+)"))
    if not height or height<=0 then return 1 end
    return (UI.DENSITY[UI.State.density] or 1)*math.max(1,height/1440)*768/(height*UIParent:GetEffectiveScale())
end
local scaled=UI._scaled or setmetatable({},{__mode="k"})
UI._scaled=scaled
-- fit: shrink a window that would not fit on a small screen.
function UI.ApplyScale(frame)
    local s=UI.PixelScale()
    local w,h=frame:GetWidth() or 0,frame:GetHeight() or 0
    if scaled[frame]=="fit" and s~=1 and w>0 and h>0 then
        s=math.min(s,(UIParent:GetWidth()-16)/w,(UIParent:GetHeight()-16)/h)
    end
    frame:SetScale(s)
end
-- Every top-level frame of the kit is registered here.
function UI.Scaled(frame,fit)
    scaled[frame]=fit and "fit" or true
    UI.ApplyScale(frame)
end
function UI.RefreshScale()
    for frame in pairs(scaled) do UI.ApplyScale(frame) end
end
function UI.IsNative() return not UI.hasMedia or UI.State.theme=="blizzard" end
-- Icons by name: ours with the kit, the game's own without it.
-- Every path here exists in the 3.3.5a client files; a missing one draws
-- nothing and keeps whatever the texture showed before. {l,r,t,b} trims art.
local STOCK={
    sort={"Interface\\Buttons\\UI-RotationRight-Button-Up",.18,.82,.18,.82},
    stop={"Interface\\Buttons\\UI-GroupLoot-Pass-Up"},
    grid={"Interface\\Buttons\\UI-GuildButton-PublicNote-Up"},
    gear={"Interface\\Icons\\INV_Misc_Gear_01",.08,.92,.08,.92},
    lock={"Interface\\LFGFrame\\UI-LFG-ICON-LOCK",0,.72,0,.82},
    clip={"Interface\\Buttons\\UI-CheckBox-Check"},
    x={"Interface\\Buttons\\UI-Panel-MinimizeButton-Up",.18,.82,.18,.82},
}
function UI.IconPath(name) return UI.IsNative() and (STOCK[name] and STOCK[name][1]) or UI.MEDIA..name end

function UI.Pal() return UI.PALETTES[UI.State.theme] or UI.PALETTES.dark end
function UI.SkinName() return UI.IsNative() and "native" or "kikita" end
function UI.Skin() return UI.Skins[UI.SkinName()] end

function UI.NextName(prefix)
    local name
    repeat
        UI._uid=(UI._uid or 0)+1
        name="KUI_"..prefix.."_"..UI._uid
    until not _G[name]
    return name
end
-- Puts the named icon on a texture, trimmed as the art needs.
function UI.SetIconTexture(texture,name)
    texture:SetTexture(UI.IconPath(name))
    local art=UI.IsNative() and STOCK[name]
    if art and art[2] then texture:SetTexCoord(art[2],art[3],art[4],art[5]) else texture:SetTexCoord(0,1,0,1) end
end

-- The only CreateFrame of the ecosystem. Clicking any control raises its dialog.
function UI.Frame(kind,name,parent,template)
    local frame=CreateFrame(kind or "Frame",name,parent,template)
    if kind=="Button" or kind=="CheckButton" or kind=="EditBox" or kind=="ScrollFrame" then
        frame:HookScript("OnMouseDown",function(self)
            local p=self
            while p do
                if p._kuiDialog then UI.FocusDialog(p);return end
                p=p:GetParent()
            end
        end)
    end
    return frame
end

-- A child that draws above the parent's textures and stock children.
function UI.Overlay(parent,lift)
    local f=UI.Frame("Frame",nil,parent)
    f:SetAllPoints(parent)
    f:SetFrameLevel(parent:GetFrameLevel()+(lift or 2))
    return f
end

-- Repaint existing frames in place: no control is created anew on a theme change.
local painters=UI._painters or setmetatable({},{__mode="k"})
UI._painters=painters
function UI.OnTheme(frame,paint)
    painters[frame]=paint
    paint(frame)
end
-- Every frame that holds skin regions, including children that have no painter of their own.
local owners=UI._owners or setmetatable({},{__mode="k"})
UI._owners=owners
function UI.RefreshTheme()
    if UI.CloseAllMenus then UI.CloseAllMenus() end
    local name=UI.SkinName()
    for frame in pairs(owners) do
        if not frame.kuiSurface then UI.Isolate(frame,name) end
    end
    for frame,paint in pairs(painters) do paint(frame) end
    UI.RefreshScale()
end
-- The client keeps a font, color and shadow set by hand even after SetFontObject
-- with the same object, so copy them back from the font object.
function UI.StockFont(fs,object)
    fs:SetFontObject(object)
    local o=_G[object]
    if o and o.GetFont then
        fs:SetFont(o:GetFont())
        fs:SetTextColor(o:GetTextColor())
        fs:SetShadowColor(o:GetShadowColor())
        fs:SetShadowOffset(o:GetShadowOffset())
    end
end

-- Regions that belong to one skin only (textures, stock template children).
-- They are created on first use and hidden while the other skin is active.
function UI.Part(frame,skin,key,create)
    local parts=frame.kuiParts
    if not parts then parts={kikita={},native={}};frame.kuiParts=parts;owners[frame]=true end
    local part=parts[skin][key]
    if not part then part=create(frame);parts[skin][key]=part end
    return part
end
function UI.Isolate(frame,skin)
    if frame.kuiBackdrop and skin~="native" then frame:SetBackdrop(nil);frame.kuiBackdrop=false end
    local parts=frame.kuiParts
    if not parts then return end
    for _,part in pairs(parts[skin=="native" and "kikita" or "native"]) do part:Hide() end
end

-- Ties a frame to a role. The returned state table is what the painter reads.
function UI.Widget(frame,role,state)
    local s=state or {}
    frame.kui=s
    local function paint()
        local name=UI.SkinName()
        UI.Isolate(frame,name)
        local painter=UI.Skins[name][role]
        if painter then painter(frame,s) end
    end
    frame.Refresh=paint
    return s,paint
end

-- Hover, press and disabled state for anything clickable.
-- 3.3.5a buttons have no SetEnabled, so widgets provide it here.
function UI.Interactive(frame,s,paint)
    frame:HookScript("OnEnter",function() s.hover=true;paint() end)
    frame:HookScript("OnLeave",function() s.hover=false;s.down=false;paint() end)
    frame:HookScript("OnMouseDown",function() s.down=true;paint() end)
    frame:HookScript("OnMouseUp",function() s.down=false;paint() end)
    frame:HookScript("OnHide",function() s.hover=false;s.down=false;paint() end)
    frame:HookScript("OnEnable",function() s.disabled=false;paint() end)
    frame:HookScript("OnDisable",function() s.disabled=true;s.hover=false;s.down=false;paint() end)
    frame.SetEnabled=function(self,enabled)
        s.disabled=not enabled
        if enabled then self:Enable() else self:Disable() end
        paint()
    end
end

-- Text with a palette tone. Stock fonts and colors are kept by the native skin.
function UI.Text(fs,tone,size,object)
    fs.kuiTone=tone
    fs.kuiSize=size or fs.kuiSize
    fs.kuiObject=object or fs.kuiObject or "GameFontHighlightSmall"
    UI.Skin().text(fs)
end

function UI.Label(parent,text,size,color,fontObject)
    local fs=parent:CreateFontString(nil,"OVERLAY",fontObject or "GameFontNormal")
    fs:SetText(text or "")
    fs.kuiTone,fs.kuiSize,fs.kuiObject=color,size,fontObject or "GameFontNormal"
    fs.SetTone=function(self,tone) self.kuiTone=tone;UI.Skin().text(self) end
    UI.OnTheme(fs,function(self) UI.Skin().text(self) end)
    return fs
end

function UI.Surface(frame,radius,fill,border)
    local name=UI.SkinName()
    UI.Isolate(frame,name)
    frame.kuiSurface=true
    UI.Skins[name].surface(frame,radius,fill,border)
end

function UI.SetSolid(texture,c)
    texture:SetTexture(UI.WHITE)
    texture:SetVertexColor(c[1],c[2],c[3],c[4] or 1)
end

function UI.DividerPaint(line) UI.Skin().divider(line) end

function UI.Divider(parent)
    local line=parent:CreateTexture(nil,"ARTWORK")
    line:SetHeight(1)
    UI.OnTheme(line,UI.DividerPaint)
    return line
end
