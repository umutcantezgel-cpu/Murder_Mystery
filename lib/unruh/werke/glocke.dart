import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../werk.dart';

/// Der große Klingelknopf: kurz drücken oder halten. Wer hält, sieht im Fenster ein Bild und lässt los, wenn auf der Uhr
/// die Ziffer steht, die im Handbuch dazugehört.
class Glockenbuch {
  Glockenbuch(Rng r) {
    final wenns = [Bedingung(Frage.farbe, r.nextInt(farben)), Bedingung(Frage.wort, r.nextInt(woerter)), Bedingung.aussen(r), Bedingung(Frage.farbe, r.nextInt(farben))];
    if (wenns[3].wert == wenns[0].wert) wenns[3] = Bedingung(Frage.farbe, (wenns[0].wert + 1) % farben);
    r.shuffle(wenns);
    // Genau zwei der fünf Regeln heißen „kurz“, damit beides vorkommt.
    final halten = [true, true, true, false, false];
    r.shuffle(halten);
    regeln = [for (final (i, h) in halten.indexed) (wenn: i < wenns.length ? wenns[i] : null, halten: h)];
    final zahlen = [for (var i = 0; i < 10; i++) i];
    r.shuffle(zahlen);
    ziffern = zahlen.take(bilder).toList();
  }

  /// Rot, blau, gelb, weiß. Sonne, Mond, Stern, Wolke.
  static const farben = 4, woerter = 4, bilder = 4;
  late final List<({Bedingung? wenn, bool halten})> regeln;

  /// Zu jedem Bild die Ziffer, bei der man loslässt.
  late final List<int> ziffern;
}

class Glockenfach extends Fach {
  Glockenfach(this._buch, this._aussen, Rng r) : super(Werk.glocke) {
    final soll = r.nextInt(_buch.regeln.length);
    for (var i = 0; i < 60; i++) {
      farbe = r.nextInt(Glockenbuch.farben);
      wort = r.nextInt(Glockenbuch.woerter);
      if (_regel == soll) break;
    }
    _bilder = [for (var i = 0; i < 8; i++) r.nextInt(Glockenbuch.bilder)];
  }

  final Glockenbuch _buch;
  final Aussen _aussen;
  late int farbe, wort;
  late final List<int> _bilder;
  int _versuch = 0;

  int get _regel => _buch.regeln.indexWhere((r) => r.wenn?.gilt(aussen: _aussen, farbe: farbe, wort: wort) ?? true);
  bool get halten => _buch.regeln[_regel].halten;

  /// Das Bild, das im Fenster steht, solange man hält. Nach einem Fehler ein anderes.
  int get bild => _bilder[_versuch % _bilder.length];

  /// Ein Wimpernschlag zu spät zählt noch.
  bool steht(int rest) => uhrzeit(rest).contains('${_buch.ziffern[bild]}') || uhrzeit(rest + 1).contains('${_buch.ziffern[bild]}');

  /// So steht die Restzeit auf der Uhr am Schrank.
  static String uhrzeit(int rest) => '${rest ~/ 60}:${'${rest % 60}'.padLeft(2, '0')}';

  @override
  bool darf(Seite seite, List<int> was) => seite == Seite.schrank && was.length == 1 && (was.first == 0 || was.first == 1);

  /// 0 heißt kurz gedrückt, 1 gehalten und jetzt losgelassen.
  @override
  Antwort tu(Seite seite, List<int> was, int rest) {
    if ((was.first == 1) == halten && (!halten || steht(rest))) return offen();
    _versuch++;
    return Antwort.falsch;
  }

  @override
  (Seite, List<int>) loesung(int rest) => (Seite.schrank, [halten ? 1 : 0]);
}
