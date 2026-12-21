-- In-memory inventory for the public probes. Only models APIs used here.
F={bags={}, moves={}, delay=.18, attempts=0, now=0, chat={}, serial=0}
NUM_BAG_SLOTS=4
local function bag(b)
    if not F.bags[b] then
        F.violation="unexpected container "..tostring(b)
        error(F.violation)
    end
    return F.bags[b]
end
function F.bag(b,n,mask) F.bags[b]={size=n,mask=mask or 0} end
for b=0,4 do F.bag(b,0) end
function F.put(b,s,id,n)
    F.serial=F.serial+1
    local r={id=id, count=n, guid="unit-"..F.serial, link="item:"..id..":0", locked=false}
    bag(b)[s]=r
    return r
end
function F.free(b)
    if b==nil then
        local total=0
        for i=0,4 do total=total+F.free(i) end
        return total
    end
    local n=0
    for i=1,bag(b).size do if not bag(b)[i] then n=n+1 end end
    return n
end
local function totals()
    local t={}
    for _,a in pairs(F.bags) do
        for i=1,a.size do
            local r=a[i]
            if r then
                assert(r.count>0 and r.count<=20)
                t[r.id]=(t[r.id] or 0)+r.count
            end
        end
    end
    return t
end
function F.record() F.initial=totals() end
function F.check()
    assert(not F.violation,F.violation)
    local t=totals()
    for id,n in pairs(F.initial) do assert(t[id]==n,"quantity changed") end
    for id in pairs(t) do assert(F.initial[id],"unexpected item") end
end
function print(line) F.chat[#F.chat+1]=line end
function GetTime() return F.now end
function InCombatLockdown() return false end
function UnitAffectingCombat() return false end
function GetCursorInfo()
    local c=F.cursor
    if c then return c.kind,c.id,c.link end
end
function CursorHasItem() return F.cursor and F.cursor.kind=="item" or false end
function ClearCursor()
    if not F.cursor or not F.cursor.item then F.violation="foreign cursor" end
    F.cursor=nil
end
ItemLocation={}
function ItemLocation:CreateFromEquipmentSlot(s) return {guid="bag-"..s} end
function ItemLocation:CreateFromBagAndSlot(b,s) return bag(b)[s] end
C_Item={}
function C_Item.GetItemGUID(loc) return loc.guid end
function C_Item.IsLocked(loc) return loc.locked or false end
function C_Item.GetItemMaxStackSize() return 20 end
function C_Item.GetItemInfoInstant(id) return id,nil,nil,nil,nil,id==200 and 0 or 7,5 end
function C_Item.GetItemFamily(link) return link:find("item:101:",1,true) and 32 or 0 end
bit={band=function(a,b) assert(a==32); return b==32 and 32 or 0 end}
C_Container={}
local C=C_Container
function C.GetContainerNumSlots(b)
    F.scans=(F.scans or 0)+1
    return bag(b).size
end
function C.GetContainerNumFreeSlots(b) return F.free(b),bag(b).mask end
function C.ContainerIDToInventoryID(b) return 20+b end
function C.GetContainerItemID(b,s) local r=bag(b)[s]; return r and r.id end
function C.GetContainerItemQuestInfo() return {isQuestItem=false,isActive=false} end
function C.GetContainerItemInfo(b,s)
    local r=bag(b)[s]
    if r then return {itemID=r.id,stackCount=r.count,isLocked=r.locked,
        isBound=r.bound or false,hasLoot=false,hyperlink=r.link} end
end
local function requireMove(condition)
    if not condition then F.violation="invalid or overlapping transfer"; error(F.violation) end
end
local function lift(b,s,amount)
    local r=bag(b)[s]
    requireMove(not F.cursor and not F.pending and r and not r.locked)
    local bulk=F.ns.activity()=="stack"
    if bulk then
        -- The test must explicitly allow a general merge. Ordinary fixtures
        -- still reject every untracked pickup, including a wrong mode switch.
        requireMove(F.allowStack and (not amount or
            (amount>0 and amount<r.count and amount==math.floor(amount))))
    elseif amount then
        requireMove(amount==1 and r.count>1)
    else
        requireMove(r.count==1 and r.parent)
    end
    F.attempts=F.attempts+1
    F.cursor={kind="item",item=r,id=r.id,link=r.link,b=b,s=s,
        split=amount~=nil,bulk=bulk and (amount or r.count)}
end
function C.SplitContainerItem(b,s,n) requireMove(type(n)=="number"); lift(b,s,n) end
function C.PickupContainerItem(b,s)
    local op=F.cursor
    if not op then return lift(b,s) end
    if F.deny=="drop" then return end
    local dest=bag(b)[s]
    requireMove(op.item and (bag(b).mask==0 or C_Item.GetItemFamily(op.link)==bag(b).mask))
    if op.bulk then
        requireMove(dest and dest~=op.item and not dest.locked and dest.id==op.id
            and dest.link==op.link and dest.bound==op.item.bound and dest.count+op.bulk<=20)
        op.recipient=dest
    elseif op.split then requireMove(not dest)
    else requireMove(dest and not dest.locked and dest.guid==op.item.parent and dest.count<20) end
    op.dstBag,op.dstSlot,op.ready=b,s,F.now+F.delay
    op.item.locked=true
    F.pending,F.cursor=op,nil
    F.event("ITEM_LOCK_CHANGED",op.b,op.s)
end
local function confirm(op)
    local b,s=op.dstBag,op.dstSlot
    if op.bulk then
        requireMove(bag(b)[s]==op.recipient and bag(op.b)[op.s]==op.item)
        op.recipient.count=op.recipient.count+op.bulk
        op.item.count=op.item.count-op.bulk
        if op.item.count==0 then bag(op.b)[op.s]=nil end
    elseif op.split then
        op.item.count=op.item.count-1
        F.put(b,s,op.id,1).parent=op.item.guid
    else
        bag(b)[s].count=bag(b)[s].count+1
        bag(op.b)[op.s]=nil
    end
    op.item.locked=false
    F.pending=nil
    F.moves[#F.moves+1]=op
    F.check()
    if F.beforeEvents then F.beforeEvents(op) end
    F.event("ITEM_LOCK_CHANGED",op.b,op.s)
    F.event("BAG_UPDATE_DELAYED")
end
function F.tick(seconds)
    local finish=F.now+seconds
    while F.now+.0001<finish do
        local dt=math.min(.025,finish-F.now)
        F.now=F.now+dt
        if F.pending and F.now>=F.pending.ready then confirm(F.pending) end
        F.update(dt)
    end
    F.check()
end
function F.settle()
    F.tick(12)
    assert(not F.pending and not F.cursor and not F.ns.activity())
    assert(F.update(.025)==0,"unexpected idle updates")
end
