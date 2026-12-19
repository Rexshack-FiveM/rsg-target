-- Draws zones that have debug = true (or all of them with Config.Debug), and a small marker for drawSprite zones.
CreateThread(function()
    while true do
        local wait, any = 1000, false
        local p = GetEntityCoords(PlayerPedId())
        for _, z in pairs(Target.zones) do
            if (Config.Debug or z.debug or z.drawSprite) and #(p - z.coords) < 60.0 then
                any = true
                wait = 0
                local c = z.coords
                if z.drawSprite and #(p - c) < 20.0 then DrawMarker(28, c.x, c.y, c.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.12, 0.12, 0.12, 79, 140, 255, 200, false, true, 2, false, nil, nil, false) end
                if Config.Debug or z.debug then
                    if z.type == 'sphere' then
                        DrawMarker(28, c.x, c.y, c.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, z.radius * 2, z.radius * 2, z.radius * 2, 79, 140, 255, 60, false, false, 2, false, nil, nil, false)
                    elseif z.type == 'box' then
                        local r = math.rad(z.rotation)
                        local cs, sn = math.cos(r), math.sin(r)
                        local hx, hy, hz = z.size.x / 2, z.size.y / 2, z.size.z / 2
                        local function pt(x, y, zz) return vector3(c.x + x * cs - y * sn, c.y + x * sn + y * cs, c.z + zz) end
                        local b = { pt(-hx, -hy, -hz), pt(hx, -hy, -hz), pt(hx, hy, -hz), pt(-hx, hy, -hz), pt(-hx, -hy, hz), pt(hx, -hy, hz), pt(hx, hy, hz), pt(-hx, hy, hz) }
                        for i = 1, 4 do
                            local j = i % 4 + 1
                            DrawLine(b[i].x, b[i].y, b[i].z, b[j].x, b[j].y, b[j].z, 79, 140, 255, 255)
                            DrawLine(b[i + 4].x, b[i + 4].y, b[i + 4].z, b[j + 4].x, b[j + 4].y, b[j + 4].z, 79, 140, 255, 255)
                            DrawLine(b[i].x, b[i].y, b[i].z, b[i + 4].x, b[i + 4].y, b[i + 4].z, 79, 140, 255, 255)
                        end
                    else
                        local pts = z.points
                        for i = 1, #pts do
                            local a, n = pts[i], pts[i % #pts + 1]
                            DrawLine(a.x, a.y, z.minZ, n.x, n.y, z.minZ, 79, 140, 255, 255)
                            DrawLine(a.x, a.y, z.maxZ, n.x, n.y, z.maxZ, 79, 140, 255, 255)
                            DrawLine(a.x, a.y, z.minZ, a.x, a.y, z.maxZ, 79, 140, 255, 255)
                        end
                    end
                end
            end
        end
        Wait(wait)
    end
end)
