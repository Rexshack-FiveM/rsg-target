fx_version 'cerulean'
game 'gta5'
name 'rsg-target'
author 'RexShack'
version '1.1.1'
repository 'https://github.com/Rexshack-FiveM/rsg-target'
description 'RSG target (third-eye) system for FiveM for GTA V Enhanced, API compatible with ox_target'
shared_scripts { '@rsg-core/shared/locale.lua', 'shared/config.lua' }
client_scripts { 'client/api.lua', 'client/indicators.lua', 'client/main.lua', 'client/debug.lua' }
ui_page 'html/index.html'
files { 'html/*', 'locales/*.json' }
dependencies { 'rsg-core' }
-- To let scripts written for ox_target work unchanged (exports.ox_target:...), remove ox_target from the server and uncomment:
-- provide 'ox_target'
