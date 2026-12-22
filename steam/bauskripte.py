#!/usr/bin/env python3
"""Erzeugt die SteamPipe-Bauskripte (app_build und drei Depots) in steam/ausgabe/.

Depots nach Steams Vorgabe: App-ID + 1 (Windows), + 2 (Linux), + 3 (macOS).
"""
import argparse
import pathlib
import sys

DEPOTS = [('windows', 1), ('linux', 2), ('macos', 3)]


def text(wert: str) -> str:
    return wert.replace('\\', '/').replace('"', "'")


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--app', required=True, help='Steam-App-ID')
    p.add_argument('--zweig', default='', help='Zweig, auf dem der Build aktiv wird; „default“ geht nur in Steamworks')
    p.add_argument('--beschreibung', default='')
    p.add_argument('--probe', action='store_true', help='nur prüfen, nichts hochladen')
    a = p.parse_args()
    if not a.app.isdigit() or int(a.app) == 0:
        print('Keine gültige App-ID. In GitHub die Variable STEAM_APP_ID setzen (steam/README.md).', file=sys.stderr)
        return 1
    if a.zweig == 'default':
        print('Der öffentliche Zweig „default“ wird nur in Steamworks von Hand gesetzt.', file=sys.stderr)
        return 1
    ordner = pathlib.Path(__file__).resolve().parent
    aus = ordner / 'ausgabe'
    aus.mkdir(exist_ok=True)
    vorhanden = [(n, int(a.app) + d) for n, d in DEPOTS if (ordner / 'inhalt' / n).is_dir()]
    if not vorhanden:
        print('steam/inhalt/ ist leer: erst steam/inhalt_ordnen.sh ausführen.', file=sys.stderr)
        return 1
    for name, depot in vorhanden:
        (aus / f'depot_{depot}.vdf').write_text(f'''"DepotBuild"
{{
	"DepotID" "{depot}"
	"ContentRoot" "{(ordner / 'inhalt' / name).as_posix()}"
	"FileMapping"
	{{
		"LocalPath" "*"
		"DepotPath" "."
		"Recursive" "1"
	}}
	"FileExclusion" "*.pdb"
	"FileExclusion" "*.DS_Store"
}}
''', encoding='utf-8')
    zeilen = '\n'.join(f'\t\t"{d}" "{(aus / f"depot_{d}.vdf").as_posix()}"' for _, d in vorhanden)
    (aus / 'app_build.vdf').write_text(f'''"AppBuild"
{{
	"AppID" "{a.app}"
	"Desc" "{text(a.beschreibung)}"
	"Preview" "{1 if a.probe else 0}"
	"SetLive" "{text(a.zweig)}"
	"BuildOutput" "{(aus / 'protokoll').as_posix()}"
	"Depots"
	{{
{zeilen}
	}}
}}
''', encoding='utf-8')
    print(f'{aus / "app_build.vdf"}: ' + ', '.join(f'{n} → {d}' for n, d in vorhanden))
    return 0


if __name__ == '__main__':
    sys.exit(main())
