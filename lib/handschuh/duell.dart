import 'dart:convert';
import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show LookDef, detectiveCoats;

import '../meta/meta_store.dart' show Gesicht, Loadout;
import 'waffe.dart';

/// Wer sich duelliert: ein Name und das Gesicht aus dem Profil.
class Fechter {
  const Fechter(this.name, this.aussehen);
  factory Fechter.aus(String name, Loadout a) => Fechter(kurz(name), a);

  final String name;
  final Loadout aussehen;

  /// So lang darf ein Name im Handschuh sein.
  static const laenge = 16;
  static String kurz(String s) => String.fromCharCodes(s.trim().runes.take(laenge));

  LookDef get look => aussehen.gesicht.look(mantel: detectiveCoats[aussehen.coat.clamp(0, detectiveCoats.length - 1)], hut: aussehen.hat);
}

/// Eine Runde: womit, und was die beiden geschafft haben. Links steht, wer den ersten Handschuh geworfen hat.
class Duellrunde {
  const Duellrunde(this.waffe, this.saat, [this.werte = const (null, null)]);
  final Waffe waffe;
  final int saat;
  final (int?, int?) werte;

  /// Aufgegeben oder weggelaufen.
  static const weg = -999999;

  int? von(int seite) => seite == 0 ? werte.$1 : werte.$2;
  bool get ganz => werte.$1 != null && werte.$2 != null;
  Duellrunde mit(int seite, int wert) => Duellrunde(waffe, saat, seite == 0 ? (wert, werte.$2) : (werte.$1, wert));

  int punkte(int seite) => switch (von(seite)) { null || weg => 0, final x => waffe.punkte(x, saat) };

  /// Null oder eins, `null` bei Gleichstand oder solange jemand fehlt.
  int? get sieger {
    final (a, b) = werte;
    if (a == null || b == null || a == b) return null;
    if (a == weg) return 1;
    if (b == weg) return 0;
    final x = waffe.daneben(a, saat), y = waffe.daneben(b, saat);
    return x == y ? null : (x < y ? 0 : 1);
  }
}

enum Fehlpost { kaputt, neuer }

/// Fünf Runden, eine für jeden Finger. Alles, was dazu gehört, steht im Handschuh selbst: Er reist als Adresse von einem Gerät
/// zum anderen, einen Server braucht es dafür nicht.
class Duell {
  const Duell({required this.nummer, required this.a, this.b, this.runden = const [], this.spitze = 0});

  /// Daran erkennen beide Geräte, dass es dasselbe Duell ist.
  final int nummer;
  final Fechter a;

  /// Fehlt, bis jemand den Handschuh aufhebt.
  final Fechter? b;
  final List<Duellrunde> runden;

  /// Die Bemerkung, die mitfliegt, siehe `Handschuhvorrat.spitzen`.
  final int spitze;

  static const finger = 5;

  /// Die letzten drei Stellen sind null, solange der Handschuh noch am Boden liegt. Heben ihn in einer Gruppe mehrere auf, bekommt
  /// so jeder sein eigenes Duell.
  static int neueNummer(math.Random z) => (1 + z.nextInt(1 << 24)) * 1000;
  int get wurf => nummer ~/ 1000;
  Duell aufgehoben(Fechter wer, math.Random z) => Duell(nummer: wurf * 1000 + 1 + z.nextInt(999), a: a, b: wer, runden: runden, spitze: spitze);

  /// Wer sonst gar nicht wüsste, wie es ausging: Den letzten Schlag macht immer der andere.
  int get empfaenger => dran ?? eroeffnet(runden.length - 1);

  Fechter? wer(int seite) => seite == 0 ? a : b;
  Duell mit({Fechter? a, Fechter? b, List<Duellrunde>? runden, int? spitze}) => Duell(nummer: nummer, a: a ?? this.a, b: b ?? this.b, runden: runden ?? this.runden, spitze: spitze ?? this.spitze);

  int siege(int seite) => runden.where((r) => r.sieger == seite).length;
  int get _ganze => runden.where((r) => r.ganz).length;

  /// Wer nicht mehr einzuholen ist, hat gewonnen.
  bool get vorbei => _ganze == runden.length && (_ganze >= finger || (siege(0) - siege(1)).abs() > finger - _ganze);

  /// `null` heißt unentschieden.
  int? get sieger => siege(0) == siege(1) ? null : (siege(0) > siege(1) ? 0 : 1);

  /// Die Runde, die noch nicht fertig ist.
  Duellrunde? get offen => runden.isEmpty || runden.last.ganz ? null : runden.last;

  /// Wer eine Runde eröffnet, sucht die Waffe aus. Es geht reihum.
  static int eroeffnet(int runde) => runde % 2;

  /// Auf wen gewartet wird. Nach dem Ende auf niemanden.
  int? get dran {
    if (vorbei) return null;
    final o = offen;
    if (o == null) return eroeffnet(runden.length);
    final erster = eroeffnet(runden.length - 1);
    return o.von(erster) == null ? erster : 1 - erster;
  }

  /// Wer dran ist, muss zuerst eine Waffe aussuchen.
  bool get braucht => !vorbei && offen == null;

  Duell waehle(Waffe w, int saat) => mit(runden: [...runden, Duellrunde(w, saat)]);
  Duell schlage(int seite, int wert) => mit(runden: [...runden.take(runden.length - 1), runden.last.mit(seite, wert)]);

  /// Welche Waffen noch im Koffer liegen.
  List<Waffe> get uebrig => [for (final w in Waffe.values) if (!runden.any((r) => r.waffe == w)) w];

  /// Wie weit das Duell ist. Kommt ein alter Handschuh noch einmal, zählt der weitere.
  int get stand => runden.fold(b == null ? 0 : 1, (s, r) => s + 1 + (r.werte.$1 == null ? 0 : 1) + (r.werte.$2 == null ? 0 : 1));

  // --- Der Handschuh als Wort --------------------------------------------------------

  static const _fassung = 1;

  String get code {
    final s = _Schreiber()
      ..zahl(_fassung)
      ..zahl(nummer)
      ..zahl(spitze)
      ..fechter(a)
      ..zahl(b == null ? 0 : 1);
    if (b case final b?) s.fechter(b);
    s.zahl(runden.length);
    for (final r in runden) {
      int art(int? x) => x == null ? 0 : (x == weg ? 2 : 1);
      s
        ..zahl(r.waffe.index)
        ..zahl(r.saat)
        ..zahl(art(r.werte.$1) + 3 * art(r.werte.$2));
      for (final x in [r.werte.$1, r.werte.$2]) {
        // Nur bei der Uhr kann man auch zu früh sein.
        if (x != null && x != weg) s.zahl(r.waffe == Waffe.uhr ? (x < 0 ? -2 * x - 1 : 2 * x) : x);
      }
    }
    return s.fertig;
  }

  static const weg = Duellrunde.weg;

  /// Wirft [Fehlpost], wenn unterwegs etwas verloren ging oder der Handschuh aus einer neueren Fassung kommt.
  static Duell lies(String code) {
    try {
      final l = _Leser(code);
      if (l.zahl() != _fassung) throw Fehlpost.neuer;
      final nummer = l.zahl(), spitze = l.zahl(), a = l.fechter(), b = l.zahl() == 1 ? l.fechter() : null, n = l.zahl();
      if (n > finger) throw Fehlpost.kaputt;
      final runden = <Duellrunde>[];
      for (var i = 0; i < n; i++) {
        final w = l.zahl(), saat = l.zahl(), art = l.zahl();
        if (w >= Waffe.values.length) throw Fehlpost.neuer;
        int? wert(int art) {
          if (art == 0) return null;
          if (art == 2) return weg;
          final x = l.zahl();
          return Waffe.values[w] == Waffe.uhr ? (x.isOdd ? -(x + 1) ~/ 2 : x ~/ 2) : x;
        }

        final eins = wert(art % 3), zwei = wert(art ~/ 3);
        runden.add(Duellrunde(Waffe.values[w], saat, (eins, zwei)));
      }
      return Duell(nummer: nummer, a: a, b: b, runden: runden, spitze: spitze);
    } on Fehlpost {
      rethrow;
    } on Object {
      throw Fehlpost.kaputt;
    }
  }

  /// Aus einer ganzen Nachricht: Gesucht wird der Teil hinter `h=`, sonst gilt der ganze Text.
  static String? codeIn(String text) => RegExp(r'[?&]h=([A-Za-z0-9_-]{12,})').firstMatch(text)?.group(1) ?? RegExp(r'^\s*([A-Za-z0-9_-]{24,})\s*$').firstMatch(text)?.group(1);
}

const _huete = ['none', 'bowler', 'fedora', 'cap', 'bun', 'top', 'beret', 'cloche', 'kopftuch'];

/// Zahlen in Bytes zu je sieben Bit. Gerechnet wird mit Teilen statt Schieben: Im Browser gehen die Bits sonst nur bis 32.
class _Schreiber {
  final _b = <int>[];
  void zahl(int n) {
    assert(n >= 0);
    while (n >= 128) {
      _b.add(n % 128 + 128);
      n = n ~/ 128;
    }
    _b.add(n);
  }

  void fechter(Fechter f) {
    final n = utf8.encode(f.name), g = f.aussehen.gesicht;
    zahl(n.length);
    _b.addAll(n);
    zahl(g.haut);
    zahl(g.haar);
    zahl(Gesicht.frisuren.indexOf(g.frisur).clamp(0, Gesicht.frisuren.length - 1));
    zahl(g.bart + (g.weich ? 4 : 0) + (g.brille ? 8 : 0) + (g.schal ? 16 : 0));
    zahl(f.aussehen.coat);
    zahl(switch (_huete.indexOf(f.aussehen.hat)) { -1 => 0, final i => i });
  }

  String get fertig => base64Url.encode([..._b, ..._probe(_b)]).replaceAll('=', '');
}

/// Zwei Bytes, an denen man merkt, dass unterwegs nichts verloren ging.
List<int> _probe(List<int> b) {
  final s = b.fold(7, (s, x) => (s * 31 + x) % 65521);
  return [s ~/ 256, s % 256];
}

class _Leser {
  _Leser(String code) {
    final alle = base64Url.decode(code.padRight((code.length + 3) ~/ 4 * 4, '='));
    _b = alle.sublist(0, alle.length - 2);
    final p = _probe(_b);
    if (p[0] != alle[alle.length - 2] || p[1] != alle.last) throw Fehlpost.kaputt;
  }
  late final List<int> _b;
  int _i = 0;

  int zahl() {
    var n = 0, mal = 1;
    while (true) {
      final x = _b[_i++];
      n += x % 128 * mal;
      if (x < 128) return n;
      mal *= 128;
    }
  }

  Fechter fechter() {
    final n = zahl(), name = utf8.decode(_b.sublist(_i, _i += n)), haut = zahl(), haar = zahl(), frisur = zahl(), rest = zahl(), mantel = zahl(), hut = zahl();
    return Fechter(
      Fechter.kurz(name),
      Loadout(
        coat: mantel.clamp(0, detectiveCoats.length - 1),
        hat: _huete[hut % _huete.length],
        gesicht: Gesicht(
          weich: rest & 4 != 0,
          haut: haut % Gesicht.haeute.length,
          haar: haar % Gesicht.haare.length,
          frisur: Gesicht.frisuren[frisur % Gesicht.frisuren.length],
          bart: rest % 4 % 3,
          brille: rest & 8 != 0,
          schal: rest & 16 != 0,
        ),
      ),
    );
  }
}
