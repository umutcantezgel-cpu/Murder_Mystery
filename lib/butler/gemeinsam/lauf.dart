import 'dart:math' as math;

import '../../l10n/lookup.dart';
import '../ablaeufe.dart' show glockeFuer, neuesBrett;
import '../aufgabe.dart';
import '../spielwerk.dart';
import '../streich.dart';
import '../vorrat.dart';
import '../werk.dart';
import 'tisch.dart';

/// Wie der Gang auf der Karte heißt.
String gangname(L l, Empfangstisch t) => t.haupt ? t.vorrat.hauptgang : [l.emp_gang_0, l.emp_gang_1, l.emp_gang_2, l.emp_gang_3, l.emp_gang_3][t.gang.clamp(0, 4)];

/// Eine einzige Klingel beim großen Empfang. Alles steht fest, sobald sie beginnt: Während jemand noch spielt, kann der Tisch
/// schon weiter sein.
class Empfangslauf extends Ablauf {
  Empfangslauf(this.tisch, this.l, {this.ich, this.gemaechlich = false})
    : v = tisch.vorrat,
      id = tisch.aufgabe,
      _saat = tisch.klingelsaat,
      _schwer = tisch.schwer,
      _tempo = tisch.tempo,
      _brettzeit = tisch.brettzeit,
      _haupt = tisch.haupt,
      _zahl = tisch.haupt ? '' : l.emp_klingel_von(gangname(l, tisch), tisch.klingel + 1, tisch.jeGang),
      _jeGang = tisch.jeGang,
      _flecken = tisch.diener(ich ?? '')?.flecken ?? 0,
      streich = ich != null && tisch.anschlag?.wen == ich ? tisch.anschlag!.was : null,
      _ruf = switch (tisch.anschlag) {
        null => '',
        final a when a.wen == ich => l.emp_trifft_dich(a.was.name, tisch.diener(a.von)?.name ?? ''),
        final a => l.emp_trifft(a.was.name, tisch.diener(a.von)?.name ?? '', tisch.diener(a.wen)?.name ?? ''),
      };

  final Empfangstisch tisch;
  final Butlervorrat v;
  final L l;

  /// Wer hier spielt; null auf der großen Bühne, da schaut nur das Haus zu.
  final String? ich;
  final bool gemaechlich, _haupt;
  final String id, _zahl, _ruf;
  final int _saat, _schwer, _jeGang, _flecken;
  final double _tempo, _brettzeit;
  final Streich? streich;

  bool _aus = false;
  ({bool gut, int ms})? ergebnis;

  @override
  bool get fertig => _aus;
  @override
  bool get blaettert => false;

  Los get _los => (schwer: _schwer, z: math.Random(_saat), worte: v.worte);

  @override
  List<Zwischenspiel> zwischen() => [
    (
      brett: neuesBrett(v)
        ..handschuhe = _haupt || ich == null ? 0 : _jeGang
        ..flecken = _haupt ? 0 : math.min(_flecken, _jeGang)
        ..klingelt = glockeFuer(v, id)
        ..zahl = _zahl
        ..ruf = _ruf
        ..wie = v.auftraege[id]!.wie
        ..griff = baue(id, _los).griff,
      dauer: _brettzeit,
      wartet: false,
    ),
  ];

  @override
  ({String id, Los los, double tempo, String befehl}) aufgabe() => (id: id, los: _los, tempo: _tempo * (streich?.hast ?? 1), befehl: v.auftraege[id]!.befehl);

  /// Wer gemächlich dient, hat davon beim Vergleichen weder Vorteil noch Nachteil.
  @override
  void merke(List<({bool gut, double zeit})> aus) {
    _aus = true;
    ergebnis = (gut: aus.single.gut, ms: (aus.single.zeit * (gemaechlich ? 0.68 : 1) * 1000).round());
  }
}
