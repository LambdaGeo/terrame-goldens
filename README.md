# terrame-goldens

**Reference execution outputs (goldens) of the TerraME 2.0.1 model packages.**

This repository holds what TerraME itself computes when it runs the models of
its packages, so that re-implementations can be checked against TerraME, and
not against someone's reading of the Lua code. It plays for the cellular
automata, system dynamics and agent-based models of TerraME the role that
[`luccme-goldens`](https://github.com/LambdaGeo/luccme-goldens) plays for
LuccME, and it was made to verify the DisSModel extensions:

| TerraME package | DisSModel extension | Suite here |
| --- | --- | --- |
| [`ca`](https://github.com/TerraME/ca) | [`dissmodel-ca`](https://github.com/DisSModel/dissmodel-ca) | `goldens/ca/` (this version) |
| [`sysdyn`](https://github.com/TerraME/sysdyn) | [`dissmodel-sysdyn`](https://github.com/DisSModel/dissmodel-sysdyn) | `goldens/sysdyn/` (this version) |
| [`logo`](https://github.com/TerraME/logo) | [`dissmodel-abm`](https://github.com/DisSModel/dissmodel-abm) | `goldens/logo/` (this version) |

## What can be compared, and how

TerraME and NumPy draw different random numbers, so a run with random draws
cannot be reproduced value by value in Python. The goldens are therefore of
two kinds:

- **Grids** (`goldens/ca/grids/`): the state of every cell before the first
  step and after every step, for the models whose rule is deterministic. Some
  of them draw their initial state at random (seed 1); the file records that
  state, so a re-implementation starts from it and must then match **cell by
  cell at every step**.
- **Ensembles** (`goldens/ca/ensembles/`): for the models that draw random
  numbers while they run, the number of cells in each state after every step,
  for seeds 1 to 50. A re-implementation is compared by distribution (for
  example, whether its runs fall within the range of TerraME's runs).

### Suite `ca` (package `ca` 0.5.9, commit `854a5c4`)

Default parameters and `finalTime` of each model.

| Golden | Model | Kind | Steps | Grid | Initial state |
| --- | --- | --- | --- | --- | --- |
| `life_glider` | Life, `pattern = "glider"` | grid | 100 | 30 × 30 | fixed |
| `life_rpentomino` | Life, `pattern = "rPentomino"` | grid | 100 | 30 × 30 | fixed |
| `life_25p3h1` | Life, `pattern = "25P3H1"` | grid | 100 | 30 × 30 | fixed (v0.2.0) |
| `life_blocker` | Life, `pattern = "blocker"` | grid | 100 | 30 × 30 | fixed (v0.2.0) |
| `life_boattie` | Life, `pattern = "boatTie"` | grid | 100 | 30 × 30 | fixed (v0.2.0) |
| `life_bookend` | Life, `pattern = "bookend"` | grid | 100 | 30 × 30 | fixed (v0.2.0) |
| `life_dinnertable` | Life, `pattern = "dinnerTable"` | grid | 100 | 30 × 30 | fixed (v0.2.0) |
| `life_figureeight` | Life, `pattern = "figureEight"` | grid | 100 | 30 × 30 | fixed (v0.2.0) |
| `life_heavyspaceship` | Life, `pattern = "heavySpaceship"` | grid | 100 | 30 × 30 | fixed (v0.2.0) |
| `life_octagon` | Life, `pattern = "octagon"` | grid | 100 | 30 × 30 | fixed (v0.2.0) |
| `life_pentadecathlon` | Life, `pattern = "pentaDecathlon"` | grid | 100 | 30 × 30 | fixed (v0.2.0) |
| `life_pulsar` | Life, `pattern = "pulsar"` | grid | 100 | 30 × 30 | fixed (v0.2.0) |
| `life_rabbits` | Life, `pattern = "rabbits"` | grid | 100 | 30 × 30 | fixed (v0.2.0) |
| `life_random` | Life | grid | 100 | 30 × 30 | random, seed 1 |
| `parity` | Parity | grid | 500 | 50 × 50 | fixed |
| `excitable` | Excitable | grid | 500 | 50 × 50 | fixed |
| `wolfram_30`, `wolfram_90`, `wolfram_110` | Wolfram, `rule = 30, 90, 110` | grid | 55 | 111 × 56 | fixed |
| `fire` | Fire | grid and ensemble | 100 | 60 × 60 | random |
| `anneal` | Anneal | grid | 100 | 80 × 80 | random, seed 1 |
| `oscillator` | Oscillator | grid | 400 | 50 × 50 | random, seed 1 |
| `parasit` | Parasit | grid | 500 | 50 × 50 | random, seed 1 |
| `growth` | Growth | ensemble | 100 | 100 × 100 | fixed |
| `snow` | Snow | ensemble | 600 | 50 × 50 | fixed |
| `solid_diffusion` | SolidDiffusion | ensemble | 400 | 31 × 31 | fixed |
| `interspecific_competition` | InterspecificCompetition | ensemble | 200 | 40 × 40 | fixed |
| `banded_vegetation` (v0.2.0) | BandedVegetation | grid and ensemble | 20 | 50 × 50 | random, seed 1 (grid) |
| `daisy_world` (v0.2.0) | DaisyWorld | ensemble (counts of `daisy` and `soil_heat_mean`) | 200 | 50 × 50 | random, but see below |
| `influenza` (v0.2.0) | Influenza | ensemble (counts of `state`) | 1800 | 40 × 40 | random |

Since v0.2.0 the suite has a golden for each of the 13 patterns of `Life`
(`data/*.life`). `lua/LifePatterns.lua` is not a model but the helpers that
read and place those patterns (`getLife`, `insertPattern`), so `ca` has 15
models; v0.1.0 listed it among the models left out.

Since v0.2.0 every model of `ca` has a golden. Three of them need care:

- `DaisyWorld` calls `Random{seed = 1}` in its `init`. In TerraME 2.0.1
  that replaces the generator shared by the whole simulation
  (`base/lua/Random.lua`), so every run uses seed 1 whatever seed was set
  before. Confirmed in v0.2.0: the 50 runs of `daisy_world` are identical,
  and a port can only be compared with that one run.
- `BandedVegetation` moves water cell by cell along a `Trajectory` sorted by
  elevation, and all the cells of a row have the same elevation. TerraME
  2.0.1 runs Lua 5.3, whose `table.sort` may pick pivots from the clock, so
  the order of equal cells could change between runs. It did not in
  practice: two generations of `banded_vegetation`, hours apart, are
  identical.
- `Influenza` runs `finalTime * flow_rate` = 1800 steps; the cells change
  every 6 steps.

### Suite `sysdyn` (package `sysdyn` 0.8.3, commit `9e671cb`; `sci` commit `42b0b3e`)

The value of each state variable before the first step and after every
step, written with 17 significant digits (enough to recover every double
exactly), for the default parameters and a few of the choices the models
offer. All of them are deterministic, except RandomWalk, recorded for seeds
1 to 50 in one file (`seed, step, value`).

| Golden | Model | Steps | Variables |
| --- | --- | --- | --- |
| `chaotic_growth` | ChaoticGrowth | 300 | `pop` |
| `coffee` | Coffee | 20 | `temperature` |
| `daisyworld` | Daisyworld | 100 | `whiteArea`, `blackArea`, `emptyArea`, `aveTemp`, `tempNearWhite`, `tempNearBlack` |
| `homeostasis`, `homeostasis_100` | Homeostasis, `stock = 0, 100` | 30 | `stock` |
| `limited_growth` | LimitedGrowth | 100 | `pop` |
| `lorenz` | Lorenz | 10000 | `x`, `y`, `z` |
| `mono_lake`, `mono_lake_export_50` | MonoLake, `export = 100, 50` | 50 | `waterInLake`, `level` |
| `population_growth` | PopulationGrowth | 7 | `population`, `growth` |
| `predator_prey` | PredatorPrey | 500 | `prey`, `predator` |
| `room_temperature` | RoomTemperature | 24 | `inside`, `outside` |
| `sir` | SIR | 30 | `susceptible`, `infected`, `recovered`, `contacts` |
| `tub` | Tub | 8 | `water` |
| `yeast`, `yeast_rate_2` | Yeast, `rate = 1.1, 2` | 9 | `cells` |
| `random_walk` | RandomWalk (50 seeds) | 100 | `value` |

A variable that does not exist yet at step 0 (`tempNearWhite` and
`tempNearBlack` of Daisyworld) is left empty in that row. In Tub, the inflow
event starts at `t = 10`, after `finalTime = 8`, so it never runs: the golden
records the model as it is.

### Suite `logo` (package `logo` 0.5.6, commit `bb57a26`)

Agent-based models draw random numbers at every step, so every logo golden
is an ensemble: for seeds 1 to 50, the values the model reports after every
step, with default parameters. Format: `seed, step, variable, value`.

| Golden | Model | Steps | Variables |
| --- | --- | --- | --- |
| `schelling` | Schelling | 500 | `unhappy` (what the model's chart shows: % of unhappy agents counted when the step starts, before the move), `unhappy_after` (% after the move) |
| `predator_prey` | PredatorPrey | 500 | `rabbits`, `wolves`, `pasture` (cells with pasture) |
| `life_cycle` | LifeCycle | 100 | `agents` |
| `ants` | Ants | 450 | `food` (the model's food counter), `bringing` (ants carrying food); see "How this version was generated" |
| `disease` | Disease | 30 | `susceptible`, `infected`, `recovered` |
| `single_agent` (v0.2.0) | SingleAgent | 100 | `x`, `y` (the walker's cell) |
| `growing_society` (v0.2.0) | GrowingSociety | 60 | `agents` |
| `overpopulation` (v0.2.0) | Overpopulation | 60 | `agents`, `full` (cells with at least one agent) |
| `labyrinth` (v0.2.0) | Labyrinth, `labyrinth = "room"` | 1000 | `found` (1 from the step the agent reaches the exit) |
| `labyrinth_cross_room` (v0.2.0) | Labyrinth, `labyrinth = "crossRoom"` | 1000 | `found` |
| `labyrinth_maze` (v0.2.0) | Labyrinth, `labyrinth = "maze"` | 1000 | `found` |

| `heatbugs` (v0.2.0) | Heatbugs | 100 | `unhappiness` (sum over the agents), `temp_mean` (mean temperature of the cells) |
| `sugarscape` (v0.2.0) | Sugarscape | 50 | `population`, `wealth` (mean sugar), `fit` (mean vision / metabolism) |

`SpatialPD` draws no random numbers, so it has a grid golden instead,
`logo/grids/spatial_pd.csv.gz` (strategy of the agent in each cell, 101 × 101,
200 steps; `lua/logo_grids.lua`). The model is in `logo` 0.5.6 but missing
from its `load.lua`; the driver loads `lua/SpatialPD.lua` from the package,
unchanged.

`ants` is not reproducible bit for bit. `Ants.lua` places each ant with
`math.random(1, 4)` (`random_start`), Lua's own generator, which
`Random{seed = ...}` does not touch and which TerraME 2.0.1 starts from a
different state in every run (`print(math.random(1, 1000000))` gives a
different number each time). The generation of v0.2.0 differed from v0.1.0
in all 50 seeds, from the first ant that reaches the food (step 13 for
seed 1). v0.2.0 keeps the file of v0.1.0, so that every file of v0.1.0 is
unchanged; for a comparison by distribution, any generation is as good.
No other model of `ca`, `sysdyn` or `logo` calls `math.random`.

Since v0.2.0 every model of `logo` has a golden. v0.1.0 left out
`SingleAgent`, `GrowingSociety`, `Heatbugs`, `Labyrinth`, `Overpopulation`,
`SpatialPD` and `Sugarscape`.

### File formats

A grid golden (`<case>.csv.gz`) is a stack of grids: one row per step and
grid row, with the columns `step, y, x0, x1, ...`; the values are TerraME's
own (`"alive"`, `"burning"`, `3`, ...). `cases.csv` lists the model,
arguments, seed, final time and size of each case.

An ensemble golden (`<case>.csv.gz`) has the columns `seed, step, value,
count`; a state that no cell has in a step is not listed.

SolidDiffusion only swaps atoms, so its counts per state never change. Its
ensemble also has two spatial counts as extra values: `atom1_right`, the
`atom1` cells to the right of the middle column, and `atom2_left`, the
`atom2` cells to its left, which measure how far the atoms have mixed.

A sysdyn golden (`<case>.csv.gz`) has a column `step` and one column per
variable.

`scripts/goldens.py` reads the grids and ensembles with NumPy:

```python
from goldens import load_grid, load_ensemble

grid = load_grid("goldens/ca/grids/parity.csv.gz")     # (step, y, x), strings
ens = load_ensemble("goldens/ca/ensembles/growth.csv.gz")
ens["alive"]                                           # (seed, step) counts
```

Coordinates are TerraME's: `x` is the column, `y` the row, both from 0. A
TerraME `Timer` runs `t = 1, ..., finalTime`; step 0 is the state after the
model's `init`. In DisSModel, `Environment(start_time=1, end_time=finalTime)`
runs the same steps.

## Regenerating the goldens

The goldens were generated by the drivers in `lua/`, which run each model
unchanged and record it with an extra `Event` that runs after the model's
events (`lua/common.lua`). Graphics are turned off and every run starts with
`Random{seed = ...}`, so a run does not depend on the clock.

With Docker (the `terrame-docker` image; the `ca` package is cloned on the
host at its fixed commit and mounted into the image):

```bash
make run-docker                    # raw output in build/
make build VERSION=v0.1.0 GENERATOR="$(cat build/docker_image.txt)"   # the image digest
make check                         # sha256sum -c checksums.sha256
```

Without Docker, with TerraME 2.0.1 installed (`TME_PATH`, `xvfb-run`, and the
packages of `packages.lock` in `$TME_PATH/packages`): `make run-local`.

Each ensemble seed runs in its own TerraME process: TerraME does not free the
cellular space of a finished model, so many seeds in one process run out of
memory.

`manifest.json` records the generator, the package commits, the SHA-256 of
each driver and the SHA-256 and size of each golden.

### How this version was generated

Version v0.1.0 was generated in the `terrame-docker` image 0.4.2
(`profsergiocosta/terrame-luccme@sha256:e0f46a7faed8a601c2ca10f3ba0dcebb352b13b8361e40d6580a0a034c21fb2c`),
with `make run-docker`; the digest is also recorded in `manifest.json`. The
runs are deterministic: running a driver twice gives byte-identical files.

Regenerating outside the image, with the same TerraME 2.0.1 binary (checked
by SHA-256) on Ubuntu 24.04, gives identical files except two, and both
differences come from libraries of the operating system, not from TerraME or
the models:

- `sysdyn/daisyworld` differs from the 16th significant digit on (at most
  2 × 10⁻¹⁵, relative) because of the C library's `pow` (glibc 2.27 in the
  image, 2.39 on Ubuntu 24.04), used for the daisies' temperatures;
- `logo/ants` differs from about step 8 on, because `Ants.lua` picks the
  side of the nest an ant leaves from (`random_start`) with Lua's own
  `math.random` instead of TerraME's `Random`, and that sequence depends on
  the Lua library installed, not on the seed. The 50 runs have
  the same distribution as in the image (food left at step 40: 90.6 ± 3.1 in
  the image, 90.4 ± 3.3 outside it).

This is why the reference is the image, pinned by digest, and why a
re-implementation should compare Daisyworld with a tolerance and Ants by
distribution.

The packages' own test suites were run with the same binary. `ca`: 964 of
965 asserts passed, including every map snapshot of the models above; the one
failure is a chart image of `Influenza` (2.9 % of the pixels differ, tolerance
0), a model that is not in these goldens. `sysdyn`: 35 of 36 asserts passed;
the failure is the final value of `RandomWalk` with the test framework's seed
(a test last updated in 2017), and the `Tub` test stops because the test mode
treats `start = 10`, the default value, as an error (in a normal run it is a
warning). `logo`: the suite does not start as published, because
`lua/SpatialPD.lua` is missing from `load.lua`; with that file listed (in a
scratch copy only; the goldens use the package unchanged), the map and chart
snapshots of Ants, Disease, PredatorPrey and SingleAgent all pass, random
placement included. The snapshots that fail are those of Schelling and
LifeCycle, made in March and May 2017 before their code changed (June and
August 2017), and those of Overpopulation and Sugarscape, which are not in
these goldens.

`make run-docker` followed by `make build` and `make check` regenerates
everything in the image; the hashes should match those of `checksums.sha256`.

## Licence

Code: MIT. Goldens: CC-BY-4.0 for what we add; see
[`THIRD_PARTY.md`](THIRD_PARTY.md) for the packages and their licences.
