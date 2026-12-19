# Facts and their sources

Where the numbers and statements in `lib/data/` come from. Checked on 11 December 2026.

The Arabic texts are in `lib/data/content_ar.dart`, beside the English ones in `content_en.dart`. They state the same facts, so
the sources below hold for both. The numbers of the planets are in `planets_data.dart` once, for both languages, and a test
compares the numbers inside the sentences. When a fact changes, change both files.

## Numbers

| What | Source | Note |
|---|---|---|
| Diameter | [JPL physical parameters](https://ssd.jpl.nasa.gov/planets/phys_par.html) | Twice the mean radius, in km |
| Length of the year | Same table | Sidereal period in years × 365.25, rounded to a day |
| Distance from the Sun | [NASA planetary fact sheet](https://nssdc.gsfc.nasa.gov/planetary/factsheet/) | Mean distance |
| Temperature | Same fact sheet | Mean at the surface. For the four giants, at a pressure of 1 bar, so the app calls it "Average temperature" |
| Moons of Jupiter (115), Saturn (293), Pluto (5), Mars (2) | [JPL satellite discoveries](https://ssd.jpl.nasa.gov/sats/discovery.html) | The moons JPL lists as known, also those without a name yet. New ones are found often, so the app gives the year with the two large counts |

Sizes, distances and speeds in the 3D view are not to scale. They are chosen so that everything can be seen.

## Statements

| Planet | Statement | Source |
|---|---|---|
| Mercury | Smallest and innermost, fastest orbit, no moons, almost no atmosphere, cratered like the Moon | [NASA](https://science.nasa.gov/mercury/facts/) |
| Venus | Hottest planet, spins the opposite way, 243 Earth days for one spin, called Earth's twin | [NASA](https://science.nasa.gov/venus/venus-facts/) |
| Earth | Origin of the name, 71% water, inner core up to 5,400 °C | [NASA](https://science.nasa.gov/earth/facts/) |
| Earth | Surface of the Sun at 5,500 °C | [NASA](https://science.nasa.gov/solar-system/temperatures-across-our-solar-system/) |
| Earth | Exosphere up to 10,000 km | [NASA](https://science.nasa.gov/earth/earth-atmosphere/earths-atmosphere-a-multi-layered-cake/) |
| Mars | Olympus Mons, rust | [NASA](https://science.nasa.gov/mars/facts/) |
| Jupiter | Largest planet, 10-hour day, size of the Great Red Spot | [NASA](https://science.nasa.gov/jupiter/jupiter-facts/) |
| Jupiter | Great Red Spot followed since 1831 | [Sánchez-Lavega et al., 2024](https://doi.org/10.5194/epsc2024-242) |
| Saturn | Rings of ice and rock, less dense than water | [NASA](https://science.nasa.gov/saturn/facts/) |
| Uranus | Spins on its side and the opposite way, 13 rings, origin of the name | [NASA](https://science.nasa.gov/uranus/facts/) |
| Neptune | Strongest winds, blue from methane, 165-year orbit, Great Dark Spot of 1989 gone | [NASA](https://science.nasa.gov/neptune/neptune-facts/) |
| Pluto | Dwarf planet since 2006, 248-year orbit, Charon is the largest moon | [NASA](https://science.nasa.gov/dwarf-planets/pluto/facts/) |

Each event of the timeline links to its Wikipedia article.

## Corrected for version 2

| Before | Now | Why |
|---|---|---|
| Jupiter has at least 79 moons, Saturn has 82 | 115 and 293 | Old counts |
| The Great Red Spot is at least 400 years old | Followed since at least 1831 | The telescope is little older than 400 years. The spot Cassini saw in 1665 was probably another one |
| Quiz: "Which planet is known as the Ice Giant?", with both Uranus and Neptune as answers | "Which planet spins on its side?" | Both are ice giants, so the question had two right answers |
| Neptune has a dark spot like Jupiter's | The Great Dark Spot has disappeared | NASA: the storm of 1989 "has since disappeared" |
| First black hole image captured in 2019 | Published in 2019, observed in 2017 | Wrong year for the observation |
| Earth's core is as hot as the Sun's surface | The *inner* core is *about* as hot | 5,400 °C and 5,500 °C |
| "Surface temperature" for the giants | "Average temperature" | They have no surface |
| Mars −63 °C, Pluto −230 °C, and slightly different years and diameters | −65 °C, −225 °C, and JPL's values | All numbers now come from the tables above |
