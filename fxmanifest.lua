fx_version 'cerulean'
game 'gta5'

name 'hbs-pettycrime'
description 'Petty crime activities for QBX Core'
author 'HBS'
version '1.0.0'

lua54 'yes'

ui_page 'html/index.html'

files {
    'html/index.html',
}

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
}

client_scripts {
    'client/minigames.lua',
    'client/main.lua',
    'client/mailbox.lua',
    'client/copper.lua',
    'client/porch.lua',
    'client/catalytic.lua',
    'client/laundromat.lua',
    'client/vending.lua',
    'client/shoplift.lua',
    'client/tipjar.lua',
    'client/streettheft.lua',
    'client/pickpocket.lua',
    'client/fence.lua',
}

server_scripts {
    'server/main.lua',
    'server/fence.lua',
}

dependencies {
    'qbx_core',
    'ox_lib',
    'ox_target',
    'ox_inventory',
    'ps-dispatch',
}
