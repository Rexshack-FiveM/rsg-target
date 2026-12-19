Config = {}

Config.Key = 'LMENU'          -- key that activates the target (left alt). Players can rebind it in the game's key settings.
Config.Toggle = false         -- false: hold the key. true: press once to turn the target on, again to turn it off.
Config.MaxDistance = 15.0     -- how far from the camera the aim ray reaches. Each option's own `distance` is measured from the player.
Config.DefaultDistance = 2.0  -- default option `distance` (metres from the player)
Config.RayFlags = 511         -- what the ray hits (511 = world, vehicles, peds, objects...)
Config.BoneDistance = 1.0     -- how close to a bone you must aim for an option with `bones`
Config.Interval = 100         -- ms between option checks while targeting (the aim ray itself runs every frame)
Config.DisableInVehicle = true
Config.BlockWhileInventory = true
Config.GroupsUseAnyJob = false -- false: `groups` match the job the player is working. true: any job they hold (multijob).
Config.Debug = false          -- draw every zone (a zone can also set debug = true)
Config.Dot = { size = 7, color = '#ffffff', activeColor = '#4f8cff' }
