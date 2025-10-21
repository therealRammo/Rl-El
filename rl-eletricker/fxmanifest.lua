fx_version 'cerulean'
game 'gta5'
lua54 'yes'
use_fxv2_oal 'yes'
author 'Rammo'
description 'Eletricker'
version '1.0.0'


client_scripts {
    'client/*',

}

server_scripts {
    'server/*',
}

dependencies {
    'ox_lib',
    'CircuitBreakerMinigame',
    'oxmysql',
}

shared_scripts {
    '@ox_lib/init.lua',

}
exports {
    'requestModel',
    'runDefaultRandom', 
    'runDefaultWithDifficulty'
}


files {
    'data.lua',
}