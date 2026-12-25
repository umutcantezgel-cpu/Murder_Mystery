import 'dart:math' as math;
import 'dart:ui' show Offset;

import '../ohrenzeuge/band.dart' show Satz;
import 'fahrt.dart';
import 'nacht.dart';
import 'stadt.dart';

/// Ein Weg zum Ziel: zwei Ecken, zwei Striche, eine Tür.
class Loesung {
  const Loesung(this.minuten, this.ecken, this.haeuser);
  final int minuten;
  final (String, String) ecken;

  /// Diese Häuser kommen nach den zwei Strichen noch in Frage.
  final List<String> haeuser;

  /// So genau trifft eine ruhige Hand das Minimum, in Grad.
  static const hand = 2.5;

  /// Alle Wege mit zwei Strichen, nach denen höchstens zwei Häuser übrig bleiben, die schnellsten zuerst.
  static List<Loesung> alle(Stadt stadt, Nacht n, Sender s) {
    final wege = <Loesung>[];
    for (final a in stadt.ecken.keys) {
      final f = Fahrt(stadt, n)
        ..erstGehoert = true
        ..fahre(a);
      if (f.verscheucht || f.zuNah || f.gestoert) continue;
      final ort1 = f.ortVon(s), w1 = f.richtungVon(s), von1 = f.ecke.ort, zeit1 = f.minute + Fahrt.strichDauer;
      for (final b in stadt.ecken.keys) {
        if (a == b) continue;
        f
          ..ecke = stadt.ecken[a]!
          ..minute = zeit1
          ..fahre(b);
        if (f.verscheucht || f.zuNah || f.gestoert) continue;
        // Wer wandert, muss beide Male am selben Ort gewesen sein.
        if (f.ortVon(s) != ort1) continue;
        final w2 = f.richtungVon(s), von2 = f.ecke.ort;
        if (abstand(w1, w2) < 25) continue;
        bool passt(Offset o) => abstand(richtung(von1, o), w1) < hand && abstand(richtung(von2, o), w2) < hand;
        final moeglich = [for (final h in stadt.haeuser.values) if (passt(h.ort)) h.id];
        if (moeglich.length > 2) continue;
        f.minute += Fahrt.strichDauer;
        final haus = s.hausBei(f.minute + f.minutenNach(stadt.eckeBei(ort1).id) + Fahrt.laeutDauer);
        final gefunden = f.laeute(haus) == Klingel.gefunden;
        f.gefunden.clear();
        if (gefunden) wege.add(Loesung(f.minute, (a, b), moeglich));
      }
    }
    return wege..sort((x, y) => x.minuten.compareTo(y.minuten));
  }
}

/// Eine lose Nacht: ein oder zwei kleine Sender an gewürfelten Türen.
class LoseNacht {
  const LoseNacht(this.nacht, this.saat, this.schwer, {this.tag});
  final Nacht nacht;
  final int saat, schwer;

  /// Kennung des Tages, wenn es die Nacht des Tages ist.
  final String? tag;

  static const funde = 9999;
  String get fund => '$saat.$schwer';

  static (int, int)? ausFund(String? roh) {
    if (RegExp(r'^(\d{1,4})\.([1-3])$').firstMatch(roh ?? '') case final m?) {
      final s = int.parse(m[1]!);
      if (s > 0) return (s, int.parse(m[2]!));
    }
    return null;
  }

  static LoseNacht desTages(Peilbuch b, DateTime tag, String kennung) {
    final n = DateTime.utc(tag.year, tag.month, tag.day).difference(DateTime.utc(2026)).inDays;
    return _wuerfle(b, 100000 + n, 1 + n % 3, tag: kennung);
  }

  static LoseNacht lose(Peilbuch b, int saat, int schwer) => _wuerfle(b, saat, schwer);

  /// 1: ein Sender, klare Nacht. 2: Schnee und gesperrte Gassen, oder die Welle ist erst zu suchen, oder es
  /// rauscht. 3: zwei Sender übereinander, oder einer, der das Weite sucht.
  static LoseNacht _wuerfle(Peilbuch b, int saat, int schwer, {String? tag}) {
    final s = b.stadt, haeuser = [for (final h in s.haeuser.values) if (!h.anleger && h.id != 'keiner') h.id];
    for (var versuch = 0; ; versuch++) {
      final z = math.Random(saat * 131 + schwer * 17 + versuch * 7919);
      final kleine = [...b.kleine]..shuffle(z), orte = [...haeuser]..shuffle(z);
      final zwei = schwer == 3 && z.nextBool(), dabei = kleine.take(zwei ? 2 : 1).toList();
      final art = z.nextInt(3), schnee = schwer == 2 && art == 0;
      final wege = s.wege.toList(), gesperrt = <String>{};
      if (schnee) {
        for (var i = 0; i < 5; i++) {
          final (a, c) = wege[z.nextInt(wege.length)];
          gesperrt.add(Stadt.strecke(a.id, c.id));
        }
      }
      final start = s.ecken.keys.elementAt(z.nextInt(s.ecken.length)), uhr = 60 * (19 + z.nextInt(5)), welle = 960 + 10 * z.nextInt(48);
      Nacht mit(int minuten) => Nacht(
        id: 'los',
        nr: 0,
        name: Satz(dabei.map((k) => k.name.de).join(', '), dabei.map((k) => k.name.en).join(', ')),
        datum: Satz.leer,
        unter: Satz.leer,
        uhr: uhr,
        minuten: minuten,
        start: start,
        sender: [for (final (i, k) in dabei.indexed) k.sender.in_(orte[i])],
        szenen: {for (final k in dabei) 'tuer ${k.id}': k.tuer},
        suchen: schwer == 2 && art == 1 ? welle : null,
        rauschen: schwer == 2 && art == 2 ? 0.45 : 0,
        scheu: schwer == 3 && !zwei ? 19 : 0,
        schnee: schnee,
        gesperrt: gesperrt,
        wahl: false,
      );
      final probe = mit(60);
      if (s.ecken.keys.any((e) => s.weg(start, e, gesperrt: gesperrt).isEmpty)) continue;
      var noetig = 0;
      for (final x in probe.sender) {
        final wege = Loesung.alle(s, probe, x);
        if (wege.length < 4) noetig = 999;
        if (wege.isNotEmpty) noetig += wege[3 < wege.length ? 3 : 0].minuten;
      }
      if (noetig > 45 && versuch < 40) continue;
      return LoseNacht(mit((noetig * (schwer == 1 ? 2.2 : 1.8) / 5).ceil() * 5), saat, schwer, tag: tag);
    }
  }
}
