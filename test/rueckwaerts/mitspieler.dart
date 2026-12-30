import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/rueckwaerts/aufgabe.dart';
import 'package:mordakte/rueckwaerts/aufgaben/foto.dart';
import 'package:mordakte/rueckwaerts/nacht.dart';
import 'package:mordakte/rueckwaerts/nachtspiel.dart';
import 'package:mordakte/rueckwaerts/schicht.dart';
import 'package:mordakte/rueckwaerts/vorrat.dart';
import 'package:mordakte/rueckwaerts/werkstatt.dart';
import 'package:mordakte/rueckwaerts/wiege.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../alibi/tischgast.dart';

Nachtvorrat nachtvorrat([String sprache = 'de']) => Nachtvorrat(jsonDecode(File('content/rueckwaerts/vorrat.json').readAsStringSync()) as Map<String, dynamic>, sprache);

/// Beim Foto redet Oma in Sätzen. Die versteht nur ein Mensch, darum weiß dieser hier, was gemeint ist.
class Fotomensch extends Kopf {
  Fotomensch(this.p, super.saat);
  @override
  final FotoPosten p;
  double _wann = 2;
  late final _reihe = [for (var i = 0; i < Foto.plaetze; i++) if (p.aufgabe.soll[i] >= 0) i];
  int _bei = -1;

  @override
  void gerufen(String ruf) {
    final a = p.aufgabe;
    if (p.rolle == 0 && ruf == 'muster' && _bei >= 0) p.funk.rufe(a.stuecke[a.soll[_reihe[_bei]]].muster.name);
  }

  @override
  void denke(double dt) {
    final a = p.aufgabe;
    if (t < _wann || a.fertig) return;
    _wann = t + 3;
    if (p.rolle == 0) {
      if (a.falsch == 0) return p.funk.rufe('stimmt');
      _bei = _reihe.indexWhere((i) => a.ist[i] != a.soll[i]);
      return p.tippe(_reihe[_bei]);
    }
    if (a.falsch == 0) return p.tippe(9);
    if (p.gezeigt case final i? when a.ist[i] != a.soll[i]) {
      p
        ..tippe(a.ist.indexOf(a.soll[i]))
        ..tippe(i);
    }
  }
}

/// Trifft den Ring um den Mond.
class _Summer extends Kopf {
  _Summer(this.p, super.saat);
  @override
  final WiegePosten p;
  int _letzter = -1;

  @override
  void denke(double dt) {
    final schlag = (p.t / WiegePosten.takt).floor();
    if (schlag == _letzter || p.t % WiegePosten.takt > 0.15) return;
    _letzter = schlag;
    p.druck(null);
  }
}

/// Denkt für einen Menschen mit: spielt den Posten einer [Schicht].
class Mitdenker {
  Mitdenker(this.schicht) {
    schicht.onGerufen = (ruf) => _kopf?.gerufen(ruf);
  }
  final Schicht schicht;
  Posten? _fuer;
  Kopf? _kopf;

  void vergeht(double dt) {
    final p = schicht.posten;
    if (schicht.geschafft) return;
    if (!identical(p, _fuer)) {
      _fuer = p;
      final saat = schicht.tisch().aufgabe!.saat + 1;
      _kopf = switch (p) { FotoPosten() => Fotomensch(p, saat), WiegePosten() => _Summer(p, saat), _ => baueKopf(p, saat) };
    }
    _kopf!.vergeht(dt);
  }
}

/// Spielt „Einbruch rückwärts“ über die Oberfläche. In den Zimmern läuft die Zeit im Zeitraffer.
class Nachtspieler {
  Nachtspieler(this.t, {this.netz = false, this.zeige, this.nebenher});
  final WidgetTester t;
  final bool netz;
  final Future<void> Function(String was)? zeige;

  /// Was in derselben Zeit bei den anderen passiert.
  final void Function(double dt)? nebenher;
  Mitdenker? _denker;
  final dauer = <(Art, double)>[];
  int geweckt = 0;

  bool zeigt(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;
  NachtspielState get spiel => t.state<NachtspielState>(find.byType(Nachtspiel));
  Nachttisch get nacht => spiel.n;

  Future<void> warte([int mal = 3, int ms = 100]) async {
    for (var i = 0; i < mal; i++) {
      if (netz) await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
      await t.pump(Duration(milliseconds: ms));
    }
    final fehler = t.takeException();
    expect(fehler, isNull, reason: fehler is FlutterError ? fehler.diagnostics.map((d) => d.toString()).join('\n') : null);
  }

  Future<void> bis(bool Function() da, String was, {int mal = 300}) async {
    for (var i = 0; i < mal && !da(); i++) {
      await warte(1);
    }
    if (!da()) fail(was);
  }

  Future<void> tippe(String key) async {
    await bis(() => zeigt(key), 'Knopf $key ist nicht da');
    await warte(3);
    final wo = find.byKey(ValueKey(key)).last;
    await t.ensureVisible(wo);
    await t.pump();
    expect(wo.hitTestable(), findsWidgets, reason: '$key ist verdeckt');
    await t.tap(wo);
    await warte(3);
  }

  /// Bringt das Zimmer hinter sich, vor dessen Tür man steht.
  Future<void> zimmer({double hoechstens = 400}) async {
    if (nacht.phase == Nachtphase.karte) {
      await zeige?.call('karte');
      await tippe('nacht-bereit-karte');
    }
    await bis(() => spiel.schicht != null, 'Die Bühne kommt nicht');
    final s = spiel.schicht!, art = nacht.zimmer.$1;
    var gezeigt = false;
    while (spiel.schicht == s) {
      if (spiel.n.phase == Nachtphase.wach && spiel.n.station == s.station) {
        geweckt++;
        await zeige?.call('wach');
        await tippe('nacht-sag-${geweckt % 3}');
        await warte(4);
        await zeige?.call('antwort');
        await warte(26);
        continue;
      }
      if (!s.geschafft) {
        if (_denker?.schicht != s) _denker = Mitdenker(s);
        // Übers Netz soll niemand schneller spielen, als die Züge ankommen.
        for (var i = 0; i < (netz ? 12 : 30) && !s.geschafft && spiel.n.phase == Nachtphase.spiel; i++) {
          _denker!.vergeht(1 / 60);
          s.vergeht(1 / 60);
          nebenher?.call(1 / 60);
        }
      }
      if (!gezeigt && s.posten.t > 9) {
        gezeigt = true;
        await zeige?.call('zimmer-${art.name}-${s.rolle}');
      }
      if (s.geschafft && s.danach! < 0.8) await zeige?.call('geschafft');
      await warte(1, s.geschafft ? 200 : 16);
      if (s.dauer > hoechstens) fail('$art als ${s.rolle} dauert zu lange, ${nacht.plan.kennung}, Zimmer ${s.station}');
    }
    dauer.add((art, s.dauer));
  }

  /// Von der Küche bis zum nächsten Morgen.
  Future<void> durch() async {
    if (nacht.phase == Nachtphase.vorher) {
      await zeige?.call('vorher');
      await tippe('nacht-bereit-vorher');
    }
    await bis(() => nacht.phase == Nachtphase.karte, 'Die Tür kommt nicht');
    while (nacht.phase != Nachtphase.morgen) {
      await zimmer();
    }
    await warte(4);
    await zeige?.call('morgen');
  }
}

/// Jemand am eigenen Gerät, ohne Oberfläche.
class Nachtgast extends Tischgast<Nachttisch> {
  Nachtgast(Ermittlungsrunde runde, this.vorrat) : super(runde, RundenKapitel.rueckwaerts, () => Nachttisch(vorrat.gespraech));
  final Nachtvorrat vorrat;
  Schicht? _schicht;
  Mitdenker? _denker;

  @override
  void setzDich() {
    super.setzDich();
    runde.hoereWinke((von, was) {
      if ((tisch.platz(von), was) case (final p?, final List w)) _schicht?.wink(p, w.cast());
    });
  }

  void vergeht(double dt) {
    final n = tisch;
    if (n.platz(id) == null) return;
    if (n.fehlen.contains(platz)) {
      _weg();
      return folge.bestehe(['bereit', n.schritt]);
    }
    if (n.phase != Nachtphase.spiel) return;
    if (_schicht case final s? when s.station != n.station || s.spiel != n.spiel) _weg();
    if (_schicht == null) {
      final s = _schicht = Schicht(
        vorrat: vorrat,
        tisch: () => tisch,
        platz: platz,
        looks: [for (final _ in n.leute) const LookDef()],
        auftrag: vorrat.auftrag(n.plan),
        zieh: (_, was) => folge.bestehe(was),
        winke: runde.winke,
        klang: (_, _) {},
      );
      _denker = Mitdenker(s);
    }
    _schicht!.pruefe();
    if (_schicht!.geschafft) return;
    _denker!.vergeht(dt);
    _schicht!.vergeht(dt);
  }

  void _weg() {
    _schicht?.dispose();
    _schicht = null;
  }
}
