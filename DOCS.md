# rsg-target - docs

Client-side only. Depends on rsg-core; rsg-inventory is used for `items`. Targeting is a convenience for the player's own game: **a script must still validate everything on the server** (distance, job, items) in the event the option triggers.

## Config (`shared/config.lua`)
`Key` (default `LMENU`, players can rebind; does nothing while a page is open), `Toggle`, `MaxDistance` (aim ray from the camera), `DefaultDistance` (option distance from the player, default 2.0), `RayFlags`, `BoneDistance`, `Interval`, `DisableInVehicle`, `BlockWhileInventory`, `GroupsUseAnyJob`, `Debug`, `Dot` (size and colours of the centre dot), `Indicators` (below).

## Exports (client)
| Export | Use |
|---|---|
| `addGlobalPed / Vehicle / Object / Player(options)` | every ped (not players), vehicle, object, or other player |
| `removeGlobalPed / Vehicle / Object / Player(names)` | remove options by name |
| `addModel(models, options)` / `removeModel(models, names)` | model names or hashes |
| `addEntity(netIds, options)` / `removeEntity` | networked entities |
| `addLocalEntity(entities, options)` / `removeLocalEntity` | local entity handles |
| `addSphereZone({ coords, radius, name, debug, drawSprite, options })` | returns the zone id |
| `addBoxZone({ coords, size, rotation, ... })` | rotation is the heading in degrees |
| `addPolyZone({ points, thickness, ... })` | points are vec3, `thickness` is the height from the lowest point (default 4) |
| `removeZone(idOrName)`, `zoneExists(idOrName)` | |
| `disableTargeting(bool)`, `isActive()` | |

Zones are tested against the point the aim ray hits (or its end), as in ox_target. A new option with the same `name` from the same resource replaces the old one; everything else is added. Everything a resource registered is removed when it stops.

The `remove*` exports for entities, models and globals only take away options of the resource that calls them, so two resources can use the same option name. Options on a local entity go when that entity is gone. When the script behind an option fails, the error is printed in the F8 console.

## Markers (`Config.Indicators`)
While the target key is held, the targets around the player are marked. Nothing is shown without the key.
- Icon and name: close enough to use. `+2` means two more options. Small dot: too far away. Arrow around the centre dot: off screen (blue when close enough). The marker being aimed at turns blue and the others fade while the option list is open; with the cursor open they are hidden.
- Only options the player can use now are marked: `groups`, `items` and `canInteract` are checked, with the distance to the target and its position as `coords`. `canInteract` therefore also runs for targets nearby that are not aimed at, so keep it quick and without side effects.
- `Enabled`, `Range` (12 m), `GlobalRange` (5 m, for things that only have global options), `Max` (12, nearest first), `Interval` (250 ms between scans), `Labels`, `Arrows`, `MaxArrows`, `CheckSight` (no markers through walls or on people out of sight; leave it on for fair play).
- To keep something secret, set `indicator = false` on an option or on a zone. It can still be targeted.
- A character and a zone around it with the same option `name` from the same resource get one marker.

## Option fields
- `name`, `label`, `icon` (Font Awesome name such as `fa-solid fa-car`; rsg-target draws a built-in icon set, so unknown names show a dot), `iconColor`.
- `distance`: metres from the player.
- `groups`: `'police'`, `{ 'police', 'ambulance' }` or `{ police = 2 }` (minimum grade). Matches the job being worked; with `Config.GroupsUseAnyJob` any held job.
- `items`: `'water'`, `{ 'water', 'bread' }` or `{ water = 2 }`; all required unless `anyItem = true`.
- `bones`: bone name(s) or index; aim near one. `offset` (vec3, relative to the entity, or world offset with `offsetAbsolute`) and `offsetSize` (radius, default 1.0).
- `canInteract(entity, distance, coords, name, bone)` returns true to show the option.
- Action, first match wins: `onSelect(data)`, `export = 'resource.function'`, `event`, `serverEvent`, `command`.
- `openMenu = 'name'` opens a submenu; options with `menuName = 'name'` appear only inside it. A Back entry is added automatically.
- `data` given to the action: `entity`, `coords`, `distance`, `zone`, `name`. For `serverEvent` the entity is sent as a network id (or nil).

## Using ox_target scripts
The exports and option fields match ox_target. To run scripts that call `exports.ox_target`, remove ox_target from the server and uncomment `provide 'ox_target'` in `fxmanifest.lua`. Differences: icons are the built-in set, partial qtarget compatibility is not included, and the menu is a cursor list beside the dot.

## Discord log
None: rsg-target is client-only.

Support: https://buymeacoffee.com/rexshack | https://rexshack.tebex.store

## Changes in 1.0.1
- The aim raycast now runs on the `Config.Interval` throttle instead of every frame.

## 1.0.2: fixes

- Unused code removed.

## 1.1.0: markers on nearby targets

- New `client/indicators.lua`, `Config.Indicators` and the `indicator` field.
- More built-in icons (flag, shield, card, vault, store, building, dice, gem and others), so fewer options show a plain dot.
- Player data and item counts are kept for 200 ms while options are checked.
