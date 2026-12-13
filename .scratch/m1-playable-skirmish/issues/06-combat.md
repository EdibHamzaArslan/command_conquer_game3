# 06: Combat

**What to build:** Blue and Red units fight. Right-clicking an enemy attacks it; A + left-click attack-moves, engaging anything on the way. Idle units automatically attack enemies that come into range, chase a short distance, then return to where they were; units always fire back when attacked. Guard Towers attack enemies in range on their own. Damage lands instantly when a unit fires (after its cooldown), scaled by a damage-type × armor-type table, so Riflemen beat infantry, Rocket Troopers beat vehicles, and Battle Tanks beat infantry and structures. Health bars appear on damaged units and buildings, a simple tracer or shell visual plays on each shot, and destroyed units and buildings are removed. This can be demoed with pre-placed or debug-spawned units, so it doesn't need production (05).

**Blocked by:** 02 (Selection and movement), 04 (Worker construction and placement)

**Status:** ready-for-agent

- [ ] Damage table (Gun / Rocket / Cannon × Infantry / Vehicle / Structure) is a rules class, unit-tested, with multipliers loaded from data
- [ ] Right-click on an enemy unit or building issues an attack; units move into range and fire on cooldown
- [ ] A + left-click attack-move: units move toward the point and engage enemies met on the way
- [ ] Idle units auto-acquire targets in range, chase a short distance, and return to their position
- [ ] Units under attack fire back
- [ ] Guard Tower auto-attacks enemies in range
- [ ] Projectiles/tracers are visual only; damage is applied at fire time
- [ ] Health bars show on damaged units and buildings; units and buildings at 0 HP are removed (navigation updates when a building is destroyed)
- [ ] A debug way to spawn Blue/Red units for testing fights
