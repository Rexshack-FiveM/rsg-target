# rsg-target

Target ("third eye") system for the RSG framework (FiveM for GTA V Enhanced). Hold **Left Alt**, aim at a ped, vehicle, object, model or zone, and click to pick one of the interactions scripts have registered. The exports use the same names and option fields as ox_target, so scripts written for ox_target port with little or no change.

## Features
- Hold (or toggle) a key; a dot at the screen centre turns blue over something you can interact with and a list of options appears beside it.
- While the key is held, every target around you is marked: an icon and a name when you are close enough to use it, a small dot when it is further away, and an arrow around the centre dot when it is off screen. Only targets you can use now (job, items) are marked, and never through walls.
- Click to open the cursor and choose an option. Right click or Esc closes.
- Targets: global peds, vehicles, objects and players; models; networked and local entities; sphere, box and polygon zones.
- Option fields: `name`, `label`, `icon`, `iconColor`, `distance`, `groups`, `items`, `anyItem`, `bones`, `offset`, `offsetAbsolute`, `offsetSize`, `canInteract`, `onSelect`, `event`, `serverEvent`, `command`, `export`, `openMenu`, `menuName`.
- Nested menus, job (`groups`) and item (`items`) checks against rsg-core and rsg-inventory.
- Options registered by a resource are removed when it stops.
- Zone debug drawing.
- Languages: en, de, el, es, fr, ja, nl, pl, pt-br, ro.

## Install
1. Put `rsg-target` after `rsg-core` (and `rsg-inventory` if you use `items`), then `ensure rsg-target` before the resources that use it.
2. Settings are in `shared/config.lua` (key, hold or toggle, distances, markers).

## Example
```lua
exports['rsg-target']:addGlobalVehicle({
    name = 'trunk', label = 'Open trunk', icon = 'fa-solid fa-box', bones = 'boot', distance = 2.0,
    onSelect = function(data) print('trunk of', data.entity) end,
})
exports['rsg-target']:addBoxZone({ coords = vec3(0.0, 0.0, 70.0), size = vec3(2.0, 2.0, 2.0), rotation = 45.0, debug = true,
    options = { { label = 'Talk', icon = 'fa-solid fa-comments', groups = { police = 2 }, event = 'myres:talk' } } })
```

## Discord log
rsg-target has no server side and logs nothing.

Support: https://buymeacoffee.com/rexshack | https://rexshack.tebex.store

## License
Copyright (C) 2026 RexShack. Released under the [GNU General Public License v3.0](LICENSE) (GPLv3).
