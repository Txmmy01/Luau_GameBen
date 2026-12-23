# Studio setup & gameplay

## Build
Install Rojo 7+, then run `rojo build default.project.json -o Coinbound.rbxlx`. Open the file in Studio. Alternatively connect Rojo to an empty place and serve the project.

## Publish and persistence
Publish the experience. In **Game Settings → Security**, enable **Enable Studio Access to API Services** only for Studio testing. DataStore calls are protected with `pcall`, retries, autosaves, and PlayerRemoving/BindToClose saves. Use a separate published test universe before production.

## First session
Players start with 500 Coins, a Starter Coin, 25 throw power, and a free plot. Throw from the spawn pad, return to the plot to re-arm, place pets on the plot, train to improve throw range, and buy better coins/machines. The starter zone is playable immediately; additional zone progression is represented by persistent unlocks and data/config foundations.

## Security model
All rewards, roll odds, purchases, placement, training, and heist outcomes are decided by the server. Client requests are rate-limited and validated against server-owned inventory and plot ownership. Never trust client-supplied prices, pet IDs, distances, or rewards.

## Current implementation scope
Implemented gameplay systems include coin shop/equip/throw, weighted pet collection, plot placement/removal, passive plot income, machine purchases and proximity-gated training, power-gated world portals with luck/income multipliers, plot return re-arm, persistent player data, procedural plot/world props, and a server-driven police pursuit that can steal another player's placed pet.

This is a substantial playable foundation, not a claim that the experience is production-finished. The current content set includes 20 pets, 8 coins, 4 machines, 5 zones, and 24 player plots per server. Daily quests, rebirth progression, and permanent achievements are implemented with server-side validation and persistent progress. hand-painted texture maps, skinned animations, premium product IDs, polished environment art, audio, localization, moderation tools, and full economy balancing still require additional development. Trading, pet progression, eggs, the world boss, and premium purchase hooks are present; configure Developer Product IDs in Config.PremiumProducts before enabling paid purchases. Roblox Studio playtests with multiple clients and a published test universe are required before public release.
