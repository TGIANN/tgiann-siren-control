# TGIANN Siren Control

Siren and emergency light control for FiveM: lights, three siren tones, a manual siren and an airhorn, synced to every
player through entity state bags. Made for [ONX vehicles](https://store.onx.gg/package/6985357) and their
[lightbars](https://store.onx.gg/package/6987421), and works with any emergency vehicle.

Licensed under the [GPL-3.0](LICENSE). Free to use, change and share, also on paid servers.

Get it free on [tgiann.com](https://www.tgiann.com/package/onx-optimized-siren-control); it reaches your [Cfx.re Portal](https://portal.cfx.re) as an asset.

## Features

- **Keys:** `Q` turns the emergency lights on and off, `Left Alt` the siren, the mouse wheel (or `Y`, picked in the config) changes the tone
  while the siren runs and plays the manual siren while it is off, `E` is the airhorn. Players can change every key in
  the GTA settings (FiveM key bindings).
- **Three tones and sound sets per model:** vanilla vehicles and ONX / WiseGuy vehicles have their own tone sets; a
  vehicle with an ONX lightbar switches to the ONX set on its own. Firetrucks and ambulances keep their real sirens.
- **ONX lightbars:** the lightbar picked in the vehicle's tuning slot is attached on every player's game, without
  collision, so target scripts never take it for a vehicle.
- **Airhorn:** the siren goes quiet while the airhorn is held and carries on after it.
- **Click sounds** when a siren key is pressed, through tgiann-sounds, xsound or interact-sound.
- **Extras:** distant AI police sirens are turned off, the radio is blocked in emergency vehicles, the siren stops when
  the driver gets out (optional), and the tone can follow [tgiann-pursuitmode](https://www.tgiann.com).
- **Exports** to drive the lights and the siren from other scripts.
- English and Turkish.

## Requirements

- OneSync.
- [ox_lib](https://github.com/overextended/ox_lib).
- [tgiann-lib](https://github.com/TGIANN/tgiann-lib) (free and open source, LGPL-3.0).

## Installation

1. Download `tgiann-siren-control.zip` from the [latest release](../../releases/latest) and put
   `tgiann-siren-control` in your resources folder.
2. Add to `server.cfg`, after its dependencies:

   ```cfg
   ensure ox_lib
   ensure tgiann-lib
   ensure tgiann-siren-control
   ```

3. For the click sounds with xsound or interact-sound, copy the `.ogg` files from `tgiann-siren-control/INSTALL` into
   `xsound/html/sounds` or `interact-sound/client/html/sounds`. tgiann-sounds needs nothing.

Settings are in `tgiann-siren-control/configs/config.lua`.

## Exports (client)

| Export | Does |
|---|---|
| `SetLights(veh, state)` | Turns the emergency lights on or off |
| `ToggleLights(veh)` | Toggles the emergency lights |
| `SetSirenTone(veh, tone)` | Sets the siren tone (0 = off, 1-3) |
| `ToggleSiren(veh)` | Toggles the siren |
| `CycleTone(veh)` | Goes to the next tone |
| `GetSirenTone(veh)` | The current tone |
| `AreLightsOn(veh)` | Whether the lights are on |
| `GetAirManuState(veh)` | The airhorn / manual siren state |
| `GetLightbarModel(veh)` | The attached lightbar model |
| `GetLightbarEntity(veh)` | The attached lightbar entity |

```lua
exports["tgiann-siren-control"]:ToggleSiren(cache.vehicle)
```

## Contributing

Issues and pull requests are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Code: [GPL-3.0](LICENSE). You may use, change and share it, also on paid servers; a version you share must stay open
source under the same license.
