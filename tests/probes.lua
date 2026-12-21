-- Release 2.0.1 characterizations. Run each function in a fresh fixture VM.
-- Controls assert normal behavior. Findings assert the *observed defect*
-- and must be converted to regression tests after a fix.
local controls, findings = {}, {}
local function start(slots, amount)
    F.bag(0, slots)
    local parent = F.put(0, 1, 200, amount)
    F.record()
    F.login()
    F.tick(.25)
    assert(F.attempts == 0)
    return parent
end
local function rendered(text)
    for _, layer in ipairs(F.layers()) do
        if layer.text == text then return true end
    end
    return false
end
local function checkChat(fragment)
    assert(F.chat[#F.chat]:find(fragment, 1, true), F.chat[#F.chat])
end

-- A drop can be refused after a successful pickup. The cursor is cleared
-- immediately, but the engine still applies its four-second barrier.
local function refuseDrop()
    start(2, 5)
    F.deny = "drop"
    assert(F.click(LoadsmithFill))
    F.deny = nil
    F.tick(.35)
    assert(F.ns.inspect().block == "wait" and rendered("Awaiting confirmation"))
    assert(F.attempts == 1 and not F.pending and not F.cursor)
    F.tick(4.75)
    local view = F.ns.inspect()
    assert(not view.block and view.fill == 1 and #F.moves == 0)
end
function findings.expired_barrier_hover()
    refuseDrop()
    assert(rendered("Awaiting confirmation"), "stale tip no longer present")
    assert(F.click(LoadsmithFill))
    assert(F.attempts == 1 and not F.pending, "first new click now reaches the engine")
    assert(F.click(LoadsmithFill))
    F.settle()
    assert(F.attempts == 2 and #F.moves == 1 and F.free() == 0)
    return "5.1s elapsed, engine ready, tooltip still waiting, two clicks to retry"
end
function controls.expired_barrier_reenter()
    refuseDrop()
    F.hover(nil)
    F.hover(LoadsmithFill)
    F.tick(.25)
    assert(rendered("Fill one slot"))
    assert(F.click(LoadsmithFill))
    F.settle()
    assert(F.attempts == 2 and #F.moves == 1)
end

-- The equipped bag never changes. One scan gets a zero slot count,
-- simulating an inventory refresh. All reads are restored before Free.
local function temporaryAbsence(status)
    F.bag(1, 1)
    start(1, 5)
    FullBags_Fill()
    F.tick(.55)
    local child = F.bags[1][1]
    assert(child and FullBagsDB.units[child.guid] and F.ns.inspect().release == 1)
    local slots = C_Container.GetContainerNumSlots
    C_Container.GetContainerNumSlots = function(b)
        if b == 1 then return 0 end
        return slots(b)
    end
    if status then
        SlashCmdList.FULLBAGS("status")
        checkChat("Tracked singles 0")
    else
        assert(F.ns.inspect().tracked == 0)
    end
    C_Container.GetContainerNumSlots = slots
    F.event("BAG_UPDATE_DELAYED")
    F.tick(.4)
    assert(F.bags[1][1] == child and not F.pending)
    return child
end
function findings.status_prunes_on_zero_size()
    local child = temporaryAbsence(true)
    assert(not FullBagsDB.units[child.guid] and F.ns.inspect().release == 0,
           "status now retains the mark")
    FullBags_Free()
    F.settle()
    assert(#F.moves == 1 and F.attempts == 1 and F.free() == 0)
    checkChat("No more tracked singles")
    return "one status read erases the mark, unchanged bag returns, no merge"
end
function controls.hud_retains_on_zero_size()
    local child = temporaryAbsence(false)
    assert(FullBagsDB.units[child.guid] and F.ns.inspect().release == 1)
    FullBags_Free()
    F.settle()
    assert(#F.moves == 2 and F.free() == 1)
end

-- The new child is visible with the correct count, GUID and ID. Vary
-- only when its hyperlink is readable or whether it differs.
local function childLink(replacement)
    start(3, 5)
    local child, link, at
    F.beforeEvents = function(op)
        F.beforeEvents = nil
        child = F.bags[op.dstBag][op.dstSlot]
        link, at = child.link, F.now
        child.link = replacement and link:gsub("item:200:", "item:200:9999:") or nil
    end
    FullBags_Fill()
    F.tick(.35)
    assert(child and child.guid and child.count == 1 and F.now - at < .2)
    return child, link
end
function findings.transient_missing_child_link()
    local child, link = childLink(false)
    assert(not child.link)
    child.link = link
    F.event("BAG_UPDATE_DELAYED")
    F.tick(.5)
    checkChat("Inventory changed")
    assert(F.ns.inspect().tracked == 0 and F.free() == 1)
    FullBags_Free()
    F.settle()
    assert(F.attempts == 1 and #F.moves == 1 and F.free() == 1)
    checkChat("No more tracked singles")
    return "link restored within 200ms, one split, no recorded child, Free cannot merge"
end
function controls.different_nonempty_link_stops()
    local child, link = childLink(true)
    assert(child.link and child.link ~= link)
    F.settle()
    checkChat("Inventory changed")
    assert(#F.moves == 1 and not next(FullBagsDB.units))
end
function controls.transient_missing_guid_recovers()
    start(3, 5)
    local child, guid
    F.beforeEvents = function(op)
        F.beforeEvents = nil
        child = F.bags[op.dstBag][op.dstSlot]
        guid, child.guid = child.guid, nil
    end
    FullBags_Fill()
    F.tick(.35)
    assert(child and not child.guid and F.attempts == 1)
    child.guid = guid
    F.event("BAG_UPDATE_DELAYED")
    F.settle()
    assert(F.attempts == 2 and #F.moves == 2 and F.ns.inspect().release == 2)
end

function controls.three_releases_off_slow_fill()
    local parent = start(7, 12)
    F.delay = .67
    FullBags_Fill()
    F.tick(1.6)
    assert(#F.moves == 2 and F.pending and F.pending.split)
    for i = 1, 3 do
        assert(F.click(LoadsmithFree))
        F.tick(.04)
    end
    F.settle()
    assert(#F.moves == 6 and F.attempts == 6 and parent.count == 12)
    assert(F.free() == 6 and not next(FullBagsDB.units))
end
function controls.late_release_never_replays_queue()
    local parent = start(4, 9)
    FullBags_Fill()
    F.tick(1.3)
    assert(F.free() == 0 and F.ns.inspect().release == 3)
    F.delay = 5.2
    for i = 1, 3 do FullBags_Free() end
    F.tick(4.5)
    assert(F.pending and F.attempts == 4 and not F.ns.activity())
    FullBags_Free()
    checkChat("Still pending")
    F.tick(1.7)
    assert(F.free() == 1 and #F.moves == 4 and parent.count == 7)
    assert(F.ns.inspect().release == 2)
    F.delay = .18
    FullBags_Free()
    F.settle()
    assert(F.free() == 2 and F.attempts == 5 and parent.count == 8)
end
function controls.locked_general_falls_back_to_special()
    F.bag(0, 2)
    F.bag(1, 1, 32)
    local parent = F.put(0, 1, 101, 4)
    F.record()
    F.login()
    FullBags_Fill()
    F.tick(1.2)
    local general = F.bags[0][2]
    assert(general and F.ns.inspect().nextGeneral)
    general.locked = true
    local v = F.ns.inspect()
    assert(v.release == 1 and v.nextGeneral == false)
    FullBags_Free()
    FullBags_Free()
    F.tick(1.2)
    assert(F.free(1) == 1 and F.free(0) == 0 and F.attempts == 3)
    general.locked = false
    F.event("ITEM_LOCK_CHANGED", 0, 2)
    F.tick(.5)
    assert(F.attempts == 3)
    FullBags_Free()
    F.settle()
    assert(F.free(0) == 1 and parent.count == 4)
end
function controls.foreign_cursor_cancels_remaining_releases()
    start(4, 6)
    FullBags_Fill()
    F.tick(1.2)
    FullBags_Free()
    FullBags_Free()
    local cursor = {kind = "spell", id = 42}
    F.cursor = cursor
    F.event("CURSOR_CHANGED")
    F.tick(.45)
    assert(F.cursor == cursor and F.free() == 1)
    F.cursor = nil
    F.event("CURSOR_CHANGED")
    F.settle()
    assert(#F.moves == 4 and F.attempts == 4 and F.ns.inspect().release == 2)
end

function controls.shortcut_paging()
    F.bindings.FULLBAGS_FILL="CTRL-SHIFT-ALT-PAGEDOWN"
    start(2,5)
    F.hover(LoadsmithFill)
    F.tick(.25)
    for _,v in ipairs(F.layers()) do
        if v.text and v.text:find("C-S-ALT-PgDn",1,true) then return end
    end
    error("missing abbreviated shortcut")
end
function findings.long_key_hidden()
    local key="CTRL-SHIFT-ALT-NUMPADMULTIPLY"
    F.bindings.FULLBAGS_FILL=key
    start(2,5)
    F.hover(LoadsmithFill)
    F.tick(.25)
    assert(rendered("Fill one slot") and GetBindingKey("FULLBAGS_FILL")==key)
    return "binding exists but no hint is appended to the enabled Fill heading"
end
function controls.transfer_diagram()
    F.bag(0,10)
    local parent=F.put(0,1,200,17)
    local untouched=F.put(0,2,201,10)
    F.record()
    F.login()
    FullBags_Fill()
    F.settle()
    F.delay=.35
    for i=1,3 do
        assert(F.click(LoadsmithFree))
        assert(select(2,F.ns.activity())==i and F.free()==0)
        F.tick(.1)
    end
    F.tick(.1)
    for i=1,3 do
        if i>1 then F.tick(.4) end
        assert(LoadsmithCount:GetText()==tostring(i) and F.free()==i)
        assert(parent.count==9+i and untouched.count==10)
        local n=0
        for _ in pairs(FullBagsDB.units) do n=n+1 end
        assert(n==8-i)
    end
    F.settle()
end

return {controls = controls, findings = findings}
