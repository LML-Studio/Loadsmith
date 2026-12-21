-- LoadSmith 3.0.0 · WoW Forever
local _,ns = ...
local french = false
local function L(fr,en) if french then return fr else return en end end
ns.L = L
BINDING_HEADER_LOADSMITH = "LoadSmith"
function ns.setLanguage(code)
    french = code=="fr"
    BINDING_NAME_LOADSMITH_FILL = L("Remplir les sacs","Fill bags")
    BINDING_NAME_LOADSMITH_FREE = L("Libérer une place","Free one slot")
end
-- Bindings can be read before the character's SavedVariables are available.
ns.setLanguage("en")

local C, I = C_Container, C_Item
local frame = CreateFrame("Frame")
local order, pending, interrupted
local MOVE_TIMEOUT = 4
local serial=0
function ns.revision() return serial end
local INCOMPLETE = {}
local function say(s) print("|cffffc86aLoadSmith|r  " .. s) end
-- Presentation cannot alter an inventory transaction or cause a retry.
local function signal(...) if ns.changed then pcall(ns.changed,...) end end

-- A failed or restricted read must never be mistaken for an empty slot.
local function public(v)
    if (issecretvalue and issecretvalue(v)) or (canaccessvalue and not canaccessvalue(v))
        or (type(v) == "table" and ((issecrettable and issecrettable(v))
            or (canaccesstable and not canaccesstable(v)))) then error("restricted") end
    return v
end

local function integer(n, lo, hi)
    assert(type(public(n)) == "number" and n >= lo and n <= hi and n == math.floor(n))
    return n
end

local function busy()
    return public(InCombatLockdown()) or public(UnitAffectingCombat("player"))
        or (UnitIsDeadOrGhost and public(UnitIsDeadOrGhost("player")))
        or (SpellIsTargeting and public(SpellIsTargeting()))
end

local function occupied()
    return public(GetCursorInfo()) ~= nil or public(CursorHasItem())
end

local function identity(loc)
    if I.DoesItemExist and not public(I.DoesItemExist(loc)) then error(INCOMPLETE) end
    local guid = public(I.GetItemGUID(loc))
    if type(guid) ~= "string" or guid == "" then error(INCOMPLETE) end
    return guid
end

local function bagInfo(b)
    local size = integer(C.GetContainerNumSlots(b), 0, 255)
    local bag = {b=b, size=size, free=0}
    if size == 0 then return bag end
    local free, mask = C.GetContainerNumFreeSlots(b)
    bag.free = integer(free, 0, size)
    bag.mask = public(mask) ~= nil and integer(mask, 0, 4294967295) or nil
    if b == 0 then
        bag.guid, bag.mask = "backpack", bag.mask or 0
    else
        local slot = integer(C.ContainerIDToInventoryID(b), 1, 255)
        local loc = ItemLocation:CreateFromEquipmentSlot(slot)
        bag.guid = identity(loc)
        bag.locked = I.IsLocked and public(I.IsLocked(loc))
    end
    -- Forever's fifth slot can hold a profession bag, or a reagent bag with mask 0.
    bag.general = bag.mask == 0 and b < 5
    return bag
end

local function read(b, s)
    local row = {b=b, s=s, key=b*256+s}
    local info = public(C.GetContainerItemInfo(b, s))
    if not info then
        if info ~= nil or public(C.GetContainerItemID(b, s)) ~= nil then error(INCOMPLETE) end
        return row
    end
    row.id = integer(info.itemID, 1, 2147483647)
    row.n = integer(info.stackCount, 1, 2147483647)
    row.locked = public(info.isLocked) ~= false
    row.bound, row.loot = public(info.isBound), public(info.hasLoot)
    row.link = public(info.hyperlink)
    row.guid = identity(ItemLocation:CreateFromBagAndSlot(b, s))
    return row
end

local function lastBag()
    local last = NUM_TOTAL_EQUIPPED_BAG_SLOTS
        or (NUM_BAG_SLOTS and NUM_REAGENTBAG_SLOTS and NUM_BAG_SLOTS + NUM_REAGENTBAG_SLOTS)
        or NUM_TOTAL_BAG_FRAMES or NUM_BAG_SLOTS
    return integer(last, 0, 5)
end

local function scan()
    -- Never enumerate bank tabs, keyring, equipped gear or virtual containers.
    local last = lastBag()
    local inv = {last=last, bags={}, slots={}, rows={}, ids={}, free=0, total=0, general=0}
    for b=0,last do
        local bag = bagInfo(b)
        inv.bags[b] = bag
        inv.total = inv.total + bag.size
        local count = 0
        for s=1,bag.size do
            local r = read(b,s)
            inv.slots[r.key], inv.rows[#inv.rows+1] = r, r
            if r.guid then
                if inv.ids[r.guid] then error(INCOMPLETE) end
                inv.ids[r.guid] = r
            else
                count = count + 1
            end
        end
        if count ~= bag.free then return nil end
        inv.free = inv.free + count
        if bag.general then inv.general = inv.general + count end
    end
    if inv.bags[0].size > 0 then return inv end
end

local function sameBag(a,b)
    return a.guid == b.guid and a.size == b.size and a.mask == b.mask
end

local function sameItem(a,b)
    return a.guid == b.guid and a.id == b.id and a.bound == b.bound and a.link == b.link
end

local function eligible(inv,r)
    if r.locked or inv.bags[r.b].locked or r.loot ~= false or type(r.bound) ~= "boolean"
        or type(r.link) ~= "string" or r.link == "" then return end
    local q = public(C.GetContainerItemQuestInfo(r.b, r.s))
    if not q or public(q.isQuestItem) ~= false or public(q.isActive) ~= false
        or (public(q.questID) or 0) > 0 then return end
    local id, _, _, _, _, class, sub = I.GetItemInfoInstant(r.id)
    if public(id) ~= r.id or not public(class) or class == 12 or not public(sub) then return end
    local loc = ItemLocation:CreateFromBagAndSlot(r.b, r.s)
    local cap = I.GetItemMaxStackSize and public(I.GetItemMaxStackSize(loc))
    if not cap and I.GetItemMaxStackSizeByID then cap = public(I.GetItemMaxStackSizeByID(r.id)) end
    if not cap then cap = public(select(8, I.GetItemInfo(r.id))) end
    if not cap or cap < r.n or cap < 2 or cap ~= math.floor(cap) then return end
    r.food = class == 0 and sub == (Enum and Enum.ItemConsumableSubclass and Enum.ItemConsumableSubclass.Fooddrink or 5)
    return cap
end

local function fits(bag, r)
    if not bag.mask then return false end
    if bag.general or bag.b == r.b then return true end
    if bag.mask == 0 then return public(select(17, I.GetItemInfo(r.id))) == true end
    local family = I.GetItemFamily and public(I.GetItemFamily(r.link))
    return family and bit and bit.band and bit.band(bag.mask, family) ~= 0
end

-- Reserve compatible specialty slots first. An augmenting path can move a
-- reservation to another stack when two bags compete for the same material.
-- These are plans only. Execute one move, discard the rest and scan again.
local function splitPair(inv)
    local first, others, special, ordinary = {}, {}, {}
    local supply,unrestricted,reserved = 0,0,0
    for _,r in ipairs(inv.rows) do
        local bag = inv.bags[r.b]
        if not r.id and not bag.locked and bag.mask then
            if bag.general then
                ordinary = ordinary or r
                unrestricted = unrestricted+1
            else special[#special+1] = r end
        elseif r.n and r.n > 1 and eligible(inv,r) then
            local pool = r.food and first or others
            pool[#pool+1] = r
            supply = supply+r.n-1
            r.reserved = {}
        end
    end
    for _,r in ipairs(others) do first[#first+1] = r end
    local options = {}
    for _,dst in ipairs(special) do
        if not options[dst.b] then
            local list = {}
            for _,r in ipairs(first) do
                if fits(inv.bags[dst.b],r) then list[#list+1] = r end
            end
            options[dst.b] = list
        end
    end
    local function reserve(dst,seen)
        for _,r in ipairs(options[dst.b]) do
            if not seen[r] then
                seen[r] = true
                local assigned = r.reserved
                if #assigned < r.n - 1 then assigned[#assigned+1] = dst; return true end
                for k,other in ipairs(assigned) do
                    if reserve(other,seen) then assigned[k] = dst; return true end
                end
            end
        end
    end
    for _,dst in ipairs(special) do if reserve(dst,{}) then reserved = reserved+1 end end
    for _,r in ipairs(first) do
        local dst = r.reserved[1] or ordinary
        if dst then return r,dst,math.min(supply,reserved+unrestricted) end
    end
end

-- Only store identities and physical addresses, never an action to resume.
local function ledger()
    if not LoadSmithDB then LoadSmithDB = {version=1, units={}} end
    assert(type(LoadSmithDB) == "table" and LoadSmithDB.version == 1 and type(LoadSmithDB.units) == "table")
    return LoadSmithDB.units
end

local function tracked(inv,choose,preview)
    local units, count = ledger(), 0
    local byParent,available = {},0
    local parent, unit
    for guid,mark in pairs(units) do
        local r = inv.ids[guid]
        local p = type(mark) == "table" and inv.ids[mark.parent]
        if not r or not p or p == r or r.n ~= 1 or r.key ~= mark.at or p.key ~= mark.origin
            or r.id ~= mark.id or p.id ~= mark.id or r.bound ~= mark.bound or p.bound ~= mark.bound
            or inv.bags[r.b].guid ~= mark.bag or inv.bags[p.b].guid ~= mark.sourceBag then
            if not preview then units[guid] = nil end
        else
            count = count + 1
            local cap = choose and eligible(inv,p)
            if cap and p.n < cap and eligible(inv,r) and r.link == p.link then
                if not unit or (inv.bags[r.b].general and not inv.bags[unit.b].general) then
                    parent, unit = p, r
                end
                local used = byParent[p] or 0
                if used < cap-p.n then byParent[p],available = used+1,available+1 end
            end
        end
    end
    return parent, unit, count, available
end

local function settled(op, inv)
    local old = op.before
    if inv.last ~= old.last then return "changed" end
    for b=0,old.last do
        if not sameBag(inv.bags[b],old.bags[b]) then return "changed" end
    end
    local p, u = inv.slots[op.p.key], inv.slots[op.u.key]
    if p.locked or u.locked then return end
    if not sameItem(p,op.p) then return "changed" end
    if p.n ~= op.p.n + (op.split and -1 or 1) then
        if p.n == op.p.n then return end
        return "changed"
    end
    if op.split then
        if not u.id then return end
        if u.n ~= 1 or u.id ~= p.id or u.bound ~= p.bound or old.ids[u.guid]
            or (op.childGuid and u.guid ~= op.childGuid) then return "changed" end
    elseif u.id then
        if sameItem(u,op.u) and u.n == 1 then return end
        return "changed"
    end
    for _,r in ipairs(old.rows) do
        if r ~= op.p and r ~= op.u then
            local now = inv.slots[r.key]
            if not sameItem(r,now) or r.n ~= now.n then return "changed" end
        end
    end
    if op.split then
        -- The child can become visible before its hyperlink. Pin its identity
        -- for later scans without recording a split or extending the deadline.
        if u.link == nil or u.link == "" then
            op.childGuid = u.guid
            return
        end
        if u.link ~= p.link then return "changed" end
        ledger()[u.guid] = {id=p.id, bound=p.bound, at=u.key, parent=p.guid, origin=p.key,
            bag=inv.bags[u.b].guid, sourceBag=inv.bags[p.b].guid}
    else
        ledger()[op.u.guid] = nil
    end
    return "ok"
end

local function matchesCursor(src)
    local kind,id,link = GetCursorInfo()
    if public(kind) ~= "item" or public(id) ~= src.id or public(link) ~= src.link then return false end
    local loc = C_Cursor and C_Cursor.GetCursorItem and public(C_Cursor.GetCursorItem())
    if loc then
        local b,s = loc:GetBagAndSlot()
        return public(b) == src.b and public(s) == src.s
    end
    return true
end

-- Both cursor calls occur on the same Lua stack. Never clear a pre-existing
-- cursor, chase a delayed cursor, retry a refusal or synthesize player input.
local function issue(inv,p,u,split)
    local src, dst = p, u
    if not split then src,dst = u,p end
    local function current(r)
        local bag = bagInfo(r.b)
        if not sameBag(bag, inv.bags[r.b]) or bag.locked then return false end
        local now = read(r.b, r.s)
        return sameItem(now,r) and now.n == r.n and not now.locked
    end
    if not current(src) or not current(dst) or busy() or occupied() then return false end
    local ok,issued = pcall(function()
        if split then C.SplitContainerItem(src.b,src.s,1) else C.PickupContainerItem(src.b,src.s) end
        if not order or busy() or not current(dst) or not matchesCursor(src) then return end
        pending.sent = true
        C.PickupContainerItem(dst.b,dst.s)
        return true
    end)
    if occupied() then
        if matchesCursor(src) and ClearCursor then ClearCursor() end
        return false
    end
    return ok and issued
end

local function halt(reason)
    frame:SetScript("OnUpdate",nil)
    frame:UnregisterAllEvents()
    if pending and pending.sent then
        -- Keep only a barrier, never resume a cancelled order or claim a late split.
        interrupted = {p=pending.p, u=pending.u, time=pending.time, split=pending.split}
    end
    order, pending = nil, nil
    signal("done")
    if reason then say(reason) end
end

-- During server latency poll only the two endpoints, not the whole inventory.
-- Another explicit command after an interruption must still respect their locks.
local function waiting(op)
    local p,u = op.p,op.u
    if p.b > lastBag() or u.b > lastBag() or public(C.GetContainerNumSlots(p.b)) < p.s
        or public(C.GetContainerNumSlots(u.b)) < u.s then return false end
    local a = public(C.GetContainerItemInfo(p.b,p.s))
    local b = public(C.GetContainerItemInfo(u.b,u.s))
    if (a and public(a.isLocked)) or (b and public(b.isLocked)) then return true end
    if GetTime() >= op.time + MOVE_TIMEOUT then return false end
    return (a and public(a.stackCount) == p.n) or (op.split and not b) or (not op.split and b ~= nil)
end

local function space(inv)
    return L("Places libres %d/%d, dont %d en sacs ordinaires.","%d/%d free slots, %d general."):format(inv.free,inv.total,inv.general)
end

function ns.activity()
    if not order then return end
    return order.fill and "fill" or "free",order.free+((pending and not pending.split) and 1 or 0),
        order.stopping,order.free
end

-- Read-only forecast for the forge. Never prune marks on an unsolicited event.
function ns.inspect()
    local inv = scan()
    if not inv then return end
    local view = {free=inv.free,total=inv.total,general=inv.general}
    if order then return view end
    if busy() then view.block="busy"
    elseif occupied() then view.block="cursor"
    elseif interrupted and waiting(interrupted) then
        view.block="wait"
        view.waitUntil=interrupted.time + MOVE_TIMEOUT
    else
        local _,unit,count,available = tracked(inv,true,true)
        if unit then view.nextGeneral = inv.bags[unit.b].general end
        view.tracked,view.release = count,available
        view.fill = inv.free>0 and select(3,splitPair(inv)) or 0
    end
    return view
end

local function step()
    if busy() or occupied() then return halt(L("Action interrompue. Vérifie le combat et le curseur.","Stopped. Check combat and cursor.")) end
    if pending and GetTime() >= pending.time + MOVE_TIMEOUT then
        return halt(L("Délai dépassé. Vérifie tes sacs avant de réessayer.","Timed out. Check your bags before retrying."))
    end
    if pending and waiting(pending) then return end
    local inv = scan()
    if not inv then
        if pending then return end
        return halt(L("Sacs en cours de mise à jour. Réessaie.","Bags updating. Try again."))
    end
    if pending then
        local state = settled(pending,inv)
        if not state then return end
        if state ~= "ok" then return halt(L("Inventaire modifié. Suite annulée.","Inventory changed. Queue cancelled.")) end
        if not pending.split then order.freed = order.freed + 1 end
        signal(pending.split and "strike" or "release",inv.free,inv.total,inv.general)
        pending = nil
    end

    local p,u = tracked(inv,order.free > 0)
    if order.free > 0 then
        if not u then return halt(L("Aucune autre unité suivie regroupable. ","No more tracked singles can merge. ") .. space(inv)) end
        order.free = order.free - 1
    elseif order.fill then
        if inv.free == 0 then return halt(L("Sacs pleins. ","Bags full. ") .. space(inv)) end
        p,u = splitPair(inv)
        if not u then return halt(L("Plus de pile compatible disponible. ","No compatible stacks left. ") .. space(inv)) end
    else
        return halt((L("Regroupements confirmés %d. ","Confirmed merges %d. ")):format(order.freed) .. space(inv))
    end
    pending = {before=inv, p=p, u=u, split=order.fill, time=GetTime()}
    if not issue(inv,p,u,order.fill) then return halt(L("Déplacement refusé ou incertain. Vérifie le curseur et les sacs.","Move refused or uncertain. Check your cursor and bags.")) end
    signal("queue",inv.free,inv.total,inv.general)
end

local function guard(fn,...)
    local ok,err = pcall(fn,...)
    if not ok then
        if rawequal(err,INCOMPLETE) and pending and pending.sent then return end
        halt(L("Lecture ou action indisponible. Vérifie le curseur et les sacs.","Read or action unavailable. Check your cursor and bags."))
    end
end

local function onUpdate(_, elapsed)
    order.wait = order.wait + elapsed
    if order.wait >= 0.08 then
        order.wait = 0
        guard(step)
    end
end

local function request(fill)
    if busy() or occupied() then return halt(L("Reviens hors combat, curseur libre.","Out of combat with an empty cursor only.")) end
    if order then
        if fill then return say(L("Opération déjà en cours.","Already working.")) end
        order.fill = false
        order.stopping = nil
        order.free = order.free + 1
        signal("queue")
        return
    end
    if interrupted and waiting(interrupted) then return say(L("Déplacement encore en attente. Réessaie plus tard.","Still pending. Try later.")) end
    interrupted = nil
    serial=serial+1
    order = {fill=fill,free=fill and 0 or 1,freed=0,wait=0}
    frame:RegisterEvent("PLAYER_REGEN_DISABLED")
    frame:RegisterEvent("PLAYER_LEAVING_WORLD")
    frame:SetScript("OnUpdate",onUpdate)
    step()
end

frame:SetScript("OnEvent",function() halt(L("Suite annulée.","Queue cancelled.")) end)
function LoadSmith_Fill() guard(request,true) end
function LoadSmith_Free() guard(request,false) end

local function status()
    if order then return say((L("1 en cours · %d en attente.","1 in progress · %d waiting.")):format(order.free)) end
    if busy() or occupied() then return say(L("Reviens hors combat, curseur libre.","Out of combat with an empty cursor only.")) end
    local inv = scan()
    if not inv then return say(L("Sacs indisponibles.","Bags unavailable.")) end
    -- Reporting a partial snapshot must never discard confirmed records.
    local _,_,count = tracked(inv,false,true)
    local sizes = {}
    for b=0,inv.last do sizes[#sizes+1] = inv.bags[b].size end
    say((L("Capacités (dos puis sacs) %s. %s %d unité(s) suivie(s).","Capacity (backpack first) %s. %s Tracked singles %d.")):format(table.concat(sizes," + "),space(inv),count))
end

local function language(code)
    if code=="fr" or code=="en" then
        local save=type(LoadSmithDB)=="table" and LoadSmithDB.version==1
        if save then LoadSmithDB.language=code end
        ns.setLanguage(code)
        signal("language")
        if not save then say(L("Langue modifiée pour cette session seulement.","Language changed for this session only.")) end
    end
    say(L("Français  ·  /loadsmith lang en  ·  /loadsmith lang fr",
        "English  ·  /loadsmith lang fr  ·  /loadsmith lang en"))
end

SLASH_LOADSMITH1, SLASH_LOADSMITH2 = "/loadsmith", "/lsm"
SlashCmdList.LOADSMITH = function(msg)
    local cmd = msg:gsub("é","e"):gsub("É","e"):lower():match("^%s*(.-)%s*$")
    local verb,code=cmd:match("^(%S+)%s*(.*)$")
    if verb=="lang" or verb=="langue" then language(code)
    elseif cmd == "remplir" or cmd == "fill" then LoadSmith_Fill()
    elseif cmd == "liberer" or cmd == "free" then LoadSmith_Free()
    elseif cmd == "etat" or cmd == "status" then guard(status)
    elseif cmd == "stop" then
        if order then
            order.fill,order.free,order.stopping = false,0,true
            signal("queue")
        end
        say(L("File annulée. Un déplacement déjà envoyé peut se terminer.","Stopped. A submitted move may still finish."))
    else
        if ns.command and ns.command(cmd) then return end
        say(L("/lsm remplir  ·  /lsm liberer  ·  /lsm etat  ·  /lsm stop","/lsm fill  ·  /lsm free  ·  /lsm status  ·  /lsm stop"))
        say(L("/loadsmith  ·  /lsm compact  ·  /lsm cacher  ·  /lsm reset  ·  /lsm mouvement",
            "/loadsmith  ·  /lsm compact  ·  /lsm hide  ·  /lsm reset  ·  /lsm motion"))
        language()
    end
end
