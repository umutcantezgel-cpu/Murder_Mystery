import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/painting.dart' show Offset;
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:mordakte_core/mordakte_core.dart' show LookDef, Rng;

import '../handgriffe/bild/reihe_toene.dart' show Reihentoene;
import '../handgriffe/faehrte_spiel.dart' show FaehrteSpiel, Spur;
import '../handgriffe/hausordnung_spiel.dart' show Zimmer;
import '../handgriffe/kastanien_spiel.dart' show Kastanienart, Kastanienprobe;
import '../handgriffe/landkarte_spiel.dart' show Zeichen;
import '../handgriffe/lampen_spiel.dart';
import '../handgriffe/laufweg_spiel.dart' show Feld, Lauftuer, LaufwegSpiel;
import '../handgriffe/locken_spiel.dart';
import '../handgriffe/packen_spiel.dart' show PackSpiel, Packform;
import '../handgriffe/pantomime_spiel.dart' show pantomimenKartei;
import '../handgriffe/rohrpost_spiel.dart';
import '../handgriffe/schluesselbund_spiel.dart';
import '../handgriffe/schritte_spiel.dart';
import '../handgriffe/spiegellicht_spiel.dart' show SpiegellichtSpiel;
import '../handgriffe/tuchprobe_spiel.dart' show Tuchart, Tuchgefuehl;
import '../handgriffe/wochenplan_spiel.dart' show WochenplanSpiel;

part 'draussen.dart';
part 'logik.dart';

typedef Json = Map<String, Object?>;

/// Eine Schublade des Rätselkabinetts: Schild, ein Satz dazu und was obenauf liegt.
class Fach {
  const Fach(this.art, this.name, this.text, this.was, this.farbe);

  /// Das Wort im Feld `handgriff` oder die Art des Kapitelrätsels.
  final String art, name, text, was;
  final String? farbe;
}

/// Baut frische Aufgaben: aus einer Art, einer Saat und einer Stufe immer dieselbe, auf jedem Gerät.
///
/// Die Texte kommen aus `content/kabinett/vorrat.json` (geschrieben in `tool/kabinett/vorrat.py`). Jede
/// Denkaufgabe wird nachgerechnet, bis genau eine Lösung bleibt.
class Werkstatt {
  Werkstatt(this._j, this.sprache);

  static Future<Werkstatt> laden(String sprache, [AssetBundle? bundle]) async =>
      Werkstatt(jsonDecode(await (bundle ?? rootBundle).loadString('content/kabinett/vorrat.json')) as Json, sprache);

  final Json _j;
  final String sprache;

  /// Die leichteste Stufe ist eins, die schwerste fünf.
  static const stufen = 5;

  /// Diese Arten gehen immer wieder neu.
  late final List<String> frische = (_j['aufgaben']! as Map).keys.cast<String>().toList();

  late final List<Fach> faecher = [
    for (final e in (_j['faecher']! as Map).cast<String, Json>().entries) Fach(e.key, _t(e.value['name']), _t(e.value['text']), e.value['was']! as String, e.value['farbe'] as String?),
  ];

  Fach fach(String art) => faecher.firstWhere((f) => f.art == art);

  /// Die Stammgäste des Kabinetts. Sie kommen in keiner Akte vor.
  late final Map<String, ({String name, String text, LookDef look})> leute = {
    for (final p in (_j['leute']! as List).cast<Json>()) p['id']! as String: (name: _t(p['name']), text: _t(p['text']), look: LookDef.fromJson(p['look']! as Map<String, dynamic>)),
  };

  // --- Texte ---

  String _t(Object? paar) => (paar! as List)[sprache == 'de' ? 0 : 1] as String;
  String _zahl(int n) => _t((_j['zahlen']! as List)[n]);
  String _stelle(int i) => _t((_j['stellen']! as List)[i]);
  String _an(int i) => _t((_j['an']! as List)[i]);

  String _satz(Object? paar, Map<String, String> luecken) {
    final t = _t(paar).replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) => luecken[m[1]]!);
    return t[0].toUpperCase() + t.substring(1);
  }

  Json _texte(String art) => (_j['aufgaben']! as Map)[art] as Json;

  /// Die Szene für [HandgriffSzene].
  Json baue(String art, int saat, int stufe) {
    final r = Rng(Rng.hashString('$art.$stufe.$saat')), v = _texte(art), s = stufe.clamp(1, stufen) - 1;
    final kopf = <String, Object?>{
      'handgriff': const {'zuordnen': 'faeden', 'gitter': 'faeden', 'auswahl': 'stempel', 'schloss': 'zahlenschloss'}[art] ?? art,
      'id': 'kabinett.$art.$stufe.$saat',
      'titel': _t(r.pick(v['titel']! as List)),
      if (v['auftrag'] != null) 'auftrag': _t(v['auftrag']),
      if (v['ende'] != null) 'ende': _t(r.pick(v['ende']! as List)),
      'hilfen': [for (final h in v['hilfen']! as List) _t(h)],
    };
    return {
      ...kopf,
      ...switch (art) {
        'lampen' => _lampen(r, s),
        'rohrpost' => _rohrpost(r, s, v),
        'tresor' => _tresor(r, s, v),
        'dietrich' => _dietrich(r, s),
        'tasten' => _tasten(r, s, v),
        'waage' => _waage(r, s, v),
        'bilderreihe' => _bilderreihe(r, s, v),
        'hoerfolge' => _hoerfolge(r, s, v),
        'faust' => _faust(r, s, v),
        'kasse' => _kasse(r, s, v),
        'kette' => _kette(r, s, v),
        'blitz' => _blitz(r, s, v),
        'knuell' => _knuell(r, s, v),
        'pantomime' => _pantomime(r, s, v),
        'streifen' => _streifen(r, s, v),
        'klavier' => _klavier(r, s),
        'schloss' => _schloss(r, s, v),
        'scheibe' => _scheibe(r, s, v),
        'reihe' => _reihe(r, s, v),
        'gitter' => _gitter(r, s, v),
        'zuordnen' => _zuordnen(r, s, v),
        'auswahl' => _auswahl(r, s, v),
        'tischordnung' => _tischordnung(r, s, v),
        'klopfen' => _klopfen(r, s, v),
        'sterne' => _sterne(r, s, v),
        'schritte' => _schritte(r, s, v),
        'abdruck' => _abdruck(r, s, v),
        'brief' => _brief(r, s, v),
        'schraffur' => _schraffur(r, s, v),
        'doppellupe' => _doppellupe(r, s, v),
        'augen' => _augen(r, s, v),
        'steckdosen' => _steckdosen(r, s, v),
        'krapfen' => _krapfen(r, s, v),
        'faehrte' => _faehrte(r, s, v),
        'stoppuhr' => _stoppuhr(r, s, v),
        'landkarte' => _landkarte(r, s, v),
        'scherenschnitt' => _scherenschnitt(r, s, v),
        'kerbzettel' => _kerbzettel(r, s, v),
        'haelften' => _haelften(r, s, v),
        'kurbelrechner' => _kurbelrechner(r, s, v),
        'buecherwand' => _buecherwand(r, s, v),
        'stofflupe' => _stofflupe(r, s, v),
        'packen' => _packen(r, s, v),
        'laermstreifen' => _laermstreifen(r, s, v),
        'kantenprobe' => _kantenprobe(r, s, v),
        'kastanien' => _kastanien(r, s, v),
        'tuchprobe' => _tuchprobe(r, s, v),
        'kleiderstange' => _kleiderstange(r, s, v),
        'handyfoto' => _handyfoto(r, s, v),
        'hausordnung' => _hausordnung(r, s, v),
        'laufweg' => _laufweg(r, s, v),
        'schreibprobe' => _schreibprobe(r, s, v),
        'wochenplan' => _wochenplan(r, s, v),
        'zwilling' => _zwilling(r, s, v),
        'kurve' => _kurve(r, s, v),
        'nachtragen' => _nachtragen(r, s, v),
        'querschnitt' => _querschnitt(r, s, v),
        'zeichensprache' => _zeichensprache(r, s, v),
        'hausstrom' => _hausstrom(r, s, v),
        'schluesselbund' => _schluesselbund(r, s, v),
        'kopfhoerer' => _kopfhoerer(r, s, v),
        'radiobau' => _radiobau(r, s, v),
        'tastenplan' => _tastenplan(r, s, v),
        'entlasten' => _entlasten(r, s, v),
        'fleckenprobe' => _fleckenprobe(r, s, v),
        'papagei' => _papagei(r, s, v),
        'anschrauben' => _anschrauben(r, s, v),
        'tischrunde' => _tischrunde(r, s, v),
        'regiebuch' => _regiebuch(r, s, v),
        'treppenhaus' => _treppenhaus(r, s, v),
        'ausprobieren' => _ausprobieren(r, s, v),
        'zuzweit' => _zuzweit(r, s, v),
        'doppelsinn' => _doppelsinn(r, s, v),
        'stricken' => _stricken(r, s, v),
        'kerzen' => _kerzen(r, s, v),
        'zustellen' => _zustellen(r, s, v),
        'nachstellen' => _nachstellen(r, s, v),
        'dirigieren' => _dirigieren(r, s, v),
        'herauslocken' => _herauslocken(r, s, v),
        'sprechstunde' => _sprechstunde(r, s, v),
        'schlupfloch' => _schlupfloch(r, s, v),
        'zauberwand' => _zauberwand(r, s, v),
        'gegenton' => _gegenton(r, s, v),
        'tanz' => _tanz(r, s, v),
        'statuen' => _statuen(r, s, v),
        'zuruf' => _zuruf(r, s, v),
        'schwimmprobe' => _schwimmprobe(r, s, v),
        'spiegellicht' => _spiegellicht(r, s, v),
        'planrolle' => _planrolle(r, s, v),
        'klappbuch' => _klappbuch(r, s, v),
        'verteilen' => _verteilen(r, s, v),
        'mitschrift' => _mitschrift(r, s, v),
        'drahtschatten' => _drahtschatten(r, s, v),
        'blindekuh' => _blindekuh(r, s, v),
        'locken' => _locken(r, s, v),
        'blinken' => _blinken(r, s, v),
        'magnet' => _magnet(r, s, v),
        'gebote' => _gebote(r, s, v),
        'stille' => _stille(r, s, v),
        _ => _nahaufnahme(r, s, v),
      },
    };
  }

  // --- Mit den Händen ---

  Json _tresor(Rng r, int s, Json v) {
    final marken = const [40, 50, 60, 80, 100][s], folge = <int>[];
    while (folge.length < const [2, 3, 3, 4, 5][s]) {
      final z = r.nextInt(marken);
      if (folge.every((f) => (f - z).abs() > marken ~/ 9)) folge.add(z);
    }
    final dinge = [...v['inhalt']! as List]..shuffleMit(r);
    return {
      'folge': folge,
      'marken': marken,
      'farbe': r.pick(const ['5a6b78', '4c5a4a', '6b4a3e', '3f4558', '70685a']),
      'innenfarbe': r.pick(const ['6b2430', '2f4a5c', '3d5a3c', '5a3d66']),
      'inhalt': [
        for (final (i, d) in dinge.take(2 + r.nextInt(2)).indexed) {'was': d, 'x': 28 + i * 23 + r.nextInt(6), 'y': 46 + r.nextInt(22), 'gross': 1.15, 'dreh': r.nextInt(50) - 25},
      ],
    };
  }

  Json _dietrich(Rng r, int s) => {
    'stifte': 3 + s,
    'schwer': const ['leicht', 'leicht', 'mittel', 'mittel', 'schwer'][s],
    'schloss': r.pick(const ['messing', 'eisen', 'silber']),
    'grund': r.pick(const ['dielen', 'metall', 'parkett', 'leinen']),
  };

  /// Drei Uhren. Erst nur Viertelstunden, später fünf Minuten genau, und sie liegen immer schiefer in der Hand.
  Json _tasten(Rng r, int s, Json v) {
    final raster = s < 2 ? 15 : 5, zeiten = <int>[], vor = [...v['vor']! as List]..shuffleMit(r), gut = [...v['gut']! as List]..shuffleMit(r);
    while (zeiten.length < 3) {
      final m = r.nextInt(720 ~/ raster) * raster, winkel = ((m / 2 - m % 60 * 6) % 360 + 360) % 360;
      // Liegen die Zeiger übereinander, fühlt man nur einen.
      if (winkel > 20 && winkel < 340 && !zeiten.contains(m)) zeiten.add(m);
    }
    return {
      'raster': raster,
      'merken': const [12, 10, 9, 7, 5][s],
      'uhren': [
        for (final (i, m) in zeiten.indexed)
          {
            'um': '${m ~/ 60 == 0 ? 12 : m ~/ 60}:${'${m % 60}'.padLeft(2, '0')}',
            'dreh': i == 0 && s < 3 ? 0 : (r.nextInt(2) == 0 ? -1 : 1) * (20 + r.nextInt(const [30, 60, 100, 140, 160][s])),
            if (i > 0) 'vor': _t(vor[i]),
            'text': _t(gut[i]),
          },
      ],
    };
  }

  /// Vier bis acht Blätter mit demselben Eimer. Mit jeder Stufe steigt das Wasser von Blatt zu Blatt weniger.
  Json _bilderreihe(Rng r, int s, Json v) {
    final n = const [4, 5, 6, 7, 8][s], von = const [0.0, 0.0, 0.05, 0.1, 0.2][s], bis = const [1.2, 1.2, 1.0, 1.0, 0.9][s], schritt = (bis - von) / (n - 1);
    final motive = ['zollstock', 'faecher', 'telefon', 'fliege', 'buch', 'wischer']..shuffleMit(r), wer = leute.keys.toList()..shuffleMit(r);
    return {
      'bild': 'blaetter',
      'anfang': _t(r.pick(v['anfang']! as List)),
      'bilder': [
        for (var i = 0; i < n; i++)
          {
            'id': motive[i % motive.length],
            'wer': wer[i % wer.length],
            'wasser': ((von + i * schritt + (i == 0 || i == n - 1 ? 0 : (r.nextDouble() - 0.5) * schritt * 0.4)) * 100).round() / 100,
            'text': _satz(r.pick(v[motive[i % motive.length]]! as List), {'A': leute[wer[i % wer.length]]!.name}),
          },
      ],
    };
  }

  /// Vier bis acht Geräusche in einer Reihenfolge, die man sich merken muss.
  Json _hoerfolge(Rng r, int s, Json v) {
    final motive = [
      for (final e in v.entries)
        if (Reihentoene.motive.contains(e.key)) e.key,
    ]..shuffleMit(r);
    return {
      'bild': r.pick(const ['dunkel', 'spur', 'tischtuch', 'notiz']),
      'vorspiel': true,
      'anfang': _t(r.pick(v['anfang']! as List)),
      'bilder': [
        for (final m in motive.take(s + 4)) {'id': m, 'text': _t(r.pick(v[m]! as List))},
      ],
    };
  }

  /// Zwei bis vier Dinge raten. Je höher die Stufe, desto mehr Karten liegen aus, und desto ähnlicher sind sie sich.
  Json _pantomime(Rng r, int s, Json v) {
    final namen = v['dinge']! as Map, wer = leute.keys.elementAt(r.nextInt(leute.length)), ein = {'A': leute[wer]!.name}, alle = [...namen.keys.cast<String>()]..shuffleMit(r);
    final runden = alle.take(const [2, 2, 3, 3, 4][s]).toList(), karten = {...runden};
    int gleich(String x) => [for (final g in runden) pantomimenKartei[g]!.where(pantomimenKartei[x]!.contains).length].fold(0, (a, b) => a > b ? a : b);
    final uebrig = alle.skip(runden.length).toList(), nah = [for (final x in uebrig) if (gleich(x) > 0) x], fern = [for (final x in uebrig) if (gleich(x) == 0) x];
    final n = const [5, 6, 8, 9, 10][s], aehnlich = const [1, 2, 4, 6, 9][s];
    karten
      ..addAll(nah.take(aehnlich.clamp(0, n - runden.length)))
      ..addAll([...fern, ...nah].where((x) => !karten.contains(x)).take(n - karten.length));
    return {
      'wer': wer,
      'anfang': _satz(r.pick(v['anfang']! as List), ein),
      'falsch': [for (final f in v['falsch']! as List) _satz(f, ein)],
      'runden': [
        for (final (i, x) in runden.indexed) {'id': x, 'gut': _satz((v['gut']! as List)[(i + s) % (v['gut']! as List).length], ein)},
      ],
      'karten': [
        for (final x in [...karten]..shuffleMit(r)) {'id': x, 'name': _t(namen[x])},
      ],
    };
  }

  /// Drei bis sechs Bänder, und eins davon war es. Mit der Stufe wird länger und wilder gezogen.
  Json _faust(Rng r, int s, Json v) {
    final wer = r.pick([...leute.keys]), ein = {'A': leute[wer]!.name}, formen = v['formen']! as Map, wahl = ([...formen.keys.cast<String>()]..shuffleMit(r)).take(const [3, 4, 5, 6, 6][s]).toList(), gesucht = r.pick(wahl);
    const farben = {
      'kordel': ['e8dfc8', 'c9cfd6', '9fb7a5'],
      'gurt': ['3e5c77', '4a4f57', '6b5a3a'],
      'seil': ['c4a46c', 'd8c9a4'],
      'schal': ['3f7d6b', '8a6bb0', 'c98a2e'],
      'gummi': ['d9a441', '6fa8b8'],
      'samt': ['6a4c93', '2f5f8a', '3f7a4f'],
      'boa': ['c86fa0', '58a5a0', 'e0b84a'],
    };
    final falsch = v['falsch']! as List;
    return {
      'wer': wer,
      'ende': _satz(r.pick(v['ende']! as List), ein),
      'hilfen': [for (final h in v['hilfen']! as List) _satz(h, ein)],
      'loesung': gesucht,
      'sekunden': const [5, 6, 8, 9, 11][s],
      'staerke': const [0.5, 0.65, 0.8, 0.95, 1.1][s],
      'samen': r.nextInt(1000),
      'miene': 'froh',
      'anfang': _satz(r.pick(v['anfang']! as List), ein),
      'danach': _satz(v['danach'], {...ein, 'S': _t((formen[gesucht]! as List)[2])}),
      'kampf': _satz(r.pick(v['kampf']! as List), ein),
      'dinge': [
        for (final (i, f) in wahl.indexed)
          {
            'id': f,
            'form': f,
            if (farben[f] case final x?) 'farbe': r.pick(x),
            'name': _t((formen[f]! as List)[0]),
            'text': _satz((formen[f]! as List)[1], ein),
            'falsch': _satz(falsch[(i + s) % falsch.length], ein),
            'miene': r.pick(const ['froh', 'staunt', 'schief']),
          },
      ],
    };
  }

  /// Zwei bis vier Häufchen. Mit der Stufe werden es mehr Münzen, und ab der dritten geht jemand mit einer davon.
  Json _kasse(Rng r, int s, Json v) {
    final n = const [2, 3, 3, 4, 4][s], viel = const [3, 4, 5, 6, 7][s], namen = [...v['namen']! as List]..shuffleMit(r), worin = [...(v['worin']! as List).cast<String>()]..shuffleMit(r);
    final sohle = s >= 2, fremd = v['fremd']! as Map, fehlt = r.nextInt(n), gut = v['gut']! as List;
    // Wo es nicht stimmt: Eins ist immer zu wenig, auf den oberen Stufen ist anderswo eins zu viel.
    final mehr = s >= 1 && r.nextInt(2) == 0 ? (fehlt + 1 + r.nextInt(n - 1)) % n : -1;
    Json haufen(int i) {
      final soll = [for (var k = 0; k < 8; k++) r.nextInt(3) == 0 ? 0 : 1 + r.nextInt(viel)];
      final k = r.nextInt(8);
      if (soll[k] == 0) soll[k] = 2;
      final ist = [...soll], was = r.nextInt(3) == 0 ? r.pick(fremd.keys.cast<String>().toList()) : null;
      if (i == fehlt) ist[k]--;
      if (i == mehr) ist[k]++;
      return {
        'id': 'h$i',
        'name': _t(namen[i]),
        'worin': worin[i],
        'soll': soll,
        if (i == fehlt || i == mehr) 'ist': ist,
        if (was != null) ...{
          'fremd': [was],
          'fund': _t(r.pick(fremd[was]! as List)),
        },
        'gut': _t(i == fehlt ? r.pick(v['weniger']! as List) : i == mehr ? r.pick(v['mehr']! as List) : gut[(i + s) % gut.length]),
      };
    }

    final wer = ([...leute.keys]..shuffleMit(r)).take(const [0, 0, 3, 4, 4][s]).toList(), arten = [...(v['laute']! as Map).keys.cast<String>()]..shuffleMit(r);
    final hat = wer.isEmpty ? -1 : r.nextInt(wer.length);
    Json gaenger(int i) {
      final ein = {'A': leute[wer[i]]!.name};
      if (i == hat) {
        return {'wer': wer[i], 'gang': r.pick(const ['leder', 'schlappen', 'absatz']), 'klang': 'muenze', 'wo': r.pick(const ['links', 'rechts']), 'sohle': r.pick(const ['leder', 'pantoffel']), 'hat': true, 'wort': _t(v['klick']), 'text': _satz(r.pick(v['schuh']! as List), ein)};
      }
      final art = arten[i], texte = (v['laute']! as Map)[art]! as List;
      return {
        'wer': wer[i],
        ...switch (art) {
          'schluessel' => {'gang': 'leder', 'klang': 'eigen_schluessel', 'wo': 'guertel', 'sohle': 'leder', 'klebt': 'faden'},
          'geschirr' => {'gang': 'gummi', 'klang': 'regung_geschirr', 'wo': 'hand', 'sohle': 'stiefel', 'klebt': 'blatt'},
          'glas' => {'gang': 'gummi', 'klang': 'regung_glas', 'wo': 'hand', 'sohle': 'pantoffel', 'klebt': 'bluete'},
          _ => {'gang': 'holz', 'wo': 'beide', 'sohle': 'holz', 'klebt': 'feder'},
        },
        'wort': _t(texte[0]),
        'text': _t(texte[1]),
      };
    }

    return {
      'haufen': [for (var i = 0; i < n; i++) haufen(i)],
      'falsch': [for (final f in v['falsch']! as List) _t(f)],
      if (sohle) ...{
        'gang': _satz(r.pick(v['gang']! as List), {'A': leute[wer.first]!.name}),
        'gaenger': [for (var i = 0; i < wer.length; i++) gaenger(i)],
      },
    };
  }

  /// Drei bis acht Streifen, auf den oberen Stufen verkohlt oder in Spiegelschrift.
  Json _streifen(Rng r, int s, Json v) {
    final texte = [for (final t in (v['texte']! as List).cast<List>()) if (t.length == s + 3 || t.length == s + 4) t], zeilen = r.pick(texte);
    final wie = s < 2 ? 0 : r.nextInt(s == 4 ? 2 : 3) + (s == 4 ? 1 : 0);
    return {
      'zeilen': [for (final z in zeilen) _t(z)],
      'bild': switch (wie) { 1 => r.pick(['kopie', 'loesch']), 2 => 'asche', _ => r.pick(['hand', 'maschine', 'zettel']) },
      if (wie == 1) ...{'spiegel': true, 'auftrag': _t(v['umdrehen'])},
      if (wie == 2) ...{'heikel': true, 'auftrag': _t(v['langsam'])},
    };
  }

  /// Drei bis sechs Rollen, und jemand aus dem Kabinett fährt mit. Der Schwindel wird mit jeder Stufe kleiner.
  Json _waage(Rng r, int s, Json v) {
    final wer = leute.keys.elementAt(r.nextInt(leute.length)), name = {'A': leute[wer]!.name}, mit = 42 + r.nextInt(24), n = const [3, 4, 5, 5, 6][s];
    final farben = ['3f5f8a', '5a7a52', 'a8483e', 'b8843a', '6e4a6e', '3e7a78']..shuffleMit(r), buch = <int>{}, luegt = r.nextInt(n);
    while (buch.length < n) {
      buch.add(8 + r.nextInt(28));
    }
    final zuviel = const [27, 18, 11, 6, 3][s] + r.nextInt(3);
    return {
      'mit': wer,
      'mit_wiegt': mit,
      'allein': _satz(r.pick(v['allein']! as List), name),
      'ruf': _satz(r.pick(v['ruf']! as List), name),
      'rollen': [
        for (final (i, b) in buch.indexed) {'buch': b, 'wiegt': i == luegt ? b + zuviel : b, 'farbe': farben[i]},
      ],
    };
  }

  /// Ein Motiv, seine Antwort, das Motiv noch einmal und ein Schluss auf dem Grundton.
  Json _klavier(Rng r, int s) {
    const dur = [0, 2, 4, 5, 7, 9, 11], moll = [0, 2, 3, 5, 7, 8, 10];
    final grund = 60 + r.pick<int>(const [0, 2, 5, 7, 9]), leiter = r.nextInt(3) == 0 ? moll : dur, laenge = const [5, 7, 8, 10, 12][s];
    String ton(int stufe) {
      final o = (stufe / 7).floor(), m = grund + leiter[stufe - o * 7] + 12 * o;
      return '${const ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'][m % 12]}${m ~/ 12 - 1}';
    }

    final motiv = [r.pick(const [0, 2, 4])];
    while (motiv.length < 3) {
      final n = motiv.last + r.pick<int>(const [-2, -1, 1, 1, 2, 3]);
      if (n >= -2 && n <= 8 && n != motiv.last) motiv.add(n);
    }
    final hoch = r.pick(const [-1, 1, 2]);
    final folge = [...motiv, for (final m in motiv) m + hoch, ...motiv.reversed, for (final m in motiv) (m - hoch)].take(laenge - 1).toList();
    // Der vorletzte Ton führt zum letzten.
    folge[folge.length - 1] = folge[folge.length - 2] == 1 ? -1 : 1;
    return {
      'melodie': [for (final (i, t) in folge.indexed) '${ton(t)}${(i + 1) % 4 == 0 ? ':2' : ''}', '${ton(0)}:2'],
      'tempo': 92 + s * 6 + r.nextInt(10),
      'schwer': const ['leicht', 'leicht', 'mittel', 'mittel', 'schwer'][s],
      if (r.nextInt(4) == 0) 'instrument': 'spieluhr',
    };
  }

  Json _scheibe(Rng r, int s, Json v) {
    // Lange Sätze verraten mehr Buchstaben, sind aber mehr zu lesen; die kurzen sind die kniffligen.
    final alle = v['klartext']! as List, n = alle.length ~/ 5, satz = alle[(4 - s) * n + r.nextInt(n)];
    return {
      'text': [_t(r.pick(v['text']! as List))],
      'klartext': _t(satz),
      'schluessel': 3 + r.nextInt(20),
      'grund': r.pick(const ['schreibtisch', 'leinen', 'dielen', 'kork']),
    };
  }

  Json _brief(Rng r, int s, Json v) => {
    'text': _t(r.pick(v['text']! as List)),
    'teile': const [6, 8, 9, 12, 15][s],
    'rand': r.nextInt(4) == 0 ? 'geschnitten' : 'gerissen',
    if (s == 0) 'drehen': false,
    if (s > 1) 'fremd': s * 2 - 3,
    'format': r.pick(const ['hoch', 'quadrat', 'quer']),
    'schrift': r.pick(const ['hand', 'hand', 'hand', 'maschine']),
    'tinte': r.pick(const ['2a3350', '2a3b2e', '4a2430', '2b2622']),
  };

  /// Die Stufe ändert hier nichts: Reiben ist immer gleich leicht.
  Json _schraffur(Rng r, int s, Json v) {
    final z = r.pick(v['zettel']! as List) as Json, fund = z['fund']! as List;
    return {
      'text': _t(z['text']),
      'gruss': z['gruss'],
      'format': r.pick(const ['hoch', 'quadrat', 'quer']),
      'stellen': [
        {'id': 'fund', 'worte': _t(z['wort']), 'name': _t(fund[0]), 'text': _t(fund[1])},
      ],
    };
  }

  /// Zwei Zettel, auf beiden dieselben oder verschiedene Fehler. Gesucht werden nur Buchstaben, die auf beiden stehen.
  Json _doppellupe(Rng r, int s, Json v) {
    final zettel = [...(v['zettel']! as List)]..shuffleMit(r), l = _t(zettel[0]), n = _t(zettel[1]);
    final klein = [for (final z in 'abdeghiklmnorstu'.split('')) if (l.contains(z) && n.contains(z)) z]..shuffleMit(r);
    final zahl = const [2, 2, 3, 4, 5][s], anders = const [0, 1, 1, 2, 2][s], links = <String>[], rechts = <String>[], paare = <Json>[];
    final gut = [...(v['gleich']! as List)]..shuffleMit(r), schlecht = [...(v['anders']! as List)]..shuffleMit(r);
    for (final (i, z) in klein.take(zahl).indexed) {
      final arten = ['hoch', 'haengt', 'schief']..shuffleMit(r), gleich = i >= anders;
      links.add('$z:${arten[0]}');
      // Auf den schweren Stufen hat auch der andere einen Fehler, nur einen eigenen.
      if (gleich || s > 2) rechts.add('$z:${arten[gleich ? 0 : 1]}');
      paare.add({'zeichen': z, 'gleich': gleich, 'gut': _t(gleich ? gut[i % gut.length] : schlecht[i % schlecht.length])});
    }
    return {
      'blaetter': [
        {'name': '', 'papier': 'bogen', 'text': l, 'fehler': links.join(',')},
        {'name': '', 'papier': 'karte', 'text': n, 'fehler': rechts.join(',')},
      ],
      'paare': paare..shuffleMit(r),
      'holz': r.pick(const ['5A3D28', '3E4A3A', '5B3030', '3A4458']),
    };
  }


  /// Lauter Dinge auf einem Tablett. Ein paar sind verschwunden, auf den schweren Stufen kommen auch welche dazu.
  Json _augen(Rng r, int s, Json v) {
    final was = [...(v['dinge']! as List).cast<String>()]..shuffleMit(r), felder = [for (var i = 0; i < const [9, 12, 12, 16, 20][s]; i++) i]..shuffleMit(r);
    final fort = const [1, 2, 2, 3, 3][s], neu = const [0, 0, 1, 1, 2][s], alle = const [7, 10, 11, 14, 18][s];
    final weg = [...(v['fort']! as List)]..shuffleMit(r), dazu = [...(v['neu']! as List)]..shuffleMit(r);
    return {
      'ort': 'tablett',
      'felder': felder.length,
      'dinge': [
        for (var i = 0; i < alle; i++)
          {
            'id': was[i],
            'was': was[i],
            'platz': felder[i],
            'dreh': r.nextInt(50) - 25,
            if (i < fort) ...{'wann': 'damals', 'text': _t(weg[i % weg.length])} else if (i < fort + neu) ...{'wann': 'jetzt', 'text': _t(dazu[i % dazu.length])},
          },
      ]..shuffleMit(r),
    };
  }

  /// Eine Leiste, an der schon etwas hängt. Genau zwei von den anderen sind zusammen zu viel, je schwerer, desto knapper.
  Json _steckdosen(Rng r, int s, Json v) {
    final je = const [100, 50, 50, 10, 10][s], grenze = r.pick(const [2300, 3000, 3500]), fest = (grenze * (0.36 + 0.14 * r.nextDouble()) / je).round() * je, frei = grenze - fest;
    // Zwei, die zusammen gerade nicht mehr gehen, und zwei, die mit jedem von ihnen noch gehen.
    final drueber = je * (1 + r.nextInt(const [4, 4, 3, 6, 3][s])), a = (frei * (0.5 + 0.2 * r.nextDouble()) / je).round() * je, b = frei + drueber - a, klein = math.min(a, b) - drueber;
    int neben() => math.max(je, klein - je * r.nextInt(const [6, 6, 4, 8, 4][s]));
    final watt = [a, b, neben(), neben()]..shuffleMit(r), was = ['teekocher', 'kaffee', 'handy', 'verstaerker', 'kette']..shuffleMit(r), texte = v['geraete']! as Json;
    return {
      'grenze': grenze,
      if (s > 1) 'summe': false,
      for (final w in const ['anfang', 'hell', 'zuviel', 'wieder', 'knall']) w: _t(r.pick(v[w]! as List)),
      'geraete': [
        {'id': was[0], 'watt': fest, 'fest': true},
        for (final (i, w) in watt.indexed) {'id': was[i + 1], 'watt': w, 'text': _t(texte[was[i + 1]])},
      ],
    };
  }

  /// Hinweise, bis nur einer übrig ist. Keiner davon ist überflüssig, und keiner nennt ihn allein.
  Json _krapfen(Rng r, int s, Json v) {
    final sorten = v['sorten']! as Json, texte = v['hinweise']! as Json, n = const [4, 5, 5, 6, 7][s];
    final reihe = ([...sorten.keys]..shuffleMit(r)).take(n).toList(), senf = r.nextInt(n), wer = r.pick(leute.keys.toList());
    bool rand(int i) => i == 0 || i == n - 1;
    final alle = <(String, String, bool Function(int))>[
      ('rand', '', rand),
      ('nichtrand', '', (i) => !rand(i)),
      for (final (x, id) in reihe.indexed) ...[
        ('neben', id, (i) => (i - x).abs() == 1),
        ('nichtneben', id, (i) => i != x && (i - x).abs() != 1),
        ('nicht', id, (i) => i != x),
        ('links', id, (i) => i < x),
        ('rechts', id, (i) => i > x),
      ],
    ].where((h) => h.$3(senf)).toList();
    late List<(String, String, bool Function(int))> wahl;
    bool genau(Iterable<(String, String, bool Function(int))> h) => [for (var i = 0; i < n; i++) if (h.every((x) => x.$3(i))) i].length == 1;
    // Nicht jeder Platz lässt sich in genau drei Hinweisen beschreiben. Dann reichen auch zwei.
    var versuche = 0;
    do {
      versuche++;
      alle.shuffleMit(r);
      wahl = [];
      final arten = <String>{};
      for (final h in alle) {
        // Jede Art höchstens einmal, sonst wird es eine Aufzählung.
        if (genau(wahl)) break;
        if (arten.add(h.$1)) wahl.add(h);
      }
      for (var i = wahl.length - 1; i >= 0; i--) {
        final ohne = [...wahl]..removeAt(i);
        if (genau(ohne)) wahl = ohne;
      }
    } while (!genau(wahl) || wahl.length < 2 || versuche < 60 && wahl.length != const [2, 2, 3, 3, 3][s]);
    final a = {'A': leute[wer]!.name};
    return {
      'wer': wer,
      'krapfen': [
        for (final (i, id) in reihe.indexed) {'id': id, if (i != senf) 'text': _t(r.pick((sorten[id]! as Json)['text']! as List))},
      ],
      'senf': reihe[senf],
      'anfang': [_satz(r.pick(v['start']! as List), a), for (final (art, id, _) in wahl) _satz(texte[art], {'X': id.isEmpty ? '' : _t((sorten[id]! as Json)['name'])})].join(' '),
      for (final w in const ['pech', 'neu', 'uebrig']) w: _satz(r.pick(v[w]! as List), a),
    };
  }

  /// Mehrere Spuren kreuz und quer über den Hof. Nur bei einer fehlt links hinten ein Stollen, und gefragt ist, bei welcher Tür sie aufhört.
  Json _faehrte(Rng r, int s, Json v) {
    const vor = {'torhaus': (17.5, 15.8), 'tor': (50.5, 16.0), 'turm': (71.4, 18.2), 'keller': (17.6, 42.2)};
    const brunnen = Offset(37.5, 28.5);
    final leuteIds = [...leute.keys]..shuffleMit(r), n = const [2, 3, 3, 4, 4][s], a = {'A': leute[leuteIds.first]!.name};
    String punkt(double x, double y) => '${x.toStringAsFixed(1)},${y.toStringAsFixed(1)}';
    // Ein Weg von Tür zu Tür, der nicht durch den Brunnen führt und lang genug ist.
    Json spur(int i, {required bool gesucht}) {
      final art = gesucht || r.nextInt(3) > 0 ? 'stiefel' : 'schuh';
      for (var versuch = 0; ; versuch++) {
        final tueren = [...vor.keys]..shuffleMit(r), umwege = 1 + r.nextInt(s < 2 ? 2 : 3);
        final mitte = [for (var k = 0; k < umwege; k++) (10 + r.nextDouble() * 60, 19 + r.nextDouble() * 21)];
        final steht = s > 0 && r.nextInt(3) == 0 ? r.nextInt(umwege) : -1, von = vor[tueren[0]]!, nach = vor[tueren[1]]!;
        final d = <String, Object?>{
          'id': 'spur$i',
          'art': art,
          'gross': (0.88 + r.nextInt(4) * 0.08).toDouble(),
          'punkte': [punkt(von.$1, von.$2), for (final (k, p) in mitte.indexed) punkt(p.$1, p.$2) + (k == steht ? '*${4 + r.nextInt(4)}' : ''), punkt(nach.$1, nach.$2)].join(';'),
          if (s > 2) 'verweht': r.pick(const ['0.3,0.42', '0.45,0.58', '0.55,0.68']),
        };
        final x = Spur(d);
        final gut = x.drucke.length >= 12 && x.drucke.length <= 34 && x.drucke.every((b) => FaehrteSpiel.hof.contains(b.ort) && (b.ort - brunnen).distance > 4.8);
        if (!gut && versuch < 400) continue;
        return {...d, if (gesucht) ...{'luecke': 1, 'wer': leuteIds.first, 'nach': tueren[1]} else 'muss': 0};
      }
    }

    final gesucht = spur(0, gesucht: true), wo = gesucht.remove('nach')! as String;
    final alle = [gesucht, for (var i = 1; i < n; i++) spur(i, gesucht: false)]..shuffleMit(r);
    if (s > 1) alle.insert(r.nextInt(alle.length + 1), {...spur(9, gesucht: false), 'art': 'pfote', 'gross': 1.0});
    return {
      'boden': r.pick(const ['schnee', 'schnee', 'reif']),
      'start': r.pick(vor.keys.toList()),
      'spuren': alle,
      'frei': 1,
      'wo': wo,
      'anfang': _satz(r.pick(v['start']! as List), a),
      'frage': _satz(v['frage'], a),
      'da': _satz(r.pick(v['da']! as List), a),
    };
  }

  /// Jede Uhr geht verschieden spät. Gefragt ist nicht, wie spät eine ist, sondern was um so und so viel nach einer anderen schlägt.
  Json _stoppuhr(Rng r, int s, Json v) {
    final namen = v['werke']! as Json, arten = [...namen.keys]..shuffleMit(r), n = const [3, 4, 4, 5, 6][s];
    final zeiten = [1, 2, 3, 4, 5, 6, 7, 8]..shuffleMit(r), werke = [for (var i = 0; i < n; i++) (arten[i], zeiten[i])]..sort((a, b) => a.$2 - b.$2);
    // Von einer zur anderen, möglichst nicht zur nächsten.
    final von = r.nextInt(n - (s < 2 ? 1 : 2)), nach = von + 1 + (s < 2 ? 0 : 1) + (s > 3 && von < n - 3 ? r.nextInt(2) : 0);
    final wer = leute[r.pick(leute.keys.toList())]!.name, sekunden = _t((v['sekunden']! as List)[werke[nach].$2 - werke[von].$2 - 1]);
    final a = {'A': wer, 'B': _t(namen[werke[von].$1]), 'N': sekunden};
    return {
      'werke': [
        {'id': 'kirche', 'nach': 0},
        for (final (art, spaet) in werke) {'id': art, 'nach': spaet},
      ],
      'wem': werke[nach].$1,
      'von': werke[von].$1,
      'wand': 'kirche',
      'anfang': _satz(r.pick(v['start']! as List), a),
      'gleich': _satz(r.pick(v['gleich']! as List), a),
      'frage': _satz(v['frage'], a),
      'ja': _satz(r.pick(v['ja']! as List), {...a, 'N': sekunden[0].toUpperCase() + sekunden.substring(1)}),
      'nein': _t(v['nein']),
    };
  }

  /// Drei bis sechs Regale mit Schildern. Später steht alles durcheinander, und die Schilder fehlen.
  Json _buecherwand(Rng r, int s, Json v) {
    final a = {'A': leute[r.pick(leute.keys.toList())]!.name}, regale = ([...v['regale']! as List]..shuffleMit(r)).take(const [3, 4, 5, 5, 6][s]).cast<Json>().toList();
    final baende = [for (final x in regale) [for (final b in x['baende']! as List) [...b as List, x['bild']]]..shuffleMit(r)], gemischt = s >= 3;
    if (gemischt) {
      final alle = [for (final b in baende) ...b]..shuffleMit(r);
      for (var i = 0; i < baende.length; i++) {
        baende[i] = alle.sublist(i * 6, i * 6 + 6);
      }
    }
    // Zwei gesuchte stehen nie im selben Regal.
    final ziele = ([for (var i = 0; i < regale.length; i++) i]..shuffleMit(r)).take(const [1, 2, 2, 3, 3][s]).toList();
    return {
      'saat': r.nextInt(1000),
      'start': 20 + r.nextInt(60),
      'fragen': [for (final z in ziele) _t(baende[z].first[1])],
      'faecher': [
        for (final (i, x) in regale.indexed)
          {
            'name': gemischt ? '' : _t(x['name']),
            'baende': [
              for (final (j, b) in baende[i].indexed) {'titel': _t(b[0]), 'text': _t(b[2]), 'bild': b[3], if (j == 0 && ziele.contains(i)) 'gesucht': ziele.indexOf(i)},
            ],
          },
      ],
      'anfang': _satz(r.pick(v['start']! as List), a),
      if (ziele.length > 1) 'gefunden': _satz(r.pick(v['gefunden']! as List), a),
      'ganz': _satz(r.pick(v['ganz']! as List), a),
    };
  }

  /// Drei bis sechs Leute, und in jeder Tasche steckt, was zu einem davon passt. Ab Stufe drei hat jemand gar keine, und niemand sagt es mehr geradeheraus.
  /// Drei bis sechs böse halbe Sätze. Weiter oben steht schon ein falsches Ende da, und es liegen Enden herum, die zu einem ganz anderen Satz gehören.
  /// Entweder hat eine Nadel aufgeschrieben, wie warm es war, oder eine Feder, wie laut. Weiter oben kommen die Zettel durcheinander.
  Json _kurve(Rng r, int s, Json v) {
    final laerm = r.nextInt(2) == 0, n = const [3, 4, 4, 5, 6][s], gruppen = <Object?>{}, a = ([...leute.values]..shuffleMit(r)).first.name;
    final gewaehlt = [
      for (final x in ([...v[laerm ? 'laut' : 'warm']! as List]..shuffleMit(r)).cast<List>())
        if (gruppen.length < n && gruppen.add(x[0])) x,
    ];
    final still = laerm && s > 0 ? r.nextInt(n + 1) : -1;
    var um = laerm ? -9.0 + r.nextInt(8) * 0.1 : 14.6 + r.nextInt(6) * 0.1;
    final merkmale = <Json>[];
    void lege(Json m, double lang, double luft) {
      merkmale.add({...m, 'id': 'm${merkmale.length}', 'um': (um * 100).round() / 100, 'lang': (lang * 100).round() / 100});
      um += lang + luft + r.nextInt(8) * 0.1;
    }

    for (var i = 0; i <= gewaehlt.length; i++) {
      if (i == still) lege({'art': 'glatt', 'name': _t(v['stillname']), 'text': _t(r.pick(v['still']! as List)), 'gut': _t(r.pick(v['stillgut']! as List))}, 5.2, 0.5);
      if (i == gewaehlt.length) break;
      final x = gewaehlt[i], m = <String, Object?>{'name': _t(x[1]), 'text': _satz(x[2] as List, {'A': a}), 'gut': _t(x[3])};
      if (laerm) {
        lege({...m, 'art': 'laut', 'form': x[0], 'tief': x[0] == 'ruehren' ? 0.6 : 0.44}, (x[4] as num).toDouble(), 0.7);
      } else {
        final art = '${x[0]}'.startsWith('dellen') ? 'dellen' : '${x[0]}'.replaceAll('auf', '');
        lege({...m, 'art': art, 'tief': x[5], if (art == 'dellen') 'n': int.parse('${x[0]}'.substring(6))}, (x[4] as num).toDouble(), 0.8);
      }
    }
    final bis = um.ceil() + 1;
    if (s > 1) merkmale.shuffleMit(r);
    return {
      'auftrag': _t(v[laerm ? 'auftraglaut' : 'auftrag']),
      if (laerm) ...{'laerm': true, 'uhr': 19 + r.nextInt(5)},
      'von': laerm ? -10 : 14,
      'bis': bis,
      'ruhig': bis,
      'merkmale': merkmale,
      'falsch': [for (final f in ([...v['daneben']! as List]..shuffleMit(r)).take(3)) _t(f)],
      'ende': _satz(r.pick(v[laerm ? 'endelaut' : 'ende']! as List), {'A': a}),
    };
  }

  Json _nachtragen(Rng r, int s, Json v) {
    final n = const [3, 4, 4, 5, 6][s], alle = [...v['saetze']! as List]..shuffleMit(r), fremd = s > 2 ? 1 : 0, rest = [...v['uebrig']! as List]..shuffleMit(r);
    return {
      'auftrag': _t(v['auftrag']),
      'form': n > 5 ? 'karten' : 'heft',
      'strich': true,
      if (r.nextInt(2) == 0) 'raster': 'liniert',
      'saat': r.nextInt(9999),
      'saetze': [
        for (final (i, x) in alle.take(n).indexed) {'halb': _t((x as List)[0]), 'rest': _t(x[2]), 'bild': x[3], if (s == 2 || s > 2 && i.isEven) 'alt': _t(x[1])},
      ],
      'uebrig': [
        for (final x in alle.skip(n).take(fremd)) {'bild': (x as List)[3], 'text': _t(x[2])},
        for (final x in rest.take(const [0, 1, 2, 1, 1][s])) {'bild': (x as List)[1], 'text': _t(x[0])},
      ],
      'anfang': _t(r.pick(v['start']! as List)),
      'sauber': _t(r.pick(v['sauber']! as List)),
      'falsch': _t(r.pick(v['falsch']! as List)),
      'ganz': _t(r.pick(v['ganz']! as List)),
      'ende': _satz(r.pick(v['ende']! as List), {'A': ([...leute.values]..shuffleMit(r)).first.name}),
    };
  }

  /// Wer war in welchem Zimmer? Je schwerer, desto mehr Leute, und desto weniger sagen sie es geradeheraus. Manchmal ist es stockdunkel, dann muss man horchen.
  Json _querschnitt(Rng r, int s, Json v) {
    final dunkel = s > 0 && r.nextInt(3) == 0, n = const [3, 4, 5, 6, 7][s], leer = dunkel ? 0 : (s.isEven ? 1 : 0), gruppen = <Object?>{};
    final gewaehlt = [
      for (final x in [...v['raeume']! as List]..shuffleMit(r))
        if ((!dunkel || (x as List).length > 5) && gruppen.add((x as List)[1])) x,
    ].take(n + leer).toList();
    // Was unter freiem Himmel ist, liegt unten.
    bool draussen(Object? x) => const {'haengematte', 'haeuschen'}.contains((x! as List)[0]);
    final raeume = [for (final hinaus in const [false, true]) ...gewaehlt.where((x) => draussen(x) == hinaus)];
    final wer = ([...leute.entries]..shuffleMit(r)).take(n).toList(), ohne = leer == 0 ? -1 : r.nextInt(n + 1);
    var k = 0;
    return {
      'auftrag': _t(v[dunkel ? 'horch' : 'auftrag']),
      'form': dunkel ? r.pick(const ['schacht', 'verein']) : r.pick(const ['haus', 'keller', 'verein']),
      if (dunkel) 'dunkel': true,
      'saat': r.nextInt(9999),
      'plaetze': [
        for (final (i, x) in raeume.indexed)
          {
            'raum': x[0],
            'text': _t(x[2]),
            if (dunkel) ...{'klang': x[5], 'hoert': _t(x[6])},
            if (i != ohne) ...{'wer': wer[k].key, 'name': wer[k++].value.name, 'sagt': _t(x[s < 2 || s == 2 && i.isEven ? 3 : 4])},
          },
      ],
      'anfang': _t(r.pick(v[dunkel ? 'horchstart' : 'start']! as List)),
      'falsch': _t(r.pick(v['falsch']! as List)),
      'ganz': _t(r.pick(v['ganz']! as List)),
      'ende': _satz(r.pick(v['ende']! as List), {'A': wer.last.value.name}),
      if (dunkel) 'hilfen': [for (final h in v['horchhilfen']! as List) _t(h)],
    };
  }

  /// Ein Klappbuch, in dem auf jedem Streifen ein Hinweis steht. Je höher die Stufe, desto öfter steht da nur, was nicht stimmt.
  /// Zwei bis fünf Sprüche auf einer Wand, dazu Zeichen, die zu nichts gut sind. Kein Spruch braucht etwas, das ein anderer verändert, und je schwerer, desto weniger verrät das Heft.
  Json _zauberwand(Rng r, int s, Json v) {
    final alle = [...(v['sprueche']! as List).cast<Json>()]..shuffleMit(r), n = const [2, 3, 3, 4, 5][s], falsch = const [1, 1, 2, 2, 2][s];
    final da = <String, bool>{}, bilder = <String>[], zeilen = <Json>[], regeln = <Json>[];
    for (final x in alle) {
      if (zeilen.length == n) break;
      final z = (x['zeichen']! as String).split(','), bleibt = (x['bleibt']! as String).split(',').toSet();
      if (z.any((k) => da.containsKey(k) && !(da[k]! && bleibt.contains(k)))) continue;
      final neu = [for (final k in z) if (!da.containsKey(k)) k];
      bilder.addAll(neu);
      for (final k in z) {
        da[k] = bleibt.contains(k);
      }
      zeilen.add({'bilder': x['bilder'], 'text': _t(x['text']! as List), if (s > 1) 'zeigt': s < 4 ? 1 : 0});
      for (final g in (x['regeln']! as List).cast<Json>()) {
        regeln.add({
          ...g,
          if (g['zeile'] != null) 'zeile': zeilen.length,
          'texte': [for (final t in g['texte']! as List) {'text': _t(t as List)}],
        });
      }
    }
    final sonst = (v['sonst']! as Map).cast<String, List<dynamic>>(), frei = [for (final k in sonst.keys) if (!da.containsKey(k)) k]..shuffleMit(r);
    bilder
      ..addAll(frei.take(falsch))
      ..shuffleMit(r);
    final je = bilder.length > 16 ? 5 : bilder.length < 7 ? 3 : 4, wieviele = <String, int>{};
    return {
      'zeilen': zeilen,
      'regeln': regeln,
      'zeichen': [
        for (final (i, k) in bilder.indexed)
          {
            'id': (wieviele[k] = (wieviele[k] ?? 0) + 1) == 1 ? k : '$k${wieviele[k]}',
            'bild': k,
            'reihe': i ~/ je,
            if (!da.containsKey(k)) 'text': _t(sonst[k]!),
          },
      ],
      'stumm': [for (final x in [...(v['stumm']! as List)]..shuffleMit(r)) {'text': _t(x as List)}],
    };
  }

  /// Drei bis sechs Stücke. Ihre Vorschriften verteilen sich auf höchstens sechs Kapitel, und auf keiner Seite stehen mehr als drei Sätze.
  Json _schlupfloch(Rng r, int s, Json v) {
    final alle = [...(v['sachen']! as List).cast<Json>()], n = const [3, 3, 4, 5, 6][s];
    final seiten = <String, List<Json>>{}, sachen = <Json>[];
    for (var versuch = 0; versuch < 90 && sachen.length < n; versuch++) {
      final weit = math.min(6, const [4, 5, 5, 6, 6][s] + versuch ~/ 20);
      alle.shuffleMit(r);
      seiten.clear();
      sachen.clear();
      for (final x in alle) {
        if (sachen.length == n) break;
        final [vk as String, vt as List] = x['verbot']! as List;
        final [lk as String, lt as List] = x['loch']! as List;
        if ({...seiten.keys, vk, lk}.length > weit || (seiten[vk]?.length ?? 0) > 2 || (seiten[lk]?.length ?? 0) > 2) continue;
        final id = x['bild']! as String;
        (seiten[vk] ??= []).add({'text': _t(vt), 'gegen': id});
        (seiten[lk] ??= []).add({'text': _t(lt), 'fuer': id});
        sachen.add({
          'id': id,
          'bild': id,
          for (final k in const ['name', 'vorher', 'nachher', 'sagt', 'gut']) k: _t(x[k]! as List),
        });
      }
    }
    // Wo nur ein Satz steht, kommen welche dazu, die zu nichts gut sind.
    final fueller = (v['fueller']! as Map).cast<String, List<dynamic>>(), kapitel = (v['kapitel']! as Map).cast<String, List<dynamic>>();
    for (final MapEntry(key: k, value: saetze) in seiten.entries) {
      final mehr = [...fueller[k]!]..shuffleMit(r), soll = s < 2 ? 2 : 3;
      while (saetze.length < soll && mehr.isNotEmpty) {
        saetze.add({'text': _t(mehr.removeLast() as List)});
      }
      saetze.shuffleMit(r);
    }
    final leute = (v['leute']! as List).cast<Json>();
    return {
      'aussehen': {...r.pick(leute), 'hat': 'cap', 'headColor': '#26384c', 'coat': '#39506b'}..remove('name'),
      'band': _t(r.pick(v['band']! as List) as List),
      'verboten': _t(r.pick(v['verboten']! as List) as List),
      'nein': [for (final x in [...(v['nein']! as List)]..shuffleMit(r)) {'text': _t(x as List)}],
      'sachen': sachen,
      'seiten': [
        for (final (titel, saetze) in [for (final e in seiten.entries) (_t(kapitel[e.key]!), e.value)]..sort((a, b) => a.$1.compareTo(b.$1))) {'titel': titel, 'saetze': saetze},
      ],
    };
  }

  /// Auf den leichten Stufen hat jeder etwas ganz Eigenes. Weiter oben teilen sich immer mehrere dasselbe, und erst zwei Befunde zusammen passen auf eine Karte.
  Json _sprechstunde(Rng r, int s, Json v) {
    final faelle = (v['faelle']! as Map).cast<String, Map<dynamic, dynamic>>(), leute = [...(v['leute']! as List).cast<Json>()]..shuffleMit(r), gruesse = [...(v['gruss']! as List)]..shuffleMit(r);
    final n = const [3, 4, 5, 4, 6][s], orte = [...faelle.keys]..shuffleMit(r);
    Json fall(String o, String a) => (faelle[o]![a]! as Map).cast<String, Object?>();
    List<String> krank(String o) => [
      for (final a in faelle[o]!.keys.cast<String>())
        if (fall(o, a)['karte'] != null) a,
    ]..shuffleMit(r);
    // Je Patient, was ihm fehlt: Ort und Art.
    final fehlt = <List<(String, String)>>[];
    if (s < 3) {
      final alle = [for (final o in orte) for (final a in krank(o)) (o, a)]..shuffleMit(r);
      for (final f in alle.take(n)) {
        fehlt.add([f]);
      }
    } else {
      final reich = [...orte.where((o) => krank(o).length > 2)], o1 = reich[0], o2 = reich[1], a1 = krank(o1).take(n ~/ 2).toList(), a2 = krank(o2).take(2).toList();
      for (final a in a1) {
        for (final b in a2) {
          fehlt.add([(o1, a), (o2, b)]);
        }
      }
      fehlt.shuffleMit(r);
    }
    final karten = [for (var i = 0; i < n; i++) i]..shuffleMit(r);
    return {
      'patienten': [
        for (final (i, f) in fehlt.indexed)
          {
            'wer': 'p$i',
            'name': leute[i]['name'],
            'aussehen': {...leute[i]}..remove('name'),
            // Wer sich leicht verrät, tut es nur auf den ersten Stufen.
            if (s < 3) 'tut': ?fall(f.first.$1, f.first.$2)['tut'],
            'sagt': _t(gruesse[i % gruesse.length] as List),
            'befunde': [
              for (final (o, a) in [
                ...f,
                for (final o in [...orte.where((o) => !f.any((x) => x.$1 == o))]..shuffleMit(r)) (o, o == 'ohr' ? 'rund' : 'ok'),
              ].take(3).toList()..shuffleMit(r))
                {'wo': o, 'ist': a, 'text': _t(fall(o, a)['text']! as List)},
            ],
          },
      ],
      'kartei': [
        for (final i in karten) {'wem': 'p$i', 'text': [for (final (o, a) in fehlt[i]) _t(fall(o, a)['karte']! as List)].join(' ')},
      ],
    };
  }

  /// Drei bis sechs Türen, höchstens sechs Karten, und auf den leichten Stufen liegt keine zu viel dabei.
  Json _herauslocken(Rng r, int s, Json v) {
    final alle = (v['faelle']! as Map).cast<String, Json>(), wahl = [...alle.keys]..shuffleMit(r), leute = [...(v['leute']! as List).cast<Json>()]..shuffleMit(r);
    final n = const [3, 4, 4, 5, 6][s], karten = wahl.take(const [3, 4, 5, 6, 6][s]).toList()..shuffleMit(r), um = 60 * (16 + r.nextInt(3)) + 40;
    Json ohneName(Json p) => {...p}..remove('name');
    String uhr(int m) => '${m ~/ 60}:${'${m % 60}'.padLeft(2, '0')}';
    return {
      'von': uhr(um),
      'bis': uhr(um + 20),
      if (r.nextInt(2) == 0) 'wetter': 'schnee',
      'mittel': [
        for (final k in karten) {'id': k, 'art': alle[k]!['art'], 'was': ?alle[k]!['was'], 'text': _t(alle[k]!['karte']! as List)},
      ],
      'tueren': [
        for (final (i, k) in wahl.take(n).indexed)
          {
            'name': leute[i]['name'],
            // Schach spielt man zu zweit.
            'aussehen': k == 'schach' ? [ohneName(leute[i]), ohneName(leute.last)] : ohneName(leute[i]),
            'tut': k,
            'lockt': k,
            for (final f in const ['lausch', 'kommt', 'nein']) f: _t(alle[k]![f]! as List),
          },
      ],
    };
  }

  /// Zwei bis fünf Fragen an einen Chor, der nur mit Liedern antwortet. Ab Stufe vier fehlen die Titel, bis man ein Lied gehört hat.
  Json _dirigieren(Rng r, int s, Json v) {
    final alle = (v['lieder']! as Map).cast<String, Json>(), wahl = [...alle.keys]..shuffleMit(r);
    final n = const [2, 3, 4, 4, 5][s], da = wahl.take(const [3, 4, 5, 5, 6][s]).toList()..shuffleMit(r);
    return {
      if (s >= 3) 'auftrag': _t(v['stumm']! as List),
      'aussehen': {...r.pick([...(v['leute']! as List).cast<Json>().where((p) => p['gender'] == 'm')])}..remove('name'),
      for (final f in const ['falsch', 'ertappt', 'schnell']) f: _t(r.pick(v[f]! as List) as List),
      if (s >= 3) 'stumm': true,
      'fragen': [
        for (final k in wahl.take(n)) {'lied': k, 'text': _t(alle[k]!['frage']! as List), 'gut': _t(alle[k]!['gut']! as List)},
      ],
      'lieder': [
        for (final k in da) {'lied': k, 'titel': _t(alle[k]!['titel']! as List)},
      ],
    };
  }

  /// Drei bis fünf gestehen, und nur bei einer Person fällt es wirklich herunter, ohne dass jemand aufwacht.
  Json _nachstellen(Rng r, int s, Json v) {
    final n = const [3, 4, 4, 5, 5][s], faelle = (v['faelle']! as Map).cast<String, Json>(), wer = [...(v['leute']! as List).cast<Json>()]..shuffleMit(r);
    final falsch = ['gong', 'schnarchen', 'schreien', 'niesen', 'pusten', 'uhr', 'kisten']..shuffleMit(r), um = 20 + r.nextInt(8) * 5 + (r.nextInt(2) + 1) * 60;
    final arten = [...falsch.take(n - 1), s < 2 ? r.pick(const ['angel', 'teppich']) : r.pick(const ['ball', 'ball', 'angel', 'teppich'])]..shuffleMit(r);
    Json ohneName(Json p) => {...p}..remove('name');
    final zeit = '${um ~/ 60}:${'${um % 60}'.padLeft(2, '0')}';
    return {
      'ding': r.pick(v['dinge']! as List),
      'gestaendnisse': [
        for (final (i, art) in arten.indexed)
          {
            'art': art,
            'name': wer[i]['name'],
            'aussehen': ohneName(wer[i]),
            if (art == 'uhr') 'mit_aussehen': ohneName(wer.last),
            if (art == 'uhr' || art == 'kisten') 'um': zeit,
            if (art == 'kisten') 'zahl': 4 + s ~/ 2,
            'sagt': _satz(r.pick(faelle[art]!['sagt']! as List) as List, {'Z': _uhrworte(um)}),
            for (final f in const ['leise', 'laut', 'ende'])
              if (faelle[art]![f] case final List<Object?> x) f: _t(x),
            'grund': _satz(faelle[art]!['grund']! as List, {'A': '${wer[i]['name']}', 'B': '${wer.last['name']}'}),
          },
      ],
    };
  }

  /// Drei bis sieben Türen, dazu ein paar Stempel zu viel. Ab der dritten Stufe liegt am Ende noch ein fremder Brief in der Tasche.
  Json _zustellen(Rng r, int s, Json v) {
    final n = 3 + s, m = const [4, 5, 7, 8, 8][s], faelle = (v['faelle']! as Map).cast<String, Json>(), arten = [...faelle.keys]..shuffleMit(r), namen = [...(v['namen']! as List)]..shuffleMit(r);
    final stempel = arten.take(m).toList()..shuffleMit(r);
    return {
      'tueren': [
        for (final (i, was) in arten.take(n).indexed)
          {'was': was, 'name': _t(namen[i] as List), 'klingelt': _t(r.pick(faelle[was]!['klingelt']! as List) as List), 'danach': _t(r.pick(faelle[was]!['danach']! as List) as List)},
      ],
      'stempel': [
        for (final was in stempel) {'was': was, 'wort': _t(faelle[was]!['wort']! as List), 'falsch': _t(faelle[was]!['falsch']! as List)},
      ],
      if (s >= 2) 'frage': {'was': r.pick(arten.take(n).toList()), 'zahl': 1 + r.nextInt(3)},
    };
  }

  /// Eine Uhrzeit, wie man sie sagt: halb neun, Viertel nach acht.
  String _uhrworte(int minuten) {
    final h = (minuten ~/ 60 + 11) % 12 + 1, m = minuten % 60, danach = h % 12 + 1, de = sprache == 'de';
    if (m == 0) return de ? '${h == 1 ? 'ein' : _zahl(h)} Uhr' : '${_zahl(h)} o’clock';
    if (m == 30) return de ? 'halb ${_zahl(danach)}' : 'half past ${_zahl(h)}';
    if (de && (m == 25 || m == 35)) return 'fünf ${m < 30 ? 'vor' : 'nach'} halb ${_zahl(danach)}';
    final weit = m < 30 ? m : 60 - m, zahl = weit == 15 ? (de ? 'Viertel' : 'quarter') : (weit == 20 ? (de ? 'zwanzig' : 'twenty') : (weit == 25 ? 'twenty-five' : _zahl(weit)));
    return m < 30 ? '$zahl ${de ? 'nach' : 'past'} ${_zahl(h)}' : '$zahl ${de ? 'vor' : 'to'} ${_zahl(danach)}';
  }

  /// Zwei bis fünf Kerzen, erst mit ganzen und halben Kerben, dann immer feiner. In jeder zweiten Nacht fällt dabei der Strom aus.
  Json _kerzen(Rng r, int s, Json v) {
    final n = const [2, 3, 4, 4, 5][s], kerbe = const [60, 60, 60, 30, 30][s], fein = const [30, 30, 15, 10, 5][s], raeume = [...(v['raeume']! as List).cast<Json>()]..shuffleMit(r);
    final jetzt = r.nextInt(180 ~/ fein) * fein, moeglich = [for (var b = (kerbe / 3 / fein).ceil() * fein; b <= kerbe * 5; b += fein) b]..shuffleMit(r), brennt = <int>[];
    for (final b in moeglich) {
      if (brennt.length < n && brennt.every((x) => (x - b).abs() >= kerbe ~/ 3)) brennt.add(b);
    }
    final halter = ['leuchter', 'tasse', 'griff', 'laterne', 'teller']..shuffleMit(r);
    String um(int b) {
      final m = (jetzt - b + 1440) % 1440;
      return '${m ~/ 60}:${'${m % 60}'.padLeft(2, '0')}';
    }

    return {
      'auftrag': _t(v[kerbe == 60 ? 'stunde' : 'halbe']! as List),
      'jetzt': um(0),
      'kerbe': kerbe,
      if (r.nextInt(2) == 0) ...{'strom': um(brennt.first), 'gewitter': true},
      'kerzen': [
        for (final (i, b) in brennt.indexed)
          {'um': um(b), 'halter': halter[i], 'name': _t(raeume[i]['name']! as List), 'zeit': _uhrworte((jetzt - b + 1440) % 1440), 'danach': _satz(raeume[i]['danach']! as List, {'Z': _uhrworte((jetzt - b + 1440) % 1440)})},
      ],
    };
  }

  /// Ein Schal als Tagebuch: drei bis sechs Stücke. Auf den hohen Stufen gibt es eine Machart in zwei Farben, dann nennt die Karte die Wolle.
  Json _stricken(Rng r, int s, Json v) {
    final n = const [3, 4, 4, 5, 6][s], vorrat = v['stuecke']! as Json, garne = [...(v['garne']! as List).cast<Json>()]..shuffleMit(r);
    final farben = garne.take(const [2, 2, 3, 3, 3][s]).toList(), arten = ['locker', 'fest', 'gefallen', 'gleich', 'halb']..shuffleMit(r);
    // Das halbe Stück hängt immer an der Nadel, also ganz am Ende.
    final gewaehlt = arten.take(math.min(n - (s >= 3 ? 1 : 0), 5)).toList();
    if (s >= 3) gewaehlt.add(gewaehlt.firstWhere((a) => a != 'halb' && a != 'gleich'));
    final reihe = [for (final a in gewaehlt..shuffleMit(r)) if (a != 'halb') a, if (gewaehlt.contains('halb')) 'halb'];
    final schon = <String>{}, stuecke = <Json>[];
    for (final (i, art) in reihe.indexed) {
      final was = vorrat[art]! as Json, doppelt = reihe.where((a) => a == art).length > 1;
      // Jede Farbe kommt dran, und dieselbe Machart nie zweimal in derselben.
      var f = farben[i % farben.length];
      if (schon.contains('$art ${f['id']}')) f = farben[(i + 1) % farben.length];
      schon.add('$art ${f['id']}');
      final stunden = [...(was['stunden']! as List).cast<List>()]..shuffleMit(r), farbe = {'F': _t(f['name']! as List)};
      final stunde = stunden.firstWhere((x) => stuecke.every((y) => !'${y['stunde']}'.startsWith(_t(x))));
      stuecke.add({'garn': f['id'], 'art': art, 'stunde': doppelt ? '${_t(stunde)}${_t(stunde).endsWith('!') ? '' : '.'}${_satz(v['dazu']! as List, farbe)}' : _t(stunde), 'name': _satz(was['name']! as List, farbe), 'danach': _t(r.pick(was['danach']! as List) as List)});
    }
    return {
      'auftrag': _t(v['auftraege']! as List),
      'garne': [for (final f in farben) {'id': f['id'], 'farbe': f['farbe']}],
      'stuecke': stuecke,
    };
  }

  /// Eine Durchsage für zwei Zuhörer: zu jeder Nachricht ein versteckter Satz, dazu verräterische und sinnlose.
  Json _doppelsinn(Rng r, int s, Json v) {
    final alle = [...(v['saetze']! as List).cast<Json>()]..shuffleMit(r), n = const [2, 3, 4, 4, 5][s], leute = [...(v['leute']! as List).cast<Json>()]..shuffleMit(r);
    final namen = {'A': '${leute[0]['name']}', 'B': '${leute[1]['name']}'}, soll = alle.take(n).toList();
    final folgen = {for (final w in const ['klappt', 'verraten', 'verwirrt']) w: [...(v[w]! as List).cast<List>()]..shuffleMit(r)};
    String folge(String was) => _satz(folgen[was]!.removeLast(), namen);
    final klar = [...soll]..shuffleMit(r), wirr = [...(v['wirr']! as List).cast<List>()]..shuffleMit(r);
    final saetze = <Json>[
      for (final x in soll) {'fuer': x['freund'], 'freund': x['freund'], 'fremd': x['fremd'], 'text': _t(x['gut']! as List), 'folge': folge('klappt')},
      for (final x in klar.take(const [1, 1, 1, 2, 2][s])) {'art': 'klar', 'freund': x['freund'], 'fremd': x['merkt'], 'text': _t(x['klar']! as List), 'folge': folge('verraten')},
      for (final x in wirr.take(const [0, 1, 1, 2, 1][s])) {'art': 'wirr', 'freund': x.first, 'fremd': x.first, 'text': _t(x.sublist(1)), 'folge': folge('verwirrt')},
    ]..shuffleMit(r);
    return {
      'auftrag': _satz(v['auftraege']! as List, namen),
      'freund_name': namen['A'],
      'freund_aussehen': leute[0],
      'freund_ort': r.pick(const ['kammer', 'boot']),
      'fremd_name': namen['B'],
      'fremd_aussehen': leute[1],
      'fremd_ort': r.pick(const ['stube', 'amt']),
      'botschaften': [for (final x in soll) {'id': x['freund'], 'text': _t(x['soll']! as List)}],
      'saetze': saetze,
    };
  }

  /// Ein Fest: Jeder Gast hat eine Marotte, und zu jeder gibt es genau eine, die sie ergänzt.
  Json _zuzweit(Rng r, int s, Json v) {
    final n = const [2, 3, 4, 5, 6][s], paare = ([...(v['paare']! as List).cast<Json>()]..shuffleMit(r)).take(n).toList();
    final wer = [...(v['leute']! as List).cast<Json>()]..shuffleMit(r);
    final gaeste = [
      for (final (i, p) in paare.indexed)
        for (final (k, seite) in const ['a', 'b'].indexed)
          {'id': '$seite$i', 'name': wer[i * 2 + k]['name'], 'geste': (p[seite]! as List).first, 'text': _satz((p[seite]! as List).sublist(1), {'A': wer[i * 2 + k]['name']! as String}), 'aussehen': {...wer[i * 2 + k]}..remove('name')},
    ];
    // Wer zusammengehört, soll nicht schon zu Beginn nebeneinanderstehen.
    do {
      gaeste.shuffleMit(r);
    } while (n > 1 && [for (var i = 0; i < gaeste.length; i += 2) '${gaeste[i]['id']}'.substring(1) == '${gaeste[i + 1]['id']}'.substring(1)].contains(true));
    return {
      'ort': r.pick(v['orte']! as List),
      'gaeste': gaeste,
      'paare': [for (final (i, p) in paare.indexed) {'a': 'a$i', 'b': 'b$i', 'text': _t(p['gut']! as List)}],
    };
  }

  /// Kleine Notlagen und alte Dinge. Später liegen mehr Dinge da, als man braucht, und sie sagen nicht mehr, wie sie aussehen.
  Json _ausprobieren(Rng r, int s, Json v) {
    final n = const [3, 4, 5, 5, 6][s], m = const [4, 5, 6, 7, 8][s];
    final faelle = ([...(v['faelle']! as List).cast<Json>()]..shuffleMit(r)).take(n).toList(), noetig = {for (final f in faelle) f['ding']};
    final alle = [...(v['dinge']! as List).cast<Json>()]..shuffleMit(r);
    final dinge = [...alle.where((d) => noetig.contains(d['id'])), ...alle.where((d) => !noetig.contains(d['id'])).take(m - n)]..shuffleMit(r);
    final da = {for (final d in dinge) d['id']};
    return {
      'faelle': [
        for (final f in faelle)
          {
            'id': f['id'],
            'text': _t(r.pick(f['text']! as List)),
            'gut': _t(r.pick(f['gut']! as List)),
            'falsch': {
              for (final e in (f['falsch']! as Map).entries)
                if (da.contains(e.key)) '${e.key}': _t(e.value as List),
            },
          },
      ],
      'dinge': [
        for (final d in dinge) {'id': d['id'], 'name': _t(d['name']! as List), if (s < 3) 'text': _t(d['text']! as List), 'falsch': _t(r.pick(d['falsch']! as List))},
      ],
    };
  }

  /// Türen und Sachen. Später gibt es mehr davon, und manche Tür verrät nur noch die Hälfte.
  Json _treppenhaus(Rng r, int s, Json v) {
    final n = const [4, 4, 5, 6, 6][s], m = const [3, 4, 5, 5, 6][s];
    final leute = ([...(v['leute']! as List).cast<Json>()]..shuffleMit(r)).take(n).toList();
    final namen = [...(v['namen']! as List).cast<String>()]..shuffleMit(r), farben = [...(v['farben']! as List).cast<String>()]..shuffleMit(r);
    final deko = [...(v['deko']! as List).cast<String>()]..shuffleMit(r), kopf = ['dutt', 'locken', 'muetze', 'hut', 'zopf', 'kind', 'glatze']..shuffleMit(r);
    // Bei den schweren hört man hinter mancher Tür nichts, oder man sieht nichts. Eins von beidem bleibt immer.
    final halb = [for (var i = 0; i < n; i++) i < const [0, 0, 1, 3, 5][s] ? 1 + r.nextInt(2) : 0]..shuffleMit(r);
    return {
      'tueren': [
        for (final (i, l) in leute.indexed)
          {
            'id': 't$i',
            'name': namen[i],
            'farbe': farben[i],
            'kopf': kopf[i],
            if (deko[i].isNotEmpty) 'deko': deko[i],
            if (halb[i] != 1) 'klang': l['klang'],
            'hoert': _t(halb[i] == 1 ? r.pick(v['stumm']! as List) : l['hoert']! as List),
            'drin': halb[i] == 2 ? 'mantel' : l['drin'],
            'sieht': _t(halb[i] == 2 ? r.pick(v['blind']! as List) : l['sieht']! as List),
            'gut': _t(l['gut']! as List),
            'falsch': _t(l['falsch']! as List),
          },
      ],
      'dinge': [
        for (final (i, l) in leute.indexed.take(m)) {'id': 'd$i', 'wem': 't$i', 'bild': l['bild'], 'text': _t(l['text']! as List)},
      ]..shuffleMit(r),
    };
  }

  /// Zeichen, die jedes Mal etwas anderes heißen. Beim ersten Mal hilft der Satz davor, später oft nur das Gedächtnis.
  Json _regiebuch(Rng r, int s, Json v) {
    final taten = (['luft', 'warten', 'fluestern', 'vorhang', 'schnee']..shuffleMit(r)).take(math.min(5, 3 + s)).toList();
    final formen = ['bogen', 'punkte', 'kringel', 'dach', 'sterne', 'welle', 'kreuz', 'pfeil']..shuffleMit(r);
    final folge = [for (var i = 0; i < taten.length; i++) i];
    // Jedes Zeichen kommt wieder, irgendwann nach seinem ersten Auftritt und möglichst nicht gleich danach.
    final nochmal = [...folge, ...([...folge]..shuffleMit(r))].take(2 + s * 2 - (s > 1 ? s - 1 : 0)).toList()..shuffleMit(r);
    for (final z in nochmal) {
      var ort = folge.length;
      for (var i = 0; i < 6; i++) {
        final o = folge.indexOf(z) + 1 + r.nextInt(folge.length - folge.indexOf(z));
        if (folge[o - 1] != z && (o == folge.length || folge[o] != z)) {
          ort = o;
          break;
        }
      }
      folge.insert(ort, z);
    }
    final zeilen = {for (final e in (v['zeilen']! as Json).entries) e.key: [...(e.value! as List)]..shuffleMit(r)}, war = <int>{};
    return {
      'merken': s == 0,
      'zeichen': [
        for (final (i, t) in taten.indexed) {'id': formen[i], 'tat': t, if (s < 3) 'text': _t((v['hinweise']! as Json)[t]! as List)},
      ],
      'zeilen': [
        for (final z in folge)
          () {
            final egal = !war.add(z) && s > 1 && r.nextDouble() < 0.4 && zeilen['egal']!.isNotEmpty;
            final alle = zeilen[egal ? 'egal' : taten[z]]!, j = alle.removeAt(0)! as List;
            if (!egal) alle.add(j);
            return {'zeichen': formen[z], 'rolle': j[0], 'bild': j[1], 'text': _t(j[2]! as List), if (j.length > 3) 'wort': _t(j[3]! as List)};
          }(),
      ],
    };
  }

  /// Halbe Sätze im Kreis, je Stufe ein Blatt mehr. Der letzte Satz hört auf dem ersten Blatt auf.
  Json _tischrunde(Rng r, int s, Json v) {
    final n = 4 + s, saetze = ([...(v['saetze']! as List).cast<List<Object?>>()]..shuffleMit(r)).take(n).toList();
    final stapel = [for (var i = 1; i < n; i++) 'b$i']..shuffleMit(r);
    return {
      'anfang': _t(r.pick(v['anfang']! as List)),
      'falsch': _t(r.pick(v['falsch']! as List)),
      'blaetter': [
        for (var i = 0; i < n; i++) {'id': 'b$i', 'oben': _t(saetze[(i + n - 1) % n][1]), 'unten': _t(saetze[i][0])},
      ],
      'stapel': stapel.join(','),
    };
  }

  /// Ein Schaltpult ohne Namen. Später ist eine Leitung dabei, die niemandem gehört, und ganz am Ende auch ein Schild zu viel.
  Json _anschrauben(Rng r, int s, Json v) {
    final n = const [3, 4, 5, 5, 5][s], leute = ([...(v['leute']! as List).cast<List<Object?>>()]..shuffleMit(r)).take(n + (s == 4 ? 1 : 0)).toList();
    final gut = [...(v['gut']! as List)]..shuffleMit(r), neu = v['neu']! as List;
    final orte = <Json>[
      for (final p in leute.take(n)) {'id': p[0], 'spur': p[0], 'klang': p[5], 'text': _t(p[3]), 'hoert': _t(p[4])},
      if (s > 2) {'id': 'neu', 'spur': 'neu', 'klang': 'regung_stoff', 'text': _t(neu[0]), 'hoert': _t(neu[1])},
    ]..shuffleMit(r);
    final schilder = <Json>[
      for (final (i, p) in leute.indexed) {'id': p[0], 'name': _t(p[1]), if (i < n) 'ort': p[0], 'text': _t(p[2]), 'gut': _t(gut[i % gut.length])},
    ]..shuffleMit(r);
    return {'anfang': _t(r.pick(v['anfang']! as List)), 'falsch': _t(r.pick(v['falsch']! as List)), 'orte': orte, 'schilder': schilder};
  }

  /// Ein Papagei mit vielen Stimmen. Später reden drei durcheinander, und ganz am Ende haben alle Federn dieselbe Farbe, nur nicht dasselbe Muster.
  Json _papagei(Rng r, int s, Json v) {
    final runden = const [[1, 2], [2, 2], [2, 3], [3, 3], [3, 3]][s], leute = ([...(v['leute']! as List).cast<List<Object?>>()]..shuffleMit(r)).take(runden.fold(0, (a, n) => a + n)).toList();
    final eigen = [...(v['eigen']! as List)]..shuffleMit(r), gut = [...(v['gut']! as List)]..shuffleMit(r);
    var i = 0, e = 0;
    final teile = <Json>[], stimmen = <Json>[];
    for (final (nr, n) in runden.indexed) {
      final ids = <String>[];
      for (var k = 0; k < n; k++) {
        final p = leute[i], saetze = (p[4]! as List);
        // Reden drei zugleich, sagt jeder nur etwas Kurzes, sonst passt es nicht auf die Theke.
        final kurz = [for (final t in saetze) if (_t(t).split(' ').length <= 4) t], satz = _t(r.pick(n > 2 ? kurz : saetze));
        ids.add(p[0]! as String);
        stimmen.add({'id': p[0], 'name': _t(p[1]), 'ding': p[2], 'text': _t(p[3]), 'satz': sprache == 'de' ? '„$satz“' : '“$satz”', 'gut': _t(gut[i % gut.length]), if (s == 4) 'farbe': '#C9B4E8'});
        i++;
      }
      final wie = const [[0, 1], [0, 2], [2, 2], [2, 2], [3, 3]][s][nr];
      teile.add({'stimmen': ids, if (wie > 0) 'eigen': [for (var k = 0; k < wie; k++) _t(eigen[e++ % eigen.length])].join(' ')});
    }
    return {'anfang': _t(r.pick(v['anfang']! as List)), 'falsch': _t(r.pick(v['falsch']! as List)), 'stimmen': stimmen, 'runden': teile};
  }

  /// Flecken zum Nachmachen. Später steht mehr im Regal, manches sieht sich ähnlich, und auf einem Stück ist zweierlei.
  Json _fleckenprobe(Rng r, int s, Json v) {
    final alle = {for (final z in (v['zeug']! as List).cast<List<Object?>>()) z[0]! as String: z}, n = const [2, 2, 3, 3, 3][s], viel = const [2, 3, 4, 5, 6][s];
    final regal = <String>[if (s > 1) ...(r.pick(v['aehnlich']! as List) as List).cast<String>().take(s == 2 ? 2 : 3)];
    regal.addAll(([...alle.keys]..shuffleMit(r)).where((z) => !regal.contains(z)).toList().take(viel - regal.length));
    final arten = ['getropft', 'gerieben', 'gedrueckt'], flecken = <Json>[], gab = <String>{};
    final orte = [...(v['fund']! as List).cast<List<Object?>>()]..shuffleMit(r);
    // Nur, was man dort auch sieht. Auf Papier und Leinen geht alles, darum findet sich immer genug.
    for (final o in orte) {
      if (flecken.length == n) break;
      final nicht = (o[3]! as List).cast<String>(), paare = [for (final z in regal) if (!nicht.contains(z)) for (final a in arten) if (!gab.contains('$z:$a')) (z, a)]..shuffleMit(r);
      if (paare.isEmpty) continue;
      final (z, a) = paare.first;
      final zwei = s > 2 && flecken.length < s - 2 ? paare.where((p) => p.$1 != z && p.$2 != a).firstOrNull : null;
      gab.add('$z:$a');
      if (zwei != null) gab.add('${zwei.$1}:${zwei.$2}');
      flecken.add({
        'id': o[0],
        'name': _t(o[1]),
        'grund': o[2],
        // Gewischtes liegt immer unten, sonst wäre das andere verschmiert.
        'teile': [if (zwei != null && zwei.$2 == 'gerieben') '${zwei.$1}:gerieben', '$z:$a', if (zwei != null && zwei.$2 != 'gerieben') '${zwei.$1}:${zwei.$2}'],
        'text': _t(r.pick(v[zwei == null ? a : 'beides']! as List)),
      });
    }
    return {
      'anfang': _t(r.pick(v['anfang']! as List)),
      'zeug': [
        for (final z in [...regal]..shuffleMit(r)) {'id': z, 'name': _t(alle[z]![1]), 'bild': alle[z]![2], 'farbe': '#${alle[z]![3]}', 'sorte': alle[z]![4], 'text': _t(alle[z]![5])},
      ],
      'flecken': flecken,
    };
  }

  /// Eine Tanzstunde. Später werden die Figuren länger, der Takt geht schneller, und mittendrin hüpft man.
  Json _tanz(Rng r, int s, Json v) {
    final n = const [2, 2, 3, 3, 4][s], takte = const [2, 3, 3, 4, 5][s], wege = ['gerade', 'bogen', 'kreis']..shuffleMit(r), gut = [...(v['gut']! as List)]..shuffleMit(r);
    final bahnen = [...wege.take(n - 1), 'acht'];
    List<String> schritte(int takte, {required bool huepft, required bool verbeugt}) {
      // Jeder Takt hat drei Schläge: laufen, einmal warten oder hüpfen. Kein Fuß kommt zweimal nacheinander.
      final aus = <String>[], h = huepft ? 1 + r.nextInt(math.max(1, takte - (verbeugt ? 2 : 1))) : -1;
      var rechts = r.nextInt(2) == 0;
      String fuss() {
        final x = rechts ? 'r' : 'l';
        rechts = !rechts;
        return x;
      }

      for (var i = 0; i < takte; i++) {
        final letzter = i == takte - 1;
        if (i == h) {
          aus.addAll([fuss(), 'h', '-']);
        } else if (letzter && verbeugt) {
          aus.addAll([fuss(), '-', 'v']);
        } else {
          aus.addAll([fuss(), fuss(), if (!letzter && r.nextInt(5) < s) fuss() else '-']);
        }
      }
      return aus;
    }

    return {
      'schuhe': r.pick(v['schuhe']! as List),
      'anfang': _t(r.pick(v['anfang']! as List)),
      'takt': const [0.72, 0.64, 0.58, 0.53, 0.48][s],
      'figuren': [
        for (final (i, b) in bahnen.indexed)
          () {
            final f = r.pick(v[b]! as List) as List, letzte = i == n - 1;
            return {'id': 'f$i', 'titel': _t(f[0]), 'bahn': b, 'schritte': schritte(takte + (letzte ? 1 : 0), huepft: s > 0 && i > 0, verbeugt: letzte), 'text': _t(f[1]), 'gut': _t(gut[i]), 'nochmal': _t(r.pick(v['nochmal']! as List))};
          }(),
      ],
    };
  }

  /// Gleiche Masken im dunklen Saal. Später sind es mehr, sie halten länger durch, und zwei verraten sich auf dieselbe Weise nie im selben Saal.
  Json _statuen(Rng r, int s, Json v) {
    final leute = [...(v['leute']! as List).cast<List<Object?>>()]..shuffleMit(r), ruhig = [...(v['ruhig']! as List).cast<List<Object?>>()]..shuffleMit(r), arten = <Object?>{};
    final zappelt = leute.where((x) => arten.add(x[1])).take(const [2, 3, 3, 4, 5][s]).toList();
    Json wer(int i, List<Object?> x, int haut) => {'id': 'p$i', 'name': _t(x[0]), 'irrtum': _t(r.pick(v['irrt']! as List)), 'haut': x[haut], 'haar': x[haut + 1]};
    return {
      'anfang': _t(r.pick(v['anfang']! as List)),
      'tempo': const [0.7, 0.8, 1.0, 1.15, 1.3][s],
      'saat': r.nextInt(90),
      'statuen': <Json>[
        for (final (i, x) in zappelt.indexed) {...wer(i, x, 4), 'art': x[1], 'merkmal': _t(x[2]), 'gut': _t(x[3])},
        for (final (i, x) in ruhig.take(const [3, 3, 4, 4, 3][s]).indexed) {...wer(20 + i, x, 1), 'art': 'still'},
      ]..shuffleMit(r),
    };
  }

  /// Ein dunkler Saal und eine Kerze. Mit jeder Stufe wird der Weg länger, und mehr Spiegel stehen nur so herum.
  Json _spiegellicht(Rng r, int s, Json v) {
    final waende = const [3, 3, 4, 5, 6][s], ziele = [...(v['ziele']! as List).cast<List<Object?>>()]..shuffleMit(r), dinge = [...(v['dinge']! as List).cast<List<Object?>>()]..shuffleMit(r), wer = leute.keys.toList()..shuffleMit(r);
    final ziel = ziele.first, andere = dinge.where((d) => d[0] != ziel[0]).toList(), sagen = [...v['leute']! as List]..shuffleMit(r);
    return {
      'auftrag': _t(ziel[2]),
      'anfang': _t(r.pick(v['anfang']! as List)),
      'karte': SpiegellichtSpiel.baue(r.nextInt, b: const [8, 9, 10, 11, 12][s], t: const [6, 6, 7, 7, 7][s], knicke: const [2, 3, 4, 5, 6][s], mehr: const [1, 2, 3, 3, 3][s], waende: waende, saeulen: const [1, 1, 2, 3, 3][s], fest: const [0, 0, 1, 1, 1][s]),
      'spiegel': [
        for (var i = 0; i < waende - 1; i++)
          if (i.isEven)
            {'id': String.fromCharCode(65 + i), 'was': andere[i][0], 'name': _t(andere[i][1]), 'text': _t(andere[i][2])}
          else
            {'id': String.fromCharCode(65 + i), 'wer': wer[i], 'name': leute[wer[i]]!.name, 'text': _satz(sagen[i], {'A': leute[wer[i]]!.name})},
        {'id': String.fromCharCode(64 + waende), 'was': ziel[0], 'name': _t(ziel[1]), 'text': _t(ziel[3]), 'ziel': true},
      ],
    };
  }

  /// Puppen im Zuber. Erst hängt nichts daran, dann ein Ding, dann zwei, zuletzt drei. Jede dieser Verteilungen geht auf (`werkstatt_test.dart`).
  Json _schwimmprobe(Rng r, int s, Json v) {
    const eins = [('saebel', 3), ('laterne', 3), ('fernrohr', 3)], zwei = [('saebel,stiefel', 3), ('laterne,stiefel', 3), ('eimer,fernrohr', 3), ('saebel,orden', 3), ('stiefel,fernrohr', 3), ('fernrohr,orden', 3)];
    const knapp = [('eimer', 3), ('laterne,orden', 3), ('saebel,laterne', 4), ('saebel,fernrohr', 4), ('laterne,eimer', 4)];
    const eng = [('stiefel,eimer', 4), ('laterne,fernrohr', 4), ('saebel,laterne,eimer', 4), ('laterne,stiefel,fernrohr', 4), ('saebel,stiefel,eimer', 4), ('laterne,stiefel,eimer', 4)];
    List<(String, int)> aus(List<(String, int)> l, int n) => ([...l]..shuffleMit(r)).take(n).toList();
    final plan = switch (s) {
      0 => [('', 4), ...aus(eins, 1)],
      1 => [('stiefel', 4), ...aus(eins, 2)],
      2 => [...aus(eins, 1), ...aus(zwei, 2)],
      3 => [...aus(zwei, 1), ...aus(knapp, 2)],
      _ => [...aus(knapp, 1), ...aus(eng, 2)],
    };
    final leute = [...(v['puppen']! as List).cast<List<Object?>>()]..shuffleMit(r), gut = [...v['gut']! as List]..shuffleMit(r), dinge = v['lasten']! as Map;
    return {
      'anfang': _t(r.pick(v['anfang']! as List)),
      for (final w in const ['schief', 'tief', 'sinkt']) w: _t(r.pick(v[w]! as List)),
      'puppen': [
        for (final (i, (l, korken)) in plan.indexed)
          {
            'art': leute[i][0],
            'name': _t(leute[i][1]),
            'text': [_t(leute[i][2]), if (l.isNotEmpty) _t(dinge[l.split(',').first])].join(' '),
            'gut': _t(gut[i]),
            'korken': korken,
            if (l.isNotEmpty) 'lasten': l.split(','),
          },
      ],
    };
  }

  /// Rufe über das Wasser. Später sind es mehr Wörter, und der Wind lässt weniger Platz.
  Json _zuruf(Rng r, int s, Json v) {
    final rufe = [...(v['rufe']! as List).cast<List<Object?>>()]..shuffleMit(r), falsch = const [1, 2, 2, 3, 3][s];
    return {
      'anfang': _t(r.pick(v['anfang']! as List)),
      'verweht': _t(r.pick(v['verweht']! as List)),
      'wind': const [0.4, 0.46, 0.52, 0.6, 0.66][s],
      'saat': r.nextInt(90),
      'rufe': [
        for (final (i, x) in rufe.take(const [2, 3, 3, 4, 5][s]).indexed)
          {
            'id': 'r$i',
            'frage': _t(x[0]),
            'antwort': _t(x[1]),
            'worte': <Json>[
              {'id': 'gut', 'text': _t(x[2]), 'richtig': true},
              for (final (k, w) in ([...(x[3]! as List)]..shuffleMit(r)).take(falsch).indexed) {'id': 'w$k', 'text': _t((w as List)[0]), 'echo': _t(w[1])},
            ]..shuffleMit(r),
          },
      ],
    };
  }

  /// Zwei Tonspuren. Später stimmt auch die Lautstärke nicht, unter einem Geräusch vom Gerät versteckt sich ein echtes, und eines gibt es zweimal, einmal so, einmal so.
  Json _gegenton(Rng r, int s, Json v) {
    final echt = const [2, 2, 3, 3, 4][s], band = const [1, 2, 2, 3, 3][s], alle = [...(v['laute']! as List).cast<List<Object?>>()]..shuffleMit(r), quelle = r.pick(v['quellen']! as List) as List, grund = r.pick(v['grund']! as List) as List;
    final wahr = alle.take(echt).toList(), falsch = alle.skip(echt).take(band).toList();
    if (s > 2) falsch[0] = wahr[0];
    // Ein echtes liegt genau unter einem vom Gerät, alle anderen haben ihren Platz für sich.
    final versteckt = s > 1 ? wahr.last : null, reihe = [for (final x in wahr) if (x != versteckt) (x, false), for (final x in falsch) (x, true)]..shuffleMit(r);
    final decke = versteckt == null ? -1 : reihe.indexWhere((x) => x.$2 && x.$1 != versteckt), breit = 90 / reihe.length, laut = s == 0 ? 1.0 : 0.6 + 0.1 * r.nextInt(8);
    Json ton(List<Object?> x, bool vomBand, double um, double lang, double stark, String id) => {
      'id': id,
      'kurz': _t(x[0]),
      if (!vomBand) 'text': _t(x[4]),
      'form': x[1],
      'um': (um * 10).round() / 10,
      'lang': (lang * 10).round() / 10,
      'stark': (stark * 100).round() / 100,
      'klang': x[3],
      if (vomBand) 'band': true,
    };
    final laute = <Json>[
      {'id': 'grund', 'kurz': _t(grund[0]), 'form': 'wind', 'um': 4, 'lang': 94, 'stark': 0.16 + 0.02 * s, 'klang': grund[1], 'band': true},
    ];
    for (final (i, (x, vomBand)) in reihe.indexed) {
      final lang = math.min(i == decke ? 18.0 : 9.0 + r.nextInt(3), breit - 2.5), um = 5 + breit * i + (breit - 2.5 - lang) * r.nextDouble();
      laute.add(ton(x, vomBand, um, lang, i == decke ? 0.85 : (x[2]! as num).toDouble(), '${vomBand ? 'b' : 'e'}$i'));
      if (i == decke) laute.add(ton(versteckt!, false, um + lang * (0.2 + 0.15 * r.nextDouble()), lang * 0.55, 0.5, 'tief'));
    }
    return {
      'anfang': _t(quelle[1]),
      'unten': _t(quelle[0]),
      'versatz': (r.nextInt(2) == 0 ? 1 : -1) * (16 + r.nextInt(8 + 5 * s)),
      'magnet': const [2.4, 1.8, 1.5, 1.3, 1.1][s],
      'laut': laut,
      'lautstart': s == 0 ? laut : (laut > 0.95 ? laut - 0.4 - 0.1 * r.nextInt(2) : laut + 0.4 + 0.1 * r.nextInt(5)),
      'laute': laute,
    };
  }

  /// Grundrisse. Später sehen sie einander ähnlich, das Papier wird eiliger, und nicht jede Röhre ist für einen Plan da.
  Json _planrolle(Rng r, int s, Json v) {
    final n = const [3, 4, 4, 5, 6][s], haus = {for (final h in (v['haeuser']! as List).cast<List<Object?>>()) h[0]! as String: h}, wahl = <String>[];
    if (s > 1) wahl.addAll(([...(r.pick(v['aehnlich']! as List) as List).cast<String>()]..shuffleMit(r)).take(s == 2 ? 2 : (s == 3 ? 3 : 4)));
    wahl.addAll(([...haus.keys]..shuffleMit(r)).where((h) => !wahl.contains(h)));
    // Die zweite leere Röhre bekommt ein Schildchen, das man fast glaubt.
    final gewichte = [...v['gewichte']! as List]..shuffleMit(r), rest = wahl.skip(n).toList();
    return {
      'anfang': _t(r.pick(v['anfang']! as List)),
      'feder': const [0.8, 1, 1.15, 1.3, 1.5][s],
      'gewichte': gewichte.take(2).toList(),
      'plaene': [
        for (final h in [...wahl.take(n)]..shuffleMit(r)) {'id': h, 'bild': h, 'name': _t(haus[h]![1]), if (s < 4) 'text': _t(haus[h]![2])},
      ],
      'rohre': [
        if (s > 1) {'id': rest[0], 'name': _t(haus[rest[0]]![1]), 'klappert': _t(r.pick(v['klappert']! as List))},
        if (s > 2) {'id': rest[1], 'name': _t(haus[rest[1]]![1])},
      ],
    };
  }

  Json _klappbuch(Rng r, int s, Json v) {
    final n = const [3, 4, 4, 5, 6][s], sicher = const [1.0, 0.7, 0.5, 0.32, 0.16][s];
    final wer = ([...(_j['leute']! as List).cast<Json>()]..shuffleMit(r)).take(n).toList(), was = ([...(v['kleider']! as List).cast<List<Object?>>()]..shuffleMit(r)).take(n).toList(), wo = ([...(v['beine']! as List).cast<List<Object?>>()]..shuffleMit(r)).take(n).toList();
    int anders(int i) => (i + 1 + r.nextInt(n - 1)) % n;
    // Wer, was und wo mit derselben Nummer gehören zusammen. Ein Hinweis nennt immer sich selbst und einen anderen Streifen.
    final kopf = [for (var i = 0; i < n; i++) (art: r.nextInt(2) == 0 ? 'kleid' : 'beine', mit: r.nextDouble() < sicher ? i : anders(i))];
    final kleid = [for (var i = 0; i < n; i++) r.nextDouble() < sicher ? (art: 'beine', mit: i) : (art: r.nextInt(2) == 0 ? 'beine' : 'kopf', mit: anders(i))];
    final bein = [for (var i = 0; i < n; i++) (art: r.nextInt(2) == 0 ? 'kopf' : 'kleid', mit: anders(i))];
    List<List<int>> reihen(bool Function(int kopf, int x) geht) {
      final alle = <List<int>>[], p = <int>[];
      void weiter() {
        if (p.length == n) return alle.add([...p]);
        for (var x = 0; x < n; x++) {
          if (p.contains(x) || !geht(p.length, x)) continue;
          p.add(x);
          weiter();
          p.removeLast();
        }
      }

      weiter();
      return alle;
    }

    bool passt(({String art, int mit}) h, String art, int selbst, int ich, int x) => h.art != art || ich != selbst || (h.mit == selbst) == (x == h.mit);
    bool eindeutig() {
      final kleider = reihen((k, x) => passt(kopf[k], 'kleid', k, k, x) && !(kleid[x].art == 'kopf' && kleid[x].mit == k));
      final beine = reihen((k, x) => passt(kopf[k], 'beine', k, k, x) && !(bein[x].art == 'kopf' && bein[x].mit == k));
      var zahl = 0;
      for (final a in kleider) {
        for (final b in beine) {
          var geht = true;
          for (var k = 0; geht && k < n; k++) {
            final h = kleid[a[k]], g = bein[b[k]];
            if (h.art == 'beine') geht = (h.mit == a[k]) == (b[k] == h.mit);
            if (geht && g.art == 'kleid') geht = a[k] != g.mit;
          }
          if (geht && ++zahl > 1) return false;
        }
      }
      return zahl == 1;
    }

    // Bis es nur noch eine Lösung gibt, wird aus einem Nein ein Ja. Spätestens wenn alle Ja sagen, ist sie da.
    final nein = [
      for (var i = 0; i < n; i++) ...[if (kopf[i].mit != i) (0, i), if (kleid[i].mit != i) (1, i)],
    ]..shuffleMit(r);
    while (!eindeutig() && nein.isNotEmpty) {
      final (reihe, i) = nein.removeLast();
      reihe == 0 ? kopf[i] = (art: kopf[i].art, mit: i) : kleid[i] = (art: 'beine', mit: i);
    }
    String sagt(String von, ({String art, int mit}) h, int i) => _satz(v['$von${h.art}${h.mit == i ? 'ja' : 'nein'}'], {'A': _t(wer[h.mit]['name']), 'N': _t(was[h.mit][1]), 'K': _t(was[h.mit][2]), 'W': _t(wo[h.mit][1])});
    final ja = [...v['ja']! as List]..shuffleMit(r);
    return {
      'auftrag': _t(v['auftrag']),
      'anfang': _t(r.pick(v['anfang']! as List)),
      'figuren': [
        for (var i = 0; i < n; i++)
          {
            'id': wer[i]['id'],
            'look': wer[i]['look'],
            'kleid': was[i][0],
            'beine': wo[i][0],
            'name': _t(wer[i]['name']),
            'dazu': sagt('kopf', kopf[i], i),
            'als': _satz(was[i][1], const {}),
            'alsdazu': sagt('kleid', kleid[i], i),
            'tut': _satz(wo[i][1], const {}),
            'tutdazu': sagt('beine', bein[i], i),
            'text': _satz(ja[i % ja.length], {'A': _t(wer[i]['name'])}),
          },
      ],
    };
  }

  /// Jemand hängt in der Luft, weil alle etwas gesehen haben wollen. Je höher die Stufe, desto mehr Nettes liegt dabei, das nichts beweist.
  Json _entlasten(Rng r, int s, Json v) {
    final wer = r.pick((v['wer']! as List).cast<Map<String, Object?>>());
    final paare = ([...(wer['paare']! as List).cast<List<Object?>>()]..shuffleMit(r)).take(const [2, 3, 4, 5, 5][s]).toList();
    final bilder = {for (final p in paare) ...[p[0], p[4]]};
    final nett = ([for (final n in (v['nett']! as List).cast<List<Object?>>()) if (!bilder.contains(n[0])) n]..shuffleMit(r)).take(const [0, 1, 1, 2, 3][s]);
    return {
      'auftrag': _t(v['auftrag']),
      'name': _t(wer['name']),
      'figur': wer['figur'],
      'anfang': _t(wer['anfang']),
      'lasten': [
        for (final (i, p) in paare.indexed) {'id': 'v$i', 'was': p[0], 'name': _t(p[1]), 'text': _t(p[2]), 'leicht': _t(p[3])},
      ],
      'gegen': [
        for (final (i, p) in paare.indexed) {'was': p[4], 'name': _t(p[5]), 'text': _t(p[6]), 'gegen': 'v$i'},
        for (final n in nett) {'was': n[0], 'name': _t(n[1]), 'text': _t(n[2]), 'falsch': _t(n[3])},
      ]..shuffleMit(r),
      'rest': [
        for (final x in wer['rest']! as List) {'text': _t(x)},
      ],
      'ende': _t(wer['ende']),
    };
  }

  /// Ein Haus auf einer Tastatur. Ab der dritten Stufe können Farbe und Richtung vertauscht sein, und das Klavier wartet nicht ewig.
  Json _tastenplan(Rng r, int s, Json v) {
    final berg = const [2, 3, 3, 4, 4][s], tal = const [2, 2, 3, 3, 4][s];
    final alle = [...(v['raeume']! as List).cast<List<Object?>>()]..shuffleMit(r);
    // Das Klavier steht immer irgendwo im Haus.
    final klavier = alle.firstWhere((x) => x[0] == 'klavier'), rest = alle.where((x) => x != klavier).take(berg + tal - 1), zimmer = [klavier, ...rest]..shuffleMit(r);
    final raeume = [
      for (final (i, x) in zimmer.indexed) {'id': x[0], 'name': _t(x[1]), 'seite': i < berg ? 'berg' : 'tal', 'b': 7 + r.nextInt(6), 'bild': x[0], 'text': _t(x[2])},
    ];
    final ids = [for (final x in zimmer) x[0]! as String], hoert = ([...ids]..shuffleMit(r)).take(const [3, 3, 4, 4, 5][s]).toList();
    // Niemand geht zweimal nacheinander ins selbe Zimmer.
    final geht = [...ids]..shuffleMit(r);
    final gedreht = s < 2 ? 0 : (s == 2 ? 1 + r.nextInt(2) : (s == 3 ? 1 + r.nextInt(3) : 2 + r.nextInt(2)));
    return {
      'auftrag': _t(v['auftrag']),
      'rand': _t(r.pick(v['rand']! as List)),
      'raeume': raeume,
      'hoert': hoert.join(','),
      'runde': [for (final id in geht.take(const [2, 3, 4, 5, 6][s])) {'raum': id, 'text': _t(zimmer.firstWhere((x) => x[0] == id)[3])}],
      if (gedreht & 1 == 1) 'berg': 'schwarz',
      if (gedreht & 2 == 2) 'spiegel': true,
      if (s > 1) 'eile': const [0, 0, 10, 8, 6][s],
      if (r.nextInt(2) == 0) 'figur': 'katze',
      'ende': _t(r.pick(v['ende']! as List)),
    };
  }

  /// Vier Sachen aus dem Haushalt, die zusammen ein Radio ergeben, und bis zu vier, die dabei nur im Weg liegen.
  Json _radiobau(Rng r, int s, Json v) {
    Json teil(List<Object?> x, [String? platz]) => {'was': x[0], 'platz': ?platz, 'name': _t(x[1]), if (platz != null) 'text': _t(x[2]) else 'falsch': _t(x[2])};
    final teile = [
      for (final p in const ['antenne', 'detektor', 'lautsprecher', 'strom']) teil(r.pick((v[p]! as List).cast<List<Object?>>()), p),
      for (final x in ([...(v['unnuetz']! as List).cast<List<Object?>>()]..shuffleMit(r)).take(s)) teil(x),
    ]..shuffleMit(r);
    // Auf der ersten Stufe liegt alles schon so, wie der Plan es zeigt.
    final plaetze = ['antenne', 'detektor', 'strom', 'lautsprecher'];
    if (s > 0) plaetze.shuffleMit(r);
    final falsch = ([...(v['falsch']! as List).cast<List<Object?>>()]..shuffleMit(r)).take(const [1, 1, 2, 3, 4][s]), richtig = r.pick((v['richtig']! as List).cast<List<Object?>>());
    return {
      'auftrag': _t(v['auftrag']),
      'teile': teile,
      'plaetze': plaetze.join(','),
      'plus': r.nextInt(2) == 0 ? 'links' : 'rechts',
      'saat': r.nextInt(100000),
      'zittern': const [0, 1, 1, 2, 3][s],
      'flecken': [
        {'richtig': true, 'klang': richtig[0], 'text': _t(richtig[1])},
        for (final f in falsch) {'klang': f[0], 'hoehe': f[1], 'text': _t(f[2])},
      ],
      'ende': _t(r.pick(v['ende']! as List)),
    };
  }

  /// Drei bis sechs Regler, und ab der vierten Stufe Orte, an denen gar kein Mikrofon hängt. Dazu Wackelkontakte und sehr leise Leute.
  Json _kopfhoerer(Rng r, int s, Json v) {
    final n = const [3, 4, 5, 5, 6][s], leer = const [0, 0, 0, 1, 2][s], orte = ([...v['orte']! as List]..shuffleMit(r)).take(n + leer).cast<List<Object?>>().toList(), zahlen = ([for (var i = 1; i <= 24; i++) i]..shuffleMit(r)).take(n).toList()..sort();
    final wackelt = {if (s > 0) r.nextInt(n), if (s > 2) r.nextInt(n)}, leise = {if (s > 1) r.nextInt(n), if (s > 3) r.nextInt(n)};
    // Kein Bild steht dort, wo sein Regler steht.
    final folge = [for (var i = 0; i < orte.length; i++) i];
    for (var k = 0; k < 40; k++) {
      folge.shuffleMit(r);
      if (!folge.indexed.any((e) => e.$1 == e.$2)) break;
    }
    return {
      'auftrag': _t(v['auftrag']),
      'regler': [
        for (var i = 0; i < n; i++) {'nr': '${zahlen[i]}', 'ort': orte[i][0], 'name': _t(orte[i][1]), 'text': _t(orte[i][2]), if (wackelt.contains(i)) 'wackelt': true, if (leise.contains(i)) 'leise': true},
      ],
      if (leer > 0)
        'leer': [
          for (final o in orte.skip(n)) {'ort': o[0], 'name': _t(o[1])},
        ],
      'bilder': [for (final i in folge) orte[i][0]].join(','),
      'ganz': _t(r.pick(v['ganz']! as List)),
      'ende': _t(r.pick(v['ende']! as List)),
    };
  }

  /// Ein Bund mit vier bis neun Schlüsseln und ein bis vier Schlössern. Zu jedem Schloss passt genau einer.
  Json _schluesselbund(Rng r, int s, Json v) {
    final m = const [1, 2, 3, 3, 4][s], n = const [4, 5, 6, 8, 9][s], orte = ([...v['orte']! as List]..shuffleMit(r)).take(m).cast<List<Object?>>().toList(), texte = [...v['schluessel']! as List]..shuffleMit(r);
    final stoffe = [for (final x in Schluesselstoff.values) x.name], griffe = [for (final g in Schluesselgriff.values) if (g != Schluesselgriff.scheibe) g.name]..shuffleMit(r);
    // Immer genau eine Lücke: Dann kann kein Bart mit mehr Lücken zu zwei Schlössern passen.
    const drei = ['101', '011'], vier = ['1011', '1101', '0111'], punkte = ['101', '110', '011', '100', '010', '001'];
    final voll = [for (final b in [...drei, if (s > 0) ...vier]) ('voll', b)]..shuffleMit(r), hohl = [for (final b in [...drei, if (s > 2) ...vier]) ('hohl', b)]..shuffleMit(r), flach = [for (final b in punkte) ('flach', b)]..shuffleMit(r);
    final schloesser = ([voll[0], if (m > 1) s > 1 ? hohl[0] : voll[1], if (m > 2) r.nextInt(2) == 0 ? flach[0] : voll[1], if (m > 3) hohl[1]])..shuffleMit(r);
    bool geht((String, String) k, (String, String) x) {
      if (k.$1 != x.$1) return false;
      if (k.$1 == 'flach') return k.$2 == x.$2;
      if (k.$2.length != x.$2.length) return false;
      for (var i = 0; i < k.$2.length; i++) {
        if (x.$2[i] == '0' && k.$2[i] == '1') return false;
      }
      return true;
    }

    // Erst was fast passt, dann der Rest.
    final fremde = [
      for (final b in const ['111', '1111', '11', '1']) ...[('voll', b), ('hohl', b)],
      ...voll,
      ...hohl,
      ...flach,
    ].where((k) => !schloesser.any((x) => geht(k, x))).toList()..shuffleMit(r);
    final nah = [for (final k in fremde) if (schloesser.any((x) => x.$1 == k.$1 && x.$2.length == k.$2.length)) k], andere = [for (final k in fremde) if (!nah.contains(k)) k];
    final bund = <((String, String), int?)>[for (final (i, x) in schloesser.indexed) (x, i), for (final k in [...nah.take(2 + s), ...andere, ...nah.skip(2 + s)].take(n - m)) (k, null)]..shuffleMit(r);
    final farben = [for (final _ in schloesser) r.pick(stoffe)], lang = [for (var i = 0; i < n; i++) 12 + (i * 14) ~/ math.max(1, n - 1)]..shuffleMit(r);
    return {
      'auftrag': _t(v['auftrag']),
      'schloesser': [
        for (final (i, x) in schloesser.indexed)
          {'ort': orte[i][0], 'name': _t(orte[i][1]), 'auf': _t(orte[i][2]), 'stoff': farben[i], 'stiel': x.$1, 'bart': x.$2, 'gang': r.pick(Schlossgang.values).name},
      ],
      'schluessel': [
        for (final (i, (k, zu)) in bund.indexed)
          {
            'griff': k.$1 == 'flach' && i.isEven ? 'scheibe' : griffe[i % griffe.length],
            // Am Anfang verrät noch die Farbe, wohin er gehört.
            'stoff': zu != null && s < 2 ? farben[zu] : r.pick(stoffe),
            'stiel': k.$1,
            'bart': k.$2,
            'lang': lang[i],
            if (r.nextInt(3) == 0) 'blank': true,
            'text': _t(texte[i]),
          },
      ],
      'ganz': _t(r.pick(v['ganz']! as List)),
      'ende': _t(r.pick(v['ende']! as List)),
    };
  }

  /// Drei bis sechs Sicherungen in einem Haus, das es noch nie gab.
  Json _hausstrom(Rng r, int s, Json v) {
    final n = const [3, 4, 5, 5, 6][s], alle = ([...v['geraete']! as List]..shuffleMit(r)).take(n).cast<List<Object?>>().toList(), haus = [for (final g in alle) '${g[0]}'];
    // Im Haus steht nichts in derselben Reihenfolge wie im Kasten.
    haus.add(haus.removeAt(0));
    final raeume = [for (var i = 0; i < n; i++) haus[(i * (n == 5 ? 2 : 1)) % n]], z = r.pick(alle);
    return {
      'auftrag': _t(v['auftrag']),
      'leitungen': [
        for (final g in alle) {'geraet': g[0], 'name': _t(g[1]), 'zettel': _t(r.pick(g[2]! as List)), 'aus': _t(g[3])},
      ],
      'haus': raeume.join(','),
      'zuletzt': z[0],
      'frage': _satz(v['frage'], {'A': _t(z[1])}),
      'falsch': _t(r.pick(v['falsch']! as List)),
      'ganz': _t(r.pick(v['ganz']! as List)),
      'ende': _t(r.pick(v['ende']! as List)),
    };
  }

  /// Zwei bis sechs Wörter ohne Ton. Je schwerer, desto mehr davon und desto länger der Satz, den man daraus sagt.
  Json _zeichensprache(Rng r, int s, Json v) {
    final n = const [2, 3, 4, 5, 6][s], lang = const [2, 3, 4, 6, 7][s], alle = [...v['worte']! as List]..shuffleMit(r);
    final worte = alle.take(n).toList(), wer = r.pick(leute.entries.toList());
    final satz = [for (final w in worte) (w as List)[0] as String]..shuffleMit(r);
    // Was zweimal kommt, steht nicht direkt hintereinander.
    for (var i = 0; satz.length < lang; i++) {
      if (satz[i] != satz.last) satz.add(satz[i]);
    }
    return {
      'auftrag': _t(v['auftrag']),
      'wer': wer.key,
      'ort': r.pick(const ['zimmer', 'studio', 'freibad']),
      'zeichen': [
        for (final w in worte.cast<List<Object?>>()) {'id': w[0], 'name': _t(w[1]), 'text': _t(w[2])},
      ],
      'satz': satz.join(','),
      'anfang': _satz(r.pick(v['start']! as List), {'A': wer.value.name}),
      'danach': _satz(r.pick(v['danach']! as List), {'A': wer.value.name}),
      'falsch': [for (final f in ([...v['falsch']! as List]..shuffleMit(r)).take(3)) _t(f)],
      'ganz': _t(r.pick(v['ganz']! as List)),
      'ende': _satz(r.pick(v['ende']! as List), {'A': wer.value.name}),
    };
  }

  Json _verteilen(Rng r, int s, Json v) {
    final n = const [3, 4, 5, 5, 6][s], leer = s > 1, wer = ([...leute.entries]..shuffleMit(r)).take(n).toList(), ist = ([...v['wer']! as List]..shuffleMit(r)).take(n).toList(), taschen = [...v['taschen']! as List]..shuffleMit(r), dank = [...v['dank']! as List]..shuffleMit(r);
    // Auf den mittleren Stufen reden die einen offen und die anderen in Rätseln.
    int wie(int i) => s < 1 ? 0 : (s > 2 ? 1 : i % 2);
    final reihe = [for (var i = leer ? 1 : 0; i < n; i++) i]..shuffleMit(r), stehen = [for (var i = 0; i < n; i++) i]..shuffleMit(r);
    return {
      'auftrag': _t(v['auftrag']),
      'ort': r.pick(const ['tapete', 'holz', 'gewoelbe', 'nacht']),
      'leute': [
        for (final i in stehen) {'wer': wer[i].key, 'name': wer[i].value.name, 'vor': _t((ist[i] as List)[wie(i)]), 'dank': _t(leer && i == 0 ? r.pick(v['leer']! as List) : dank[i % dank.length])},
      ],
      'dinge': [
        for (final (k, i) in reihe.indexed) {'bild': (taschen[k] as List)[0], 'name': _t((taschen[k] as List)[1]), 'wem': wer[i].key, 'text': _t((ist[i] as List)[2]), 'drin': (ist[i] as List)[3]},
      ],
      'anfang': _t(r.pick(v['start']! as List)),
      'falsch': _t(r.pick(v['falsch']! as List)),
      'frage': _t(r.pick(v['frage']! as List)),
      'ende': _satz(r.pick(v['ende']! as List), {'A': wer.last.value.name}),
    };
  }

  /// Zwei bis fünf Geräusche mit Pausen, dazu drei bis fünf Zettel, von denen einer genauso klingt. Je schwerer, desto ähnlicher die anderen.
  Json _mitschrift(Rng r, int s, Json v) {
    final n = const [2, 3, 3, 4, 5][s], zettel = const [3, 3, 3, 4, 4][s], anders = const [2.6, 2.0, 1.5, 1.4, 1.1][s];
    double zehntel(double x) => (x * 10).round() / 10;
    // In Zehntelsekunden: abwechselnd laut und still.
    final folge = <double>[
      for (var i = 0; i < n * 2 - 1; i++) i.isEven ? 1.1 + r.nextInt(s > 2 ? 14 : 24) / 10 : -(1.1 + r.nextInt(9) / 10),
    ];
    bool laut(List<double> f, double t) {
      for (final x in f) {
        if (t < x.abs()) return x > 0;
        t -= x.abs();
      }
      return false;
    }

    double abstand(List<double> a, List<double> b) {
      double dauer(List<double> f) => f.fold(0.0, (n, x) => n + x.abs());
      final lang = math.max(dauer(a), dauer(b));
      var weg = 0.0;
      for (var t = 0.05; t < lang; t += 0.1) {
        if (laut(a, t) != laut(b, t)) weg += 0.1;
      }
      return weg;
    }

    final alle = <List<double>>[folge];
    for (var versuch = 0; alle.length < zettel; versuch++) {
      final f = [...folge], art = versuch > 60 ? 3 : r.nextInt(3), i = 1 + 2 * r.nextInt(n - 1), um = (5 + r.nextInt(12)) / 10 * (r.nextInt(2) == 0 ? 1 : -1);
      if (art == 0) {
        // Die Pause kommt früher oder später.
        f[i - 1] += um;
        f[i + 1] -= um;
      } else if (art == 1) {
        // Die Pause ist länger oder kürzer.
        f[i] -= um;
        f[i + 1] -= um;
      } else if (art == 3) {
        // Notfalls dauert etwas einfach länger. Das geht immer.
        final k = r.nextInt(f.length);
        f[k] += f[k].sign * (0.9 + r.nextInt(8) / 10);
      } else {
        // Zwei Geräusche sind vertauscht.
        final k = 2 * r.nextInt(n), merk = f[k];
        f[k] = f[i - 1];
        f[i - 1] = merk;
      }
      if (f.indexed.any((x) => x.$1.isEven ? x.$2 < 0.8 : x.$2 > -0.8)) continue;
      // Findet sich lange nichts, darf es auch etwas ähnlicher sein.
      final genug = versuch > 400 ? 0.4 : math.max(0.8, anders - versuch / 200);
      if (alle.every((x) => abstand(x, f) >= genug)) alle.add([for (final x in f) zehntel(x)]);
    }
    final reihe = [for (var i = 0; i < zettel; i++) i]..shuffleMit(r), tage = ([for (var i = 0; i < 7; i++) i]..shuffleMit(r)).take(zettel).toList()..sort(), treffer = reihe.indexOf(0);
    final quelle = r.pick(v['quellen']! as List) as List, a = {'A': r.pick([for (final l in leute.values) l.name])};
    return {
      'ort': 'wand',
      'motiv': r.pick(v['motive']! as List),
      'klang': quelle[0],
      'folge': [for (final x in folge) zehntel(x)],
      'blaetter': [
        for (final (i, k) in reihe.indexed) {'name': _t((v['tage']! as List)[tage[i]]), 'folge': [for (final x in alle[k]) zehntel(x)]},
      ],
      'ziele': [
        {'blatt': treffer, 'text': _satz(r.pick(v['treffer']! as List), {'T': _t((v['tage']! as List)[tage[treffer]])})},
      ],
      'anfang': _satz(quelle[1], a),
      'dann': _t(r.pick(v['dann']! as List)),
      'ende': _satz(r.pick(v['ende']! as List), a),
    };
  }

  /// Eine Farbe und ein bis drei Schieber. Je schwerer, desto dunkler die Farbe und desto kleiner der Spielraum.
  Json _zwilling(Rng r, int s, Json v) {
    const was = [['akku'], ['schrift'], ['schrift', 'akku'], ['schrift', 'punkt', 'uhr'], ['akku', 'punkt', 'uhr']];
    final a = {'A': r.pick([for (final l in leute.values) l.name])}, dunkel = s == 1 || s == 3 || (s == 4 && r.nextInt(2) == 0), grad = r.nextInt(360);
    // Jeder Schieber fängt weit weg von seinem Ziel an.
    Json schieber(String w) {
      final ziel = 12 + r.nextInt(77);
      return {'was': w, 'von': ziel > 50 ? 4 + r.nextInt(ziel - 34) : 96 - r.nextInt(66 - ziel), 'ziel': ziel};
    }

    return {
      'uhr': '${'${r.nextInt(24)}'.padLeft(2, '0')}:${'${r.nextInt(60)}'.padLeft(2, '0')}',
      'dunkel': dunkel,
      'genau': const [1.3, 1.15, 1.0, 0.85, 0.7][s],
      'farbe': {'grad': grad, 'stark': const [70, 55, 45, 34, 26][s] + r.nextInt(24), if (!dunkel && s < 3) 'von': (grad + 90 + r.nextInt(180)) % 360},
      'akku': 8 + r.nextInt(90),
      'schrift': 45 + r.nextInt(30),
      'punkt': 30 + r.nextInt(30),
      'regler': [for (final w in was[s]) schieber(w)],
      'anfang': _satz(r.pick(v[dunkel ? 'dunkel' : 'start']! as List), a),
      'farbtext': _satz(r.pick(v['farbtext']! as List), a),
      'ende': _satz(r.pick(v['ende']! as List), a),
    };
  }

  /// Ein Monat, zwei oder drei Fundstücke mit einem Rätsel um ihren Tag, und so viele ausradierte Sterne, dass genau ein Tag übrig bleibt.
  Json _wochenplan(Rng r, int s, Json v) {
    final monat = 1 + r.nextInt(12), n = WochenplanSpiel.laenge[monat - 1], ab = r.nextInt(math.min(7, 36 - n)), namen = ([...leute.values.map((l) => l.name)]..shuffleMit(r)).where((x) => x.length <= 10).take(3).toList(), einer = s < 2;
    int wt(int d) => (ab + d - 1) % 7;
    // Der Dienst wechselt alle zwei oder drei Tage, bei den leichten ist immer jemand da.
    final wer = List.filled(n + 1, namen.first);
    if (!einer) {
      for (var d = 1, i = r.nextInt(2); d <= n; i++) {
        for (var k = 2 + r.nextInt(2); k > 0 && d <= n; k--) {
          wer[d++] = namen[i % (s > 3 ? 3 : 2)];
        }
      }
    }
    bool zaehlt(int d) => wt(d) < 6 && wer[d] == namen.first;
    final tag = r.pick([for (var d = 9; d <= n - 8; d++) if (zaehlt(d)) d]);
    final unten = <int>[tag - 2 - r.nextInt(5)], oben = <int>[tag + 2 + r.nextInt(5)];
    if (s > 2) r.nextInt(2) == 0 ? unten.insert(0, math.max(1, unten.first - 1 - r.nextInt(3))) : oben.add(math.min(n, oben.first + 1 + r.nextInt(3)));

    String am(int d) => _satz(v['am'], {'n': _t((v['wievielter']! as List)[d + 7 > n && d > 21 ? 4 : (d - 1) ~/ 7]), 'w': _t((v['wochentage']! as List)[wt(d)])});
    String klein(String t) => t[0].toLowerCase() + t.substring(1);
    // Je schwerer, desto mehr Umwege zu einem Tag.
    String wann(int d) {
      final wege = <String>[if (s < 3) am(d)];
      if (s > 0) {
        for (final w in v['weg']! as List) {
          final um = (w as List)[0] as int, von = d - um;
          if (von < 1 || von > n || (um.abs() == 7 && s < 3)) continue;
          wege.add(_satz(w[1], {'n': _t((v['wievielter']! as List)[von + 7 > n && von > 21 ? 4 : (von - 1) ~/ 7]), 'w': _t((v['wochentage']! as List)[wt(von)])}));
        }
      }
      if (s > 2) {
        final k = 2 + r.nextInt(3);
        if (d - k >= 1 && d + k <= n) wege.add(_satz(v['zwischen'], {'x': _t((v['tage']! as List)[d - k - 1]), 'y': _t((v['tage']! as List)[d + k - 1])}));
      }
      return klein(r.pick(wege));
    }

    final dinge = [...v['funde']! as List]..shuffleMit(r), mitte = r.pick(v['mitte']! as List) as List, a = {'A': namen.first};
    final sterne = {
      for (var d = unten.last; d <= oben.first; d++) if (d != tag && zaehlt(d)) d,
      // Ein paar Sterne mehr, damit man nicht nach ihnen gehen kann.
      for (var i = 0; i < 4 + s; i++) r.pick([for (var d = 1; d <= n; d++) if (d != tag) d]),
    };
    final leer = [for (var d = 1; d <= n; d++) if (d != tag && !sterne.contains(d)) d]..shuffleMit(r);
    return {
      'von': '$monat-1',
      'bis': '$monat-$n',
      'wochentag': ab + 1,
      'auftrag': _satz(mitte[einer ? 2 : 3], a),
      if (!einer) 'wer': namen.first,
      'dienst': [for (var d = 1; d <= n; d++) {'wer': wer[d], 'von': '$monat-$d', 'bis': '$monat-$d'}],
      'sterne': [for (final d in sterne) '$monat-$d'],
      'kritzel': {for (final d in leer.take(3)) '$monat-$d': r.pick(const ['schneemann', 'dackel', 'herz', 'mond', 'fisch', 'krone', 'gesicht'])},
      'stapel': r.pick(const ['schnee', 'laub', 'sand', 'papier']),
      'mitte': {'bild': mitte[0], 'name': _t(mitte[1])},
      'funde': [
        for (final (i, d) in [...unten, ...oben].indexed)
          () {
            final p = {'P': wann(d)}, f = dinge[i] as List;
            return {'name': _t(f[1]), 'bild': f[0], 'tag': '$monat-$d', 'seite': i < unten.length ? 'nach' : 'vor', 'text': _satz(f[2], p), 'falsch': _satz(v['falsch'], p)};
          }(),
      ],
      'stern': _t(r.pick(v['stern']! as List)),
      'anfang': _satz(r.pick(v['start']! as List), a),
      'ende': _satz(r.pick(v['ende']! as List), a),
    };
  }

  /// Drei bis sechs Zettel und eine Maschine mit ein bis drei Macken. Die anderen Maschinen haben fast dieselben.
  Json _schreibprobe(Rng r, int s, Json v) {
    final a = {'A': leute[r.pick(leute.keys.toList())]!.name}, n = const [3, 4, 4, 5, 6][s], m = const [1, 1, 2, 2, 3][s], fremd = s < 4 && r.nextInt(2) == 0;
    final arten = ['fehlt', 'schief', if (s > 0) ...['hoch', 'doppelt'], if (s > 1) ...['voll', 'blass', 'tief']];
    late List<String> texte, geht;
    do {
      texte = [for (final t in ([...v['texte']! as List]..shuffleMit(r)).take(n)) _t(t as List)];
      // Nur Buchstaben, die auf jedem Zettel vorkommen. Punkte und dünne Striche sieht man schlecht.
      geht = [for (final z in 'aeonrstdhu'.split('')) if (texte.every((t) => t.contains(z))) z]..shuffleMit(r);
    } while (geht.length < m + 1);
    String macke(String z, [String? nicht]) => r.pick([for (final x in arten) if (x != nicht && (x != 'voll' || 'aeod'.contains(z))) x]);
    final maschine = {for (final z in geht.take(m)) z: macke(z)};
    // Eine andere Maschine: Eine Macke ist anders, sitzt auf einem anderen Buchstaben oder ist gar nicht da.
    Map<String, String> andere() {
      final x = {...maschine}, z = r.pick(maschine.keys.toList());
      switch (r.nextInt(s == 0 ? 2 : 3)) {
        case 0:
          x[z] = macke(z, maschine[z]);
        case 1:
          x.remove(z);
          final neu = geht[m + r.nextInt(geht.length - m)];
          x[neu] = macke(neu);
        case _:
          x.remove(z);
      }
      return x;
    }

    final eine = r.nextInt(n), schon = <String>{};
    return {
      'maschine': maschine,
      'gesucht': fremd ? 'fremd' : 'hier',
      'auftrag': _t(v[fremd ? 'fremd' : 'hier']! as List),
      if (fremd) 'proben': 1,
      'lack': r.pick(v['lack']! as List),
      'zettel': [
        for (final (i, t) in texte.indexed)
          {
            'text': t,
            if ((i == eine) == fremd)
              'macken': () {
                var x = andere();
                for (var k = 0; k < 20 && !schon.add('$x'); k++) {
                  x = andere();
                }
                return x;
              }(),
          },
      ],
      'anfang': _satz(r.pick(v[fremd ? 'start_fremd' : 'start_hier']! as List), a),
      'ende': _satz(r.pick(v['ende']! as List), a),
    };
  }

  /// Ein Boden aus zwei bis vier Belägen und bis zu fünf Türen. Der gehörte Weg passt nur zu einer Tür hinein und einer hinaus, auch mit Umwegen.
  Json _laufweg(Rng r, int s, Json v) {
    final b = const [6, 6, 7, 7, 7][s], h = const [5, 5, 6, 6, 6][s], n = const [2, 3, 3, 4, 5][s];
    final wer = r.pick(leute.keys.toList()), anderer = r.pick([for (final x in leute.keys) if (x != wer) x]), a = {'A': leute[wer]!.name, 'B': leute[anderer]!.name};
    final namen = ([...v['tueren']! as List]..shuffleMit(r)).take(n).toList();
    while (true) {
      // Jedes Feld gehört zum nächsten Fleck, so entstehen zusammenhängende Böden.
      final arten = s == 0 ? ['p', '.'] : (s == 1 ? [...(['p', 't', 's']..shuffleMit(r)).take(2), '.'] : (['p', 't', 's', '.']..shuffleMit(r)));
      final flecken = [for (var i = 0; i < const [2, 3, 4, 5, 6][s]; i++) (r.nextInt(b), r.nextInt(h), arten[i % arten.length])];
      final feld = [
        for (var y = 0; y < h; y++)
          [
            for (var x = 0; x < b; x++)
              flecken.reduce((p, q) => (p.$1 - x) * (p.$1 - x) + (p.$2 - y) * (p.$2 - y) <= (q.$1 - x) * (q.$1 - x) + (q.$2 - y) * (q.$2 - y) ? p : q).$3,
          ],
      ];
      final ziel = (1 + r.nextInt(b - 2), 1 + r.nextInt(h - 2)), belegt = {ziel};
      bool setze(Feld f, String was) {
        if (f.$1 < 0 || f.$2 < 0 || f.$1 >= b || f.$2 >= h || !belegt.add(f)) return false;
        feld[f.$2][f.$1] = was;
        return true;
      }

      // Türen, oben und unten, nie zwei nebeneinander.
      final rand = [for (final y in [0, h - 1]) for (var x = 0; x < b; x++) (x, y)]..shuffleMit(r), tueren = <Feld>[];
      for (final f in rand) {
        if (tueren.length < n && !tueren.any((t) => t.$2 == f.$2 && (t.$1 - f.$1).abs() < 2)) tueren.add(f);
      }
      if (tueren.length < n) continue;
      for (final (i, f) in tueren.indexed) {
        setze(f, '${i + 1}');
      }
      final neben = [(ziel.$1 + 1, ziel.$2), (ziel.$1 - 1, ziel.$2), (ziel.$1, ziel.$2 - 1)]..shuffleMit(r), dinge = ['S', 'T', 'L', 'K', 'F']..shuffleMit(r);
      if (!neben.any((f) => setze(f, dinge.first))) continue;
      for (var i = 0; i < const [1, 1, 2, 2, 3][s]; i++) {
        setze((r.nextInt(b), r.nextInt(h)), dinge[1 + i]);
      }
      for (var i = 0; i < const [0, 0, 1, 2, 3][s]; i++) {
        setze((r.nextInt(b), 1 + r.nextInt(h - 2)), r.pick(const ['d', 'w', 'g']));
      }
      final szene = <String, Object?>{
        'boden': [for (final z in feld) z.join()],
        'ziel': [ziel.$1, ziel.$2],
        'tueren': [for (final (i, t) in namen.indexed) {'nr': i + 1, 'name': _t(t as List)}],
      };
      final probe = LaufwegSpiel({...szene, 'gehoert': ''}), von = r.pick(probe.tueren), nach = s > 0 && r.nextInt(3) > 0 ? r.pick(probe.tueren) : von;
      void misch(List<Feld> l) => l.shuffleMit(r);
      final hin = probe.kurz(von.feld, ziel, misch: misch), heim = probe.kurz(ziel, nach.feld, misch: misch);
      if (probe.tueren.any((Lauftuer t) => probe.kurz(t.feld, ziel).isEmpty)) continue;
      final gehoert = LaufwegSpiel.hoerbar('${hin.skip(1).map(probe.klangAuf).join()}|${heim.map(probe.klangAuf).join()}'), teile = gehoert.split('|');
      final arten2 = {for (final x in gehoert.split('')) if (x != '|' && x != '.') x};
      if (teile.any((t) => LaufwegSpiel.schritte(t) < 2) || gehoert.length > 15 || arten2.length < const [1, 2, 2, 3, 3][s] || '.'.allMatches(gehoert).length > 1) continue;
      szene['gehoert'] = gehoert;
      final fertig = LaufwegSpiel(szene);
      var wege = 0;
      for (final x in fertig.tueren) {
        for (final y in fertig.tueren) {
          if (fertig.suche(x, y) != null) wege++;
        }
      }
      if (wege != 1) continue;
      return {...szene, 'anfang': _satz(r.pick(v['start']! as List), a), 'ende': _satz(r.pick(v['ende']! as List), a)};
    }
  }

  /// Ein Zimmer, in dem gerade manches gilt und manches nicht. Zu jedem Ding, um das es geht, gibt es eine Regel, die gilt, und eine, die nicht gilt.
  Json _hausordnung(Rng r, int s, Json v) {
    final wer = r.pick(leute.keys.toList()), a = {'A': leute[wer]!.name}, n = const [1, 2, 2, 3, 4][s];
    final wenn = v['wenn']! as Map, ausser = v['ausser']! as Map, fragen = v['fragen']! as Map, auch = v['auchnicht']! as Map, dinge = v['dinge']! as Map, sehen = v['sehen']! as Map;
    // Was man sehen kann: am Anfang wenig, später alles. Das Fenster ist immer da.
    final teile = ['zug', 'uhr', 'tag', 'grad', 'durst', 'tropft']..shuffleMit(r);
    late Json zimmer;
    late Zimmer z;
    late List<String> wahr, falsch;
    do {
      final da = teile.take(const [2, 3, 4, 5, 6][s]).toSet(), himmel = r.pick(const ['sonne', 'mond', 'regen']);
      zimmer = {
        'himmel': himmel,
        if (da.contains('zug')) 'zug': r.nextInt(2) == 0,
        if (da.contains('uhr')) 'uhr': r.nextInt(2) == 0 && himmel != 'mond' ? '12:${10 + r.nextInt(45)}' : '${himmel == 'mond' ? 9 + r.nextInt(2) : 3 + r.nextInt(3)}:${10 + r.nextInt(45)}',
        if (da.contains('tag')) 'tag': r.nextInt(2) == 0 ? 7 : 1 + r.nextInt(6),
        if (da.contains('grad')) 'grad': r.nextInt(2) == 0 ? 4 + r.nextInt(4) : 19 + r.nextInt(5),
        if (da.contains('durst')) 'durst': r.nextInt(2) == 0,
        if (da.contains('tropft')) 'tropft': r.nextInt(2) == 0,
      };
      z = Zimmer(zimmer);
      // Bei Regen sieht man nicht gut, ob es Tag ist. Danach fragt dann keiner.
      final alle = [for (final x in wenn.keys.cast<String>()) if (z.da.contains(Zimmer.zeichen[x]) && !(x == 'tag' && himmel == 'regen')) x]..shuffleMit(r);
      wahr = [for (final x in alle) if (z.gilt(x)) x];
      falsch = [for (final x in alle) if (!z.gilt(x)) x];
    } while (wahr.length < math.min(n, 3) || falsch.length < 2);

    final worum = dinge.keys.cast<String>().toList()..shuffleMit(r), regeln = <Json>[];
    var w = 0, f = 0;
    void regel(String ding, String bedingung, {String? nicht, bool nebenbei = false}) {
      final t = dinge[ding]! as List, satz = _t(t.first as List), an = _t(wenn[bedingung]! as List);
      regeln.add({
        'text': nicht == null ? '$an $satz. ${_t(r.pick(t.sublist(1)) as List)}' : '$an $satz, ${_t(ausser[nicht]! as List)}.',
        'ding': ding,
        'wenn': bedingung,
        'ausser': ?nicht,
        if (nebenbei) 'nebenbei': true,
        'fragen': [_t(fragen[bedingung]! as List), if (nicht != null) _t(auch[nicht]! as List)],
        'gut': _t(r.pick(v['gut']! as List) as List),
      });
    }

    for (final (i, d) in worum.take(n).indexed) {
      final gilt = wahr[w++ % wahr.length], fehlt = falsch[f++ % falsch.length], mit = s >= 3 && i.isEven;
      final andere = [for (final x in falsch) if (Zimmer.zeichen[x] != Zimmer.zeichen[gilt]) x], auchwahr = [for (final x in wahr) if (Zimmer.zeichen[x] != Zimmer.zeichen[gilt]) x];
      regel(d, gilt, nicht: mit && andere.isNotEmpty ? r.pick(andere) : null);
      // Die zweite Regel zum selben Ding scheitert an der Bedingung oder erst an der Ausnahme.
      if (mit && auchwahr.isNotEmpty) {
        regel(d, gilt, nicht: r.pick(auchwahr));
      } else {
        regel(d, fehlt);
      }
    }
    if (s >= 2) regel(worum[n], r.pick(wahr), nebenbei: true);
    final unsinn = r.pick(v['unsinn']! as List) as List;
    regeln.add({'text': _t(unsinn[0] as List), 'nein': _t(unsinn[1] as List)});
    regeln.shuffleMit(r);
    final nummern = ([for (var i = 2; i < 99; i++) i]..shuffleMit(r)).take(regeln.length).toList()..sort();
    String blick(bool? x, String ja, String nein) => _t(sehen[x ?? false ? ja : nein]! as List);
    final da = {for (final x in regeln) ?x['ding'] as String?};
    return {
      'wer': wer,
      'zimmer': zimmer,
      'regeln': [for (final (i, x) in regeln.indexed) {'nr': nummern[i], ...x}],
      'wirkt': true,
      'sehen': {
        'fenster': _t(sehen[zimmer['himmel']]! as List),
        if (z.zug != null) 'streifen': blick(z.zug, 'zug', 'ruhe'),
        if (z.uhr != null) 'uhr': blick(z.gilt('mittag'), 'mittag', 'vorbei'),
        if (z.tag != null) 'kalender': blick(z.gilt('sonntag'), 'sonntag', 'werktag'),
        if (z.grad != null) 'thermometer': blick(z.gilt('kaelte'), 'kaelte', 'warm'),
        if (z.durst != null) 'pflanze': blick(z.durst, 'durst', 'satt'),
        if (z.tropft != null) 'decke': blick(z.tropft, 'tropft', 'trocken'),
        for (final x in da) if (x != 'fenster') x: _t(sehen[x]! as List),
        'person': _satz(sehen['person']! as List, a),
      },
      for (final x in const ['stimmtnicht', 'falschding', 'falschzeichen']) x: [for (final t in v[x]! as List) _t(t as List)],
      'anfang': _satz(r.pick(v['start']! as List), a),
      'ende': _satz(r.pick(v['ende']! as List), a),
    };
  }

  /// Ein bis vier Dinge, die nur für einen Augenblick seltsam sind. Je höher die Stufe, desto kürzer.
  Json _handyfoto(Rng r, int s, Json v) {
    final wer = (leute.keys.toList()..shuffleMit(r)).take(3).toList(), a = {'A': leute[wer[0]]!.name, 'B': leute[wer[1]]!.name, 'C': leute[wer[2]]!.name};
    final seltsam = v['seltsam']! as Map, normal = v['normal']! as Map, arten = seltsam.keys.cast<String>().toList()..shuffleMit(r), n = const [1, 2, 3, 3, 4][s], breit = const [34, 26, 20, 15, 11][s];
    (int, int) wann(String art) {
      // Hinten ist es am Anfang noch dunkel, und eine schwere Tasche bleibt schwer.
      if (art == 'tasche') return (34 + r.nextInt(20), 100);
      final ab = art == 'glitzer' ? 40 : 6;
      final von = ab + r.nextInt(94 - ab - breit);
      return (von, von + breit);
    }

    return {
      'vorn': wer.take(2).toList(),
      'hinten': wer[2],
      'mantel': '#${r.pick(v['maentel']! as List)}',
      'uhrzeit': '${20 + r.nextInt(4)}:${10 + r.nextInt(50)}',
      'dinge': [
        for (final art in ['finger', 'umschlag', 'gesicht', 'daumen', ...arten.skip(n).where((x) => x != 'glitzer').take(const [2, 3, 3, 4, 4][s])]) {'art': art, 'text': _satz(normal[art]! as List, a)},
        for (final art in arten.take(n))
          if (wann(art) case (final von, final bis)) {'art': art, 'text': _satz(r.pick(seltsam[art]! as List) as List, a), 'von': von, 'bis': bis, 'seltsam': true},
      ],
      'anfang': _satz(r.pick(v['start']! as List), a),
      'ende': _satz(r.pick(v['ende']! as List), a),
    };
  }

  /// Drei bis sechs Zeilen auf der Quittung, manche doppelt, und ein Kostüm, das niemand geliehen hat.
  Json _kleiderstange(Rng r, int s, Json v) {
    final zeilen = const [3, 4, 5, 5, 6][s], doppelt = const [0, 0, 1, 2, 2][s], a = {'A': leute[r.pick(leute.keys.toList())]!.name};
    final wahl = ([...v['kostueme']! as List]..shuffleMit(r)).take(zeilen + 1).cast<List>().toList(), zwei = ([for (var i = 0; i < zeilen; i++) i]..shuffleMit(r)).take(doppelt).toSet();
    Json schild(int i, int notiz) => {'was': wahl[i][0], 'name': _t(wahl[i][1] as List), 'text': _t(wahl[i][4 + notiz] as List), if (i < zeilen) 'zu': i};
    return {
      'kopf': _t(r.pick(v['kopf']! as List) as List),
      'zeilen': [
        for (var i = 0; i < zeilen; i++) {'text': _t(wahl[i][zwei.contains(i) ? 3 : 2] as List), if (zwei.contains(i)) 'zahl': 2},
      ],
      'schilder': [
        for (var i = 0; i <= zeilen; i++)
          if (zwei.contains(i)) ...[schild(i, 0), schild(i, 1)] else schild(i, r.nextInt(2)),
      ]..shuffleMit(r),
      'anfang': _satz(r.pick(v['start']! as List), a),
      'ende': _satz(r.pick(v['ende']! as List), a),
    };
  }

  /// Drei bis sechs Tücher und zwei bis vier Zettel, die zusammen nur zu einem passen.
  Json _tuchprobe(Rng r, int s, Json v) {
    final viele = const [3, 4, 5, 6, 6][s], n = const [2, 2, 3, 3, 4][s], a = {'A': leute[r.pick(leute.keys.toList())]!.name}, pool = v['saetze']! as Json;
    while (true) {
      final tuecher = ([...v['tuecher']! as List]..shuffleMit(r)).take(viele).cast<List>().toList(), wahl = ([...Tuchgefuehl.values]..shuffleMit(r)).take(n).toList();
      final arten = [for (final t in tuecher) Tuchart.values.byName('${t[0]}')], das = r.pick(arten);
      if (arten.where((x) => wahl.every((g) => x.wie(g) == das.wie(g))).length != 1) continue;
      // Kein Zettel darf das Tuch schon allein verraten, solange es anders geht.
      if (s > 0 && s < 4 && wahl.any((g) => arten.where((x) => x.wie(g) == das.wie(g)).length == 1)) continue;
      return {
        'tuecher': [for (final t in tuecher) {'art': t[0], 'name': _t(t[1] as List)}],
        'saetze': [
          for (final g in wahl..sort((a, b) => a.index - b.index)) {'gefuehl': g.name, 'soll': das.wie(g), 'text': _t(r.pick((pool[g.name]! as Json)[das.wie(g)]! as List) as List)},
        ],
        'anfang': _satz(r.pick(v['start']! as List), a),
        'ende': _satz(r.pick(v['ende']! as List), a),
      };
    }
  }

  /// Drei bis sechs Kastanienfiguren und zwei bis vier Sätze, die zusammen nur zu einer passen.
  Json _kastanien(Rng r, int s, Json v) {
    final viele = const [3, 4, 5, 6, 6][s], n = const [2, 3, 3, 4, 4][s], a = {'A': leute[r.pick(leute.keys.toList())]!.name}, pool = v['saetze']! as Json;
    const proben = [Kastanienprobe.kopf, Kastanienprobe.kippen, Kastanienprobe.licht, Kastanienprobe.rufen];
    while (true) {
      final figuren = ([...v['figuren']! as List]..shuffleMit(r)).take(viele).cast<List>().toList(), wahl = ([...proben]..shuffleMit(r)).take(n).toList();
      final arten = [for (final f in figuren) Kastanienart.values.byName('${f[0]}')], wer = r.pick(arten);
      bool passt(Kastanienart x, List<Kastanienprobe> w) => w.every((p) => x.tut(p) == wer.tut(p));
      // Es muss genau eine übrig bleiben, und kein Satz darf überflüssig sein.
      if (arten.where((x) => passt(x, wahl)).length != 1 || s > 0 && wahl.every((p) => arten.where((x) => x.tut(p) == wer.tut(p)).length == 1)) continue;
      return {
        'figuren': [for (final f in figuren) {'art': f[0], 'name': _t(f[1] as List)}],
        'saetze': [
          for (final p in wahl) {'probe': p.name, 'soll': wer.tut(p), 'text': _t(r.pick((pool[p.name]! as Json)[wer.tut(p)]! as List) as List)},
        ],
        'anfang': _satz(r.pick(v['start']! as List), a),
        'ende': _satz(r.pick(v['ende']! as List), a),
      };
    }
  }

  /// Zwei bis fünf alte Papiere, jedes mit etwas anderem abgetrennt. Erst weiter oben liegt auch Ähnliches im Kasten.
  Json _kantenprobe(Rng r, int s, Json v) {
    final n = const [2, 2, 3, 4, 5][s], viele = const [3, 4, 5, 6, 6][s], a = {'A': leute[r.pick(leute.keys.toList())]!.name};
    final leicht = ['schere', 'hand', 'zacken', 'wasser', 'gebiss', 'fisch']..shuffleMit(r);
    final alle = ['schere', 'messer', 'lineal', 'hand', 'falz', 'wasser', 'zacken', 'kranich', 'fisch', 'stick', 'gebiss']..shuffleMit(r);
    final werkzeuge = (s < 2 ? leicht : alle).take(viele).toList(), papiere = [...v['papiere']! as List]..shuffleMit(r), womit = [...werkzeuge]..shuffleMit(r);
    return {
      'werkzeuge': werkzeuge,
      'kanten': [
        for (final (i, p) in papiere.cast<List>().take(n).indexed) {'art': womit[i], 'name': _t(p[0] as List), 'zeile': _t(p[1 + r.nextInt(p.length - 1)] as List)},
      ],
      'anfang': _satz(r.pick(v['start']! as List), a),
      'ende': _satz(r.pick(v['ende']! as List), a),
    };
  }

  /// Drei bis sechs Geräusche an einem Abend. Von einer Minute an hat das Gerät nichts mehr gehört.
  Json _laermstreifen(Rng r, int s, Json v) {
    final n = const [3, 4, 4, 5, 6][s], fehlen = const [1, 2, 2, 3, 3][s], echos = const [0, 0, 1, 2, 3][s], a = {'A': leute[r.pick(leute.keys.toList())]!.name};
    final stunde = r.pick(v['stunden']! as List) as List, minuten = v['minuten']! as List, zeiten = v['zeiten']! as List, taub = r.nextInt(4) + 2.6;
    // Jede Form nur einmal, sonst wüsste man nicht, welcher Zacken wem gehört.
    final formen = <Object?>{}, alle = [...v['laute']! as List]..shuffleMit(r);
    final gewaehlt = [
      for (final l in alle.cast<List>())
        if (formen.length < n && formen.add(l[2])) l,
    ];
    final vorher = [for (var m = -8; m < taub - 0.5; m++) m]..shuffleMit(r), nachher = [for (var m = (taub + 0.5).ceil(); m <= 13; m++) m]..shuffleMit(r);
    final laute = <Json>[
      for (final (i, l) in gewaehlt.indexed)
        () {
          final m = i < fehlen ? nachher.removeLast() : vorher.removeLast();
          final zeit = _satz(zeiten[m < 0 ? 0 : (m == 0 ? 1 : 2)] as List, {'was': _t(l[5] as List), 'h': _t(stunde[1] as List), if (m != 0) 'm': _t(minuten[m.abs() - 1] as List)});
          return {'bild': l[0], 'geste': l[1], 'form': l[2], 'klang': l[3], 'name': _t(l[4] as List), 'zettel': zeit, 'minute': m, if (i < fehlen) 'fehlt': true};
        }(),
    ]..shuffleMit(r);
    final fremd = ['zacken', 'niesen', 'kichern', for (final l in alle.cast<List>()) if (!formen.contains(l[2])) l[2]]..shuffleMit(r);
    return {
      'uhr': int.parse('${stunde[0]}'),
      'von': -10,
      'bis': 16,
      'anfangs': 0,
      'taub': [taub, 14.4],
      'laute': laute,
      'echos': [for (var i = 0; i < echos; i++) {'laut': i, 'minute': vorher.removeLast()}],
      'andere': [
        for (final f in fremd.take(math.min(const [2, 3, 3, 4, 4][s], vorher.length))) {'form': f, 'minute': vorher.removeLast()},
        {'form': r.pick(fremd), 'minute': 15},
      ],
      'anfang': _satz(r.pick(v['start']! as List), a),
      'ende': _satz(r.pick(v['ende']! as List), a),
    };
  }

  /// Ein Koffer, der ganz voll wird. Erst liegt alles darin, dann wird es ausgepackt.
  Json _packen(Rng r, int s, Json v) {
    final (b, h) = const [(5, 4), (5, 5), (6, 5), (7, 5), (7, 6)][s];
    final nein = const [0, 1, 1, 2, 2][s], a = {'A': leute[r.pick(leute.keys.toList())]!.name};
    final weg = ([...v['nein']! as List]..shuffleMit(r)).take(nein).cast<List>().toList(), gern = {for (final x in (v['sagt']! as List).cast<List>()) x[0]: x[1]}, farben = v['farben']! as Json;
    // Was nicht mitdarf, soll man nicht mit etwas verwechseln, das mitmuss.
    final auswahl = {...Packform.alle.keys}..removeAll(['leuchter', 'pudding', 'rechnung', for (final x in weg) x[0]]);
    var kleine = const [4, 4, 3, 3, 2][s];
    late List<({String was, int x, int y, int dreh})> voll;
    for (var i = 0; ; i++) {
      final f = PackSpiel.fuelle(r.nextInt, b, h, kleine: kleine, ab: s < 2 ? 2 : 3, auswahl: auswahl);
      if (f != null) {
        voll = f;
        break;
      }
      if (i % 6 == 5) kleine++;
    }
    final klein = ['apfel', 'wecker', 'ente', 'ball', for (var i = 0; i < 12; i++) 'socken']..shuffleMit(r);
    final dinge = [
      for (final (i, x) in voll.indexed)
        {
          'was': x.was == 'klein' ? klein[i] : x.was,
          'dreh': x.was == 'klein' ? 0 : r.nextInt(4),
          if (farben[x.was] case final List f) 'farbe': r.pick(f),
          if (gern[x.was == 'klein' ? klein[i] : x.was] case final List t) 'text': _t(t),
          'wo': [x.x, x.y, x.dreh],
        },
      for (final x in weg) {'was': x[0], 'nein': true, 'text': _t(x[1]), 'dreh': 0},
    ]..shuffleMit(r);
    return {'auftrag': _t((v['frage']! as List)[nein]), 'breite': b, 'hoehe': h, 'zettel': a['A'], 'dinge': dinge, 'anfang': _satz(r.pick(v['start']! as List), a), 'ende': _satz(r.pick(v['ende']! as List), a)};
  }

  /// Acht bis achtzehn Leute auf einem vergilbten Bild. Manche tragen den richtigen Stoff in der falschen Farbe, andere umgekehrt.
  Json _stofflupe(Rng r, int s, Json v) {
    final a = {'A': leute[r.pick(leute.keys.toList())]!.name}, n = const [8, 10, 12, 15, 18][s], wie = const [1, 2, 2, 3, 3][s];
    final stoffe = ([...v['stoffe']! as List]..shuffleMit(r)).take(const [4, 5, 6, 6, 6][s]).cast<List>().toList(), farben = [...v['farben']! as List]..shuffleMit(r);
    final namen = [...v['namen']! as List]..shuffleMit(r), stoff = stoffe.first, farbe = farben.first as List;
    const haut = ['#f2dcc4', '#e9c7a5', '#d9a983', '#c28f68', '#a06f4a', '#7a5136'], haar = ['#16110e', '#3b2a20', '#6b4a2e', '#9a7a52', '#c9a35a', '#b9b4aa', '#8a4a2a'];
    Json mensch(int i, List st, List fa, {bool gesucht = false}) => {
      'name': namen[i],
      'stueck': r.pick((st[4] as String).split(',')),
      'stoff': st[0],
      'farbe': fa[1],
      'unter': r.pick(const ['ece6d8', 'ddd6c6', 'cfd4d6']),
      'look': {
        'skin': r.pick(haut),
        'hair': r.pick(haar),
        'hat': r.nextInt(5) == 0 ? 'bun' : 'none',
        'build': r.pick(const ['slim', 'normal', 'normal', 'broad', 'small', 'tall']),
        'gender': r.pick(const ['w', 'm', 'd']),
      },
      if (r.nextInt(9) == 0) 'tut': 'schlaeft',
      if (gesucht) 'gesucht': true,
    };
    final bild = [for (var i = 0; i < wie; i++) mensch(i, stoff, farbe, gesucht: true)];
    for (var i = wie; i < n; i++) {
      // Abwechselnd stimmt nur der Stoff oder nur die Farbe, der Rest ist bunt.
      final andererStoff = stoffe[1 + r.nextInt(stoffe.length - 1)], andereFarbe = farben[1 + r.nextInt(farben.length - 1)] as List;
      bild.add(switch ((i - wie) % 3) { 0 => mensch(i, stoff, andereFarbe), 1 => mensch(i, andererStoff, farbe), _ => mensch(i, andererStoff, andereFarbe) });
    }
    final wort = _t(farbe[0]), f = {'F': sprache == 'de' ? '$wort${stoff[3]}' : wort, 'S': _t(stoff[2])};
    return {
      'auftrag': _satz((v['frage']! as List)[wie - 1], f),
      'zettel': _t(r.pick(v['zettel']! as List)),
      'proben': [for (final x in stoffe..shuffleMit(r)) {'name': _t(x[1]), 'stoff': x[0], 'farbe': const {'leder': 'a9825a', 'daune': 'b9bcc0', 'cord': 'c9b48e'}[x[0]] ?? 'd9cfb8'}],
      'leute': bild..shuffleMit(r),
      'anfang': _satz(r.pick(v['start']! as List), a),
    };
  }

  /// Drei bis sechs Rechnungen, auf einer steht zu wenig als bezahlt.
  Json _kurbelrechner(Rng r, int s, Json v) {
    final a = {'A': leute[r.pick(leute.keys.toList())]!.name}, waren = [...v['waren']! as List]..shuffleMit(r), n = const [3, 4, 4, 5, 6][s], falsch = r.nextInt(n);
    final zettel = <Json>[];
    for (var i = 0; i < n; i++) {
      final [List titel, List ware, int von, int bis] = waren[i] as List;
      final (ab, auf) = const [(2, 6), (3, 12), (11, 25), (12, 48), (21, 125)][s];
      // Oben hat die Maschine fünf Stellen, mehr darf auch die Summe nicht haben.
      var preis = von + r.nextInt(bis - von + 1);
      preis -= preis % const [10, 5, 1, 1, 1][s];
      final stueck = ab + r.nextInt(math.max(1, math.min(auf, 99999 ~/ preis) - ab + 1)), summe = stueck * preis;
      zettel.add({'titel': _t(titel), 'ware': _t(ware), 'stueck': stueck, 'preis': preis, 'bezahlt': i == falsch ? _zuWenig(r, summe, s) : summe});
    }
    return {
      'komma': 2,
      'geld': '€',
      'farbe': r.pick(const ['1F4A44', '2C2C34', '3A2F4C', '4A3222', '27405C']),
      'zettel': zettel,
      'anfang': _satz(r.pick(v['start']! as List), a),
      'stimmt': _satz(r.pick(v['stimmt']! as List), a),
      'fehlt': _satz(r.pick(v['fehlt']! as List), a),
      'ganz': _satz(r.pick(v['ganz']! as List), a),
    };
  }

  /// Zuerst fehlen ein paar Cent hinten. Später sind zwei Ziffern vertauscht, dann sieht man es an der letzten nicht mehr.
  int _zuWenig(Rng r, int summe, int s) {
    if (s >= 3) {
      final z = '$summe'.split(''), tausch = [
        for (var i = 0; i < z.length - 2; i++)
          if (z[i].compareTo(z[i + 1]) > 0 && (i > 0 || z[1] != '0')) i,
      ];
      if (tausch.isNotEmpty) {
        final i = r.pick(tausch), weg = z[i];
        z[i] = z[i + 1];
        z[i + 1] = weg;
        return int.parse(z.join());
      }
    }
    final weg = r.pick(const [[10, 20, 50], [5, 10, 15], [1, 2, 3, 7], [10, 20, 30], [10, 20, 100]][s]);
    return weg < summe ? summe - weg : summe - 1;
  }

  /// Drei bis sechs halbe Sätze aus einer Runde.
  Json _haelften(Rng r, int s, Json v) {
    final a = {'A': leute[r.pick(leute.keys.toList())]!.name}, runde = [...r.pick(v['saetze']! as List) as List]..shuffleMit(r);
    return {
      'saat': r.nextInt(1000),
      'schrift': r.pick(const ['hand', 'hand', 'maschine']),
      'paare': [
        for (final satz in runde.take(const [3, 4, 5, 6, 6][s]))
          if ((satz as List)[sprache == 'de' ? 0 : 1] case [final String links, final String rechts]) {'links': links, 'rechts': rechts},
      ],
      'anfang': _satz(r.pick(v['start']! as List), a),
      'falsch': _satz(r.pick(v['falsch']! as List), a),
      'ganz': _satz(r.pick(v['ganz']! as List), a),
    };
  }

  /// Ein Satz in drei, vier oder sechs Stücken. Ab der dritten Stufe kommt der Fächer dazu, und zuletzt sind seine Farben fast gleich.
  Json _kerbzettel(Rng r, int s, Json v) {
    final satz = r.pick(v[const ['drei', 'vier', 'vier', 'sechs', 'sechs'][s]]! as List) as List, worte = (satz[sprache == 'de' ? 0 : 1] as List).cast<String>(), a = {'A': leute[r.pick(leute.keys.toList())]!.name};
    final alle = [for (var j = 1881 + r.nextInt(12); j < 1990; j += 9 + r.nextInt(12)) j]..shuffleMit(r), jahre = [...(alle.take(const [0, 0, 3, 4, 6][s]).toList()..sort()), 0], ganz = sprache == 'de' ? '„${worte.join(' ')}“' : '“${worte.join(' ')}”';
    // Höchstens drei Funde, und der letzte ist von heute.
    final funde = [...([...jahre]..removeLast()..shuffleMit(r)).take(2), 0];
    final wann = [...funde, for (var i = funde.length; i < worte.length; i++) r.pick(funde)]..shuffleMit(r);
    return {
      if (s > 1) 'auftrag': _t(v['jahr']! as List),
      'spalten': worte.length == 6 ? 3 : worte.length,
      if (s == 0) 'gerade': true,
      'saat': r.nextInt(1000),
      if (s > 1) 'jahre': jahre.join(','),
      'stuecke': [
        for (final (i, w) in worte.indexed) {'text': w, if (s > 1) 'jahr': wann[i]},
      ],
      'anfang': _satz(r.pick(v['start']! as List), a),
      'ganz': ganz,
      if (s > 1) 'zuerst': _satz(r.pick(v['zuerst']! as List), a),
      if (s > 1) 'zuletzt': ganz,
    };
  }

  /// Vom leichten Umriss zum schweren, und in den oberen Stufen ist die Linie an einigen Stellen verwischt.
  Json _scherenschnitt(Rng r, int s, Json v) {
    final motive = v['motive']! as Json, ids = motive.keys.toList(), m = ids[math.min(ids.length - 1, s + r.nextInt(3))], a = {'A': leute[r.pick(leute.keys.toList())]!.name}, schluss = _satz(r.pick(motive[m]! as List), a);
    return {
      'motiv': m,
      if (s > 1) 'luecken': s + 1,
      'anfang': _satz(r.pick(v['start']! as List), a),
      'abgesetzt': _satz(r.pick(v['abgesetzt']! as List), a),
      'glatt': schluss,
      'kerben': schluss,
    };
  }

  /// Eine Karte mit Wegen, die einander nicht zu nahe kommen, und Orten dazwischen. Ein Zeichen der Legende gibt es darauf nicht.
  Json _landkarte(Rng r, int s, Json v) {
    final alle = v['zeichen']! as Json, n = const [4, 5, 5, 6, 7][s], a = {'A': leute[r.pick(leute.keys.toList())]!.name};
    String punkt(Offset o) => '${o.dx.toStringAsFixed(1)},${o.dy.toStringAsFixed(1)}';
    // Drei Bänder von oben nach unten: In jedem läuft höchstens eine Linie, so kreuzen sie sich nicht.
    for (;;) {
      final arten = ([...alle.keys]..shuffleMit(r)).take(n).toList(), fehlt = r.pick(arten), ort = Offset(12 + r.nextDouble() * 40, 46 + r.nextDouble() * 4);
      final linien = [for (final x in arten) if (Zeichen.linien.contains(x) && x != fehlt) x], stellen = [for (final x in arten) if (!Zeichen.linien.contains(x) && x != fehlt) x];
      if (linien.isEmpty || linien.length > 3 || stellen.isEmpty) continue;
      final baender = [0, 1, 2]..shuffleMit(r), wo = <String, String>{}, belegt = <Zeichen>[];
      for (final (i, x) in linien.indexed) {
        final mitte = 24.0 + baender[i] * 10.5, rechts = r.nextInt(2) == 0, m = 4 + r.nextInt(2);
        final p = [for (var k = 0; k <= m; k++) Offset(4 + 56 * k / m, mitte + (r.nextDouble() - 0.5) * 6)];
        wo[x] = (rechts ? p : p.reversed.toList()).map(punkt).join(';');
        belegt.add(Zeichen({'id': x, 'art': x, 'wo': wo[x]}));
      }
      final orte = <Offset>[];
      bool passt(Offset o, double weit) => belegt.every((b) => b.abstand(o) > weit) && orte.every((x) => (x - o).distance > 11) && ((o - ort).dy.abs() > 8 || (o - ort).dx.abs() > 14);
      var gut = belegt.every((b) => b.abstand(ort) > 3);
      for (final x in stellen) {
        final wieviele = x == 'ente' || s == 0 ? 1 : 1 + r.nextInt(2), hier = <Offset>[];
        for (var i = 0; i < 160 && hier.length < wieviele; i++) {
          final o = x == 'ente' ? Offset(12 + r.nextDouble() * 40, 26 + r.nextDouble() * 23) : Offset(6 + r.nextDouble() * 52, 21 + r.nextDouble() * 31);
          if (!passt(o, x == 'ente' ? 6.6 : 4.6)) continue;
          hier.add(o);
          orte.add(o);
        }
        gut = gut && hier.isNotEmpty;
        wo[x] = hier.map(punkt).join(';');
      }
      if (!gut) continue;
      return {
        'samen': r.nextInt(900),
        'ort': '${punkt(ort)},${_t(r.pick(v['orte']! as List))}',
        'wald': [for (var i = 0; i < 2 + r.nextInt(2); i++) '${punkt(Offset(6 + r.nextDouble() * 52, 22 + r.nextDouble() * 30))},${6 + r.nextInt(6)}'].join(';'),
        'wort': _t(r.pick(v['woerter']! as List)),
        'zeichen': [
          for (final x in arten..shuffleMit(r))
            {
              'id': x,
              'art': x,
              if (x != fehlt) 'wo': wo[x],
              'text': _t((alle[x]! as Json)['text']),
              if (x != fehlt) 'da': _t(r.pick((alle[x]! as Json)['da']! as List)),
            },
        ],
        'anfang': _satz(r.pick(v['start']! as List), a),
        'rest': _satz(r.pick(v['rest']! as List), a),
        'nirgends': _t(v['nirgends']),
        'fetzen': _t(v['fetzen']),
      };
    }
  }

  Json _drahtschatten(Rng r, int s, Json v) {
    final motive = [...(v['motive']! as Json).entries]..shuffleMit(r);
    return {
      'ordnen': false,
      'figuren': [
        for (final m in motive.take(const [1, 2, 3, 4, 5][s])) {'id': m.key, 'motiv': m.key, 'text': _t(m.value)},
      ],
    };
  }

  Json _blindekuh(Rng r, int s, Json v) {
    final alle = (v['gaeste']! as Json).cast<String, Json>(), wer = [...alle.keys]..shuffleMit(r), n = const [3, 3, 4, 5, 6][s];
    return {
      'gaeste': [
        for (final id in wer.take(n))
          {
            'id': id,
            'text': _t(alle[id]!['text']),
            'klang': alle[id]!['klang'],
            'zeilen': [for (final sinn in const ['horchen', 'hand', 'aermel']) _t(r.pick(alle[id]![sinn]! as List))],
            'pech': _t(alle[id]!['pech']),
            'antwort': _t(alle[id]!['antwort']),
          },
      ],
      'auch': wer.skip(n).take(const [0, 2, 2, 3, 2][s]).toList(),
    };
  }

  Json _klopfen(Rng r, int s, Json v) {
    final alle = [...v['gespraeche']! as List]..shuffleMit(r);
    return {
      'schritte': [
        for (final g in alle.take(const [1, 1, 2, 2, 3][s]).cast<List<Object?>>()) ...[
          {'hoer': _t((g[0]! as List)[0]), 'text': _t((g[0]! as List)[1])},
          {
            'worte': [for (final (i, w) in (g[1]! as List).cast<List<Object?>>().indexed) {'wort': _t(w[0]), 'text': _t(w[1]), if (i == 0) 'gut': true}]..shuffleMit(r),
          },
        ],
      ],
    };
  }

  Json _sterne(Rng r, int s, Json v) {
    final bilder = (v['bilder']! as Map).cast<String, List<Object?>>(), pol = v['pol']! as List;
    final namen = [...bilder.keys]..shuffleMit(r);
    // Der Kleine Wagen ist blass, den findet man erst mit etwas Übung.
    if (s < 3) namen.remove('kleiner_wagen');
    final richtung = r.pick(const ['nord', 'ost', 'sued', 'west']);
    return {
      'nord': r.nextInt(8) * 45,
      'schritte': [
        for (final b in namen.take(const [1, 2, 2, 3, 4][s])) {'bild': b, 'name': _t(bilder[b]![0]), 'text': _t(bilder[b]![1])},
        if (s > 1) {'pol': true, 'name': _t(pol[0]), 'text': _t(pol[1])},
        if (s > 2) {'richtung': richtung, 'name': _t((v['richtungen']! as Map)[richtung]), 'text': _t(v['richtung']), 'warum': _t(v['warum'])},
      ],
    };
  }

  Json _abdruck(Rng r, int s, Json v) {
    final namen = [...leute.keys]..shuffleMit(r);
    final karten = namen.take(const [3, 3, 4, 5, 6][s]).toList(), n = const [1, 2, 2, 3, 3][s];
    final taeter = [...karten]..shuffleMit(r);
    // Ab der dritten Stufe war manchmal jemand da, den die Kartei nicht kennt.
    final fremd = s > 1 && r.nextInt(5) < 2 ? r.nextInt(n) : -1;
    final finger = [...v['finger']! as List]..shuffleMit(r);
    const orte = [(34, 60), (66, 38), (50, 78)];
    return {
      'frage': _t(v['frage']),
      'ding': r.pick(v['dinge']! as List),
      'grund': r.pick(const ['schreibtisch', 'dielen', 'metall', 'leinen']),
      'abdruecke': [
        for (var i = 0; i < n; i++)
          {
            'id': 'a$i',
            'x': orte[i].$1 + r.nextInt(7) - 3,
            'y': orte[i].$2 + r.nextInt(7) - 3,
            'dreh': r.nextInt(60) - 30,
            'person': i == fremd ? 'kabinett.fremd.${r.nextInt(900)}' : 'kabinett.${taeter[i]}',
            'name': _t(finger[i]),
            'text': i == fremd ? _t(v['fremd']) : _satz(v['passt'], {'A': leute[taeter[i]]!.name}),
            'anteil': const [0.95, 0.85, 0.75, 0.65, 0.55][s],
          },
      ],
      'kartei': [for (final p in karten) {'id': 'kabinett.$p', 'name': leute[p]!.name, 'text': leute[p]!.text}],
    };
  }

  Json _nahaufnahme(Rng r, int s, Json v) {
    final laden = [...v['laden']! as List]..shuffleMit(r);
    final gesucht = laden.first as List, funde = [...gesucht[2]! as List]..shuffleMit(r);
    final uebrig = [for (final l in laden.skip(1)) ...(l as List)[2]! as List]..shuffleMit(r);
    final bemerkungen = v['daneben']! as List;
    const spalten = 4;
    final zeilen = const [3, 4, 4, 5, 5][s], n = const [3, 4, 5, 6, 6][s];
    // Jedes Ding bekommt ein Feld und rückt darin ein wenig umher. Zwei Felder bleiben leer.
    final felder = [for (var i = 0; i < spalten * zeilen; i++) i]..shuffleMit(r);
    Json lege(int feld, Object? was, double gross) => {
      'was': was,
      'x': (4 + 92 * (feld % spalten + 0.5 + (r.nextDouble() - 0.5) * 0.36) / spalten).round(),
      'y': (4 + 92 * (feld ~/ spalten + 0.5 + (r.nextDouble() - 0.5) * 0.36) / zeilen).round(),
      'gross': gross,
      'dreh': r.nextInt(360) - 180,
    };
    final gross = const [1.05, 0.95, 0.9, 0.8, 0.75][s];
    final staub = s > 2 && r.nextInt(2) == 0, dunkel = !staub && s > 1 && r.nextInt(2) == 0;
    return {
      'auftrag': _t(gesucht[1]),
      'grund': r.pick(const ['dielen', 'schreibtisch', 'leinen', 'samt', 'kork', 'parkett']),
      'rahmen': r.pick(const ['schublade', 'schublade', 'kiste', 'koffer']),
      if (dunkel) 'licht': 'dunkel',
      if (staub) 'belag': 'staub',
      'funde': [
        for (final (i, f) in funde.take(n).cast<List<Object?>>().indexed) {...lege(felder[i], f[0], gross), 'id': f[0], 'name': _t(f[1]), 'text': _t(f[2]), if (staub && i < 2) 'sicht': 'pinsel'},
      ],
      'dinge': [
        for (final (i, f) in uebrig.take(spalten * zeilen - n - 2).cast<List<Object?>>().indexed) {...lege(felder[n + i], f[0], gross), 'text': _t(bemerkungen[r.nextInt(bemerkungen.length)]), 'lose': true},
      ],
    };
  }

  // --- Wege ---

  Json _schritte(Rng r, int s, Json v) {
    for (var versuch = 0;; versuch++) {
      final haus = r.pick(v['haeuser']! as List) as Json, raeume = (haus['raeume']! as List).cast<List<Object?>>(), tueren = (haus['tueren']! as List).cast<List<Object?>>();
      final breite = [for (final z in raeume) (z[3]! as num) + (z[5]! as num)].reduce((a, b) => a > b ? a : b), spiegel = r.nextInt(2) == 0;
      final laenge = const [4, 5, 5, 6, 7][s];
      final weg = [r.pick(raeume)[0]! as String];
      while (weg.length < laenge) {
        final hin = [
          for (final t in tueren)
            if (t[0] == weg.last) t[1]! as String else if (t[1] == weg.last) t[0]! as String,
        ];
        // Umkehren darf nur, wer nicht anders kann.
        final weiter = weg.length > 1 && hin.length > 1 ? [for (final h in hin) if (h != weg[weg.length - 2]) h] : hin;
        weg.add(r.pick(weiter));
      }
      final szene = {
        'hoerer': haus['hoerer'],
        'weg': weg,
        'gang': {'takt': (52 + r.nextInt(22)) / 100, 'schrittweite': (60 + r.nextInt(30)) / 100, if (r.nextInt(5) == 0) 'hinkt': true},
        'raeume': [
          for (final z in raeume) {'id': z[0], 'name': _t(z[1]), 'boden': z[2], 'x': spiegel ? breite - (z[3]! as num) - (z[5]! as num) : z[3], 'y': z[4], 'b': z[5], 'h': z[6]},
        ],
        'tueren': [for (final t in tueren) {'von': t[0], 'nach': t[1], 'art': t[2]}],
      };
      // Es darf nur ein Weg so klingen.
      if (versuch > 200 || SchritteSpiel(szene).gleiche().length == 1) return szene;
    }
  }

  Json _rohrpost(Rng r, int s, Json v) {
    final reihen = const [2, 3, 3, 3, 4][s], post = const [2, 3, 4, 5, 5][s];
    final orte = [...v['orte']! as List]..shuffleMit(r), sachen = [...v['post']! as List]..shuffleMit(r);
    String weiche(int reihe, int i) => reihe == reihen ? 's$i' : 'w$reihe$i';
    final schritt = 84 / (reihen + 1);
    double x(int reihe, int i) => 50 + (i - reihe / 2) * schritt;
    double y(int reihe) => 90 - reihe * (70 / reihen);
    for (;;) {
      final weichen = [
        for (var k = 0; k < reihen; k++)
          for (var i = 0; i <= k; i++) {'id': weiche(k, i), 'x': x(k, i), 'y': y(k), 'links': weiche(k + 1, i), 'rechts': weiche(k + 1, i + 1), 'steht': r.nextInt(2) == 0 ? 'links' : 'rechts'},
      ];
      Json szene(List<Json> buechsen) => {
        'weichen': weichen,
        'stationen': [for (var i = 0; i <= reihen; i++) {'id': 's$i', 'name': _t(orte[i]), 'x': x(reihen, i), 'y': y(reihen)}],
        'buechsen': buechsen,
      };
      Json buechse(int k, String nach) => {'nach': nach, 'name': _t((sachen[k] as List)[0]), 'text': _t((sachen[k] as List)[1])};
      // Jemand stellt die Weichen irgendwie, und wo die Büchsen dann landen, dort sollen sie hin.
      final soll = [for (final _ in weichen) r.nextInt(2)];
      final probe = RohrpostSpiel(szene([for (var k = 0; k < post; k++) buechse(k, 's0')])).probe(soll);
      final fertig = szene([for (var k = 0; k < post; k++) buechse(k, probe[k])]);
      // Eine Weiche, an der nie etwas vorbeikommt, ist festgerostet, sonst gäbe es zwei Lösungen.
      final spiel = RohrpostSpiel(fertig)..gestellt = [...soll];
      spiel.zurueck();
      final benutzt = <int>{};
      while (!spiel.fertig) {
        benutzt.addAll([for (final (i, _) in spiel.fahrt().weg) i]);
        spiel.kommtAn();
      }
      for (final (i, w) in weichen.indexed) {
        if (!benutzt.contains(i)) w['klemmt'] = true;
      }
      final p = RohrpostSpiel(fertig);
      if (p.loesungen.length == 1 && !p.stimmt && benutzt.length >= reihen + 1 && probe.toSet().length > 1) return fertig;
    }
  }

  Json _lampen(Rng r, int s) {
    final (breite, hoehe) = const [(5, 5), (6, 6), (6, 7), (7, 8), (8, 9)][s];
    for (;;) {
      final feld = List.generate(hoehe, (_) => List.filled(breite, '.'));
      final felsen = (breite * hoehe * (0.2 + r.nextDouble() * 0.06)).round();
      for (var i = 0; i < felsen; i++) {
        feld[r.nextInt(hoehe)][r.nextInt(breite)] = '#';
      }
      feld[0][r.nextInt(breite)] = 'Z';
      feld[hoehe - 1][r.nextInt(breite)] = 'A';
      LampenSpiel spiel() => LampenSpiel({'feld': [for (final z in feld) z.join()]});
      final leer = spiel();
      if (leer.weg.isEmpty) continue;
      // Irgendwie aufhängen, bis alles hell ist.
      final wo = [for (var f = 0; f < leer.felder; f++) if (leer.haken(f)) f]..shuffleMit(r);
      for (final f in wo) {
        if (!leer.hell(f)) leer.marken[f] = LampenSpiel.lampe;
      }
      if (leer.dunkel > 0) continue;
      final fels = [for (var f = 0; f < leer.felder; f++) if (!leer.gang(f)) f]..shuffleMit(r);
      void striche(int f, String z) => feld[f ~/ breite][f % breite] = z;
      for (final f in fels) {
        striche(f, '${leer.daneben(f)}');
      }
      bool eindeutig() => spiel().loesungen().length == 1;
      if (!eindeutig()) continue;
      // Je schwerer, desto weniger Striche bleiben stehen.
      var weg = (fels.length * const [0.2, 0.35, 0.5, 0.6, 0.65][s]).round();
      for (final f in fels) {
        if (weg == 0) break;
        final z = feld[f ~/ breite][f % breite];
        striche(f, '#');
        if (eindeutig()) {
          weg--;
        } else {
          striche(f, z);
        }
      }
      return {'feld': [for (final z in feld) z.join()]};
    }
  }
}

extension ZufallsListe<T> on List<T> {
  void shuffleMit(Rng r) => r.shuffle(this);
}
