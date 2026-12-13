# 09: AI opponent

**What to build:** Red plays a full match on its own. It follows a build order that adapts to which of its structures are still standing, keeps its Workers gathering and replaces lost ones, builds Supply Depots and expands to new caches when nearby ones run dry, trains a mixed army, and attacks the player in waves that grow over time. When its base is attacked, it pulls units back to defend. It never gets permanently stuck: idle Workers, blocked production, and stranded units are detected and resolved. The AI uses the same rules and commands as the player (no free resources, same costs, same cap); with no fog, it sees the whole map.

**Blocked by:** 05 (Production and rally points), 06 (Combat), 07 (Win/lose and menus)

**Status:** ready-for-agent

- [ ] AI decision logic is a rules class that takes a snapshot of game state and returns actions; unit-tested on key scenarios (next build step, replace Workers, start an attack, defend)
- [ ] AI issues commands through the same command paths as the player; no cheats
- [ ] Build order adapts when structures are lost (rebuilds missing key buildings)
- [ ] Keeps Workers gathering, replaces dead Workers, and expands to new caches when its current ones run out
- [ ] Mixed army composition (Rifleman, Rocket Trooper, Battle Tank); attack waves grow in size over time
- [ ] Defends: when its base is under attack, nearby and returning units engage the attackers
- [ ] Stuck detection/recovery for idle Workers, blocked production, and units unable to path
- [ ] Playtest: the AI beats a player who does nothing, and an AI-vs-passive match reaches a result
