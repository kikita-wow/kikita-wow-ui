local UI = KikitaUI
local ADDON = UI.ADDON
local MEDIA = UI.MEDIA
local WHITE = UI.WHITE
local NextName = UI.NextName
local State = UI.State
local SIZE = UI.SIZE
local DENSITY = UI.DENSITY
local CurDensity = UI.CurDensity
local CtrlSizeKey = UI.CtrlSizeKey
local CtrlH = UI.CtrlH
local Sp = UI.Sp
local SPACE = UI.SPACE
local PALETTES = UI.PALETTES
local ZONE_TREE = UI.ZONE_TREE
local IsNative = UI.IsNative
local Pal = UI.Pal
-- =============================================================================
--  Утилиты отрисовки скруглённых рамок для тем Kikita Dark / Light
-- =============================================================================
local function SetSolid(tex, c)
    tex:SetTexture(WHITE)
    tex:SetVertexColor(c[1], c[2], c[3], c[4] or 1)
end

local function DrawRoundedBox(frame, radius, fillCol, borderCol, layerOffset)
    local r = radius or 7
    local bgLayer = (layerOffset == 1) and "BORDER" or "BACKGROUND"
    local bdLayer = (layerOffset == 1) and "ARTWORK" or "BORDER"

    if not frame._kuiBox then
        local b = {}
        b.cfTL = frame:CreateTexture(nil, bgLayer)
        b.cfTR = frame:CreateTexture(nil, bgLayer)
        b.cfBL = frame:CreateTexture(nil, bgLayer)
        b.cfBR = frame:CreateTexture(nil, bgLayer)
        for _, t in ipairs({ b.cfTL, b.cfTR, b.cfBL, b.cfBR }) do
            t:SetTexture(MEDIA .. "corner_fill")
        end
        b.cfTR:SetTexCoord(1, 0, 0, 1)
        b.cfBL:SetTexCoord(0, 1, 1, 0)
        b.cfBR:SetTexCoord(1, 0, 1, 0)

        b.fMid = frame:CreateTexture(nil, bgLayer)
        b.fTop = frame:CreateTexture(nil, bgLayer)
        b.fBot = frame:CreateTexture(nil, bgLayer)
        b.fL   = frame:CreateTexture(nil, bgLayer)
        b.fR   = frame:CreateTexture(nil, bgLayer)

        b.csTL = frame:CreateTexture(nil, bdLayer)
        b.csTR = frame:CreateTexture(nil, bdLayer)
        b.csBL = frame:CreateTexture(nil, bdLayer)
        b.csBR = frame:CreateTexture(nil, bdLayer)
        for _, t in ipairs({ b.csTL, b.csTR, b.csBL, b.csBR }) do
            t:SetTexture(MEDIA .. "corner_stroke")
        end
        b.csTR:SetTexCoord(1, 0, 0, 1)
        b.csBL:SetTexCoord(0, 1, 1, 0)
        b.csBR:SetTexCoord(1, 0, 1, 0)

        b.eTop = frame:CreateTexture(nil, bdLayer)
        b.eBot = frame:CreateTexture(nil, bdLayer)
        b.eL   = frame:CreateTexture(nil, bdLayer)
        b.eR   = frame:CreateTexture(nil, bdLayer)

        frame._kuiBox = b
    end

    local b = frame._kuiBox
    b.cfTL:ClearAllPoints(); b.cfTL:SetPoint("TOPLEFT", 0, 0); b.cfTL:SetSize(r, r)
    b.cfTR:ClearAllPoints(); b.cfTR:SetPoint("TOPRIGHT", 0, 0); b.cfTR:SetSize(r, r)
    b.cfBL:ClearAllPoints(); b.cfBL:SetPoint("BOTTOMLEFT", 0, 0); b.cfBL:SetSize(r, r)
    b.cfBR:ClearAllPoints(); b.cfBR:SetPoint("BOTTOMRIGHT", 0, 0); b.cfBR:SetSize(r, r)

    b.fMid:ClearAllPoints(); b.fMid:SetPoint("TOPLEFT", r, -r); b.fMid:SetPoint("BOTTOMRIGHT", -r, r)
    b.fTop:ClearAllPoints(); b.fTop:SetPoint("TOPLEFT", r, 0); b.fTop:SetPoint("TOPRIGHT", -r, 0); b.fTop:SetHeight(r)
    b.fBot:ClearAllPoints(); b.fBot:SetPoint("BOTTOMLEFT", r, 0); b.fBot:SetPoint("BOTTOMRIGHT", -r, 0); b.fBot:SetHeight(r)
    b.fL:ClearAllPoints(); b.fL:SetPoint("TOPLEFT", 0, -r); b.fL:SetPoint("BOTTOMLEFT", 0, r); b.fL:SetWidth(r)
    b.fR:ClearAllPoints(); b.fR:SetPoint("TOPRIGHT", 0, -r); b.fR:SetPoint("BOTTOMRIGHT", 0, r); b.fR:SetWidth(r)

    for _, t in ipairs({ b.cfTL, b.cfTR, b.cfBL, b.cfBR, b.fMid, b.fTop, b.fBot, b.fL, b.fR }) do
        t:SetVertexColor(fillCol[1], fillCol[2], fillCol[3], fillCol[4] or 1)
    end
    for _, t in ipairs({ b.fMid, b.fTop, b.fBot, b.fL, b.fR }) do
        t:SetTexture(WHITE)
    end

    local bw = 1
    b.csTL:ClearAllPoints(); b.csTL:SetPoint("TOPLEFT", 0, 0); b.csTL:SetSize(r, r)
    b.csTR:ClearAllPoints(); b.csTR:SetPoint("TOPRIGHT", 0, 0); b.csTR:SetSize(r, r)
    b.csBL:ClearAllPoints(); b.csBL:SetPoint("BOTTOMLEFT", 0, 0); b.csBL:SetSize(r, r)
    b.csBR:ClearAllPoints(); b.csBR:SetPoint("BOTTOMRIGHT", 0, 0); b.csBR:SetSize(r, r)

    b.eTop:ClearAllPoints(); b.eTop:SetPoint("TOPLEFT", r, 0); b.eTop:SetPoint("TOPRIGHT", -r, 0); b.eTop:SetHeight(bw)
    b.eBot:ClearAllPoints(); b.eBot:SetPoint("BOTTOMLEFT", r, 0); b.eBot:SetPoint("BOTTOMRIGHT", -r, 0); b.eBot:SetHeight(bw)
    b.eL:ClearAllPoints(); b.eL:SetPoint("TOPLEFT", 0, -r); b.eL:SetPoint("BOTTOMLEFT", 0, r); b.eL:SetWidth(bw)
    b.eR:ClearAllPoints(); b.eR:SetPoint("TOPRIGHT", 0, -r); b.eR:SetPoint("BOTTOMRIGHT", 0, r); b.eR:SetWidth(bw)

    for _, t in ipairs({ b.csTL, b.csTR, b.csBL, b.csBR, b.eTop, b.eBot, b.eL, b.eR }) do
        if borderCol then
            t:Show()
            t:SetVertexColor(borderCol[1], borderCol[2], borderCol[3], borderCol[4] or 1)
        else
            t:Hide()
        end
    end
    for _, t in ipairs({ b.eTop, b.eBot, b.eL, b.eR }) do
        t:SetTexture(WHITE)
    end
end

local function SetBoxBorder(frame, borderCol)
    local b = frame and frame._kuiBox
    if not b then return end
    for _, t in ipairs({ b.csTL, b.csTR, b.csBL, b.csBR, b.eTop, b.eBot, b.eL, b.eR }) do
        t:SetVertexColor(borderCol[1], borderCol[2], borderCol[3], borderCol[4] or 1)
    end
end

local function SetBoxFill(frame, fillCol)
    local b = frame and frame._kuiBox
    if not b then return end
    for _, t in ipairs({ b.cfTL, b.cfTR, b.cfBL, b.cfBR, b.fMid, b.fTop, b.fBot, b.fL, b.fR }) do
        t:SetVertexColor(fillCol[1], fillCol[2], fillCol[3], fillCol[4] or 1)
    end
end

-- Цельная вертикальная пилюля из 3 текстур (не разъезжается на узких скроллбарах 6-8px)
local function DrawVPill(frame, fillCol, layer)
    local lyr = layer or "ARTWORK"
    if not frame._kuiVPill then
        local p = {}
        p.top = frame:CreateTexture(nil, lyr)
        p.top:SetTexture(IsNative() and WHITE or MEDIA .. "circle")
        p.top:SetTexCoord(0, 1, 0, 0.5)
        p.mid = frame:CreateTexture(nil, lyr)
        p.mid:SetTexture(WHITE)
        p.bot = frame:CreateTexture(nil, lyr)
        p.bot:SetTexture(IsNative() and WHITE or MEDIA .. "circle")
        p.bot:SetTexCoord(0, 1, 0.5, 1)
        frame._kuiVPill = p
    end
    local w = frame:GetWidth() or 6
    local r = w / 2
    local p = frame._kuiVPill
    p.top:ClearAllPoints()
    p.top:SetPoint("TOPLEFT", 0, 0)
    p.top:SetPoint("TOPRIGHT", 0, 0)
    p.top:SetHeight(r)

    p.bot:ClearAllPoints()
    p.bot:SetPoint("BOTTOMLEFT", 0, 0)
    p.bot:SetPoint("BOTTOMRIGHT", 0, 0)
    p.bot:SetHeight(r)

    p.mid:ClearAllPoints()
    p.mid:SetPoint("TOPLEFT", 0, -r)
    p.mid:SetPoint("BOTTOMRIGHT", 0, r)

    for _, t in ipairs({ p.top, p.mid, p.bot }) do
        t:SetVertexColor(fillCol[1], fillCol[2], fillCol[3], fillCol[4] or 1)
    end
end

local function MakeLabel(parent, text, size, color, fontObj)
    local object=fontObj or "GameFontNormal"
    local fs=parent:CreateFontString(nil,"OVERLAY",object)
    fs:SetText(text or "")
    local function paint()
        if IsNative() then
            fs:SetFontObject(object)
        else
            fs:SetFontObject(object)
            if size then
                local font=fs:GetFont()
                fs:SetFont(font,size,"")
            end
            local p=Pal()
            local c=type(color)=="string" and p[color] or color
            c=c or (object:find("GameFontNormal",1,true) and p.gold or p.textMain)
            fs:SetTextColor(c[1],c[2],c[3],c[4] or 1)
            fs:SetShadowOffset(0,0)
        end
    end
    fs.SetTone=function(_,tone) color=tone;paint() end
    UI.OnTheme(fs,paint)
    return fs
end

local function BoxVisible(frame,visible)
    local box=frame._kuiBox
    if not box then return end
    for _,t in pairs(box) do if visible then t:Show() else t:Hide() end end
end

-- Native surfaces use the unmodified Blizzard textures.
local function NativeSurface(frame,dialog)
    frame:SetBackdrop({
        bgFile=dialog and "Interface\\DialogFrame\\UI-DialogBox-Background" or "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile=dialog and "Interface\\DialogFrame\\UI-DialogBox-Border" or "Interface\\Tooltips\\UI-Tooltip-Border",
        tile=true,tileSize=dialog and 32 or 16,edgeSize=dialog and 32 or 12,
        insets=dialog and {left=11,right=12,top=12,bottom=11} or {left=3,right=3,top=3,bottom=3}
    })
    frame:SetBackdropColor(1,1,1,1)
    frame:SetBackdropBorderColor(1,1,1,1)
end
local function Surface(frame,r,fill,border)
    if IsNative() then
        BoxVisible(frame,false)
        NativeSurface(frame,false)
    else
        frame:SetBackdrop(nil)
        DrawRoundedBox(frame,r,fill,border)
        BoxVisible(frame,true)
        if not border then
            local b=frame._kuiBox
            for _,k in ipairs({"csTL","csTR","csBL","csBR","eTop","eBot","eL","eR"}) do b[k]:Hide() end
        end
    end
end
function UI.DividerPaint(line)
    if IsNative() then
        line:SetTexture("Interface\\FriendsFrame\\UI-FriendsFrame-OnlineDivider")
        line:SetVertexColor(1,1,1,1)
    else
        SetSolid(line,Pal().bdSubtle)
    end
end
UI.NativeSurface=NativeSurface

UI.SetSolid = SetSolid
UI.DrawRoundedBox = DrawRoundedBox
UI.SetBoxBorder = SetBoxBorder
UI.SetBoxFill = SetBoxFill
UI.DrawVPill = DrawVPill
UI.MakeLabel = MakeLabel
UI.Label = MakeLabel
UI.BoxVisible = BoxVisible
UI.Surface = Surface
