fx_version "cerulean"
games { "gta5", "gta5enhanced" }
lua54 "yes"
version "1.2.1"

dependencies {
    "ox_lib",
    "tgiann-lib",
}

escrow_ignore {
    "*.lua",
    "**/*.lua",
}

shared_scripts {
    "@ox_lib/init.lua",
    "@tgiann-lib/init.lua",
    "@tgiann-lib/lib/resources.lua",
    "configs/*.lua",
    "languages/*.lua",
    "@tgiann-lib/lib/lang.lua",
    "shared/*.lua",
}

client_scripts {
    -- in this order: each file imports from the ones above it
    "client/utilty/vehicleState.lua",
    "client/lightbar.lua",
    "client/utilty/vehicle.lua",
    "client/editable.lua",
    "client/main.lua",
    "client/sounds.lua",
    "client/exports.lua",
}

server_scripts {
    "server/*.lua",
}
