# Dimensional Engineering

<p align="center"><img src="logo.png" alt="Dimensional Engineering" width="256"></p>

Dimensional Engineering is a modular expansion for Factorio. Each module continues one part of the game past vanilla, up to tier 10: machines, belts, power, robots, trains, defenses, armor and the Space Age buildings. Install only the modules you want, or the whole suite.

Formerly 5Dim's mod. Saves from 5Dim's mod carry over: machines, items and research keep working under the new names.

- [Mod Portal](https://mods.factorio.com/user/McGuten)
- [Discord](https://discord.gg/CTEMFd9)
- [Report a bug](https://github.com/McGuten/DimensionalEngineering/issues)

## Getting Started

1. Install **Core**. Every other module needs it.
2. Add the modules you want from the list below. They can be added to an existing save.
3. Or install the **Modpack** to get the whole suite in one step. It also requires Space Age, Quality and Bob's Inserters.

## Modules

### Core

| Module | What it adds |
| --- | --- |
| [Core](dimensional-engineering-core/) | The shared base and the game settings. Required by every module. |

### Content

| Module | What it adds |
| --- | --- |
| [Automation](dimensional-engineering-automation/) | Assembling machines, chemical plants, oil refineries and labs up to tier 10. |
| [Battlefield](dimensional-engineering-battlefield/) | Turrets, walls, gates, mines, radars, grenades and combat robots up to tier 10, plus sniper weapons and special artillery shells. |
| [Enemies](dimensional-engineering-enemies/) | Many new biters, spitters and worms, each with ten tiers and a boss. Much harder: for experienced players. |
| [Energy](dimensional-engineering-energy/) | Boilers, steam engines, solar panels, accumulators, poles and lamps up to tier 10. |
| [Equipment](dimensional-engineering-equipment/) | Power armor and personal equipment up to tier 10. |
| [Infinite Research](dimensional-engineering-infinite-research/) | Repeatable research for crafting, mining, research and shooting speed, robots, inserters and more. |
| [Logistics](dimensional-engineering-logistics/) | Robots and roboports up to tier 10, plus specialised roboports. |
| [Mining](dimensional-engineering-mining/) | Mining drills, pumpjacks and offshore pumps up to tier 10, and water pumpjacks that work on land. |
| [Modules](dimensional-engineering-modules/) | Speed, efficiency, productivity and quality modules and beacons up to tier 10, plus merged and pollution modules. |
| [Nuclear](dimensional-engineering-nuclear/) | Reactors, heat exchangers, heat pipes, turbines and centrifuges up to tier 10. |
| [Resources](dimensional-engineering-resources/) | Mashers and ore dust for more plates per ore, electric furnaces up to tier 10 and an industrial furnace. |
| [Storage](dimensional-engineering-storage/) | Chests, storage tanks and logistic chests up to tier 10, plus multi-connection tanks. |
| [Trains](dimensional-engineering-trains/) | Locomotives, cargo wagons and fluid wagons up to tier 10. |
| [Transport](dimensional-engineering-transport/) | Belts, splitters, loaders, inserters and pumps up to tier 10, and long underground belts. Recommended: [Bob's Inserters](https://mods.factorio.com/mod/bobinserters). |

### Space Age

| Module | What it adds |
| --- | --- |
| [Space Age](dimensional-engineering-space-age/) | The buildings of every planet and of space platforms up to tier 10. |
| [Quality](dimensional-engineering-quality/) | Five qualities above Legendary, for a ladder of ten. |
| [Yeters](dimensional-engineering-yeters/) | A new endgame planet beyond the solar system edge, with resources from every planet. |

### Utilities

| Module | What it adds |
| --- | --- |
| [Modpack](dimensional-engineering-modpack/) | Installs the whole suite in one step. |
| [Autofill](dimensional-engineering-autofill/) | Fills turrets and vehicles with ammo and fuel when you place them. |
| [Compatibility](dimensional-engineering-compatibility/) | Makes the suite work with Bob's mods, Krastorio 2, Space Exploration and other popular mods. |
| [Locales](dimensional-engineering-locale/) | Translations for the whole suite. |

## Troubleshooting

### Missing recipes after adding a module to a save

If a module was added to an existing save and some recipes you already researched are still locked, run this command in the console. It keeps your research and unlocks what it should:

```lua
/c game.player.force.reset_technology_effects()
```

## Translations

1. Copy the template in [dimensional-engineering-locale/locale/en.example](dimensional-engineering-locale/locale/en.example).
2. Translate it into your language.
3. Send it as a [pull request](https://github.com/McGuten/DimensionalEngineering/pulls).

## License

Dimensional Engineering is licensed under [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/): you can share the mods as they are, with credit, but not sell them or publish modified copies. Translations and fixes are welcome as pull requests to this repository. Autofill is based on [Automated Fuel & Ammo](https://mods.factorio.com/mod/folk-fill) by folk, under CC BY-NC 4.0. Full text in [LICENSE](LICENSE), copyright in [NOTICE](NOTICE).

## Play 5Dim

From the author of Dimensional Engineering: [5Dim](https://play5dim.com/c/mods-factorio) is a free massively multiplayer space strategy game for your browser and Android. Colonize planets, design your own ships and fight other players' fleets. No pay-to-win.
