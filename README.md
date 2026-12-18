# CASTLE WARS: INFINITE

A starter 2D castle-lane battle project for Godot 4.3+.

## Current prototype features
- Player and enemy castles with health bars.
- Knight, Archer and Mage unit buttons.
- Enemy Raider, Brute and Scout waves that scale with the saved wave number.
- Melee and ranged combat with simple attack effects.
- Pause and restart controls.
- Local wave progress save (`user://progress.save`).
- Unlimited coins and gems displayed in the HUD.
- Hero Collection with six rarity grades: Common, Rare, Epic, Master, Legend and God.
- Twelve original placeholder heroes (two per grade), rarity-based summon odds, duplicate hero level-ups (up to Level 50), and equip selection.
- Equipped hero grants HP and damage bonuses to friendly troops; hero collection and levels are saved locally.
- Original geometric placeholder art drawn in GDScript; no Castle Crush assets or code are included.

## Run
1. Install Godot 4.3 or newer.
2. Import `project.godot` in Godot.
3. Run the main scene.

## Android export
Configure an Android export preset in Godot, install the matching export templates and Android build tools, then export an APK. This source project has not yet been run or exported in this environment because a Godot executable is not available here.

## Current limitations
This is an early playable prototype, not a complete commercial game. Campaign map, troop upgrade screen, full shop UI, sound, online multiplayer and polished production art are not implemented yet. Hero rarity/collection is an early prototype system. The currency display is unlimited in this offline prototype; there are no online purchases or server economy.


## Hero Skills & Evolution Update
- Active Hero Skill button with grade-based signature abilities: Rally Heal (Common/Rare), Arcane Blast (Epic/Master), Divine Strike (Legend/God).
- Skill cooldowns differ by rarity tier.
- Hero evolution milestones at Levels 10, 20, 30, 40 and 50: Ascend I, Evolved, Awakened, Mythic and Ascended.
- Hero level and equipped hero persist in local save data.
- This remains a prototype. Godot runtime validation and Android export have not yet been performed.
