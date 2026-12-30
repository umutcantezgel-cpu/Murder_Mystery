import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../klang/huellen.dart';
import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Ein gemaltes Bild und was man sieht, wenn man es sich genau ansieht.
class Reihenbild {
  Reihenbild(Map<String, Object?> d)
    : motiv = d.text('motiv', d.text('id')),
      text = d.text('text'),
      wer = d.text('wer'),
      ruf = d.text('ruf'),
      wasser = d.zahl('wasser'),
      hand = d.ja('hand'),
      rand = d.ja('rand'),
      fleck = d.ja('fleck'),
      klang = [
        for (final t in d.text('klang', _klaenge[d.text('motiv', d.text('id'))] ?? '').split(','))
          if (t.split(':') case [final datei, ...final ab] when datei.isNotEmpty) (datei: datei, ab: ab.isEmpty ? 0 : double.parse(ab.first)),
      ];

  final String motiv, text, wer;

  /// Nur für Geräusche: was dabei gerufen wird, und woraus es besteht, jeweils mit den Sekunden bis zum Einsatz.
  final String ruf;
  final List<({String datei, double ab})> klang;

  /// Wie jedes Motiv klingt, wenn nichts anderes dasteht.
  static const _klaenge = {
    'knall': 'knall',
    'stecker': 'knall,lampen_aus1:0.3',
    'tuer': 'szene_quietschen',
    'klimpern': 'szene_klimpern',
    'dosen': 'szene_poltern,szene_dosen:0.5',
    'ketten': 'fern_kette1,szene_quietschen:0.7',
    'fuesse': 'schritt_stein1,schritt_stein3:0.17,schritt_stein2:0.36,schritt_stein5:0.5,schritt_stein4:0.7,schritt_stein1:0.86,schritt_stein3:1.05,schritt_stein2:1.2',
    'leuchter': 'scheppern',
    'schluessel': 'szene_schluessel',
    'schlurf': 'gang_schlurf1,gang_schlurf2:0.55,gang_schlurf3:1.1,eigen_seufzt1:1.5',
    'kratzen': 'szene_schriftkratzen',
    'blatt': 'blatt1,szene_bleistift:0.5,klopfen1:2.4',
    'nagel': 'szene_plopp,szene_plopp:0.7,eigen_summt1:1.4',
    'kichern': 'gang_socke1,gang_socke2:0.3,gang_socke3:0.6,eigen_kicher1:0.9',
    'ritsch': 'zettel1,faden_reisst1:0.1,gang_socke4:0.7,gang_socke1:0.9,gang_socke2:1.1,gang_socke3:1.3',
    'glocke': 'turmglocke',
    'hund': 'fern_hund1',
    'kuckuck': 'szene_kuckuck',
    'kauz': 'fern_kauz1',
    'niesen': 'szene_niesen',
    'streichholz': 'streichholz',
    'ski': 'szene_skier',
    'tablett': 'szene_tassezittert',
    'maschine': 'szene_schreibmaschine',
    'klopft': 'klopfen1,szene_klirren:0.9',
    'ruck': 'szene_ruck',
    'laterne': 'szene_laterneleise',
    'spieluhr': 'szene_uhrdurchwand',
    'muenzen': 'szene_dreimuenzen,eigen_seufzt1:2.1',
    'ruder': 'szene_rudertfort',
    'tau': 'szene_taureisst',
    'anstoss': 'szene_ohnelenker',
    'ente': 'szene_entevorfahrt',
  };

  static (int, String) _huelle(String datei) => huellen[datei] ?? (900, '3456776554433222211100000000000000000000000000000000000000000000');

  /// Wie lange es dauert, in Sekunden. Was nur ausklingt, wartet niemand ab.
  late final double dauer = math.max(ruf.isEmpty ? 0.9 : 1.3, [
    for (final k in klang)
      if (_huelle(k.datei) case (final ms, final u)) k.ab + ms / 1000 * (u.lastIndexOf(RegExp('[2-9]')) + 1) / 64,
  ].fold<double>(0, math.max)).clamp(0.9, 3.0);

  /// Der Umriss in dreißig Stufen von null bis eins.
  late final List<double> welle = [
    for (var i = 0; i < 30; i++)
      if ((i + 0.5) / 30 * dauer case final t)
        [
          for (final k in klang)
            if (_huelle(k.datei) case (final ms, final u) when t >= k.ab && t < k.ab + ms / 1000) int.parse(u[((t - k.ab) / (ms / 1000) * 64).floor()]) / 9,
          if (ruf.isNotEmpty) 0.25 + 0.6 * math.sin(i * 0.9).abs() * math.sin((i + 0.5) / 30 * math.pi),
        ].fold<double>(0, math.max),
  ];

  /// Nur für Blätter: wie voll der Eimer ist, von null bis eins. Darüber läuft er über.
  final double wasser;

  /// Auch nur für Blätter: eine weiße Hand am linken Rand, etwas Hingekritzeltes, ein Fleck vom Käse.
  final bool hand, rand, fleck;
}

/// Bilder ohne Datum. Auf jedem wächst etwas, und danach bringt man sie in die richtige Reihenfolge. In der Szene stehen sie
/// schon richtig, gemischt wird hier.
class BilderreiheSpiel extends ChangeNotifier {
  BilderreiheSpiel(this.szene) {
    bilder = [for (final d in szene.liste('bilder')) Reihenbild(d)];
    folge = mischeFest(bilder.length, '${szene.text('id')} ${szene.text('bild')}');
    // Am Anfang ist keins an seinem Platz.
    final n = bilder.length;
    for (var i = 0; i < n && n > 1; i++) {
      if (folge[i] != i) continue;
      final k = (i + 1) % n;
      folge[i] = folge[k];
      folge[k] = i;
    }
    if (ton && szene.ja('vorspiel')) hoereVor();
  }

  /// Statt Bildern sind es Geräusche ([HandgriffArt.hoerfolge]).
  late final bool ton = szene.text('handgriff') == HandgriffArt.hoerfolge.name;

  /// Das Band läuft: was darauf ist, seit wann, und ob es das Vorspiel ist oder die Probe.
  List<int> _band = const [];
  double _seit = 0;
  bool vorspiel = false;

  /// Der Platz, an dem die Probe zuletzt gestolpert ist.
  int? stolper;
  bool get laeuft => _band.isNotEmpty;

  /// Zwischen zwei Geräuschen auf dem Band.
  static const luft = 0.18;

  /// Was gerade zu hören ist: an welcher Stelle des Bandes, welches Geräusch, und wie weit es ist, von null bis eins.
  ({int stelle, int bild, double bis})? get hoert {
    var ab = 0.0;
    for (final (stelle, b) in _band.indexed) {
      final d = bilder[b].dauer;
      if (_seit < ab + d + luft) return (stelle: stelle, bild: b, bis: ((_seit - ab) / d).clamp(0.0, 1.0));
      ab += d + luft;
    }
    return null;
  }

  /// Alles einmal in der richtigen Reihenfolge, zum Merken.
  void hoereVor() {
    _band = [for (var i = 0; i < bilder.length; i++) i];
    _seit = -0.7;
    vorspiel = true;
  }

  /// Spielt ab, was daliegt. Beim ersten falschen Geräusch stolpert das Band.
  void spieleAb() {
    if (geschafft || laeuft) return;
    _band = [...folge];
    _seit = 0;
    vorspiel = false;
    stolper = null;
    notifyListeners();
  }

  /// Hält das Band an, ohne dass etwas passiert.
  void halteAn() {
    _band = const [];
    vorspiel = false;
    notifyListeners();
  }

  void _laufe(double dt) {
    _seit += dt;
    final h = hoert;
    if (h == null) {
      _band = const [];
      if (!vorspiel) {
        geschafft = true;
        gezeigt = null;
      }
      vorspiel = false;
    } else if (!vorspiel && h.bild != h.stelle && h.bis * bilder[h.bild].dauer > 0.6) {
      stolper = h.stelle;
      fehler++;
      _band = const [];
    }
    notifyListeners();
  }

  final Map<String, Object?> szene;
  late final List<Reihenbild> bilder;

  /// Welches Bild an welchem Platz ist.
  late final List<int> folge;

  /// Wo das Bild in der Hand gerade hinkäme. Die anderen machen dort schon Platz.
  int? _hand, _platz;

  /// Schon aus der Nähe angesehen.
  final gesehen = <int>{};

  /// Was ein Tipp hervorhebt, und wohin es gehört.
  int? gezeigt;
  int fehler = 0, tipps = 0;
  bool geschafft = false, bewegt = false;

  /// Sekunden seit dem Schluss: Dann laufen die Bilder einmal durch wie ein Daumenkino.
  double vorbei = 0;

  /// So lange bleibt jedes Bild im Daumenkino stehen.
  static const takt = 0.62;

  /// Das Bild, das im Daumenkino gerade dran ist, minus eins davor und danach.
  int get kino => ton || !geschafft || vorbei < 0.5 || vorbei >= kinoEnde ? -1 : math.min(bilder.length - 1, (vorbei - 0.5) ~/ takt);
  double get kinoEnde => ton ? 0.6 : 0.5 + takt * bilder.length + 0.7;
  bool get fertig => geschafft && vorbei >= kinoEnde;

  int get richtig => [for (var i = 0; i < folge.length; i++) if (folge[i] == i) i].length;

  /// Die Ordnung, wie man sie gerade sieht.
  List<int> get sicht => switch ((_hand, _platz)) {
    (final h?, final p?) => [...folge]
      ..remove(h)
      ..insert(p, h),
    _ => folge,
  };

  void siehAn(int bild) {
    gesehen.add(bild);
    notifyListeners();
  }

  /// [bild] schwebt über [platz]. Wahr, wenn die anderen dafür rücken.
  bool halte(int bild, int platz) {
    if (geschafft || laeuft || _hand == bild && _platz == platz) return false;
    _hand = bild;
    _platz = platz.clamp(0, folge.length - 1);
    notifyListeners();
    return true;
  }

  /// Losgelassen. Wahr, wenn sich die Ordnung geändert hat.
  bool lege() {
    final h = _hand, p = _platz;
    _hand = _platz = null;
    if (h == null || p == null || folge[p] == h) return false;
    folge
      ..remove(h)
      ..insert(p, h);
    bewegt = true;
    stolper = null;
    if (gezeigt == h && folge[h] == h) gezeigt = null;
    notifyListeners();
    return true;
  }

  void lasse() {
    _hand = _platz = null;
    notifyListeners();
  }

  bool pruefe() {
    if (richtig == folge.length) {
      geschafft = true;
      gezeigt = null;
    } else {
      fehler++;
    }
    notifyListeners();
    return geschafft;
  }

  /// Zeigt das erste Bild, das noch nicht an seinem Platz ist, und liefert ihn. Steht alles richtig, kommt nichts.
  int? tipp() {
    tipps++;
    gezeigt = [for (var i = 0; i < folge.length; i++) if (folge[i] != i) i].firstOrNull;
    notifyListeners();
    return gezeigt;
  }

  void schritt(double dt) {
    if (laeuft) return _laufe(dt);
    if (!geschafft || fertig) return;
    vorbei += dt;
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps * 2 + fehler;
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 1 ? 3 : (l <= 4 ? 2 : 1));
  }
}
