-- Replicated siren state lives on the vehicle entity itself (statebags).
-- The driver writes these keys; every client that has the vehicle in scope
-- applies the sound locally via the statebag handlers in client/sounds.lua.
-- Statebag values replay automatically when a vehicle enters scope, so late
-- joiners and players driving into range need no extra sync.
SirenKeys = {
    lx = "siren:lx", ---@type string main siren tone (0 = off, 1-3 = tone)
    airManu = "siren:manu", ---@type string airhorn/manual state (0 = off, 1 = horn, 2 = manual, 3 = both)
    lightbar = "siren:lightbar", ---@type string attached lightbar model name (string | nil), written by the vehicle's network owner
}
-- built from state.tlua by cfx-lua-ls
