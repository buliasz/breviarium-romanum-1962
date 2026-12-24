# Breviarium Romanum 1962

The Roman Breviary according to the rubrics of 1960 (*Breviarium Romanum*, 1961/62 typical
edition) as a text package for the [Liturgia Horarum](https://github.com/buliasz/liturgia-horarum-app)
app: all hours (Matins, Lauds, Prime, Terce, Sext, None, Vespers, Compline), the whole year,
the General Roman Calendar of 1960 with precedence and commemorations.

The texts are in Latin only. The app (version with the `rubrics-1962` engine) ships this package
and updates it from the releases of this repository. Its engine gives the same calendar and the
same text of every hour as Divinum Officium (2025–2027, see below).

## Releases

A tag `vYYYY.MM.DD` (the date of the release, never a semantic version) starts the Package
workflow: it builds `package.zip` with the app's `content-tool` and attaches it to the release.
The app downloads the latest release.

## Source: Divinum Officium

The texts and calendar tables are taken without changes from the
[Divinum Officium](https://github.com/DivinumOfficium/divinum-officium) project (MIT License),
whose web site is the reference implementation of these rubrics. Only the files listed in
[files.yaml](files.yaml) are copied, by `tools/import_divinum_officium.py`; the commit they come
from is recorded in `divinum-officium/UPSTREAM`. Corrections to the texts belong upstream, in
Divinum Officium; this repository is refreshed from it.

```
divinum-officium/
  horas/Latin/{Tempora,Sancti,Commune,Psalterium,SanctiM}/   Latin texts (SanctiM: martyrology)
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

`tools/do-reference/hours.pl` writes the reference text of the hours (Latin, tags removed), one file per day:

```bash
perl tools/do-reference/hours.pl /path/to/divinum-officium 2026-12-08 Matutinum Laudes Prima Tertia Sexta Nona Vespera Completorium \
  > reference/hours/2026/2026-12-08.txt
```

`Rubrics1962ConformanceTest` and `Rubrics1962HoursConformanceTest` of the app
([docs/BREVIARY_1962.md](https://github.com/buliasz/liturgia-horarum-app/blob/main/docs/BREVIARY_1962.md))
compare the engine with them, with this repository checked out next to the app. Known differences would be listed in
`reference/ordo-differences.txt` and `reference/hours-differences.txt`; there are none, so these files do not exist.

## Licence

MIT (see [LICENSE](LICENSE) and [NOTICE](NOTICE)). The liturgical texts are in the public
domain; the licence covers the transcription, the structure and the tools.
