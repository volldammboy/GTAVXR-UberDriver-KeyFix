# GTAVXR Uber Driver key fix

Patch for **Uber Driver 4.0 (Legacy)** by [FPVSKY](https://www.gta5-mods.com/scripts/uber-driver-enhanced), so the activation key
actually works inside **GTAVXR** (GTA V Legacy in VR) and the mod can be used with the GTAVXR Script Host.

This repository contains **only the patch and the build helper**. The mod itself is FPVSKY's; download it from
gta5-mods and apply the patch to your own copy.

## Problem

Uber Driver starts correctly under GTAVXR — the Script Host log says

```
Loading assembly uberdriver.dll ...
resolved to API version 3.6.0
Started script UberDriver.
```

— but pressing the activation key (`L` by default) does nothing.

Two reasons:

1. **The mod only subscribes to `KeyUp`** (`KeyUp += OnKeyUp;`). The GTAVXR host does not forward SHVDN's
   keyboard events to the script, so that event never fires. Nothing in the mod reacts to the key.
2. Even with a key, the toggle path starts with `if (e.KeyCode != _toggleKey || !Game.Player.CanStartMission) return;`
   — when `CanStartMission` is false it returns **silently**, with no message, so it is impossible to tell why.

## Patch

`patch/uberdriver-gtavxr.patch` (four hunks):

- the activation logic moves from `OnKeyUp` into a new `ToggleUber()` with a 300 ms debounce;
- `OnTick` polls the key with **`GetAsyncKeyState` via P/Invoke** (`user32.dll`), which is global and does not
  depend on the host forwarding events or on the window having keyboard focus;
- the cancel key is polled the same way;
- when the ride cannot start, it now shows a notification instead of returning silently;
- a small diagnostic log goes to `%LOCALAPPDATA%\GTAVXR\uberdriver-gtavxr.log` (not next to the `.dll`: the
  Suite wipes the game folder when a session ends, so logs written there are lost).

Nothing else is touched: no gameplay change, no natives replaced.

## Build

1. Download **Uber Driver 4.0 (Legacy)** from gta5-mods and extract `uberdriver.cs` + `uberdriver.ini`.
2. Apply the patch:

   ```
   git apply --directory=. patch/uberdriver-gtavxr.patch     REM run inside the folder with uberdriver.cs
   ```

   (or edit by hand, it is four small hunks)
3. Compile it **against the ScriptHookVDotNet3 that ships with GTAVXR** (API 3.6.0), not against a nightly:

   ```
   build.cmd "C:\Games\GTAVXR\GTAVXR Suite\runtime\gtavxr-1-0-5\scripthost\ScriptHookVDotNet3.dll"
   ```

   The script uses Roslyn's `csc.exe` from Visual Studio 2022 and the .NET Framework 4.x assemblies in
   `C:\Windows\Microsoft.NET\Framework64\v4.0.30319`.
4. Package `scripts/uberdriver.dll` + `scripts/uberdriver.ini` in a zip and import it with
   **Suite → Mods → Add mod**.

   The `scripts/` folder matters: a bare `.dll` at the root of the archive is classified as
   `kind: "archive"` / `not_loadable_reason: "ENGINE_PENDING"` and cannot be enabled.

## Result

Verified on GTAVXR 1.0.5 (Legacy, `GTAVXR_SourceBaseline.exe`), Virtual Desktop (VDXR), Quest 3, Windows 11:
`L` starts and ends the ride from inside any vehicle, `K` toggles Auto Drive, `O` cancels the current ride.

## License

The patch and the build helper in this repository are MIT. The mod itself is FPVSKY's work and is not
redistributed here.
