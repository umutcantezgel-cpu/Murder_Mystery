import 'dart:convert';
import 'dart:math' as math;

import '../kabinett/verschicken.dart' show spielAdresse;
import '../ohrenzeuge/band.dart' show Satz;
import 'film.dart';
import 'kulissen.dart' show filmtoene;
import 'noten.dart' show Blatt;
import 'programm.dart';

/// Ein Stück Film auf dem Klebetisch: welche Szene, was davor steht, wie sie klingen und aussehen soll.
class Klebstueck {
  Klebstueck(this.abend, this.szene, {this.karte = '', required this.blatt, this.farbe = -1, this.gang = 1});

  /// Beides ab 0.
  final int abend, szene;

  /// Der Zwischentitel davor.
  String karte;

  /// Das Notenblatt, das gemeint ist.
  String blatt;

  /// Nummer in [Eigenfilm.farben], -1 lässt den Film, wie er ist.
  int farbe;

  /// 0 gemächlich, 1 wie gedreht, 2 flott, 3 immer schneller.
  int gang;

  Klebstueck kopie() => Klebstueck(abend, szene, karte: karte, blatt: blatt, farbe: farbe, gang: gang);
}

/// Ein selbst geklebter Film. Als [code] passt er in einen Link: Bilder und Noten hat jedes Gerät selbst, verschickt
/// wird nur, was dazu ausgedacht wurde.
class Eigenfilm {
  Eigenfilm({this.titel = '', List<Klebstueck>? stuecke}) : stuecke = stuecke ?? [];
  String titel;
  final List<Klebstueck> stuecke;

  static const mindestens = 2, hoechstens = 6, titelLang = 40, karteLang = 110, gaenge = 4;

  /// Nur hinten anfügen, die Nummern stehen in verschickten Filmen.
  static const farben = ['nacht', 'gold', 'rot', 'gruen', 'rosa', 'sepia', 'lila'];
  static const _fassung = 1;

  bool get fertig => stuecke.length >= mindestens;

  Eigenfilm kopie() => Eigenfilm(titel: titel, stuecke: [for (final s in stuecke) s.kopie()]);

  static String farbe(Klebstueck s, Szene z) => s.farbe < 0 ? z.ton : farben[s.farbe];

  /// Ein Notenblatt heißt im Link nach seinem Namen, nicht nach seinem Platz: So darf die Sammlung wachsen.
  static int _nummer(String blatt) => utf8.encode(blatt).fold(7, (h, z) => (h * 31 + z) % 65521);

  static String _sauber(String s, int lang) {
    final t = s.replaceAll(RegExp(r'[\x00-\x1f\x7f\u200b-\u200f\u202a-\u202e\u2060-\u2069]+'), ' ').trim();
    return String.fromCharCodes(t.runes.take(lang));
  }

  String get code {
    final aus = <int>[_fassung];
    void wort(String s, int lang) {
      final b = utf8.encode(_sauber(s, lang));
      aus
        ..add(b.length ~/ 256)
        ..add(b.length % 256)
        ..addAll(b);
    }

    wort(titel, titelLang);
    aus.add(stuecke.length);
    for (final s in stuecke) {
      final n = _nummer(s.blatt);
      aus.addAll([s.abend, s.szene, n ~/ 256, n % 256, (s.farbe + 1) * 8 + s.gang]);
      wort(s.karte, karteLang);
    }
    aus.add(aus.fold(3, (h, z) => (h * 31 + z) % 251));
    return base64Url.encode(aus).replaceAll('=', '');
  }

  /// Der Film, oder `null`, wenn der Code unterwegs gelitten hat.
  static Eigenfilm? lies(String code, Kinoprogramm p) {
    final List<int> b;
    try {
      b = base64Url.decode(base64Url.normalize(code.trim()));
    } on FormatException {
      return null;
    }
    if (b.length < 5 || b.first != _fassung || b.last != b.take(b.length - 1).fold(3, (h, z) => (h * 31 + z) % 251)) return null;
    var i = 1;
    int byte() => i < b.length - 1 ? b[i++] : throw const FormatException('zu kurz');
    String wort(int lang) {
      final n = byte() * 256 + byte();
      if (i + n > b.length - 1) throw const FormatException('zu kurz');
      final t = utf8.decode(b.sublist(i, i += n));
      return _sauber(t, lang);
    }

    final blaetter = {for (final id in p.blaetter.keys) _nummer(id): id};
    try {
      final f = Eigenfilm(titel: wort(titelLang)), zahl = byte();
      if (zahl > hoechstens) return null;
      for (var k = 0; k < zahl; k++) {
        final a = byte(), s = byte(), blatt = blaetter[byte() * 256 + byte()], art = byte();
        if (a >= p.abende.length || s >= p.abende[a].film.length || blatt == null || art ~/ 8 > farben.length || art % 8 >= gaenge) return null;
        f.stuecke.add(Klebstueck(a, s, blatt: blatt, farbe: art ~/ 8 - 1, gang: art % 8, karte: wort(karteLang)));
      }
      return i == b.length - 1 ? f : null;
    } on FormatException {
      return null;
    }
  }

  /// Aus einem ganzen Link oder dem Code allein: der Code und, wenn dabei, wer ihn schickt.
  static (String code, String von)? ausText(String text) {
    final m = RegExp(r'[?&]film=([0-9A-Za-z_-]+)').firstMatch(text)?.group(1);
    final von = RegExp(r'[?&]von=([^&\s]+)').firstMatch(text)?.group(1);
    if (m != null) return (m, von == null ? '' : name(Uri.decodeQueryComponent(von)));
    final roh = text.trim();
    return RegExp(r'^[0-9A-Za-z_-]{8,}$').hasMatch(roh) ? (roh, '') : null;
  }

  /// Ein Name aus einer Adresse, kurz und ohne Unfug.
  static String name(String? von) => _sauber(von ?? '', 24);

  String adresse({String von = '', Uri? seite}) => spielAdresse('/stummfilm?film=$code${von.isEmpty ? '' : '&von=${Uri.encodeQueryComponent(name(von))}'}', seite);

  /// Welches Blatt zu jeder Szene gemeint ist.
  List<Blatt> gemeint(Kinoprogramm p) => [for (final s in stuecke) p.blaetter[s.blatt]!];

  /// Zum Vorführen: die Szenen mit eigenen Tafeln. Auf dem Pult liegt das gemeinte Blatt zwischen zweien, die etwas ganz
  /// anderes wollen.
  List<Szene> szenen(Kinoprogramm p) {
    final z = math.Random(code.codeUnits.fold<int>(11, (h, c) => (h * 31 + c) % 1000003));
    return [
      for (final s in stuecke)
        () {
          final roh = p.abende[s.abend].film[s.szene], blatt = p.blaetter[s.blatt]!;
          final andere = [for (final b in p.blaetter.values) if (b.passt.intersection(blatt.passt).isEmpty) b.id]..shuffle(z);
          final pult = [s.blatt, ...andere.take(2)]..shuffle(z);
          double mal(double f) => f.clamp(0.7, 1.32);
          return roh.umgeklebt(
            Satz(s.karte, s.karte),
            pult,
            ton: farbe(s, roh),
            will: {for (final t in blatt.passt) t: 3},
            fahrt: switch (s.gang) {
              0 => [for (final (ab, f) in roh.fahrt) (ab, mal(f * 0.8))],
              2 => [for (final (ab, f) in roh.fahrt) (ab, mal(f * 1.2))],
              3 => [(0, 0.8), (roh.laenge * 0.25, 0.92), (roh.laenge * 0.5, 1.06), (roh.laenge * 0.75, 1.24)],
              _ => roh.fahrt,
            },
          );
        }(),
    ];
  }

  /// Würfelt einen ganzen Film aus dem, was bis zum Abend [bis] gelaufen ist, mit Tafeln aus der Restekiste.
  static Eigenfilm wuerfle(Kinoprogramm p, {required int bis, required int samen}) {
    final r = p.reste(bis: bis, samen: samen);
    return Eigenfilm(
      titel: _sauber(r.titel.text, titelLang),
      stuecke: [
        for (final (i, (a, s)) in r.herkunft.indexed) Klebstueck(a, s, karte: _sauber(r.szenen[i].karte.text, karteLang), blatt: bestes(p, p.abende[a].film[s])),
      ],
    );
  }

  /// Das Blatt, das im Kino zu dieser Szene lag.
  static String bestes(Kinoprogramm p, Szene s) => s.pult.reduce((a, b) => s.passung(p.blaetter[a]!.passt) >= s.passung(p.blaetter[b]!.passt) ? a : b);

  /// Alle Farben gibt es auch auf der Leinwand.
  static bool get stimmt => farben.every(filmtoene.containsKey);
}
