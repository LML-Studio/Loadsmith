-- Keep actual event and button callbacks. Record sizes without simulating layout.
local frames,labels={},{}
local methods={}
for name in ("SetFrameStrata SetClampedToScreen SetMovable EnableMouse SetPoint "..
    "SetVertexColor SetShadowOffset SetShadowColor SetJustifyH SetJustifyV "..
    "SetWordWrap SetDesaturated SetBlendMode SetRotation RegisterForClicks "..
    "RegisterForDrag ClearAllPoints SetTextColor"):gmatch("%S+") do
    methods[name]=function() end
end
function CreateFrame(kind,name,parent)
    local o=setmetatable({shown=true,parent=parent,scripts={},events={}},{__index=methods})
    if name then _G[name]=o end
    if kind=="text" then labels[#labels+1]=o
    elseif kind~="texture" then frames[#frames+1]=o end
    return o
end
function methods:CreateTexture() return CreateFrame("texture",nil,self) end
function methods:CreateFontString(name) return CreateFrame("text",name,self) end
function methods:SetTexture(path)
    if type(path)=="string" and path:match("Embers%.tga$") then F.flames=self end
end
function methods:SetTexCoord(u,v,y,z) self.uv={u,v,y,z} end
function methods:SetAlpha(a) self.alpha=a end
function methods:SetText(t) self.text=t end
function methods:GetText() return self.text end
function methods:SetFont(path,size) self.size=size; return true end
function methods:GetStringWidth() return F.measure(nil,self.size,self.text) end
function methods:GetCenter() return F.width/2,F.height/2 end
function methods:SetSize(w,h) self.width,self.height=w,h end
function methods:SetWidth(w) self.width=w end
function methods:GetWidth() return self.width or F.width end
function methods:GetHeight() return self.height or F.height end
function methods:SetScript(k,fn) self.scripts[k]=fn end
function methods:RegisterEvent(k) self.events[k]=true end
function methods:UnregisterEvent(k) self.events[k]=nil end
function methods:UnregisterAllEvents() self.events={} end
function methods:SetShown(v) self.shown=v end
function methods:Show() self.shown=true end
function methods:Hide() self.shown=false end
function methods:IsShown() return self.shown end
function methods:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
function methods:IsMouseOver() return F.over==self end
function IsShiftKeyDown() return F.shift or false end
function F.setShift(down)
    F.shift=down
    F.event("MODIFIER_STATE_CHANGED","LSHIFT",down and 1 or 0)
end
-- One repeating visual timer. Time advances only under F.tick().
C_Timer={}
function C_Timer.NewTicker(interval,fn)
    assert(not F.ticker and interval>0,"duplicate or invalid ticker")
    local t={interval=interval,nextAt=F.now+interval,callback=fn}
    function t:Cancel() assert(F.ticker==self); F.ticker=nil end
    F.ticker=t
    return t
end
function F.event(k,...)
    for _,o in ipairs(frames) do
        if o.events[k] then o.scripts.OnEvent(o,k,...) end
    end
end
function F.update(dt)
    local t=F.ticker
    if t and F.now>=t.nextAt then
        t.nextAt=t.nextAt+t.interval
        t.callback(t)
    end
    local n=0
    for _,o in ipairs(frames) do
        if o.shown and o.scripts.OnUpdate then
            o.scripts.OnUpdate(o,dt)
            n=n+1
        end
    end
    return n
end
function F.layers()
    local visible={}
    for _,o in ipairs(labels) do
        if o:IsVisible() and o.alpha~=0 and o.text then visible[#visible+1]=o end
    end
    return visible
end
function F.hover(o)
    if F.over==o then return end
    if F.over and F.over.scripts.OnLeave then F.over.scripts.OnLeave(F.over) end
    F.over=o
    if o and o.scripts.OnEnter then o.scripts.OnEnter(o) end
end
function F.click(o)
    assert(o:IsVisible() and o.scripts.OnClick,"not a visible button")
    F.hover(o)
    for _,name in ipairs({"OnMouseDown","OnMouseUp","OnClick"}) do
        if o.scripts[name] then o.scripts[name](o,"LeftButton") end
    end
    return true
end
F.bindings={}
function GetBindingKey(id) return F.bindings[id] end
function GetCVarBool() return false end
function GetLocale() return F.locale end
function F.load()
    UIParent=CreateFrame("Frame")
    SlashCmdList,F.ns={},{}
    for _,file in ipairs({"LoadSmith.lua","Forge.lua"}) do
        assert(loadstring(F.modules[file],"@"..file))("LoadSmith",F.ns)
    end
end
function F.login()
    F.event("ADDON_LOADED","LoadSmith")
    F.event("PLAYER_LOGIN")
    F.event("PLAYER_ENTERING_WORLD")
end
