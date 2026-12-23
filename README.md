# Coinbound — Roblox Coin & Pet Simulator

Coinbound is a modular Roblox experience built in Luau. Its core loop is:

**Throw a coin → collect a pet → place it on your plot → earn coins → upgrade training → unlock stronger worlds → repeat.**

## Included systems

- Server-authoritative coin throws with coin luck/power stats and a rarity-weighted pet roll.
- 20 pets across Common, Uncommon, Rare, Epic, Legendary, Mythic, and Secret.
- 8 collectible/equippable coins.
- 24 procedural player plots with 12 pet slots each.
- Persistent pet inventory, equipped coin, cash, throw power, machine levels, unlocked worlds, and heist statistics.
- Passive income from placed pets.
- 4 training machines with purchase, proximity-gated training, levels, and escalating upgrade costs.
- 5 power-gated world portals with luck and pet-income multipliers.
- Multiplayer pet heists with a procedural police character that pursues the thief.
- Daily quests with server-tracked progress and claimable rewards.
- Rebirth progression with escalating requirements and permanent luck/income multipliers.
- Permanent achievements with server-validated milestones and claimable rewards.
- Two-player pet trading with server-owned offers, accept/cancel, and inventory revalidation.
- Pet levels, income scaling, duplicate-based evolution, and five world-themed egg purchases.
- Shared world boss encounter with server-validated proximity, damage, and rewards.
- Premium developer-product shop hooks for coin packs (IDs configured in Creator Dashboard).
- Client HUD, shops, pet inventory, result toasts, and rarity-colored reward panels.

## Build in Roblox Studio

1. Install [Rojo 7](https://rojo.space/).
2. From this repository, run:

   ```sh
   rojo build default.project.json -o Coinbound.rbxlx
   ```

3. Open `Coinbound.rbxlx` in Roblox Studio.
4. Publish the experience.
5. In **Game Settings → Security**, enable **Enable Studio Access to API Services** for Studio DataStore testing.
6. Set the server player limit to **24** to match the included plot capacity.
7. For heist testing, use **Test → Start** with at least two clients and place a pet on the victim's plot.

See [docs/SETUP.md](docs/SETUP.md) for additional setup and implementation notes.

## Important status note

The repository contains an implemented, playable core and procedural pet rigs with rarity visuals. It has **not** been run inside Roblox Studio in this session. Before public release, run Studio multiplayer tests, verify DataStore access in a published test universe, and tune the economy. Custom pet rigs/textures/animations, authored environment art, audio, localization, and final economy balancing remain future content. Premium product IDs must be configured before paid purchases are enabled.
