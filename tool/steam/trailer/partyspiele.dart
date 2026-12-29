import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/alibi/alibi_seite.dart';
import 'package:mordakte/alibi/karte.dart';
import 'package:mordakte/alibi/spiel.dart';
import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/alibi/zeichenblatt.dart';
import 'package:mordakte/augenzeuge/augenzeuge_seite.dart';
import 'package:mordakte/augenzeuge/fahrt.dart';
import 'package:mordakte/augenzeuge/gesicht.dart';
import 'package:mordakte/augenzeuge/lauf.dart';
import 'package:mordakte/bunterabend/nummer.dart';
import 'package:mordakte/bunterabend/reihum_seite.dart';
import 'package:mordakte/bunterabend/tisch.dart';
import 'package:mordakte/detektei/programm.dart';
import 'package:mordakte/geruecht/seite.dart';
import 'package:mordakte/geruecht/kritzelei.dart';
import 'package:mordakte/ermittlung/gemeinsam/reihum.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/geruecht/teile.dart';
import 'package:mordakte/geruecht/tisch.dart';
import 'package:mordakte/geruecht/vorrat.dart';
import 'package:mordakte/hotel/hotel_seite.dart';
import 'package:mordakte/hotel/nachtpult.dart';
import 'package:mordakte/hotel/vorrat.dart';
import 'package:mordakte/kasse/kasse_seite.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/peilwagen/jagd_haus.dart';
import 'package:mordakte/peilwagen/jagd_seite.dart';
import 'package:mordakte/peilwagen/nacht.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/unruh/hausspiel.dart';
import 'package:mordakte/unruh/tisch.dart';
import 'package:mordakte/unruh/uhr.dart';
import 'package:mordakte/unruh/werk.dart' show Seite;

import '../../../test/bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../../../test/bunterabend/reihum_hilfe.dart';
import '../../../test/geruecht/geruecht_hilfe.dart';
import '../../../test/hotel/hotel_hilfe.dart';
import '../../../test/peilwagen/jagd_test.dart' show Jaeger;
import '../../../test/unruh/hilfe.dart' as unruh;
import '../../bild/alibi_schnecke.dart';
import '../../bild/store_werkbank.dart';
import 'einblendung.dart';
import 'szenen.dart';

/// Ein Takt der Musik: vier Schläge bei 126 je Minute. Jeder Schnitt liegt auf einer Eins.
const _takt = 240 / 126;

Future<void> _tipp(Werkbank w, String key) async {
  final wo = find.byKey(ValueKey(key)).hitTestable();
  if (wo.evaluate().isNotEmpty) await w.t.tap(wo.last, warnIfMissed: false);
}

/// Kleine Gäste für jeden Tisch: Kennung und Name aus dem Vorrat.
void _tisch(MetaStore meta, Map<String, String> leute, int zahl, [Set<Rundenart>? arten]) => meta.alibi.merkeTisch([for (final e in leute.entries.take(zahl)) (e.key, e.value)], 3, arten ?? meta.alibi.arten);

Alibivorrat _alibi(String sprache) => Alibivorrat(jsonDecode(File('content/alibi/vorrat.json').readAsStringSync()) as Map<String, dynamic>, sprache);

/// Kassandra Knips fragt, wie viele es sind, und legt drei Karten hin. Eine reißt ab.
Future<Ablauf> _kasse(Werkbank w) async {
  await w.t.runAsync(Programm.laden);
  w.meta.merkeKasse('2.stunde.egal.0');
  // Die abgerissene Karte will weiter ins Spiel. Hier führt der Weg nirgendwohin.
  final wege = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => const SizedBox())]);
  await w.zeige(InheritedGoRouter(goRouter: wege, child: const KasseSeite(zurueck: '/', saat: 3)), dauer: 14);
  final los = 3.05 * _takt;
  TestGesture? hand;
  Offset? von;
  final tippen = dann([(0.55, () => _tipp(w, 'leute-5')), (1.45, () => _tipp(w, 'zeit-abend')), (2.35, () => _tipp(w, 'lust-lachen'))]);
  return (s) async {
    await tippen(s);
    if (s < los) return;
    if (hand == null) {
      final r = w.t.getRect(find.byKey(const ValueKey('karte-0')));
      von = Offset(r.right - 30, r.center.dy);
      hand = await w.t.startGesture(von!, kind: PointerDeviceKind.mouse);
    }
    // Bis die Lochreihe nachgibt, hält das Papier dagegen.
    final weg = Curves.easeInCubic.transform(((s - los) / 1.1).clamp(0.0, 1.0));
    await hand!.moveTo(von! + Offset(110 * weg, 0));
  };
}

/// Ein Satz aus dem Vorrat, der zu den Zeichnungen passt, und der Samen, mit dem ein Spiel damit beginnt.
int _samen(Geruechtvorrat v, String wer, String wo) {
  final fassung = v.fassung;
  for (var i = 0; i < 100000; i++) {
    final s = Geruechtvorrat.geber(fassung, math.Random(i))();
    if (v.teil(0, s.wer) == wer && v.teil(2, s.wo) == wo) return i;
  }
  throw StateError('Kein Spiel beginnt mit $wer $wo');
}

/// Vier Leute an einem Gerät. Zuerst zeichnet jemand die Gräfin in der Badewanne.
Future<Geruechtspiel> _geruecht(Werkbank w) async {
  final v = geruechtvorrat(w.sprache), leute = _alibi(w.sprache).leute, en = w.sprache == 'en';
  await w.zeige(AkteThema(
    akte: 'geruecht',
    child: GeruechtrundeTisch(
      runde: Reihumrunde(
        [for (final (i, e) in leute.entries.take(4).indexed) (id: 'platz$i', name: e.value.name, look: e.value.look)],
        spiel: const RundenKapitel(id: RundenKapitel.geruecht, lauf: 'reihum', mitgenommen: {}, merker: {}),
      ),
      vorrat: v,
      onRaus: () {},
    ),
  ));
  final s = Geruechtspiel(w.t, v, math.Random(4));
  s.seite.ziehFrei(['los', _samen(v, en ? 'the countess' : 'die Gräfin', en ? 'in the bathtub' : 'in der Badewanne'), 1, 60, 1, v.fassung]);
  await s.warte(8);
  if (!s.tisch.laeuft) fail('Das Gerücht fängt nicht an');
  return s;
}

/// Die Gräfin in der Badewanne entsteht Strich für Strich, mit jedem Stift aus dem Becher.
Future<Ablauf> _zeichnen(Werkbank w) async {
  final s = await _geruecht(w), bild = Geruechtekueche.wanne, dauer = 2 * _takt - 0.25;
  await s.tippe('reihum-ich');
  await s.warte(10);
  final blatt = w.t.getRect(find.byType(Kritzelblatt).last);
  final laengen = [for (final k in bild.striche) Kritzelei([k]).laenge], gesamt = laengen.fold<double>(0, (a, b) => a + b);
  // Die ersten Striche stehen schon da.
  var strich = 0, bis = 0.0;
  TestGesture? stift;
  Future<void> beginne(int i) async {
    final k = bild.striche[i];
    await _tipp(w, 'stift-${k.farbe}');
    await _tipp(w, 'dick-${k.dick}');
    await w.t.pump();
    stift = await w.t.startGesture(blatt.topLeft + k.punkte.first * blatt.width);
  }

  return (sek) async {
    final weit = (sek / dauer).clamp(0.0, 1.0) * gesamt;
    while (strich < bild.striche.length) {
      if (stift == null) await beginne(strich);
      final k = bild.striche[strich], anteil = ((weit - bis) / laengen[strich]).clamp(0.0, 1.0);
      final punkte = Kritzelei([k]).bis(math.max(0.13 / laengen[strich], anteil)).striche;
      await stift!.moveTo(blatt.topLeft + (punkte.isEmpty ? k.punkte.first : punkte.first.punkte.last) * blatt.width);
      if (anteil < 1) return;
      await stift!.up();
      stift = null;
      bis += laengen[strich++];
    }
  };
}

/// Drei Walzen später steht in der Zeitung, was daraus geworden ist.
Future<Ablauf> _zeitung(Werkbank w) async {
  final s = await _geruecht(w), en = w.sprache == 'en';
  final v = geruechtvorrat(w.sprache);
  int wo(int walze, String wort) => [for (var i = 0; i < v.fassung[walze]; i++) v.teil(walze, i)].indexOf(wort);
  final pinguin = Satz(wo(0, en ? 'the penguin' : 'der Pinguin'), wo(1, en ? 'is reading the paper' : 'liest Zeitung'), wo(2, en ? 'on the moon' : 'auf dem Mond'));
  for (var i = 0; s.tisch.phase != Geruechtphase.lesen; i++) {
    if (i > 40) fail('Das Gerücht hängt in ${s.tisch.phase}');
    if (s.zeigt('reihum-ich')) await s.tippe('reihum-ich');
    final t = s.tisch, z = t.aufgabe(t.leute[t.fehlen.first].id)!;
    s.seite.ziehFrei(t.phase == Geruechtphase.zeichnen ? ['bild', t.schritt, z, Geruechtekueche.mond.alsJson()] : ['satz', t.schritt, z, ...pinguin.teile]);
    await s.warte(3);
  }
  // Alles vorlesen, bis nur noch die Druckerpresse fehlt.
  for (var i = 0; s.tisch.offen < s.tisch.zettel.first.stationen.length; i++) {
    if (i > 40) fail('Beim Vorlesen hängt es');
    s.seite.ziehFrei(['weiter', s.tisch.schritt]);
    await s.warte(1);
  }
  await s.warte(20);
  return dann([(0.3, () async => s.seite.ziehFrei(['weiter', s.tisch.schritt]))]);
}

/// Alle zeichnen an einem Bild, jeder Strich in einer anderen Farbe.
Future<Ablauf> _skizze(Werkbank w) async {
  final v = _alibi(w.sprache), t = w.t;
  _tisch(w.meta, {for (final e in v.leute.entries) e.key: e.value.name}, 6, {Rundenart.skizze});
  w.meta.alibi.merkeGehabt([for (final (i, m) in v.motive.indexed) for (var j = 0; j < m.motive.length; j++) if (i + j > 0) 'm$i.$j']);
  await w.zeige(AlibiSeite(zurueck: '/', saat: 7, vorrat: v), dauer: 14);
  final seite = t.state<AlibiSeiteState>(find.byType(AlibiSeite));
  Future<void> tippe(String key) async {
    await w.warte(1);
    await _tipp(w, key);
    await w.warte(2);
  }

  Future<void> ziehe(int nr) async {
    final blatt = t.getRect(find.byType(Zeichenblatt)), p = schneckenstrich(nr), stift = await t.startGesture(blatt.topLeft + p.first * blatt.width);
    for (final x in p.skip(1)) {
      await stift.moveTo(blatt.topLeft + x * blatt.width);
    }
    await stift.up();
  }

  await tippe('alibi-los');
  await tippe('alibi-austeilen');
  while (seite.spiel!.phase == Alibiphase.karten) {
    final finger = await t.startGesture(t.getCenter(find.byType(Geheimkarte)));
    await w.warte(5);
    await finger.up();
    await tippe('alibi-gemerkt');
  }
  while (seite.spiel!.zug < 2) {
    await ziehe(seite.spiel!.zug);
    await tippe('alibi-strich');
  }
  // Jeder Schlag ein Strich.
  const schlag = _takt / 4;
  return dann([
    for (var i = 2; i < 10; i++) ...[
      (0.1 + (i - 2) * schlag, () => ziehe(i)),
      (0.3 + (i - 2) * schlag, () => _tipp(w, 'alibi-strich')),
    ],
  ]);
}

Future<LaufState> _bahnhof(Werkbank w) async {
  w.meta.augenzeuge.merkeFahrt(Zugart.bummel, 22);
  await w.zeige(AugenzeugeSeite(zurueck: '/', saat: 7, vorrat: vorratVonPlatte(w.sprache).zeugen), dauer: 10);
  await _tipp(w, 'zeuge-zeile-bummel');
  await w.warte(3);
  return w.t.state<LaufState>(find.byType(Lauf));
}

/// Die Schranke ist unten, der Zug rauscht vorbei, hinter einem hellen Fenster ein Gesicht.
Future<Ablauf> _zug(Werkbank w) async {
  await _bahnhof(w);
  await _tipp(w, 'zeuge-ab');
  await w.laufe(const Duration(milliseconds: 1100));
  return (_) async {};
}

/// Das Gesicht aus dem Kopf nachbauen, jeden halben Takt ein Teil mehr.
Future<Ablauf> _bauen(Werkbank w) async {
  var lauf = await _bahnhof(w);
  Future<void> vorbei() async {
    await _tipp(w, 'zeuge-ab');
    for (var i = 0; i < 40; i++) {
      await w.t.pump(const Duration(milliseconds: 400));
    }
  }

  await vorbei();
  for (var i = 0; i < 6 && lauf.frage.art != Frageart.bauen; i++) {
    for (var k = 0; k < 2; k++) {
      await _tipp(w, 'zeuge-person-${lauf.frage.richtig}');
      await w.warte(1);
    }
    await _tipp(w, 'zeuge-weiter');
    await w.warte(2);
    lauf = w.t.state<LaufState>(find.byType(Lauf));
    await vorbei();
  }
  final ziel = lauf.frage.ziel;
  const schritt = _takt / 4;
  return dann([
    for (final (i, g) in Griff.values.indexed) ...[
      (0.1 + i * schritt, () => _tipp(w, 'griff-${g.name}')),
      (0.1 + (i + 0.5) * schritt, () => _tipp(w, 'teil-${ziel[g]}')),
    ],
  ]);
}

/// Am Schrank im Haus Unruh ([amSchrank]) oder im Zimmer daneben beim Handbuch.
Future<Ablauf> _haus(Werkbank w, String plan, {required bool amSchrank}) async {
  final uhr = Schrankuhr(), vorrat = unruh.vorratVonPlatte(w.sprache);
  final h = Haustisch()..wende((von: 'ich', was: ['sitz', ['ich', 'Ben'], ['b', 'Mira'], ['c', 'Ole']]));
  h.wende((von: 'ich', was: ['plan', h.schritt, plan, 11, w.sprache, Haustisch.fassung, amSchrank ? 'ich' : 'b']));
  for (final (id, _) in [...h.sitze]) {
    h.wende((von: id, was: ['bereit', h.schritt]));
  }
  uhr.rest.value = 101;
  late StateSetter setze;
  await w.zeige(AkteThema(
    akte: 'unruh',
    child: StatefulBuilder(builder: (context, s) {
      setze = s;
      return Hausspiel(tisch: h, vorrat: vorrat, uhr: uhr, ich: 'ich', namen: const {'ich': 'Ben', 'b': 'Mira', 'c': 'Ole'}, onZu: () {}, onTu: (_, _, _) {});
    }),
  ));
  final tun = dann([
    if (amSchrank)
      for (var n = 0; n < 4; n++) (0.45 + n * _takt / 2, () async {
        // Immer dasselbe Fach, damit man die Lämpchen angehen sieht.
        final (seite, was) = h.schrank!.faecher.first.loesung(uhr.rest.value);
        final wer = seite == Seite.schrank ? 'ich' : 'b';
        setze(() => h.wende((von: wer, was: ['tu', h.schritt, h.taten(wer), 0, seite.index, uhr.rest.value, was])));
      }),
  ]);
  return (double s) async {
    uhr.rest.value = 101 - s.floor();
    await tun(s);
  };
}

/// Der Film einer ganzen Jagd: Alle Wagen fahren zugleich, und der Fuchs läuft ihnen davon.
Future<Ablauf> _jagd(Werkbank w) async {
  final t = w.t, j = Jaeger(t);
  await t.runAsync(Peilbuch.laden);
  await w.zeige(JagdHaus(zurueck: '/', zufall: math.Random(1)));
  await j.druecke('jagd-beginnen');
  await w.warte(3);
  while (j.da('peil-skip') || j.da('peil-weiter')) {
    await j.druecke(j.da('peil-skip') ? 'peil-skip' : 'peil-weiter');
    await t.pump(const Duration(milliseconds: 500));
  }
  t.widget<JagdSeite>(find.byType(JagdSeite));
  await j.jage();
  await t.pump(const Duration(milliseconds: 300));
  return (_) async {};
}

/// Herr Leise antwortet mit seinen Schildern.
Future<Ablauf> _hotel(Werkbank w) async {
  await w.zeige(HotelSeite(zurueck: '/', vorrat: hotelvorrat(w.sprache)));
  final seite = w.t.state<HotelSeiteState>(find.byType(HotelSeite))..nimm(1);
  await w.warte(6);
  final g = seite.gespraech!;
  Future<void> frage(bool Function(Frage) passt) async =>
      w.t.state<NachtpultState>(find.byType(Nachtpult)).frage([for (final (i, f) in g.zimmer.fragen.indexed) if (g.sichtbar(i) && !g.gefragt.contains(i) && passt(f)) i].first);
  return dann([(0.35, () => frage((f) => f.antwort == Antwort.nein)), (0.35 + _takt, () => frage((f) => f.antwort == Antwort.ja))]);
}

/// Philomena Samt sagt an, und der Vorhang geht auf.
Future<Ablauf> _vorhang(Werkbank w) async {
  final v = vorratVonPlatte(w.sprache), t = w.t;
  _tisch(w.meta, {for (final e in v.alibi.leute.entries) e.key: e.value.name}, 6);
  await w.zeige(BunterabendReihumSeite(vorrat: v));
  final s = Reihumspiel(t, v, math.Random(4));
  await s.tippe('reihum-los');
  await s.warte(8);
  s.seite.ziehFrei(['los', 4, 1, 1, <String>[], <int>[], <int>[], v.regeln.fassung, w.sprache, -1, 1]);
  await s.warte(12);
  assert(s.tisch.phase == Buntphase.ansage && Nummernart.values.contains(s.tisch.art));
  return dann([(1.25 * _takt, () => _tipp(w, 'bunt-weiter'))]);
}

/// Dritter Film: die Partyspiele. Zeigt nie, wer flunkert, und nie eine Auflösung.
final partyspiele = {
  for (final s in [
    Szene('p01_kasse', akte: 'bunterabend', dauer: 4 * _takt, faktor: 1.5,
        zeilen: const [Zeile('Wie viele|seid ihr heute?', 'How many|are you tonight?', von: 0.3, bis: 3.6)], tun: _kasse),
    Szene('p02_zeichnen', akte: 'geruecht', dauer: 2 * _takt, faktor: 1.5,
        zeilen: const [Zeile('Zeichne|einen Satz.', 'Draw|a sentence.', von: 0.2)], tun: _zeichnen),
    Szene('p03_zeitung', akte: 'geruecht', dauer: 2 * _takt, faktor: 1.5,
        zeilen: const [Zeile('Am Ende steht es|in der Zeitung.', 'In the end it is|in the paper.', von: 0.2, bis: 2.0)], tun: _zeitung),
    Szene('p04_skizze', akte: 'alibi', dauer: 2 * _takt, faktor: 1.5,
        zeilen: const [Zeile('Eine Person|hat keine Ahnung.', 'One of you|has no idea.', von: 0.3)], tun: _skizze),
    Szene('p05_zug', akte: 'augenzeuge', dauer: 1 * _takt, faktor: 1.5,
        zeilen: const [Zeile('Merk dir|das Gesicht.', 'Remember|that face.', von: 0.1)], tun: _zug),
    Szene('p06_bauen', akte: 'augenzeuge', dauer: 2 * _takt, faktor: 1.5,
        zeilen: const [Zeile('Bau es|nach.', 'Build it|again.', von: 0.2)], tun: _bauen),
    Szene('p07_schrank', akte: 'unruh', dauer: 2 * _takt, faktor: 1.5,
        zeilen: const [Zeile('Du siehst|den Schrank.', 'You see|the cabinet.', von: 0.2)], tun: (w) => _haus(w, 'h16', amSchrank: true)),
    Szene('p08_handbuch', akte: 'unruh', dauer: 1 * _takt, faktor: 1.5,
        zeilen: const [Zeile('Die anderen|haben das Handbuch.', 'The others|have the manual.', von: 0.1)], tun: (w) => _haus(w, 'h16', amSchrank: false)),
    Szene('p09_jagd', akte: 'peilwagen', dauer: 2 * _takt, faktor: 1.5,
        zeilen: const [Zeile('Eine Person flieht.|Alle anderen hinterher.', 'One of you runs.|Everyone else gives chase.', von: 0.2)], tun: _jagd),
    Szene('p10_hotel', akte: 'hotel', dauer: 2 * _takt, faktor: 1.5,
        zeilen: const [Zeile('Er sagt nur|Ja oder Nein.', 'He only says|yes or no.', von: 0.2)], tun: _hotel),
    Szene('p11_vorhang', akte: 'bunterabend', dauer: 3 * _takt, faktor: 1.5,
        zeilen: const [Zeile('Vorhang auf|für euch.', 'Curtain up|for you.', von: 0.3)], tun: _vorhang),
    const Szene('p12_schluss', akte: 'bunterabend', dauer: 4 * _takt, zeilen: [Zeile('Ein Gerät für alle, oder jeder das eigene', 'One device for everyone, or one each')]),
  ])
    s.name: s,
};
