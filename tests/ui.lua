-- Keep actual event and button callbacks. Geometry is outside these probes.
local frames,labels={},{}
local methods={}
for name in ("SetFrameStrata SetClampedToScreen SetMovable EnableMouse SetPoint SetSize "..
    "SetVertexColor SetTexture SetShadowOffset SetShadowColor SetJustifyH SetJustifyV "..
    "SetWordWrap SetAlpha SetDesaturated SetBlendMode SetRotation RegisterForClicks "..
    "RegisterForDrag ClearAllPoints SetTextColor"):gmatch("%S+") do
    methods[name]=function() end
end
function CreateFrame(kind,name)
    local o=setmetatable({shown=true,scripts={},events={}},{__index=methods})
    if name then _G[name]=o end
    if kind=="text" then labels[#labels+1]=o
    elseif kind~="texture" then frames[#frames+1]=o end
    return o
end
function methods:CreateTexture() return CreateFrame("texture") end
function methods:CreateFontString(name) return CreateFrame("text",name) end
function methods:SetText(t) self.text=t end
function methods:GetText() return self.text end
function methods:SetFont(path,size) self.size=size; return true end
function methods:GetStringWidth() return F.measure(nil,self.size,self.text) end
function methods:GetCenter() return F.width/2,F.height/2 end
function methods:GetWidth() return F.width end
function methods:GetHeight() return F.height end
function methods:SetScript(k,fn) self.scripts[k]=fn end
function methods:RegisterEvent(k) self.events[k]=true end
function methods:UnregisterEvent(k) self.events[k]=nil end
function methods:UnregisterAllEvents() self.events={} end
function methods:SetShown(v) self.shown=v end
function methods:Show() self.shown=true end
function methods:Hide() self.shown=false end
function methods:IsShown() return self.shown end
function F.event(k,...)
    for _,o in ipairs(frames) do
        if o.events[k] then o.scripts.OnEvent(o,k,...) end
    end
end
function F.update(dt)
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
        if LoadSmithForge.shown and o.shown and o.text then visible[#visible+1]=o end
    end
    return visible
end
function F.hover(o)
    if F.over==o then return end
    if F.over then F.over.scripts.OnLeave(F.over) end
    F.over=o
    if o then o.scripts.OnEnter(o) end
end
function F.click(o)
    F.hover(o)
    for _,name in ipairs({"OnMouseDown","OnMouseUp","OnClick"}) do
        o.scripts[name](o,"LeftButton")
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
