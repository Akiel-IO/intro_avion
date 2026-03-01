
fx_version 'cerulean'
game 'gta5'

author 'Digital Dudes'
description 'First Spawn System with Taxi and Welcome UI'
version '1.0.0'
lua54 'yes'

client_scripts {
    'client.lua',
    'config.lua'
}

server_scripts {
    'server.lua',
    'config.lua'
}

shared_scripts {
    'config.lua'
}

escrow_ignore{
    'config.lua',
    'client.lua',
    'server.lua',
}

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}

ui_page 'html/index.html'

dependency '/assetpacks'