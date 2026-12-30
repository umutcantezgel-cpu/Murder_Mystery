import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein Zimmer auf dem Plan. Oben liegt die Bergseite, unten die Talseite, dazwischen der Flur.
class Planraum {
  Planraum(this.nr, Map<String, Object?> j, this.von, this.bis) : id = j.text('id'), name = j.text('name'), text = j.text('text'), bild = j.text('bild'), berg = j.text('seite', 'berg') == 'berg';

  final int nr;

  /// Der Name im Zimmer, und was dasteht, wenn man es gefunden hat.
  final String id, name, text, bild;
  final bool berg;

  /// Wo es am Flur anfängt und aufhört, null bis eins von links.
  final double von, bis;
  double get mitte => (von + bis) / 2;
  double get breit => bis - von;
  bool gefunden = false;
  double seitNein = 99, seitJa = 99;

  /// Mit welcher Taste man es zuletzt getroffen hat.
  Plantaste? mit;
}

/// Eine Taste, weiß oder schwarz. [platz] ist ihre Mitte, null bis eins von links.
class Plantaste {
  const Plantaste(this.nr, this.note, this.platz, {required this.schwarz});
  final int nr, note;
  final double platz;
  final bool schwarz;
}

/// Zwei Oktaven, erst alle weißen, dann alle schwarzen.
const weisse = 14;
final plantasten = [
  for (var i = 0; i < weisse; i++) Plantaste(i, 48 + 12 * (i ~/ 7) + const [0, 2, 4, 5, 7, 9, 11][i % 7], (i + 0.5) / weisse, schwarz: false),
  for (final (n, i) in const [0, 1, 3, 4, 5, 7, 8, 10, 11, 12].indexed) Plantaste(weisse + n, 49 + 12 * (i ~/ 7) + const [0, 2, 4, 5, 7, 9, 11][i % 7], (i + 1) / weisse, schwarz: true),
];

/// Jemand geht durchs Haus und kommt in ein Zimmer.
typedef Planbesuch = ({Planraum raum, String text});

enum Hausphase { hoeren, spielen, fertig }

enum Tastending {
  /// Ein Ton erklingt noch einmal, das Zimmer stimmt, es stimmt nicht, alle sind gefunden.
  ton,
  raum,
  nein,
  alle,

  /// Jemand steht in einem Zimmer, die Taste stimmt, der Ton kommt wirklich, die Taste hieße etwas anderes, zu spät, geschafft.
  da,
  taste,
  echo,
  anders,
  spaet,
  geschafft,
}

typedef Tastenmelder = void Function(Tastending was, {Planraum? raum, Plantaste? taste, String text});

/// Jemand hat ein Haus auf eine Tastatur gelegt: Die Farbe sagt, auf welcher Seite man ist, die Stelle, wie weit links.
class TastenplanSpiel extends ChangeNotifier {
  TastenplanSpiel(this.szene) {
    final l = szene.liste('raeume');
    for (final seite in const ['berg', 'tal']) {
      final da = [for (final j in l.where((j) => j.text('seite', 'berg') == seite)) j], ganz = da.fold(0.0, (s, j) => s + j.zahl('b', 1));
      var x = 0.0;
      for (final j in da) {
        final b = j.zahl('b', 1) / ganz;
        raeume.add(Planraum(raeume.length, j, x, x + b));
        x += b;
      }
    }
    Planraum? raum(String id) => raeume.where((r) => r.id == id.trim()).firstOrNull;
    hoert = [for (final id in szene.text('hoert').split(',')) ?raum(id)];
    runde = [
      for (final j in szene.liste('runde'))
        if (raum(j.text('raum')) case final r?) (raum: r, text: j.text('text')),
    ];
    if (hoert.isEmpty) phase = Hausphase.spielen;
    ort = runde.isEmpty ? 0 : (runde.first.raum.mitte > 0.5 ? 0.02 : 0.98);
  }

  final Map<String, Object?> szene;
  final raeume = <Planraum>[];

  /// Die Töne, die man wiedererkennen soll, und danach die Zimmer, durch die jemand geht.
  late final List<Planraum> hoert;
  late final List<Planbesuch> runde;

  late final bool schwarzIstBerg = szene.text('berg', 'weiss') == 'schwarz', spiegel = szene.ja('spiegel');

  /// So lange bleibt jemand in einem Zimmer. Null heißt: bis man die Taste hat.
  late final double eile = szene.zahl('eile', 0);

  Hausphase phase = Hausphase.hoeren;
  int stelle = 0, besuch = 0, irrtum = 0, tipps = 0, verpasst = 0;

  /// Wie lange der Ton her ist, den es zu erraten gibt, und welche Taste gerade klingt.
  double seitTon = 99, seitTaste = 99, vorbei = 0, _wartet = 0;
  Plantaste? klingt;

  /// Wo der Hut ist: wie weit links im Flur, und wie tief im Zimmer ([ort], [tief]).
  double ort = 0, tief = 0, wartezeit = 0;
  bool _drin = false, _hinaus = false;
  double? _echo;

  bool get geschafft => phase == Hausphase.fertig;
  bool get fertig => geschafft && vorbei > 1.6;
  int get getan => stelle + besuch;
  int get insgesamt => hoert.length + runde.length;

  Planraum? get gesucht => switch (phase) {
    Hausphase.hoeren => hoert[math.min(stelle, hoert.length - 1)],
    Hausphase.spielen => runde[math.min(besuch, runde.length - 1)].raum,
    Hausphase.fertig => null,
  };

  /// Steht gerade jemand im Zimmer und wartet darauf, dass man die Taste findet?
  bool get wartet => phase == Hausphase.spielen && _drin && _echo == null;

  /// In welchem Zimmer der Hut gerade steht.
  Planraum? get besucht => phase == Hausphase.spielen && _drin ? gesucht : null;

  /// War der Hut schon in diesem Zimmer?
  bool warDa(Planraum r) => runde.take(besuch).any((x) => x.raum == r);

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps + verpasst;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 5 ? 1 : 0)));
  }

  Planraum raumVon(Plantaste t) {
    final berg = t.schwarz == schwarzIstBerg, x = spiegel ? 1 - t.platz : t.platz;
    return raeume.firstWhere((r) => r.berg == berg && x >= r.von && x < r.bis, orElse: () => raeume.lastWhere((r) => r.berg == berg));
  }

  List<Plantaste> tastenFuer(Planraum r) => [for (final t in plantasten) if (raumVon(t) == r) t];

  /// Welche Taste jemand anschlägt, der [r] meint: am Rand die äußerste, sonst die mittlere.
  Plantaste tasteFuer(Planraum r) {
    final l = tastenFuer(r), mitte = spiegel ? 1 - r.mitte : r.mitte;
    if (r.von < 0.001 || r.bis > 0.999) return l.reduce((a, b) => (a.platz - 0.5).abs() >= (b.platz - 0.5).abs() ? a : b);
    return l.reduce((a, b) => (a.platz - mitte).abs() <= (b.platz - mitte).abs() ? a : b);
  }

  /// Das Zimmer zu dem Ton, den man gehört hat.
  Tastending? zeige(Planraum r) {
    if (phase != Hausphase.hoeren) return null;
    notifyListeners();
    if (r != gesucht) {
      irrtum++;
      r.seitNein = 0;
      return Tastending.nein;
    }
    r
      ..gefunden = true
      ..mit = tasteFuer(r)
      ..seitJa = 0;
    stelle++;
    seitTon = stelle < hoert.length ? -2.4 : 99;
    if (stelle < hoert.length) return Tastending.raum;
    phase = runde.isEmpty ? Hausphase.fertig : Hausphase.spielen;
    _wartet = 2.2;
    return Tastending.alle;
  }

  /// Die Taste zu dem Zimmer, in dem gerade jemand steht.
  Tastending? spiele(Plantaste t) {
    klingt = t;
    seitTaste = 0;
    notifyListeners();
    if (!wartet) return null;
    final r = raumVon(t);
    if (r != gesucht) {
      irrtum++;
      r.seitNein = 0;
      return Tastending.anders;
    }
    r
      ..mit = t
      ..seitJa = 0;
    _echo = 1.1;
    return Tastending.taste;
  }

  Tastending? tipp(Tastenmelder melde) {
    if (geschafft) return null;
    if (phase == Hausphase.hoeren) {
      tipps++;
      final r = gesucht!, was = zeige(r);
      if (was != null) melde(was, raum: r);
      return was;
    }
    if (_echo != null) return null;
    if (!_drin) {
      // Unterwegs: gleich hinein.
      ort = gesucht!.mitte;
      tief = 1;
      _hinaus = false;
      _drin = true;
      wartezeit = 0;
      melde(Tastending.da, raum: gesucht);
    }
    tipps++;
    final t = tasteFuer(gesucht!), was = spiele(t);
    if (was != null) melde(was, raum: gesucht, taste: t);
    return was;
  }

  static const _tempo = 0.34;

  /// Eine kleine Weile vergeht. [langsam] ist, wer die Tasten mit den Pfeilen suchen muss.
  void schritt(double dt, Tastenmelder melde, {bool langsam = false}) {
    if (geschafft) vorbei += dt;
    seitTaste += dt;
    for (final r in raeume) {
      r
        ..seitNein += dt
        ..seitJa += dt;
    }
    if (phase == Hausphase.hoeren) {
      final vorher = seitTon;
      seitTon += dt;
      if (vorher < 0 && seitTon >= 0 || seitTon > 4.2) {
        seitTon = 0;
        klingt = tasteFuer(gesucht!);
        seitTaste = 0;
        melde(Tastending.ton, taste: klingt);
        notifyListeners();
      }
      return;
    }
    if (phase != Hausphase.spielen) return;
    if (_wartet > 0) {
      _wartet -= dt;
      return;
    }
    if (_echo case final e?) {
      _echo = e - dt;
      if (e > 0.35 && e - dt <= 0.35) {
        klingt = tasteFuer(gesucht!);
        seitTaste = 0;
        melde(Tastending.echo, raum: gesucht, taste: klingt, text: runde[besuch].text);
      }
      if (e - dt > 0) return;
      _echo = null;
      _weiter(melde);
      return;
    }
    if (_drin) {
      wartezeit += dt;
      if (eile > 0 && wartezeit > eile * (langsam ? 2.5 : 1)) {
        verpasst++;
        final r = runde[besuch];
        melde(Tastending.spaet, raum: r.raum);
        // Was man verpasst hat, kommt am Ende noch einmal, aber nicht ewig.
        if (verpasst <= 3 && r.raum != runde.last.raum) runde.add(r);
        _weiter(melde);
      }
      return;
    }
    // Hinaus auf den Flur, entlang, und zur nächsten Tür hinein.
    final ziel = gesucht!.mitte;
    if (_hinaus) {
      tief = math.max(0, tief - dt * 2.4);
      if (tief == 0) _hinaus = false;
    } else if ((ziel - ort).abs() > 0.002) {
      final d = ziel - ort;
      ort += d.sign * math.min(d.abs(), dt * _tempo);
    } else {
      tief = math.min(1, tief + dt * 2);
      if (tief == 1) {
        _drin = true;
        wartezeit = 0;
        melde(Tastending.da, raum: gesucht);
      }
    }
    notifyListeners();
  }

  void _weiter(Tastenmelder melde) {
    besuch++;
    _drin = false;
    wartezeit = 0;
    if (besuch >= runde.length) {
      phase = Hausphase.fertig;
      melde(Tastending.geschafft);
    } else if (runde[besuch].raum != runde[besuch - 1].raum) {
      _hinaus = true;
    } else {
      _drin = true;
    }
    notifyListeners();
  }

  /// In welchem Zimmer der Hut ist, oder in welches er gleich geht.
  Planraum? get drin => runde.isEmpty ? null : (_hinaus && besuch > 0 ? runde[besuch - 1].raum : gesucht ?? runde.last.raum);
  bool get aufBerg => drin?.berg ?? true;
}
