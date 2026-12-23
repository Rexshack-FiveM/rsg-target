-- Markers on the targets around the player while the target key is held.
-- A slow scan decides which targets to mark; every frame only their screen positions are sent to the page.
local M = Config.Indicators or { Enabled = false }
local marks, run, moved = {}, 0, false

---------------------------------------------------------------- geometry
-- Distance from a point to an entity's bounding box, the middle of the box (kept low on tall props) and its half width.
local function boxOf(ent, p)
    local min, max = GetModelDimensions(GetEntityModel(ent))
    local l = GetOffsetFromEntityGivenWorldCoords(ent, p.x, p.y, p.z)
    local function out(v, lo, hi) return v < lo and lo - v or v > hi and v - hi or 0.0 end
    local d = #vector3(out(l.x, min.x, max.x), out(l.y, min.y, max.y), out(l.z, min.z, max.z))
    local mid = vector3((min.x + max.x) / 2, (min.y + max.y) / 2, math.min((min.z + max.z) / 2, min.z + 1.3))
    return d, mid, math.max(max.x - min.x, max.y - min.y) / 2
end

-- Where an entity mark sits right now. nil when the entity is gone.
local function anchorOf(m)
    if not m.ent then return m.coords end
    if not DoesEntityExist(m.ent) then return nil end
    if m.bone then return GetWorldPositionOfEntityBone(m.ent, m.bone) end
    if m.world then return GetEntityCoords(m.ent) + m.world end
    if m.ped and not m.moved then return GetPedBoneCoords(m.ent, 24818, 0.0, 0.0, 0.0) end -- chest
    return GetOffsetFromEntityInWorldCoords(m.ent, m.off.x, m.off.y, m.off.z)
end

-- Nothing solid between the player and the target. Other people are only marked when they can really be seen,
-- so the markers never give away someone behind a wall or in the bushes.
local function visible(m, at)
    if not M.CheckSight then return true end
    local ped = PlayerPedId()
    if m.ped then return HasEntityClearLosToEntity(ped, m.ent, 17 + 256) end
    local o = GetFinalRenderedCamCoord()
    local h = StartExpensiveSynchronousShapeTestLosProbe(o.x, o.y, o.z, at.x, at.y, at.z, 17, ped, 4) -- world and props
    local _, hit, coords, _, ent = GetShapeTestResult(h)
    if hit ~= 1 or (m.ent and ent == m.ent) then return true end
    return #(coords - at) <= m.slack
end

---------------------------------------------------------------- what to mark
-- Picks the option that names the mark: one in reach if there is any, otherwise the first usable one.
local function choose(m, options, place)
    local first, near, count, nearCount
    count, nearCount = 0, 0
    for _, o in ipairs(options) do
        if o.indicator ~= false and not o.menuName then
            local spot = place(o)
            if spot and Target.usable(o, m.ent, spot.d, spot.at, spot.bone) then
                count = count + 1
                first = first or { o = o, spot = spot }
                if spot.d <= (tonumber(o.distance) or Config.DefaultDistance) then
                    nearCount = nearCount + 1
                    near = near or { o = o, spot = spot }
                end
            end
        end
    end
    local pick = near or first
    if not pick then return false end
    m.opt, m.near = pick.o, near ~= nil
    m.more = (near and nearCount or count) - 1
    m.bone, m.world, m.off, m.moved = pick.spot.bone, pick.spot.world, pick.spot.off or m.off, pick.spot.off ~= nil
    return true
end

local function entityMark(c, p)
    local ent = c.ent
    local boxD, mid, half = boxOf(ent, p)
    local m = { id = 'e' .. ent, ent = ent, ped = c.ped, off = mid, slack = half + 0.5 }
    local centre = GetOffsetFromEntityInWorldCoords(ent, mid.x, mid.y, mid.z)
    local ok = choose(m, c.options, function(o)
        if o.bones then
            local list, best = type(o.bones) == 'table' and o.bones or { o.bones }, nil
            for _, b in ipairs(list) do
                local idx = type(b) == 'number' and b or GetEntityBoneIndexByName(ent, b)
                if idx and idx ~= -1 then
                    local at = GetWorldPositionOfEntityBone(ent, idx)
                    local d = #(at - p)
                    if not best or d < best.d then best = { d = d, at = at, bone = idx } end
                end
            end
            return best
        elseif o.offset then
            local v = vector3(o.offset.x, o.offset.y, o.offset.z)
            local at = o.offsetAbsolute and GetEntityCoords(ent) + v or GetOffsetFromEntityInWorldCoords(ent, v.x, v.y, v.z)
            return { d = #(at - p), at = at, world = o.offsetAbsolute and v or nil, off = v }
        end
        return { d = boxD, at = centre }
    end)
    return ok and m or nil
end

local function zoneMark(c)
    local z = c.zone
    local slack = 0.5 + (z.radius or z.size and math.max(z.size.x, z.size.y) / 2 or 1.5)
    local m = { id = 'z' .. z.id, zone = z.id, coords = z.coords, slack = slack }
    local spot = { d = c.d, at = z.coords }
    return choose(m, z.options, function() return spot end) and m or nil
end

-- Everything within range that has options, nearest first.
local function around(p)
    local out, me = {}, PlayerPedId()
    for _, z in pairs(Target.zones) do
        local d = #(p - z.coords)
        if d <= M.Range and #z.options > 0 and z.indicator ~= false then out[#out + 1] = { zone = z, d = d } end
    end
    local g = Target.globals
    local byEntity = next(Target.models) or next(Target.net) or next(Target.locals)
    local pools = {
        CPed = byEntity or #g.ped > 0 or #g.player > 0,
        CVehicle = byEntity or #g.vehicle > 0,
        CObject = byEntity or #g.object > 0,
    }
    for pool, wanted in pairs(pools) do
        if wanted then
            for _, ent in ipairs(GetGamePool(pool)) do
                if ent ~= me then
                    local d = #(p - GetEntityCoords(ent))
                    if d <= M.Range then
                        local options, own = Target.entityOptions(ent)
                        if #options > 0 and (own or d <= M.GlobalRange) and IsEntityVisible(ent) then
                            out[#out + 1] = { ent = ent, d = d, options = options, ped = pool == 'CPed' }
                        end
                    end
                end
            end
        end
    end
    table.sort(out, function(a, b) return a.d < b.d end)
    return out
end

local function scan()
    local p = GetEntityCoords(PlayerPedId())
    local list, checked = {}, 0
    for _, c in ipairs(around(p)) do
        if #list >= M.Max or checked >= M.Max * 4 then break end
        checked = checked + 1
        local m = c.ent and entityMark(c, p) or c.zone and zoneMark(c) or nil
        local at = m and anchorOf(m)
        if at and visible(m, at) then m.at = at list[#list + 1] = m end
    end
    -- A script often puts the same option on a character and on a zone around them: keep one mark.
    for i = #list, 1, -1 do
        local z = list[i]
        if z.zone then
            for _, e in ipairs(list) do
                if e.ent and Target.zones[z.zone] and e.opt.name and e.opt.name == z.opt.name and e.opt.resource == z.opt.resource and Target.inZone(Target.zones[z.zone], e.at) then
                    e.alias = z.zone
                    table.remove(list, i)
                    break
                end
            end
        end
    end
    -- Neighbours with the same text (double doors, a row of machines): only the nearest one is named.
    for i, m in ipairs(list) do
        m.label = M.Labels and (m.opt.label or m.opt.name) or ''
        for j = 1, i - 1 do
            if list[j].label == m.label and list[j].near == m.near and #(list[j].at - m.at) < 3.0 then m.label = '' break end
        end
    end
    return list
end

---------------------------------------------------------------- drawing
local function round(v) return math.floor(v * 10000 + 0.5) / 10000 end

-- Three numbers for each mark: 0 hidden, 1 on screen (x, y from 0 to 1), 2 off screen (angle in degrees, 0 is ahead).
-- The last number is the mark the player is aiming at.
local function positions(list)
    local out, arrows, aimed = {}, 0, 0
    local cam, yaw = GetFinalRenderedCamCoord(), math.rad(GetFinalRenderedCamRot(2).z)
    for i, m in ipairs(list) do
        local kind, a, b = 0, 0, 0
        local at = anchorOf(m)
        if at then
            local on, x, y = GetScreenCoordFromWorldCoord(at.x, at.y, at.z)
            if on then kind, a, b = 1, round(x), round(y)
            elseif M.Arrows and arrows < M.MaxArrows then
                arrows = arrows + 1
                local dx, dy = at.x - cam.x, at.y - cam.y
                local ahead, right = -math.sin(yaw) * dx + math.cos(yaw) * dy, math.cos(yaw) * dx + math.sin(yaw) * dy
                kind, a = 2, math.floor(math.deg(math.atan(right, ahead)) + 0.5)
            end
        end
        out[#out + 1], out[#out + 2], out[#out + 3] = kind, a, b
        for _, v in ipairs(Target.aimed or {}) do
            if (m.ent and v.ctx.entity == m.ent) or (v.ctx.zone and (v.ctx.zone == m.zone or v.ctx.zone == m.alias)) then aimed = i break end
        end
    end
    out[#out + 1] = aimed
    return out
end

local function signature(list)
    local s = {}
    for i, m in ipairs(list) do s[i] = table.concat({ m.id, m.near and 1 or 0, m.more, m.label, tostring(m.opt.icon) }, '|') end
    return table.concat(s, ';')
end

-- Called when the target key goes down. Both loops end when the target closes or the menu takes the cursor.
function Target.startMarks()
    if not M.Enabled then return end
    run = run + 1
    local mine = run
    marks = {}
    local function live() return mine == run and Target.active and not Target.focused end

    CreateThread(function()
        local last = ''
        while live() do
            local list = scan()
            if not live() then return end
            local sig = signature(list)
            marks = list
            if sig ~= last then
                last, moved = sig, true
                local items = {}
                for i, m in ipairs(list) do
                    items[i] = { id = m.id, label = m.label, more = m.more, icon = m.opt.icon, color = m.opt.iconColor, near = m.near }
                end
                SendNUIMessage({ action = 'marks', items = items })
            end
            Wait(M.Interval)
        end
    end)
    CreateThread(function()
        local last = ''
        while live() do
            local pos = positions(marks)
            local sig = table.concat(pos, ',')
            if sig ~= last or moved then
                last, moved = sig, false
                SendNUIMessage({ action = 'pos', p = pos })
            end
            Wait(0)
        end
    end)
end
