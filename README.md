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

## Licence

MIT (see [LICENSE](LICENSE) and [NOTICE](NOTICE)). The liturgical texts are in the public
domain; the licence covers the transcription, the structure and the tools.
