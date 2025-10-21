fx_version 'cerulean'
lua54 'yes'
game 'gta5'

description 'Eletricker shop'

author 'Rammo'
version '1.0.0'

server_scripts {
    'server/server.lua',
}

client_scripts {
    'client/client.lua',
}

shared_scripts {
    '@ox_lib/init.lua',

}

dependency {
    'qb-core',
    'ox_target',
    'qb-menu',
}

files {
    'data.lua',
}
