fx_version "cerulean"
games { "gta5", "gta5enhanced" }
lua54 "yes"
version "1.2.0"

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
    "client/utilty/*.lua",
    "client/*.lua",
}

server_scripts {
    "server/*.lua",
}
