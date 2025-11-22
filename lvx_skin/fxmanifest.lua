fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'lvx_skin'
author 'LVX (Love Visual eXperience)'
description 'Custom skin & clothes UI for 404 CITY'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/fonts/*.woff2',
    'html/assets/*.png',
    'html/assets/*.jpg',
    'html/assets/*.jpeg',
    'html/assets/*.svg'
}

shared_scripts {
    '@es_extended/imports.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

dependencies {
    'es_extended',
    'skinchanger',
    'oxmysql'
}
