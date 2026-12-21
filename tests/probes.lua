-- Exercise the 3.0.0 release with fresh game globals for each case.
local controls = {}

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
    assert(F.click(LoadSmithFill))
    F.deny = nil
    F.tick(.35)
    assert(F.ns.inspect().block == "wait" and rendered("Awaiting confirmation"))
    assert(F.attempts == 1 and not F.pending and not F.cursor)
end
function controls.expired_barrier_hover()
    refuseDrop()
    F.tick(4.75)
    assert(rendered("Fill one slot") and F.update(.025) == 0)
    assert(F.attempts == 1 and #F.moves == 0)
    assert(F.click(LoadSmithFill))
    F.settle()
    assert(F.attempts == 2 and #F.moves == 1 and F.free() == 0)
end
function controls.persistent_lock_after_barrier()
    refuseDrop()
    F.bags[0][1].locked = true
    F.tick(4.75)
    assert(rendered("Awaiting confirmation") and F.update(.025) == 0)
    assert(F.click(LoadSmithFill) and F.attempts == 1)
    F.bags[0][1].locked = false
    F.event("ITEM_LOCK_CHANGED", 0, 1)
    F.tick(.25)
    assert(rendered("Fill one slot") and F.attempts == 1)
end
function controls.disabled_press_spans_expiry()
    refuseDrop()
    local b = LoadSmithFill
    b.scripts.OnMouseDown(b, "LeftButton")
    F.tick(4.75)
    assert(rendered("Fill one slot"))
    b.scripts.OnMouseUp(b, "LeftButton")
    b.scripts.OnClick(b, "LeftButton")
    F.settle()
    assert(F.attempts == 1 and #F.moves == 0)
end
function controls.expired_barrier_reenter()
    refuseDrop()
    F.tick(4.75)
    F.hover(nil)
    F.hover(LoadSmithFill)
    F.tick(.25)
    assert(rendered("Fill one slot"))
    assert(F.click(LoadSmithFill))
    F.settle()
    assert(F.attempts == 2 and #F.moves == 1)
end

-- The equipped bag never changes. One scan gets a zero slot count,
-- simulating an inventory refresh. All reads are restored before Free.
local function temporaryAbsence(status)
    F.bag(1, 1)
    start(1, 5)
    LoadSmith_Fill()
    F.tick(.55)
    local child = F.bags[1][1]
    assert(child and LoadSmithDB.units[child.guid] and F.ns.inspect().release == 1)
    local slots = C_Container.GetContainerNumSlots
    C_Container.GetContainerNumSlots = function(b)
        if b == 1 then return 0 end
        return slots(b)
    end
    if status then
        SlashCmdList.LOADSMITH("status")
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
function controls.status_retains_on_zero_size()
    local child = temporaryAbsence(true)
    assert(LoadSmithDB.units[child.guid] and F.ns.inspect().release == 1)
    LoadSmith_Free()
    F.settle()
    assert(#F.moves == 2 and F.attempts == 2 and F.free() == 1)
    assert(not next(LoadSmithDB.units))
end
function controls.replaced_bag_after_status()
    temporaryAbsence(true)
    function ItemLocation:CreateFromEquipmentSlot(s) return {guid="different-"..s} end
    assert(F.ns.inspect().release == 0)
    LoadSmith_Free()
    F.settle()
    assert(#F.moves == 1 and F.attempts == 1 and F.free() == 0)
    checkChat("No more tracked singles")
end
function controls.hud_retains_on_zero_size()
    local child = temporaryAbsence(false)
    assert(LoadSmithDB.units[child.guid] and F.ns.inspect().release == 1)
    LoadSmith_Free()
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
    LoadSmith_Fill()
    F.tick(.35)
    assert(child and child.guid and child.count == 1 and F.now - at < .2)
    return child, link
end
function controls.transient_missing_child_link()
    local child, link = childLink(false)
    assert(not child.link and F.ns.activity() and F.attempts == 1)
    assert(not next(LoadSmithDB.units))
    child.link = link
    F.event("BAG_UPDATE_DELAYED")
    F.settle()
    assert(F.attempts == 2 and #F.moves == 2 and F.free() == 0)
    assert(LoadSmithDB.units[child.guid] and F.ns.inspect().release == 2)
    LoadSmith_Free()
    LoadSmith_Free()
    F.settle()
    assert(F.attempts == 4 and F.free() == 2 and not next(LoadSmithDB.units))
end
function controls.link_wait_guid_swap()
    local child, link = childLink(false)
    assert(F.ns.activity() and F.attempts == 1 and not next(LoadSmithDB.units))
    child.guid, child.link = "another-single", link
    F.tick(.25)
    checkChat("Inventory changed")
    assert(not F.ns.activity() and not next(LoadSmithDB.units) and F.attempts == 1)
end
function controls.link_wait_timeout()
    local child, link = childLink(false)
    F.tick(3.45)
    assert(F.ns.activity() and F.attempts == 1)
    F.tick(.5)
    checkChat("Timed out")
    child.link = link
    F.event("BAG_UPDATE_DELAYED")
    F.settle()
    assert(F.attempts == 1 and #F.moves == 1 and not next(LoadSmithDB.units))
end
function controls.different_nonempty_link_stops()
    local child, link = childLink(true)
    assert(child.link and child.link ~= link)
    F.settle()
    checkChat("Inventory changed")
    assert(#F.moves == 1 and not next(LoadSmithDB.units))
end
function controls.transient_missing_guid_recovers()
    start(3, 5)
    local child, guid
    F.beforeEvents = function(op)
        F.beforeEvents = nil
        child = F.bags[op.dstBag][op.dstSlot]
        guid, child.guid = child.guid, nil
    end
    LoadSmith_Fill()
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
    LoadSmith_Fill()
    F.tick(1.6)
    assert(#F.moves == 2 and F.pending and F.pending.split)
    for i = 1, 3 do
        assert(F.click(LoadSmithFree))
        F.tick(.04)
    end
    F.settle()
    assert(#F.moves == 6 and F.attempts == 6 and parent.count == 12)
    assert(F.free() == 6 and not next(LoadSmithDB.units))
end
function controls.late_release_never_replays_queue()
    local parent = start(4, 9)
    LoadSmith_Fill()
    F.tick(1.3)
    assert(F.free() == 0 and F.ns.inspect().release == 3)
    F.delay = 5.2
    for i = 1, 3 do LoadSmith_Free() end
    F.tick(4.5)
    assert(F.pending and F.attempts == 4 and not F.ns.activity())
    LoadSmith_Free()
    checkChat("Still pending")
    F.tick(1.7)
    assert(F.free() == 1 and #F.moves == 4 and parent.count == 7)
    assert(F.ns.inspect().release == 2)
    F.delay = .18
    LoadSmith_Free()
    F.settle()
    assert(F.free() == 2 and F.attempts == 5 and parent.count == 8)
end
function controls.locked_general_falls_back_to_special()
    F.bag(0, 2)
    F.bag(1, 1, 32)
    local parent = F.put(0, 1, 101, 4)
    F.record()
    F.login()
    LoadSmith_Fill()
    F.tick(1.2)
    local general = F.bags[0][2]
    assert(general and F.ns.inspect().nextGeneral)
    general.locked = true
    local v = F.ns.inspect()
    assert(v.release == 1 and v.nextGeneral == false)
    LoadSmith_Free()
    LoadSmith_Free()
    F.tick(1.2)
    assert(F.free(1) == 1 and F.free(0) == 0 and F.attempts == 3)
    general.locked = false
    F.event("ITEM_LOCK_CHANGED", 0, 2)
    F.tick(.5)
    assert(F.attempts == 3)
    LoadSmith_Free()
    F.settle()
    assert(F.free(0) == 1 and parent.count == 4)
end
function controls.foreign_cursor_cancels_remaining_releases()
    start(4, 6)
    LoadSmith_Fill()
    F.tick(1.2)
    LoadSmith_Free()
    LoadSmith_Free()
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
    F.bindings.LOADSMITH_FILL="CTRL-SHIFT-ALT-PAGEDOWN"
    start(2,5)
    F.hover(LoadSmithFill)
    F.tick(.25)
    for _,v in ipairs(F.layers()) do
        if v.text and v.text:find("C-S-ALT-PgDn",1,true) then return end
    end
    error("missing abbreviated shortcut")
end
function controls.numpad_operator_hints()
    start(2,5)
    F.hover(LoadSmithFill)
    F.tick(.25)
    assert(rendered("Fill one slot"))
    local operators = {MULTIPLY="*", DIVIDE="/", PLUS="+", MINUS="-", DECIMAL=".", ADD="+", SUBTRACT="-"}
    for suffix, symbol in pairs(operators) do
        local key = "CTRL-SHIFT-ALT-NUMPAD"..suffix
        F.bindings.LOADSMITH_FILL = key
        for language, heading in pairs({en="Fill one slot", fr="Remplir une place"}) do
            SlashCmdList.LOADSMITH("lang "..language)
            F.event("UPDATE_BINDINGS")
            F.tick(.25)
            assert(rendered(heading.."   [C-S-ALT-NUM"..symbol.."]"), key)
            assert(GetBindingKey("LOADSMITH_FILL") == key)
        end
    end
end
function controls.transfer_diagram()
    F.bag(0,10)
    local parent=F.put(0,1,200,17)
    local untouched=F.put(0,2,201,10)
    F.record()
    F.login()
    LoadSmith_Fill()
    F.settle()
    F.delay=.35
    for i=1,3 do
        assert(F.click(LoadSmithFree))
        assert(select(2,F.ns.activity())==i and F.free()==0)
        F.tick(.1)
    end
    F.tick(.1)
    for i=1,3 do
        if i>1 then F.tick(.4) end
        assert(LoadSmithCount:GetText()==tostring(i) and F.free()==i)
        assert(parent.count==9+i and untouched.count==10)
        local n=0
        for _ in pairs(LoadSmithDB.units) do n=n+1 end
        assert(n==8-i)
    end
    F.settle()
end

-- Keep the command surface explicit. Check both languages through the
-- registered handler and exercise the real action and binding names.
function controls.command_identity()
    assert(SLASH_LOADSMITH1 == "/loadsmith" and SLASH_LOADSMITH2 == "/lsm")
    assert(not SLASH_LOADSMITH3 and type(SlashCmdList.LOADSMITH) == "function")
    for name in pairs(SlashCmdList) do assert(name == "LOADSMITH") end
    for name in pairs(_G) do
        if name:match("^SLASH_") then
            assert(name == "SLASH_LOADSMITH1" or name == "SLASH_LOADSMITH2")
        end
    end
    F.locale = "frFR"
    local parent = start(4, 4)
    assert(BINDING_HEADER_LOADSMITH == "LoadSmith")
    assert(BINDING_NAME_LOADSMITH_FILL == "Fill bags" and BINDING_NAME_LOADSMITH_FREE == "Free one slot")
    local command = SlashCmdList.LOADSMITH
    command("help")
    assert(table.concat(F.chat, " "):find("/lsm fill", 1, true))
    command("langue fr")
    assert(LoadSmithDB.language == "fr" and BINDING_NAME_LOADSMITH_FREE == "Libérer une place")
    command("aide")
    assert(table.concat(F.chat, " "):find("/lsm remplir", 1, true))
    command("remplir")
    F.settle()
    assert(parent.count == 1 and F.free() == 0)
    command("libérer")
    command("liberer")
    command("free")
    F.settle()
    assert(parent.count == 4 and F.free() == 3 and not next(LoadSmithDB.units))
    command("lang en")
    command("hide")
    assert(LoadSmithDB.forge.hidden)
    command("")
    assert(LoadSmithDB.language == "en" and LoadSmithForge:IsShown())
    command("status")
    checkChat("LoadSmith")
end

return controls
