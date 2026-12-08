# Breviarium Romanum 1962

The Roman Breviary according to the rubrics of 1960 (*Breviarium Romanum*, 1961/62 typical
edition) as a text package for the [Liturgia Horarum](https://github.com/buliasz/liturgia-horarum-app)
app: all hours (Matins, Lauds, Prime, Terce, Sext, None, Vespers, Compline), the whole year,
the General Roman Calendar of 1960 with precedence and commemorations.

**Status: in development.** The Latin texts are imported; the app engine (`rubrics-1962`) is
being written. English and Polish translations will follow, limited to texts whose licence is
certain (see [sources.yaml](sources.yaml)).

## Source: Divinum Officium

The texts and calendar tables are taken without changes from the
[Divinum Officium](https://github.com/DivinumOfficium/divinum-officium) project (MIT License),
whose web site is the reference implementation of these rubrics. Only the files listed in
[files.yaml](files.yaml) are copied, by `tools/import_divinum_officium.py`; the commit they come
from is recorded in `divinum-officium/UPSTREAM`. Corrections to the texts belong upstream, in
Divinum Officium; this repository is refreshed from it.

```
divinum-officium/
  horas/Latin/{Tempora,Sancti,Commune,Psalterium}/   Latin texts
  horas/Ordinarium/                                   order of each hour
  Tabulae/                                            calendars and transfer tables
```

## Updating from Divinum Officium

```bash
git clone --depth 1 https://github.com/DivinumOfficium/divinum-officium.git /path/to/do
python3 tools/import_divinum_officium.py /path/to/do        # copy the listed files
python3 tools/check_files.py                                 # every file has a listed source
```

## Conformance with Divinum Officium

The app's engine must give the same office as Divinum Officium. `tools/do-reference/ordo.pl` (Perl, run against a
Divinum Officium checkout) writes the reference ordo of a span of days: office, rank, commemorations at Lauds and
Vespers, concurrence. The reference is generated locally and not committed (`reference/` is ignored):

```bash
mkdir -p reference
perl tools/do-reference/ordo.pl /path/to/divinum-officium 2025-01-01 2027-12-31 > reference/ordo-2025-2027.tsv
```

`Rubrics1962ConformanceTest` of the app ([docs/BREVIARY_1962.md](https://github.com/buliasz/liturgia-horarum-app/blob/main/docs/BREVIARY_1962.md))
compares the engine with it, with this repository checked out next to the app. Documented differences go into
`reference/ordo-differences.txt`.

## Licence

MIT (see [LICENSE](LICENSE) and [NOTICE](NOTICE)). The liturgical texts are in the public
domain; the licence covers the transcription, the structure and the tools.
