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
local heat, fire = tex("Bloom","BACKGROUND",-2),tex("Fire","ARTWORK",4)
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
-- Confirmations cannot arrive more often than once every 80 ms.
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
local short,span,unit,drop,hot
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
    local show=hover and not moving and not tipDelay
    plaque:SetShown(not not show); heading:SetShown(not not show); note:SetShown(not not show)
    if not show then return end
    local headline,sub,color
    if hover==core then
        if view.free then
            local total=L(view.free>1 and "%d libres sur %d" or "%d libre sur %d","%d free of %d")
            local general=L(view.general>1 and "%d ordinaires" or "%d ordinaire","%d general")
            headline=total:format(view.free,view.total).."   ·   "..general:format(view.general)
        else headline=L("Inventaire indisponible","Inventory unavailable") end
        sub=short and L("Glisser  ·  Clic ouvre  ·  Clic droit masque","Drag  ·  Click to expand  ·  Right-click hides")
            or L("Glisser  ·  Clic replie  ·  Clic droit masque","Drag  ·  Click to fold  ·  Right-click hides")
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
            sub=L("Nourriture et boissons en priorité","Food and drink first")
        else
            headline=(view.release>0 and L("Libérer une place","Free one slot") or L("Aucune unité regroupable","No safe merges"))..shortcut("LOADSMITH_FREE")
            sub=view.release==0 and L("Uniquement les unités de LoadSmith","Only LoadSmith splits can be merged")
                or (view.nextGeneral and L("Prochaine ordinaire  ·  %d au total","Next general  ·  %d total")
                or L("Prochaine spéciale  ·  %d au total","Next specialized  ·  %d total")):format(view.release)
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

local function paintKey(k)
    local fill=k==left
    local b=k.button
    local x,y=span*k.sign,10*unit
    local enabled=view.free and not view.block and (active or (fill and view.fill>0 or not fill and view.release>0))
    k.enabled=not not enabled
    local over=hover==b and k.enabled
    local pressed=over and k.down
    local scale=(pressed and .95 or over and 1.045 or 1)*unit
    local w,h=122*scale,93*scale
    local dy=y+(pressed and 3*unit or over and -2*unit or 0)
    local center=x-k.sign*5*scale
    place(b,root,66*unit,60*unit,x-k.sign*3*unit,y+4*unit)
    place(k.face,root,w,h,x,dy)
    k.face:SetDesaturated(not k.enabled)
    k.face:SetAlpha(.99)
    tint(k.face,k.enabled and {1,1,1} or {.63,.69,.77})
    if fill then place(k.base,root,85*scale,36*scale,x+4*scale,dy+38*scale)
    else place(k.base,root,57*scale,48*scale,x+16*scale,dy+35*scale) end
    k.base:SetDesaturated(not k.enabled)
    place(k.shine,root,w,h,x,dy)
    k.shine:SetBlendMode("ADD")
    k.shine:SetAlpha(pressed and .14 or over and .38 or 0)
    place(k.lock,root,17*unit,20*unit,center+k.sign*26*unit,dy-7*unit)
    k.lock:SetShown(not k.enabled)
    place(k.chain,root,88*unit,88*unit,83*unit*k.sign,-28*unit)
    k.chain:SetRotation(k.sign*math.rad(56))
    place(k.stay,root,73*unit,73*unit,78*unit*k.sign,26*unit)
    k.stay:SetRotation(k.sign*math.rad(97))
    local title
    if fill then
        title=stopping and L("ARRÊT","WAIT") or active and "STOP" or L("REMPLIR","FILL")
    else
        title=queued>0 and (L("FILE ",short and "Q " or "QUEUE ")..queued) or short and "+1" or L("LIBÉRER 1","FREE 1")
    end
    write(k.title,tall,title,short and 12 or 17,k.enabled and cream or {.91,.88,.83},73*scale,center,dy+23*scale)
end

paint=function()
    active,queued,stopping,waiting=ns.activity()
    queued=queued or 0
    short=prefs.compact
    unit=short and .62 or 1
    span=133*unit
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
    paintKey(left); paintKey(right)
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
    if not effect and not due and not tipDelay then root:SetScript("OnUpdate",nil) end
end
function ns.changed(kind,free,total,general)
    if free then view={free=free,total=total,general=general} end
    if not root:IsShown() then return end
    if kind=="done" then refresh(); return end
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
    hover=b
    tipDelay=.19
    root:SetScript("OnUpdate",update)
    refresh()
end
local function onLeave(b)
    if hover==b then hover=nil; tipDelay=nil end
    left.down,right.down=false,false
    left.intent,right.intent=nil,nil
    if root:IsShown() then paint() end
end
local function bind(k)
    local b=k.button
    b:SetScript("OnEnter",onEnter)
    b:SetScript("OnLeave",onLeave)
    b:SetScript("OnMouseDown",function(_,mouse)
        if mouse=="LeftButton" then
            if view.block=="wait" then refresh() end
            k.down=true
            k.intent=k.enabled and {stop=not not active,revision=ns.revision()} or nil
            paintKey(k)
        end
    end)
    b:SetScript("OnMouseUp",function() k.down=false; paintKey(k) end)
    b:SetScript("OnClick",function(_,mouse)
        if mouse~="LeftButton" then return end
        local intent=k.intent
        k.intent=nil
        refresh()
        if not k.enabled then tipDelay=nil; tip(); return end
        -- A release can finish between mouse-down on STOP and mouse-up.
        -- Never turn that gesture into a fill or cancel a newer transaction.
        if not intent or (k==left and (intent.stop~=(not not active) or intent.revision~=ns.revision())) then return end
        if k==right then LoadSmith_Free()
        elseif intent.stop then SlashCmdList.LOADSMITH("stop")
        else LoadSmith_Fill() end
    end)
end
bind(left); bind(right)
core:RegisterForDrag("LeftButton")
core:SetScript("OnEnter",onEnter)
core:SetScript("OnLeave",onLeave)
core:SetScript("OnDragStart",function()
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
    if not moving then ns.command(mouse=="RightButton" and "hide" or "compact") end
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
    if cmd=="hide" or cmd=="cacher" then
        finishMove()
        prefs.hidden=true
        hover,due,tipDelay=nil,nil,nil
        left.intent,right.intent,left.down,right.down=nil,nil,nil,nil
        stopEffects()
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
            "UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED","UPDATE_BINDINGS","PLAYER_ALIVE","PLAYER_DEAD"}) do
            pcall(events.RegisterEvent,events,name)
        end
        if not prefs.hidden then show() end
    elseif root:IsShown() then
        if event=="UI_SCALE_CHANGED" or event=="DISPLAY_SIZE_CHANGED" then position() end
        if event=="PLAYER_ENTERING_WORLD" or event=="PLAYER_REGEN_DISABLED" or event=="PLAYER_REGEN_ENABLED" then
            refresh()
        elseif not ns.activity() then retries=0; later(.09) end
    end
end)
