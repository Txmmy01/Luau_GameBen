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
The repository contains a complete playable core loop: coin shop/equip/throw, pet collection and placement/removal, passive plot income, training machine purchase/use, plot return re-arm, persistent player data, procedural plots/world props, and a police pursuit heist event. World/quest expansion, polished authored 3D assets, audio, localization, and live multiplayer playtesting still require Roblox Studio iteration.
