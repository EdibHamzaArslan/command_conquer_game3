# 08: HUD polish and minimap

**What to build:** The in-match HUD is complete and usable. A selection panel shows what's selected (name and health, or a compact multi-unit view). The command card shows each build/train button with cost and hotkey, and the hotkeys work. The production queue display is clear. Ctrl+1–9 assigns control groups and 1–9 recalls them. A minimap shows the whole map with colored dots for Blue units/buildings, Red units/buildings, and supply caches, plus the camera's view area; clicking the minimap jumps the camera there.

**Blocked by:** 05 (Production and rally points), 06 (Combat)

**Status:** ready-for-agent

- [ ] Selection panel: single selection shows name + health; multi-selection shows a compact list or grid with health
- [ ] Command card buttons show cost and hotkey; hotkeys trigger the same actions as the buttons
- [ ] Production queue display is in the HUD for the selected building
- [ ] Ctrl+1–9 assigns control groups; 1–9 selects that group
- [ ] Minimap shows Blue, Red, and cache dots plus the camera's view area; left-click on the minimap moves the camera
- [ ] HUD shows Supply and units / 60 at all times

## Notes from M1/01

- `CameraRig` uses local `position`. That is correct only while its parent has an identity transform, as `Game` does now.
- The rig doesn't expose its `Camera3D`; use `get_viewport().get_camera_3d()` for the view-area outline.
- The minimap's `jump_to` relies on the rig clamping to the map bounds. `Game` applies them via `set_bounds(map.get_bounds())` and a test pins that.
