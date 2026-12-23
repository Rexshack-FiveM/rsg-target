-- Aiming, option filtering, the menu and running the chosen option.
local core = exports['rsg-core']
local active, focused = false, false
local view, curMenu, lastSig, ctxSnap = {}, nil, nil, nil
local running = false

-- Player data and item counts are kept for a moment, because many options are checked in one go.
local CACHE = 200 -- ms
local pdata, pdataAt, counts, countsAt = nil, -CACHE, {}, -CACHE

local function data()
    local now = GetGameTimer()
    if now - pdataAt >= CACHE then pdata, pdataAt = core:GetPlayerData(), now end
    return pdata
end

local function itemCount(name)
    local now = GetGameTimer()
    if now - countsAt >= CACHE then counts, countsAt = {}, now end
    if not counts[name] then counts[name] = exports['rsg-inventory']:GetItemCount(name) or 0 end
    return counts[name]
end

---------------------------------------------------------------- checks
local function hasGroup(groups)
    if not groups then return true end
    local d = data()
    if not d or not d.job then return false end
    local held = { [d.job.name] = tonumber(d.job.grade) or 0 }
    if Config.GroupsUseAnyJob and type(d.jobs) == 'table' then
        for name, grade in pairs(d.jobs) do held[name] = math.max(held[name] or 0, tonumber(grade) or 0) end
    end
    if type(groups) == 'string' then groups = { groups } end
    for k, v in pairs(groups) do
        local name, grade
        if type(k) == 'number' then name, grade = v, 0 else name, grade = k, tonumber(v) or 0 end
        if held[name] and held[name] >= grade then return true end
    end
    return false
end

local function hasItems(items, any)
    if not items then return true end
    if GetResourceState('rsg-inventory') ~= 'started' then return false end
    if type(items) == 'string' then items = { items } end
    local all, some = true, false
    for k, v in pairs(items) do
        local name, count
        if type(k) == 'number' then name, count = v, 1 else name, count = k, tonumber(v) or 1 end
        if itemCount(name) >= count then some = true else all = false end
    end
    if any then return some end
    return all
end

local function boneOk(opt, ent, hit)
    if not opt.bones then return true end
    local bones = opt.bones
    if type(bones) ~= 'table' then bones = { bones } end
    local best, bd
    for _, b in ipairs(bones) do
        local idx = type(b) == 'number' and b or GetEntityBoneIndexByName(ent, b)
        if idx and idx ~= -1 then
            local d = #(GetWorldPositionOfEntityBone(ent, idx) - hit)
            if d <= Config.BoneDistance and (not bd or d < bd) then best, bd = idx, d end
        end
    end
    return best ~= nil, best
end

local function offsetOk(opt, ent, hit)
    if not opt.offset then return true end
    local o = opt.offset
    local c = opt.offsetAbsolute and (GetEntityCoords(ent) + vector3(o.x, o.y, o.z)) or GetOffsetFromEntityInWorldCoords(ent, o.x, o.y, o.z)
    return #(c - hit) <= (tonumber(opt.offsetSize) or 1.0)
end

---------------------------------------------------------------- aiming
local function aim()
    local o = GetFinalRenderedCamCoord()
    local rot = GetFinalRenderedCamRot(2)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local num = math.abs(math.cos(rx))
    local d = vector3(-math.sin(rz) * num, math.cos(rz) * num, math.sin(rx))
    local e = o + d * Config.MaxDistance
    local h = StartExpensiveSynchronousShapeTestLosProbe(o.x, o.y, o.z, e.x, e.y, e.z, Config.RayFlags, PlayerPedId(), 4)
    local _, hit, coords, _, ent = GetShapeTestResult(h)
    if hit ~= 1 then return nil, e end
    if ent and ent ~= 0 and DoesEntityExist(ent) and GetEntityType(ent) ~= 0 then return ent, coords end
    return nil, coords
end

-- All options registered for an entity. The second result says whether any of them is for this entity or its model,
-- and not only for every entity of its kind.
function Target.entityOptions(ent)
    local out = {}
    local function take(list) if list then for _, o in ipairs(list) do out[#out + 1] = o end end end
    local t = GetEntityType(ent)
    if t == 1 then
        if ent ~= PlayerPedId() then take(IsPedAPlayer(ent) and Target.globals.player or Target.globals.ped) end
    elseif t == 2 then take(Target.globals.vehicle)
    elseif t == 3 then take(Target.globals.object) end
    local general = #out
    take(Target.models[GetEntityModel(ent)])
    if NetworkGetEntityIsNetworked(ent) then take(Target.net[NetworkGetNetworkIdFromEntity(ent)]) end
    take(Target.locals[ent])
    return out, #out > general
end

-- All options registered for what the player is aiming at (before the per-option checks).
local function candidates(ent, coords)
    local out = {}
    if ent then
        for _, o in ipairs((Target.entityOptions(ent))) do out[#out + 1] = { opt = o, ent = ent } end
    end
    for id, z in pairs(Target.zones) do
        if #z.options > 0 and Target.inZone(z, coords) then
            for _, o in ipairs(z.options) do out[#out + 1] = { opt = o, ent = ent, zone = id } end
        end
    end
    return out
end

-- The checks that do not depend on where the player aims: job, items and the script's own canInteract.
function Target.usable(o, ent, dist, coords, bone)
    if not hasGroup(o.groups) or not hasItems(o.items, o.anyItem) then return false end
    if not o.canInteract then return true end
    local ok, res = pcall(o.canInteract, ent, dist, coords, o.name, bone)
    return ok and res and true or false
end

local function filter(cands, coords)
    local pcoords = GetEntityCoords(PlayerPedId())
    local dist = #(pcoords - coords)
    local res = {}
    for _, c in ipairs(cands) do
        local o = c.opt
        if (o.menuName or nil) == curMenu and dist <= (tonumber(o.distance) or Config.DefaultDistance) then
            local ok, bone = true, nil
            if c.ent then
                ok, bone = boneOk(o, c.ent, coords)
                if ok then ok = offsetOk(o, c.ent, coords) end
            end
            if ok and Target.usable(o, c.ent, dist, coords, bone) then res[#res + 1] = { opt = o, ctx = { entity = c.ent, coords = coords, distance = dist, zone = c.zone, name = o.name } } end
        end
    end
    return res
end

---------------------------------------------------------------- menu
local function push(force)
    local items, sig = {}, {}
    if curMenu then items[1] = { back = true, label = L('back'), icon = 'arrow-left' } sig[1] = 'back' end
    for _, v in ipairs(view) do
        items[#items + 1] = { label = v.opt.label or v.opt.name or '?', icon = v.opt.icon, color = v.opt.iconColor, menu = v.opt.openMenu ~= nil }
        sig[#sig + 1] = (v.opt.label or '') .. '|' .. (v.opt.icon or '')
    end
    local s = table.concat(sig, ';')
    if not force and s == lastSig then return end
    lastSig = s
    SendNUIMessage({ action = 'update', items = items, hit = #items > 0 })
end

local function stop()
    if not active then return end
    active, focused, curMenu, lastSig, view, ctxSnap = false, false, nil, nil, {}, nil
    Target.active, Target.focused, Target.aimed = false, false, nil
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({ action = 'hide' })
end

local function run(item)
    local o, ctx = item.opt, item.ctx
    local d = { entity = ctx.entity, coords = ctx.coords, distance = ctx.distance, zone = ctx.zone, name = o.name }
    stop()
    local ok, err = true, nil
    if o.onSelect then ok, err = pcall(o.onSelect, d)
    elseif o.export then
        local res, fn = tostring(o.export):match('^(.-)%.(.+)$')
        if res then ok, err = pcall(function() return exports[res][fn](exports[res], d) end) end
    elseif o.event then TriggerEvent(o.event, d)
    elseif o.serverEvent then
        if d.entity and NetworkGetEntityIsNetworked(d.entity) then d.entity = NetworkGetNetworkIdFromEntity(d.entity) else d.entity = nil end
        TriggerServerEvent(o.serverEvent, d)
    elseif o.command then ExecuteCommand(o.command) end
    if not ok then print(('^1[rsg-target] %s of %s failed: %s^0'):format(o.name or o.label or '?', o.resource, err)) end
end

RegisterNUICallback('select', function(d, cb)
    cb('ok')
    if not active or not focused or type(d) ~= 'table' then return end
    local i = math.tointeger(d.index)
    if not i then return end
    if curMenu then
        if i == 1 then curMenu = nil view = filter(candidates(ctxSnap.ent, ctxSnap.coords), ctxSnap.coords) push(true) return end
        i = i - 1
    end
    local item = view[i]
    if not item then return end
    if item.opt.openMenu then
        curMenu = item.opt.openMenu
        view = filter(candidates(ctxSnap.ent, ctxSnap.coords), ctxSnap.coords)
        push(true)
        return
    end
    run(item)
end)
RegisterNUICallback('close', function(_, cb) cb('ok') stop() end)

---------------------------------------------------------------- the loop
local function allowed()
    local ped = PlayerPedId()
    if Target.disabled or IsPedDeadOrDying(ped, true) or IsPauseMenuActive() then return false end
    if Config.DisableInVehicle and IsPedInAnyVehicle(ped, false) then return false end
    if Config.BlockWhileInventory and GetResourceState('rsg-inventory') == 'started' and exports['rsg-inventory']:IsOpen() then return false end
    return true
end

local BLOCK = { 24, 25, 140, 141, 142, 257, 263, 264, 37, 44, 45 }

local function start()
    if active or running or IsNuiFocused() or not allowed() then return end
    active, running = true, true
    Target.active = true
    Target.forgetGone()
    SendNUIMessage({ action = 'show', dot = Config.Dot })
    Target.startMarks()
    CreateThread(function()
        local last = 0
        while active do
            if not allowed() then break end
            if focused then
                DisableAllControlActions(0)
                EnableControlAction(0, 249, true) -- push to talk
                if IsDisabledControlJustReleased(0, 25) or IsDisabledControlJustReleased(0, 202) then break end
            else
                for _, c in ipairs(BLOCK) do DisableControlAction(0, c, true) end
                local now = GetGameTimer()
                if now - last >= Config.Interval then
                    last = now
                    local ent, coords = aim() -- a synchronous raycast: only on the throttle, not every frame
                    ctxSnap = { ent = ent, coords = coords }
                    view = filter(candidates(ent, coords), coords)
                    Target.aimed = view
                    push(false)
                end
                if IsDisabledControlJustReleased(0, 24) and #view > 0 then
                    focused, Target.focused = true, true
                    SetNuiFocus(true, true)
                    SetNuiFocusKeepInput(true)
                    SetCursorLocation(0.55, 0.5)
                    SendNUIMessage({ action = 'focus', on = true })
                end
            end
            Wait(0)
        end
        stop()
        running = false
    end)
end

RegisterCommand('+rsg_target', function()
    if Config.Toggle then
        if active then stop() else start() end
    else
        start()
    end
end, false)
RegisterCommand('-rsg_target', function()
    if not Config.Toggle and active and not focused then stop() end
end, false)
RegisterKeyMapping('+rsg_target', L('key_target'), 'keyboard', Config.Key)

AddEventHandler('onResourceStop', function(res) if res == GetCurrentResourceName() then stop() end end)
