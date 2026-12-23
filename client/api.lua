-- Registries and the public API (same export names as ox_target).
Target = { globals = { ped = {}, vehicle = {}, object = {}, player = {} }, models = {}, net = {}, locals = {}, zones = {}, disabled = false }
local nextZone = 1

local function owner() return GetInvokingResource() or GetCurrentResourceName() end

-- One option or a list of options -> a clean list.
local function normalise(options, resource)
    if type(options) ~= 'table' then return {} end
    if options.label or options.onSelect or options.event or options.serverEvent or options.command or options.export or options.openMenu then options = { options } end
    local out = {}
    for _, o in ipairs(options) do
        if type(o) == 'table' then
            o.resource = resource
            out[#out + 1] = o
        end
    end
    return out
end

-- An option with the same name from the same resource replaces the old one; anything else is added.
local function add(list, opts)
    for _, o in ipairs(opts) do
        local replaced = false
        if o.name then
            for i, e in ipairs(list) do
                if e.name == o.name and e.resource == o.resource then list[i] = o replaced = true break end
            end
        end
        if not replaced then list[#list + 1] = o end
    end
end

-- Only the options of the resource that asks, so two resources can use the same name.
local function remove(list, names, resource)
    if type(names) == 'string' then names = { names } end
    if type(names) ~= 'table' then return end
    local set = {}
    for _, n in ipairs(names) do set[n] = true end
    for i = #list, 1, -1 do if set[list[i].name] and list[i].resource == resource then table.remove(list, i) end end
end

local function listFor(map, key, create)
    if not map[key] and create then map[key] = {} end
    return map[key]
end

local function eachKey(keys, fn)
    if type(keys) ~= 'table' then keys = { keys } end
    for _, k in ipairs(keys) do fn(k) end
end

local function hashOf(m) return type(m) == 'string' and GetHashKey(m) or m end

---------------------------------------------------------------- globals
for _, kind in ipairs({ 'Ped', 'Vehicle', 'Object', 'Player' }) do
    local list = Target.globals[kind:lower()]
    exports('addGlobal' .. kind, function(options) add(list, normalise(options, owner())) end)
    exports('removeGlobal' .. kind, function(names) remove(list, names, owner()) end)
end

---------------------------------------------------------------- models and entities
exports('addModel', function(models, options)
    local opts = normalise(options, owner())
    eachKey(models, function(m) add(listFor(Target.models, hashOf(m), true), opts) end)
end)
exports('removeModel', function(models, names)
    local from = owner()
    eachKey(models, function(m) local l = listFor(Target.models, hashOf(m)) if l then remove(l, names, from) end end)
end)
exports('addEntity', function(netIds, options)
    local opts = normalise(options, owner())
    eachKey(netIds, function(n) add(listFor(Target.net, n, true), opts) end)
end)
exports('removeEntity', function(netIds, names)
    local from = owner()
    eachKey(netIds, function(n) local l = listFor(Target.net, n) if l then remove(l, names, from) end end)
end)
exports('addLocalEntity', function(entities, options)
    local opts = normalise(options, owner())
    eachKey(entities, function(e) add(listFor(Target.locals, e, true), opts) end)
end)
exports('removeLocalEntity', function(entities, names)
    local from = owner()
    eachKey(entities, function(e) local l = listFor(Target.locals, e) if l then remove(l, names, from) end end)
end)

---------------------------------------------------------------- zones
local function newZone(z)
    z.id, z.resource = nextZone, owner()
    nextZone = nextZone + 1
    z.options = normalise(z.options, z.resource)
    Target.zones[z.id] = z
    return z.id
end

exports('addSphereZone', function(d)
    if type(d) ~= 'table' or not d.coords then return nil end
    return newZone({ type = 'sphere', name = d.name, coords = vector3(d.coords.x, d.coords.y, d.coords.z), radius = (tonumber(d.radius) or 1.5) + 0.0, debug = d.debug, drawSprite = d.drawSprite, indicator = d.indicator, options = d.options })
end)
exports('addBoxZone', function(d)
    if type(d) ~= 'table' or not d.coords then return nil end
    local s = d.size or vector3(2.0, 2.0, 2.0)
    return newZone({ type = 'box', name = d.name, coords = vector3(d.coords.x, d.coords.y, d.coords.z), size = vector3(s.x + 0.0, s.y + 0.0, s.z + 0.0), rotation = (tonumber(d.rotation) or 0.0) + 0.0, debug = d.debug, drawSprite = d.drawSprite, indicator = d.indicator, options = d.options })
end)
-- points: a list of vector3 (or vector2). thickness is the height of the zone, starting at the lowest point.
exports('addPolyZone', function(d)
    if type(d) ~= 'table' or type(d.points) ~= 'table' or #d.points < 3 then return nil end
    local pts, cx, cy, minZ = {}, 0.0, 0.0, 1e9
    for i, p in ipairs(d.points) do
        pts[i] = { x = p.x + 0.0, y = p.y + 0.0 }
        cx, cy = cx + p.x, cy + p.y
        minZ = math.min(minZ, p.z or d.coords and d.coords.z or 0.0)
    end
    local n = #pts
    return newZone({ type = 'poly', name = d.name, points = pts, minZ = minZ, maxZ = minZ + (tonumber(d.thickness) or 4.0), coords = vector3(cx / n, cy / n, minZ + (tonumber(d.thickness) or 4.0) / 2), debug = d.debug, drawSprite = d.drawSprite, indicator = d.indicator, options = d.options })
end)
exports('removeZone', function(id)
    if type(id) == 'string' then
        for zid, z in pairs(Target.zones) do if z.name == id then Target.zones[zid] = nil end end
    else
        Target.zones[id] = nil
    end
end)
exports('zoneExists', function(id)
    if type(id) == 'string' then
        for _, z in pairs(Target.zones) do if z.name == id then return true end end
        return false
    end
    return Target.zones[id] ~= nil
end)

-- Is this world point inside the zone?
function Target.inZone(z, p)
    if z.type == 'sphere' then return #(p - z.coords) <= z.radius end
    if z.type == 'box' then
        local dx, dy, dz = p.x - z.coords.x, p.y - z.coords.y, p.z - z.coords.z
        local r = math.rad(-z.rotation)
        local c, s = math.cos(r), math.sin(r)
        local x, y = dx * c - dy * s, dx * s + dy * c
        return math.abs(x) <= z.size.x / 2 and math.abs(y) <= z.size.y / 2 and math.abs(dz) <= z.size.z / 2
    end
    if p.z < z.minZ or p.z > z.maxZ then return false end
    local inside, pts, j = false, z.points, #z.points
    for i = 1, #pts do
        local a, b = pts[i], pts[j]
        if (a.y > p.y) ~= (b.y > p.y) and p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x then inside = not inside end
        j = i
    end
    return inside
end

-- The game uses the number of an entity again after it is gone, so options that a script left on one must not reach the next.
function Target.forgetGone()
    for ent in pairs(Target.locals) do if not DoesEntityExist(ent) then Target.locals[ent] = nil end end
end

---------------------------------------------------------------- state
exports('disableTargeting', function(state) Target.disabled = state and true or false end)
exports('isActive', function() return Target.active == true end)

-- Everything a resource registered goes when it stops.
AddEventHandler('onResourceStop', function(res)
    local function clean(list) for i = #list, 1, -1 do if list[i].resource == res then table.remove(list, i) end end end
    for _, l in pairs(Target.globals) do clean(l) end
    for _, map in ipairs({ Target.models, Target.net, Target.locals }) do
        for k, l in pairs(map) do clean(l) if #l == 0 then map[k] = nil end end
    end
    for id, z in pairs(Target.zones) do if z.resource == res then Target.zones[id] = nil end end
end)
