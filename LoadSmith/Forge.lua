-- The forge observes inventory state and delegates transfers to the engine.
local _, ns = ...
local L, media = ns.L, "Interface\\AddOns\\LoadSmith\\Media\\"
local brass, aqua, cream = {1,.59,.13}, {.18,1,.95}, {1,.95,.80}
local tall, display = "BarlowCondensed-Bold", "CinzelDecorative-Bold"
local root = CreateFrame("Frame","LoadSmithForge",UIParent)
root:Hide()
root:SetFrameStrata("MEDIUM")
root:SetClampedToScreen(true)
root:SetMovable(true)
root:EnableMouse(false)
if root.SetDontSavePosition then root:SetDontSavePosition(true) end

local prefs, hover, moving, active, queued, stopping, waiting
local view={}
local refresh, paint, update, position
local closePicker, togglePicker
local corePress,canStack
local function shifted()
    return IsShiftKeyDown and not not IsShiftKeyDown() or false
end
local due, effect, tipDelay
local function at(o,parent,x,y)
    o:ClearAllPoints()
    o:SetPoint("CENTER",parent,"CENTER",x,-y)
end
local function place(o,parent,w,h,x,y)
    o:SetSize(w,h)
    at(o,parent,x,y)
end
local function tint(o,col)
    o:SetVertexColor(col[1],col[2],col[3])
end
local function tex(file,layer,z)
    local t = root:CreateTexture(nil,layer or "ARTWORK",nil,z or 0)
    t:SetTexture(media..file..".tga")
    return t
end
local function label(name)
    local f = root:CreateFontString(name,"OVERLAY")
    f:SetShadowOffset(1,-1)
    f:SetShadowColor(.01,.015,.025,1)
    f:SetJustifyH("CENTER")
    f:SetJustifyV("MIDDLE")
    f:SetWordWrap(false)
    return f
end
local function write(o,face,str,n,col,w,x,y)
    str=tostring(str)
    o:SetTextColor(unpack(col))
    local function font()
        if not o:SetFont(media..face..".ttf",n,"") then o:SetFont(STANDARD_TEXT_FONT,n,"") end
    end
    font()
    o:SetText(str)
    while o:GetStringWidth()>w-1 and n>10 do n=n-1; font() end
    place(o,root,w,n+6,x,y)
end

-- Only the three opaque touch surfaces own mouse input. Chains, points and
-- transient readouts are textures on the click-through parent.
local function button(name)
    local b=CreateFrame("Button",name,root)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:EnableMouse(true)
    return b
end
local core=button("LoadSmithCore")
local plate, lens, glow = tex("Warplate"),tex("Lens","ARTWORK",1),tex("Rim","ARTWORK",2)
local heat, fire = tex("Bloom","BACKGROUND",-2),tex("Fire","ARTWORK",6)
local mouth, hearth = tex("Bloom","ARTWORK",3),tex("Bloom","ARTWORK",5)
local weight = tex("Weight","BORDER",1)
local links,marks={},{}
for i=1,3 do links[i]=tex("Link","BORDER") end
for i=1,12 do marks[i]=tex("Coal","ARTWORK",3) end
local inset,ordinary=tex("Tablet","ARTWORK",6),label("LoadSmithGeneral")
local count,caption=label("LoadSmithCount"),label("LoadSmithCaption")
local plaque,heading,note=tex("Tablet","OVERLAY",0),label(),label()
local sparks,flashes,shoulders={},{},{}
for i=1,12 do sparks[i]=tex("Spark","ARTWORK",6) end
for i=1,2 do shoulders[i]=tex("Bloom","ARTWORK",4); tint(shoulders[i],brass) end
-- A bounded pool absorbs bursts of confirmations without allocating frames.
for i=1,5 do
    flashes[i]={gem=tex("Ice","ARTWORK",5),aura=tex("Bloom","ARTWORK",4)}
end
local function key(name,file,side,colour)
    return {button=button(name), colour=colour, sign=side, face=tex(file,"BORDER",2),
        shine=tex(file,"BORDER",3), chain=tex("Chain","BACKGROUND"),
        stay=tex("Chain","BACKGROUND"), lock=tex("Lock","ARTWORK",3),
        base=tex(side<0 and "Foot" or "Clasp","BORDER",1), title=label(name.."Text")}
end
local left,right=key("LoadSmithFill","Strike",-1,brass), key("LoadSmithFree","Release",1,aqua)
local short,unit,drop,hot
local travel,linger,overPlate,reduced=0,0,false,false
local burnTimer
local flames=tex("Embers","ARTWORK",5)
flames:Hide()
local function element(i)
    local x,y=i%8,math.floor(i/8)
    flames:SetTexCoord(x/8,(x+1)/8,y/4,(y+1)/4)
end
local function flicker()
    if not hot or reduced or not root:IsShown() then return end
    local t=GetTime()
    element(math.floor(t*24)%32)
    -- Illuminate the original chimney independently of the rising tongues.
    local p=.5+.31*math.sin(t*12.9)+.19*math.sin(t*21.4)
    fire:SetAlpha(.70+.30*p)
    heat:SetAlpha(.68+.31*p)
    hearth:SetAlpha(.73+.27*p)
    fire:SetRotation(.095*math.sin(t*9.8))
end
local function extinguish()
    if burnTimer then burnTimer:Cancel(); burnTimer=nil end
    flames:Hide()
    fire:SetRotation(0)
    fire:SetAlpha(1); heat:SetAlpha(1); hearth:SetAlpha(1)
end
local function burn()
    if not hot or not flames.SetTexCoord or not root:IsShown()
        or (root.IsVisible and not root:IsVisible()) then extinguish(); return end
    place(flames,root,216*unit,216*unit,0,-26*unit)
    if reduced or not (C_Timer and C_Timer.NewTicker) then
        extinguish()
        element(9); flames:Show()
    elseif not burnTimer then
        flames:Show()
        flicker()
        burnTimer=C_Timer.NewTicker(1/24,flicker)
    end
end
root:SetScript("OnHide",extinguish)
root:SetScript("OnShow",function() if hot and unit then burn() end end)
local function stopEffects()
    effect=nil
    for _,s in ipairs(sparks) do s:Hide() end
    for _,s in ipairs(shoulders) do s:Hide() end
    for _,v in ipairs(flashes) do v.age=nil; v.gem:Hide(); v.aura:Hide() end
end
stopEffects()
-- All joints share the pivot in the breastplate. The weight hangs upright
-- from the last joint even on the first frame after a confirmation.
local function suspend(angle)
    local dx,dy=math.sin(angle),math.cos(angle)
    for i,link in ipairs(links) do
        local arm=11*i-3
        at(link,root,arm*dx*unit,(78+arm*dy)*unit)
    end
    local arm=drop-95
    at(weight,root,arm*dx*unit,(95+arm*dy)*unit)
end
local function animate(dt)
    effect.age=effect.age+dt
    local dir=effect.dir
    local a=math.min(1,effect.age/.48)
    local pulse=math.sin(math.pi*a)
    for _,v in ipairs(flashes) do
        if v.age then
            v.age=v.age+dt
            local u=math.min(1,v.age/.35)
            local x=v.dir*(113-56*u)*unit
            local y=(-8-39*u)*unit
            place(v.gem,root,16*unit,16*unit,x,y)
            v.gem:SetAlpha(math.min(1,6*(1-u)))
            place(v.aura,root,82*unit,82*unit,x,y)
            v.aura:SetAlpha(math.sin(u*math.pi)*.77)
            if u>=1 then v.age=nil; v.gem:Hide(); v.aura:Hide() end
        end
    end
    local spring=math.sin(a*math.pi*2)*(1-a)^2
    suspend(dir*.54*spring)
    for i,s in ipairs(sparks) do
        local side=i%2==0 and -1 or 1
        local x,y
        if hot then
            x=side*(8+(15+7*(i%6))*a)
            y=-69-(48+3*i)*a+18*a*a
        else
            x=side*(49+(i%5)*4+22*a)
            y=-14+(i%6)*10-46*a
        end
        local size=(10+i%3*6)*unit
        place(s,root,size,size,x*unit,y*unit)
        tint(s,i%3==0 and cream or dir>0 and aqua or brass)
        s:SetAlpha(pulse); s:Show()
    end
    if hot then
        local blaze=a>=1 and 0 or math.sin(math.pi*math.max(0,(effect.age-.08)/.40))
        place(fire,root,(54+14*blaze)*unit,(57+22*blaze)*unit,0,(-90-11*blaze)*unit)
        for i,s in ipairs(shoulders) do
            place(s,root,101*unit,95*unit,(i==1 and -1 or 1)*(28+55*a)*unit,-37*unit)
            s:SetAlpha(.80*math.sin(math.pi*math.min(1,effect.age/.4))); s:Show()
        end
    end
    if a>=1 then stopEffects() end
end

local keypad = {
    NUMPADMULTIPLY="NUM*", NUMPADDIVIDE="NUM/", NUMPADDECIMAL="NUM.",
    NUMPADPLUS="NUM+", NUMPADADD="NUM+", NUMPADMINUS="NUM-", NUMPADSUBTRACT="NUM-",
    NUMPADENTER="NUMEnt",
}
local function shortcut(command)
    local keyName=GetBindingKey and GetBindingKey(command)
    if not keyName or keyName=="" then return "" end
    keyName=keyName:gsub("NUMPAD[A-Z]+$",keypad)
    keyName=keyName:gsub("CTRL%-","C-"):gsub("SHIFT%-","S-"):gsub("NUMPAD","NUM")
    keyName=keyName:gsub("MOUSEWHEELUP",L("MOL+","WH+")):gsub("MOUSEWHEELDOWN",L("MOL-","WH-"))
        :gsub("BUTTON",L("B","MB")):gsub("PAGEDOWN","PgDn"):gsub("PAGEUP","PgUp")
        :gsub("DELETE","Del"):gsub("INSERT","Ins"):gsub("BACKSPACE","Bksp")
    if #keyName>12 then keyName=keyName:gsub("ALT%-","A-") end
    if #keyName>12 then return "" end
    return "   ["..keyName.."]"
end
local function tip()
    local show=hover and not moving and not tipDelay and not (LoadSmithPicker and LoadSmithPicker:IsShown())
    plaque:SetShown(not not show); heading:SetShown(not not show); note:SetShown(not not show)
    if not show then return end
    local headline,sub,color
    if hover==core then
        if view.free then
            local total=L(view.free>1 and "%d libres sur %d" or "%d libre sur %d","%d free of %d")
            local general=L(view.general>1 and "%d ordinaires" or "%d ordinaire","%d general")
            headline=total:format(view.free,view.total).."   ·   "..general:format(view.general)
        else headline=L("Inventaire indisponible","Inventory unavailable") end
        sub=shifted() and L("Maj + clic · Choisir l’objet prioritaire","Shift-click · Choose split priority")
            or short and L("Clic ouvre · Glisser · Maj + clic : priorité","Click to expand · Drag · Shift-click to prioritize")
            or L("Clic replie · Glisser · Maj + clic : priorité","Click to fold · Drag · Shift-click to prioritize")
        color=cream
    else
        local fill=hover==left.button
        color=fill and brass or aqua
        if not view.free then
            headline,sub=L("Lecture en attente","Waiting for bags"),L("Aucun déplacement","No movement")
        elseif view.block then
            headline = view.block=="cursor" and L("Curseur occupé","Cursor occupied")
                or view.block=="wait" and L("Réponse en attente","Awaiting confirmation")
                or L("Action suspendue","Action paused")
            sub=view.block=="wait" and L("Attends la fin du transfert","Wait for the transfer to finish")
                or L("Hors combat, en vie et curseur libre","Out of combat, alive, with an empty cursor")
        elseif active=="stack" then
            headline=fill and L("Arrêter la file","Stop queue") or L("Regroupement en cours","Stacking items")
            sub=stopping and L("Dernier transfert en cours","Finishing last transfer")
                or L("Un transfert vérifié à la fois","Checking each transfer")
        elseif active and not fill and shifted() then
            headline=L("Opération en cours","Already working")
            sub=L("Termine la file avant de tout regrouper","Finish the queue before stacking all")
        elseif active then
            headline=fill and (stopping and L("Arrêt demandé","Stopping") or L("Arrêter la file","Stop queue"))
                or L("Libérer une place","Free one slot")
            sub=queued>0 and L("1 en cours  ·  %d en attente","1 in progress  ·  %d waiting"):format(waiting)
                or stopping and L("Dernier transfert en cours","Finishing last transfer")
                or L("Libérer interrompt le remplissage","Free interrupts filling")
        elseif fill then
            headline=(view.fill==1 and L("Remplir une place","Fill one slot")
                or view.fill>0 and L("Remplir jusqu’à %d places","Fill up to %d slots"):format(view.fill)
                or view.free==0 and L("Sacs pleins","Bags full") or L("Aucune pile compatible","No compatible stacks"))..shortcut("LOADSMITH_FILL")
            sub=view.preferred and (L("Priorité · ","First · ")..view.preferred)
                or view.preferred==false and L("Choix indisponible · Priorité auto","Choice unavailable · Auto priority")
                or L("Nourriture et boissons en priorité","Food and drink first")
        elseif shifted() then
            headline=canStack and L("Tout regrouper","Stack all") or L("Aucune pile compatible","No compatible stacks")
            sub=L("Inclut les piles séparées à la main","Includes manually separated stacks")
        else
            headline=(view.release>0 and L("Libérer une place","Free one slot") or L("Aucune unité regroupable","No safe merges"))..shortcut("LOADSMITH_FREE")
            sub=(view.release==0 and L("Unités de LoadSmith","Only LoadSmith splits")
                or (view.nextGeneral and L("Prochaine ordinaire  ·  %d au total","Next general  ·  %d total")
                or L("Prochaine spéciale  ·  %d au total","Next specialized  ·  %d total")):format(view.release))
                ..L(" · Maj + clic regroupe tout"," · Shift-click stacks all")
        end
    end
    local cx,cy=root:GetCenter()
    local tw=math.min(354,UIParent:GetWidth()-8)
    local dx=math.max(tw/2+3-cx,math.min(0,UIParent:GetWidth()-cx-tw/2-3))
    local dy=cy>150*unit+68 and 150*unit+32 or -(135*unit+31)
    place(plaque,root,tw,64,dx,dy)
    write(heading,tall,headline,18,color,tw*.74,dx,dy-9)
    write(note,tall,sub,14,cream,tw*.73,dx,dy+9)
end

local function chain(t,sign,x1,y1,x2,y2)
    local dx,dy=x2-x1,y2-y1
    place(t,root,76*unit,math.sqrt(dx*dx+dy*dy)*unit,
        sign*(x1+x2)*.5*unit,(y1+y2)*.5*unit)
    t:SetRotation(sign*(math.pi*.5-math.atan(dy/dx)))
end
local function paintKey(k)
    local fill=k==left
    local b=k.button
    local s=travel*travel*(3-2*travel)
    local dock=.42+.58*s
    local x,y=(76+57*s)*unit*k.sign,(29-19*s)*unit
    local stackMode=not fill and hover==b and shifted()
    local enabled=view.free and not view.block and
        ((fill and (active or (view.fill or 0)>0))
        or (not fill and active~="stack" and
            ((stackMode and not active and canStack) or (not stackMode and (active or (view.release or 0)>0)))))
    k.enabled=not not enabled
    local over=hover==b and k.enabled
    local pressed=over and k.down
    local scale=(pressed and .95 or over and 1.045 or 1)*unit*dock
    local w,h=122*scale,93*scale
    local dy=y+(pressed and 3*unit or over and -2*unit or 0)
    local center=x-k.sign*5*scale
    place(b,root,66*unit*dock,60*unit*dock,x-k.sign*3*unit*dock,y+4*unit*dock)
    place(k.face,root,w,h,x,dy)
    k.face:SetDesaturated(not k.enabled)
    k.face:SetAlpha(.94+.05*s)
    tint(k.face,k.enabled and {1,1,1} or {.63,.69,.77})
    if fill then place(k.base,root,85*scale,36*scale,x+4*scale,dy+38*scale)
    else place(k.base,root,57*scale,48*scale,x+16*scale,dy+35*scale) end
    k.base:SetDesaturated(not k.enabled)
    place(k.shine,root,w,h,x,dy)
    k.shine:SetBlendMode("ADD")
    k.shine:SetAlpha(pressed and .14 or over and .38 or 0)
    place(k.lock,root,17*unit*dock,20*unit*dock,center+k.sign*26*unit*dock,dy-7*unit)
    k.lock:SetShown(not k.enabled)
    -- The attachment on the armor is fixed. The other tracks the moving tool.
    chain(k.chain,k.sign,47,-50,73+47*s,20-23*s)
    chain(k.stay,k.sign,42,30,74+40*s,34-12*s)
    local title
    if fill then
        title=stopping and L("ARRÊT","WAIT") or active and "STOP" or L("REMPLIR","FILL")
    elseif active=="stack" or (stackMode and not active) then
        title=active=="stack" and L("EN COURS","STACKING") or L("TOUT","STACK ALL")
    else
        title=queued>0 and (L("FILE ",short and "Q " or "QUEUE ")..queued) or short and "+1" or L("LIBÉRER 1","FREE 1")
    end
    local labelY=s>.76 and dy+23*scale or y+4*unit*dock
    write(k.title,tall,title,short and 12 or 17,k.enabled and cream or {.91,.88,.83},73*unit*dock,center,labelY)
    k.title:SetAlpha(math.max(0,(s-.76)/.24))
end

local function extend()
    return hover or overPlate or active or moving or left.down or right.down or linger>0
end
local function slide(dt)
    if left.down or right.down then return end
    if extend() then travel=reduced and 1 or math.min(1,travel+dt/.20)
    else travel=reduced and 0 or math.max(0,travel-dt/.24) end
end
local function sliding()
    if linger>0 then return true end
    if left.down or right.down then return false end
    if extend() then return travel<1 end
    return travel>0
end

-- The mantle listens only for motion. Clicks through gaps still reach the game.
local mantle
if root.SetMouseMotionEnabled and root.SetMouseClickEnabled then
    mantle=CreateFrame("Frame",nil,root)
    mantle:SetFrameLevel(root:GetFrameLevel())
    mantle:SetScript("OnEnter",function()
        overPlate,linger=true,0
        root:SetScript("OnUpdate",update)
    end)
    mantle:SetScript("OnLeave",function()
        overPlate,linger=false,.32
        if root:IsShown() then root:SetScript("OnUpdate",update) end
    end)
    mantle:SetMouseClickEnabled(false)
    mantle:SetMouseMotionEnabled(true)
    if mantle.SetPropagateMouseMotion then mantle:SetPropagateMouseMotion(true) end
end
local function wings()
    if mantle then place(mantle,root,(142+68*travel)*unit,110*unit,0,-5*unit) end
    paintKey(left); paintKey(right)
end

paint=function()
    active,queued,stopping,waiting=ns.activity()
    queued=queued or 0
    short=prefs.compact
    unit=short and .62 or 1
    local ok,value=pcall(GetCVarBool,"reducedMotion")
    reduced=not not (prefs.still or (ok and value))
    if reduced then slide(0) end
    local free=view.free
    hot=free==0
    if not hot then for _,s in ipairs(shoulders) do s:Hide() end end
    local colour=not free and {.60,.63,.65} or hot and brass or aqua
    root:SetSize(398*unit,302*unit)
    place(core,root,76*unit,70*unit,0,0)
    place(plate,root,168*unit,162*unit,0,7*unit)
    place(lens,root,78*unit,78*unit,0,0)
    place(glow,root,101*unit,101*unit,0,0)
    tint(lens,colour); tint(glow,colour)
    glow:SetAlpha(hover==core and 1 or .77)
    plate:SetAlpha(.97)
    place(heat,root,152*unit,152*unit,0,-53*unit)
    tint(heat,brass)
    heat:SetShown(hot)
    place(mouth,root,75*unit,26*unit,0,-66*unit)
    place(hearth,root,48*unit,11*unit,0,-64*unit)
    tint(mouth,brass); tint(hearth,{1,.90,.36})
    place(fire,root,54*unit,57*unit,0,-90*unit)
    mouth:SetShown(hot); hearth:SetShown(hot); fire:SetShown(hot)
    burn()
    local load=free and view.total>0 and math.floor((view.total-free)*12/view.total) or 0
    for i,m in ipairs(marks) do
        local radians=(i-1)*math.pi/6
        place(m,root,7*unit,8*unit,42*unit*math.sin(radians),-42*unit*math.cos(radians))
        m:SetShown(i<=load)
    end
    local special=free and free~=view.general
    inset:SetShown(not not special); ordinary:SetShown(not not special)
    if special then
        local w=short and 86 or 113
        place(inset,root,w,short and 20 or 27,0,56*unit)
        write(ordinary,tall,L(view.general>1 and "%d ORDINAIRES" or "%d ORDINAIRE","%d GENERAL"):format(view.general),short and 11 or 14,
            view.general==0 and brass or cream,w*.75,0,56*unit)
    end
    local labelText=not free and L("ATTENTE","WAIT") or hot and L("PLEIN","FULL") or L(free==1 and "LIBRE" or "LIBRES","FREE")
    write(count,display,free or "?",short and 24 or 40,cream,65*unit,0,-10*unit)
    write(caption,tall,labelText,short and 11 or 15,colour,56*unit,0,18*unit)
    -- One visible link of travel per opening up to the third quick release.
    local open=math.min(3,free or 0)
    drop=95+open*11
    for i,link in ipairs(links) do
        link:SetSize((i==2 and 9 or 12)*unit,18*unit)
        link:SetShown(i<=open)
    end
    weight:SetSize(22*unit,40*unit)
    suspend(0)
    weight:SetDesaturated(not free)
    wings()
    if sliding() then root:SetScript("OnUpdate",update) end
    tip()
end

local retries=0
local function later(delay)
    if not root:IsShown() then return end
    due=math.min(due or 10,delay)
    root:SetScript("OnUpdate",update)
end
refresh=function()
    if not root:IsShown() then return end
    due=nil
    if not ns.activity() then
        local ok,v=pcall(ns.inspect)
        view=ok and v or {}
        canStack=shifted() and hover==right.button and view.free and not view.block and ns.canRestack()
        if view.free then
            retries=0
            -- A refused drop may have no final inventory event. Recheck once
            -- at the deadline. Persistent locks then rely on normal events.
            if view.waitUntil then
                local remaining=view.waitUntil-GetTime()
                if remaining>0 then later(remaining) end
            end
        elseif retries<3 then retries=retries+1; later(.18*retries) end
    end
    paint()
end
update=function(_,dt)
    if due then due=due-dt; if due<=0 then refresh() end end
    if tipDelay then
        tipDelay=tipDelay-dt
        if tipDelay<=0 then tipDelay=nil; tip() end
    end
    if effect then
        animate(dt)
    end
    local before=travel
    linger=math.max(0,linger-dt)
    slide(dt)
    if travel~=before then wings() end
    if not effect and not due and not tipDelay and not sliding() then root:SetScript("OnUpdate",nil) end
end
function ns.changed(kind,free,total,general)
    if free then view={free=free,total=total,general=general} end
    if not root:IsShown() then return end
    if closePicker and (kind=="queue" or kind=="language") then closePicker() end
    if kind=="done" or kind=="priority" then refresh(); return end
    paint()
    if kind=="release" or kind=="strike" then
        local ok,reduced=pcall(GetCVarBool,"reducedMotion")
        if not prefs.still and not (ok and reduced) then
            effect={age=0,dir=kind=="release" and 1 or -1}
            for _,v in ipairs(flashes) do
                if not v.age then
                    v.age,v.dir=0,effect.dir
                    v.gem:SetTexture(media..(v.dir>0 and "Ice" or "Coal")..".tga")
                    tint(v.aura,v.dir>0 and aqua or brass)
                    v.gem:Show(); v.aura:Show()
                    break
                end
            end
            animate(0)
            root:SetScript("OnUpdate",update)
        end
    end
end
local function onEnter(b)
    hover,linger=b,0
    tipDelay=.19
    root:SetScript("OnUpdate",update)
    refresh()
end
local function onLeave(b)
    if hover==b then hover=nil; tipDelay=nil; linger=.32 end
    left.down,right.down=false,false
    left.intent,right.intent=nil,nil
    corePress=nil
    if root:IsShown() then paint() end
end
local function bind(k)
    local b=k.button
    b:SetScript("OnEnter",onEnter)
    b:SetScript("OnLeave",onLeave)
    b:SetScript("OnMouseDown",function(_,mouse)
        if mouse=="LeftButton" then
            if view.block=="wait" or (k==right and shifted()) then refresh() end
            k.down=true
            k.intent=k.enabled and {stop=not not active,revision=ns.revision(),stack=k==right and shifted()} or nil
            paintKey(k)
        end
    end)
    b:SetScript("OnMouseUp",function()
        k.down=false; paintKey(k)
        if sliding() then root:SetScript("OnUpdate",update) end
    end)
    b:SetScript("OnClick",function(_,mouse)
        if mouse~="LeftButton" then return end
        local intent=k.intent
        k.intent=nil
        refresh()
        if not k.enabled then tipDelay=nil; tip(); return end
        -- A release can finish between mouse-down on STOP and mouse-up.
        -- Never turn that gesture into a fill or cancel a newer transaction.
        if not intent or (k==left and (intent.stop~=(not not active) or intent.revision~=ns.revision())) then return end
        if k==right and intent.stack~=shifted() then return end
        if closePicker then closePicker() end
        if intent.stack then
            if not active and intent.revision==ns.revision() then ns.restack() end
        elseif k==right then LoadSmith_Free()
        elseif intent.stop then SlashCmdList.LOADSMITH("stop")
        else LoadSmith_Fill() end
    end)
end
-- A paged set of hanging tablets. Build once on first use. Only the opaque
-- centers of the controls accept clicks, never the frame or its outer tips.
do
    local panel, items, page, perPage, pages, chosen
    local function text(parent,align)
        local t=parent:CreateFontString(nil,"OVERLAY")
        t:SetJustifyH(align or "CENTER")
        t:SetWordWrap(false)
        t:SetShadowOffset(1,-1)
        t:SetShadowColor(.01,.015,.025,1)
        return t
    end
    local function fit(parent,t,str,size,width,x,color)
        if not t:SetFont(media..tall..".ttf",size,"") then t:SetFont(STANDARD_TEXT_FONT,size,"") end
        t:SetTextColor(unpack(color))
        t:SetWidth(0)
        t:SetText(str)
        -- Remove whole UTF-8 characters. The tooltip keeps the full name.
        local cut=str
        while #cut>0 and t:GetStringWidth()>width-1 do
            cut=cut:gsub(".[\128-\191]*$","")
            t:SetText(cut.."...")
        end
        place(t,parent,width,size+6,x,0)
    end
    local function plateAt(parent)
        local t=parent:CreateTexture(nil,"BACKGROUND")
        t:SetTexture(media.."Tablet.tga")
        return t
    end
    local function glowKey(b,over)
        b.title:SetTextColor(unpack(over and aqua or b.selected and brass or cream))
        if b.plate then b.plate:SetAlpha((b.selected or over) and 1 or .86) end
    end
    local function hideTip(b)
        if GameTooltip and GameTooltip:IsOwned(b) then GameTooltip:Hide() end
    end
    closePicker=function()
        if not items then return end
        items=nil
        panel:Hide()
        for _,b in ipairs(panel.rows) do hideTip(b); b.id,b.fullName=nil,nil end
    end
    local function apply(id)
        closePicker()
        if not ns.setPriority(id) then
            print("|cffffc86aLoadSmith|r  "..L("Sacs modifiés. Rouvre le choix.","Bags changed. Reopen the picker."))
        end
    end
    local function control(suffix,action)
        local b=CreateFrame("Button","LoadSmithPick"..suffix,panel)
        b:RegisterForClicks("LeftButtonUp","RightButtonUp")
        b.title=text(b)
        b:SetScript("OnEnter",function(self)
            glowKey(self,true)
            if self.fullName and self.title:GetText()~=self.fullName and GameTooltip then
                GameTooltip:SetOwner(self,"ANCHOR_TOP")
                GameTooltip:SetText(self.fullName)
                GameTooltip:Show()
            end
        end)
        b:SetScript("OnLeave",function(self) glowKey(self,false); hideTip(self) end)
        b:SetScript("OnClick",function(self,key)
            if not items or not self:IsVisible() then return end
            if key=="RightButton" or ns.activity() then closePicker()
            elseif key=="LeftButton" then action(self) end
        end)
        return b
    end
    local function draw()
        local w=panel:GetWidth()
        local inside=math.floor(w*.77)
        local function footer(b,x,width,str,visible)
            b:SetShown(visible)
            if not visible then return end
            place(b,panel,width,27,x,17*(perPage+1))
            fit(b,b.title,str,15,width-2,0,b.selected and brass or cream)
        end
        local title=L("DIVISER EN PRIORITÉ","SPLIT FIRST")
        fit(panel,panel.heading,title.."    "..page.." / "..pages,16,inside-44,-6,brass)
        at(panel.heading,panel,-6,-17*(perPage+1))
        for i,b in ipairs(panel.rows) do
            local item=i<=perPage and items[(page-1)*perPage+i]
            hideTip(b)
            b:SetShown(not not item)
            b.fullName,b.id=nil,nil
            if item then
                b.id,b.fullName=item.id,item.name
                b.selected=item.id==chosen
                place(b,panel,inside,28,0,(2*i-perPage-1)*17)
                place(b.plate,b,w,39,0,0)
                local x=inside/2
                place(b.icon,b,22,22,14-x,0)
                b.icon:SetTexture(item.icon or media.."Coal.tga")
                fit(b,b.title,item.name,16,inside-92,-7,cream)
                fit(b,b.qty,"+"..item.units,14,46,x-25,aqua)
                b.mark:SetShown(b.selected)
                place(b.mark,b,12,12,33-x,0)
                glowKey(b,b:IsMouseOver())
            end
        end
        panel.auto.selected=chosen==nil
        footer(panel.auto,0,inside-74,L("Auto · Nourriture et boissons","Auto · Food and drink"),true)
        footer(panel.back,17-inside/2,32,"<",page>1)
        footer(panel.next,inside/2-17,32,">",page<pages)
    end
    local function init()
        panel=CreateFrame("Frame","LoadSmithPicker",root)
        panel:Hide()
        panel:EnableMouse(false)
        panel:SetClampedToScreen(true)
        panel.header,panel.footer=plateAt(panel),plateAt(panel)
        panel.heading=text(panel)
        panel.empty, panel.message=plateAt(panel),text(panel)
        panel.rows={}
        for i=1,4 do
            local b=control(i,function(row) if row.id then apply(row.id) end end)
            b.title:SetJustifyH("LEFT")
            b.plate=plateAt(b)
            b.icon=b:CreateTexture(nil,"ARTWORK")
            b.icon:SetTexCoord(.07,.93,.07,.93)
            b.mark=b:CreateTexture(nil,"ARTWORK")
            b.mark:SetTexture(media.."Coal.tga")
            b.qty=text(b,"RIGHT")
            panel.rows[i]=b
        end
        panel.auto=control("Auto",function() apply(nil) end)
        panel.back=control("Prev",function() page=page-1; draw() end)
        panel.next=control("Next",function() page=page+1; draw() end)
        panel.close=control("Close",closePicker)
    end
    togglePicker=function()
        if items then closePicker(); return end
        if moving or ns.activity() or not root:IsShown() then return end
        local list=ns.priorities()
        if not list then
            print("|cffffc86aLoadSmith|r  "..L("Choix indisponible. Vérifie tes sacs.","Selection unavailable. Check your bags."))
            return
        end
        if not panel then init() end
        items,chosen=list,ns.priority()
        local cx,cy=root:GetCenter()
        local sw,sh=UIParent:GetWidth(),UIParent:GetHeight()
        local room=math.max(cy,sh-cy)
        perPage=math.max(1,math.min(4,#items,math.floor((room-59*unit-14)/34)-2))
        page,pages=1,math.max(1,math.ceil(#items/perPage))
        for i,r in ipairs(items) do if r.id==chosen then page=math.ceil(i/perPage); break end end
        local w,h=math.min(344,sw-8),34*(perPage+2)+6
        local gap=math.min(149*unit,math.max(0,room-h-5))
        place(panel,root,w,h,0,(cy>sh-cy and 1 or -1)*(gap+h/2))
        local y=17*(perPage+1)
        place(panel.header,panel,w,39,0,-y)
        place(panel.footer,panel,w,39,0,y)
        place(panel.close,panel,28,26,math.floor(w*.38)-15,-y)
        fit(panel.close,panel.close.title,"X",15,21,0,cream)
        local empty=#items==0
        panel.empty:SetShown(empty); panel.message:SetShown(empty)
        if empty then
            place(panel.empty,panel,w,39,0,0)
            fit(panel,panel.message,L("Aucune pile à diviser","No eligible stacks"),15,w*.7,0,cream)
        end
        draw()
        panel:Show()
        tip()
    end
end


bind(left); bind(right)
core:RegisterForDrag("LeftButton")
core:SetScript("OnEnter",onEnter)
core:SetScript("OnLeave",onLeave)
core:SetScript("OnMouseDown",function(_,mouse)
    corePress=mouse=="LeftButton" and {shift=shifted(),revision=ns.revision()} or nil
end)
core:SetScript("OnDragStart",function()
    corePress=nil
    closePicker()
    moving=true; tip(); root:StartMoving()
end)
local function finishMove()
    if not moving then return end
    root:StopMovingOrSizing()
    moving=nil
    local x,y=root:GetCenter()
    prefs.x,prefs.y=x/UIParent:GetWidth(),y/UIParent:GetHeight()
    if root.SetUserPlaced then root:SetUserPlaced(false) end
    position()
    tip()
end
core:SetScript("OnDragStop",finishMove)
core:SetScript("OnClick",function(_,mouse)
    local press=corePress
    corePress=nil
    if moving then return end
    if mouse=="RightButton" then ns.command("hide"); return end
    if not press or mouse~="LeftButton" or press.shift~=shifted() then return end
    if not press.shift then ns.command("compact")
    elseif not active and press.revision==ns.revision() then togglePicker(); tip() end
end)
position=function()
    local function coordinate(v,default)
        return type(v)=="number" and v>=0 and v<=1 and v or default
    end
    root:ClearAllPoints()
    root:SetPoint("CENTER",UIParent,"BOTTOMLEFT",
        coordinate(prefs.x,.77)*UIParent:GetWidth(),coordinate(prefs.y,.72)*UIParent:GetHeight())
end
local function show()
    prefs.hidden=false
    root:Show()
    position()
    retries=0
    refresh()
end
function ns.command(cmd)
    if not prefs then return end
    closePicker()
    if cmd=="hide" or cmd=="cacher" then
        finishMove()
        prefs.hidden=true
        hover,due,tipDelay=nil,nil,nil
        overPlate,travel,linger,corePress=false,0,0,nil
        left.intent,right.intent,left.down,right.down=nil,nil,nil,nil
        stopEffects(); extinguish()
        root:SetScript("OnUpdate",nil)
        root:Hide()
        print(L("|cffffc86aLoadSmith|r  /loadsmith pour rouvrir.","|cffffc86aLoadSmith|r  /loadsmith to reopen."))
    elseif cmd=="compact" then
        prefs.compact=not prefs.compact
        show()
    elseif cmd=="reset" or cmd=="recentrer" then
        prefs.x,prefs.y,prefs.compact=nil,nil,false
        show()
    elseif cmd=="motion" or cmd=="mouvement" then
        prefs.still=not prefs.still
        stopEffects()
        if root:IsShown() then paint() end
        print("|cffffc86aLoadSmith|r  "..(prefs.still and L("Mouvement réduit","Reduced motion")
            or L("Mouvement standard","Standard motion")))
    elseif cmd=="" or cmd=="show" or cmd=="afficher" then show()
    else return false end
    return true
end

local events=CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent",function(_,event,addon)
    if event=="ADDON_LOADED" then
        if addon=="LoadSmith" then
            events:UnregisterEvent(event)
            local db=LoadSmithDB
            ns.setLanguage(type(db)=="table" and db.version==1 and db.language)
        end
    elseif event=="PLAYER_LOGIN" then
        if LoadSmithDB==nil then LoadSmithDB={version=1,units={}} end
        prefs={}
        if type(LoadSmithDB)=="table" and LoadSmithDB.version==1 then
            if type(LoadSmithDB.forge)~="table" then LoadSmithDB.forge={} end
            prefs=LoadSmithDB.forge
        end
        for _,name in ipairs({"PLAYER_ENTERING_WORLD","BAG_UPDATE_DELAYED","PLAYER_EQUIPMENT_CHANGED",
            "ITEM_LOCK_CHANGED","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","CURSOR_CHANGED",
            "UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED","UPDATE_BINDINGS","PLAYER_ALIVE","PLAYER_DEAD","MODIFIER_STATE_CHANGED","CVAR_UPDATE"}) do
            pcall(events.RegisterEvent,events,name)
        end
        if not prefs.hidden then show() end
    elseif root:IsShown() then
        if event=="CVAR_UPDATE" then
            if type(addon)=="string" and addon:lower()=="reducedmotion" then stopEffects(); paint() end
            return
        end
        if event=="MODIFIER_STATE_CHANGED" then
            if hover==right.button or hover==core then
                if right.intent and right.intent.stack~=shifted() then right.intent=nil end
                if corePress and corePress.shift~=shifted() then corePress=nil end
                refresh()
            end
            return
        end
        if event~="UPDATE_BINDINGS" then closePicker() end
        if event=="UI_SCALE_CHANGED" or event=="DISPLAY_SIZE_CHANGED" then position() end
        if event=="PLAYER_ENTERING_WORLD" or event=="PLAYER_REGEN_DISABLED" or event=="PLAYER_REGEN_ENABLED" then
            refresh()
        elseif not ns.activity() then retries=0; later(.09) end
    end
end)
