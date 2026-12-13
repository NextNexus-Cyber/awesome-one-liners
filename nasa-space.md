# Awesome NASA & Space One-Liners [![Awesome](https://awesome.re/badge.svg)](https://awesome.re)

> One command, one orbit. NASA and JPL data, flight software, and mission tools straight from the terminal. Curated by RoZel-RoSle (K2 King) of NEXT Nexus.

Needs `curl` and `jq`. `DEMO_KEY` works for testing; get a free key at api.nasa.gov for higher limits.

## Contents

- [NASA Open APIs](#nasa-open-apis)
- [Earth and Space Weather](#earth-and-space-weather)
- [Asteroids and Fireballs (JPL)](#asteroids-and-fireballs-jpl)
- [Ephemeris and Astronomy](#ephemeris-and-astronomy)
- [Exoplanets](#exoplanets)
- [ISS](#iss)
- [Flight Software](#flight-software)
- [Mission Control and 3D](#mission-control-and-3d)
- [Resources](#resources)

## NASA Open APIs

- Today's Astronomy Picture of the Day - `curl -s "https://api.nasa.gov/planetary/apod?api_key=DEMO_KEY" | jq -r '.title, .url'`
- APOD for a past date - `curl -s "https://api.nasa.gov/planetary/apod?date=2026-01-01&api_key=DEMO_KEY" | jq -r .explanation`
- Search NASA's image library (no key) - `curl -s "https://images-api.nasa.gov/search?q=apollo%2011&media_type=image" | jq -r '.collection.items[:5][].links[0].href'`
- Latest full-Earth photo caption (EPIC) - `curl -s "https://api.nasa.gov/EPIC/api/natural?api_key=DEMO_KEY" | jq -r '.[0].date, .[0].caption'`

## Earth and Space Weather

- Open natural events on Earth (EONET) - `curl -s "https://eonet.gsfc.nasa.gov/api/v3/events?status=open&limit=5" | jq -r '.events[].title'`
- Recent solar flares (DONKI) - `curl -s "https://ccmc.gsfc.nasa.gov/DONKI-API/get/FLR" | jq -r '.[-5:][] | "\(.beginTime) \(.classType)"'`
- Recent coronal mass ejections - `curl -s "https://ccmc.gsfc.nasa.gov/DONKI-API/get/CME" | jq -r '.[-5:][].startTime'`

## Asteroids and Fireballs (JPL)

- Asteroids passing today - `curl -s "https://api.nasa.gov/neo/rest/v1/feed?start_date=$(date +%F)&end_date=$(date +%F)&api_key=DEMO_KEY" | jq .element_count`
- Next close approaches inside 0.05 AU - `curl -s "https://ssd-api.jpl.nasa.gov/cad.api?dist-max=0.05&date-min=now&sort=date" | jq -r '.data[:5][] | "\(.[0]) \(.[3])"'`
- Latest fireballs - `curl -s "https://ssd-api.jpl.nasa.gov/fireball.api?limit=5" | jq -r '.data[] | .[0]'`

## Ephemeris and Astronomy

- Mars physical data from JPL Horizons - `curl -s "https://ssd.jpl.nasa.gov/api/horizons.api?format=text&COMMAND='499'&OBJ_DATA='YES'&MAKE_EPHEM='NO'"`
- Where Mars is right now (astropy) - `python3 -c "from astropy.coordinates import get_body; from astropy.time import Time; print(get_body('mars', Time.now()))"`
- SPICE toolkit version (spiceypy) - `python3 -c "import spiceypy as s; print(s.tkvrsn('TOOLKIT'))"`

## Exoplanets

- Count confirmed exoplanets - `curl -s "https://exoplanetarchive.ipac.caltech.edu/TAP/sync?query=select+count(*)+from+pscomppars&format=csv"`

## ISS

- Where the ISS is now - `curl -s http://api.open-notify.org/iss-now.json | jq .iss_position`
- Who's in space - `curl -s https://corquaid.github.io/international-space-station-APIs/JSON/people-in-space.json | jq -r '.people[] | "\(.name) (\(.spacecraft))"'`

## Flight Software

- Start an F Prime project - `pip install fprime-bootstrap && fprime-bootstrap project`
- Build and launch F Prime ground station - `fprime-util generate && fprime-util build && fprime-gds`
- Build and run cFS in simulation - `git clone --recursive https://github.com/nasa/cFS.git && cd cFS && cp cfe/cmake/Makefile.sample Makefile && cp -r cfe/cmake/sample_defs . && make SIMULATION=native prep && make && make install && cd build/exe/cpu1 && ./core-cpu1`

## Mission Control and 3D

- Run Open MCT locally (port 8080) - `git clone https://github.com/nasa/openmct.git && cd openmct && npm install && npm start`
- Grab NASA 3D models without the whole repo - `git clone --depth 1 --filter=blob:none --sparse https://github.com/nasa/NASA-3D-Resources.git`
- How many public NASA repos - `curl -s https://api.github.com/orgs/nasa | jq .public_repos`

## Resources

- [awesome-space](https://github.com/elburz/awesome-space) - Community space list.
- [NASA on GitHub](https://github.com/nasa) - 600+ official repos.
- [NASA Open APIs](https://api.nasa.gov/) - Free keys and endpoint docs.
- [JPL SSD APIs](https://ssd-api.jpl.nasa.gov/) - Asteroids, comets, fireballs.
- [F Prime](https://github.com/nasa/fprime) - JPL flight software framework.
- [cFS](https://github.com/nasa/cFS) - Goddard Core Flight System.
- [Open MCT](https://github.com/nasa/openmct) - Mission control web framework.
- [NASA-3D-Resources](https://github.com/nasa/NASA-3D-Resources) - Free spacecraft models.

## Contributing

One line per entry: a short description, a dash, then the command in backticks. Never commit your API key.

## License

[![CC0](https://licensebuttons.net/p/zero/1.0/88x31.png)](https://creativecommons.org/publicdomain/zero/1.0/)
