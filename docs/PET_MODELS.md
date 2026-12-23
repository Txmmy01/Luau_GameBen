# Pet Models

Coinbound builds its 20 pet rigs at runtime through `src/shared/PetModels.lua`.
This keeps the first playable version self-contained: it does not rely on private
mesh IDs, third-party uploads, or unpublished asset permissions.

## Included visual families

- Forest: Mossling, Pebble Pup, Bramble Boar
- Sky / fire / moon: Cloud Chick, Ember Fox, Moon Moth
- Elemental: Tide Turtle, Neon Mantis, Frost Lynx
- Arcane: Prism Stag, Solar Serpent, Storm Golem
- Legendary: Crown Griffin, Void Whale, Inferno Phoenix
- Mythic: Galaxy Kitsune, Chrono Dragon, Abyss Leviathan
- Secret: ???, Null Sovereign

Rigs use layered smooth parts, distinct silhouettes, face details, ears, beaks,
muzzles, shells, wings, fins, horns, antlers, tails, and back spines. Rarity is
communicated with a matching Highlight and PointLight; evolution adds visible
rings and the overhead level badge shows the pet's current level.

## Editing and adding pets

1. Edit the pet's base color, rarity and income in `src/shared/Config.lua`.
2. Edit its silhouette recipe in the `profiles` table in `src/shared/PetModels.lua`.
3. Add optional details by composing more calls to the local `makePart` helper.
4. Keep parts anchored and non-collidable; the plot renderer positions the whole
   model using its Body PrimaryPart.

The generated rigs are production-independent placeholder art, not imported
hand-painted texture maps or custom skinned meshes. A later art pass can replace
individual rigs with uploaded MeshParts / SurfaceAppearance assets without
changing pet inventory IDs, trading, eggs, or plot save data.
