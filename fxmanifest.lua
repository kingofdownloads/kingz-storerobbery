fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'kingz-storerobbery'
author 'Kingz'
description 'Advanced store robbery script with skill system integration'
version '1.0.0'

shared_scripts {
    '@qb-core/shared/locale.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua',
    'client/patrols.lua',
    'client/clerks.lua',
    'client/time.lua',
    'client/heat.lua',
    'client/intel.lua'
}

server_scripts {
    'server/main.lua',
    'server/heat.lua',
    'server/intel.lua',
    'doorlock.lua'
}

dependencies {
    'qb-core',
    'kingz-minigames',
    'kingz-skills'
}

lua54 'yes'
