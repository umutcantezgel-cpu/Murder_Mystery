import 'dart:math' as math;
import 'dart:ui' show Color, Offset;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show HSVColor;

import 'handgriff.dart';

/// Etwas an der Leiste, das man schieben kann: Schriftgröße, Akku, Uhr oder die Größe des Punkts. Alles von 0 bis 100.
class Zwillingsregler {
  Zwillingsregler(Map<String, Object?> j) : was = '${j['was']}', wert = (j['von']! as num).toDouble(), ziel = (j['ziel']! as num).toDouble();

  final String was;
  final double ziel;
  double wert;
  bool sitzt = false;
}

/// Wem so ein Handy gehören könnte, und woran man seines erkennt.
class Zwillingsgast {
  Zwillingsgast(Map<String, Object?> j)
    : wer = '${j['wer'] ?? ''}',
      name = '${j['name'] ?? ''}',
      was = '${j['was'] ?? ''}',
      ab = ((j['ab'] as num?) ?? 0).toDouble(),
      bis = ((j['bis'] as num?) ?? 0).toDouble(),
      text = '${j['text'] ?? ''}',
      falsch = '${j['falsch'] ?? ''}',
      richtig = j['richtig'] == true,
      look = j['look'] is Map ? (j['look']! as Map).cast<String, Object?>() : null;

  final String wer, name, was, text, falsch;

  /// Steht der Regler [was] zwischen [ab] und [bis], sieht die Leiste aus wie auf diesem Handy.
  final double ab, bis;
  final bool richtig;
  final Map<String, Object?>? look;
  bool erkannt = false;
}

enum Zwillingsding { hell, erkannt, sitzt, dunkel, alles, erst, falsch, geschafft, fertig }

/// Die Leiste eines Bildschirmfotos nachbauen, bis zwischen Bild und Nachbau keine Naht mehr zu sehen ist,
/// und dann sagen, wessen Handy so aussieht.
///
/// Unterwegs kommt man an den Einstellungen der anderen vorbei: riesige Schrift, ein voller Akku.
class ZwillingSpiel extends ChangeNotifier {
  ZwillingSpiel(this.szene) {
    regler = [for (final r in szene.liste('regler')) Zwillingsregler(r)];
    leute = [for (final p in szene.liste('leute')) Zwillingsgast(p)];
    final f = (szene['farbe'] as Map? ?? const {'grad': 150, 'stark': 45}).cast<String, Object?>();
    farbziel = Offset.fromDirection((f['grad']! as num) * math.pi / 180, (f['stark']! as num) / 100);
    farbe = f['von'] == null ? Offset.zero : Offset.fromDirection((f['von']! as num) * math.pi / 180, 0.7);
    hell = szene.ja('dunkel') ? 0.1 : 1;
    genau = szene.zahl('genau', 1);
  }

  final Map<String, Object?> szene;
  late final List<Zwillingsregler> regler;
  late final List<Zwillingsgast> leute;

  /// Die Farbe steckt in einer Scheibe: Die Richtung ist der Farbton, zur Mitte hin wird alles schwarz.
  late final Offset farbziel;
  late Offset farbe;
  bool farbeSitzt = false;

  /// Wie hell der Bildschirm gestellt ist. Unter [hellGenug] sieht jede dunkle Farbe schwarz aus.
  late double hell;
  static const hellGenug = 0.65;
  late final double genau;

  double get spielraum => 3.2 * genau;
  double get farbraum => 0.105 * genau;

  /// Wer gerade erkannt oder falsch angetippt wurde.
  Zwillingsgast? zuletzt;

  /// Was der Tipp gerade von selbst bewegt: `hell`, `farbe` oder ein Regler.
  String? faehrt;
  bool glimmt = false;

  /// Was zuletzt eingerastet ist: `farbe` oder ein Regler.
  String? zuletztFest;
  int fehler = 0, tipps = 0;

  /// Sekunden, seit alles sitzt, und seit der Richtige feststeht.
  double nahtlos = 0, seit = 0;
  bool geschafft = false, fertig = false;

  bool get alleSitzen => farbeSitzt && regler.every((r) => r.sitzt);
  bool get zuDunkel => hell < hellGenug;

  Zwillingsregler? der(String was) => regler.where((r) => r.was == was).firstOrNull;

  /// Wie weit die Farbe noch daneben liegt, null bis eins.
  double get farbabstand => farbeSitzt ? 0 : math.min(1, (farbe - farbziel).distance);

  /// Eine Farbe aus der Scheibe, so hell, wie der Bildschirm gerade ist.
  static Color farbeBei(Offset v, double hell) {
    final r = math.min(1.0, v.distance), g = 0.03 + 1.22 * math.pow(hell, 1.5);
    return HSVColor.fromAHSV(1, (v.direction * 180 / math.pi + 360) % 360, 0.25 + 0.55 * r, math.min(1, (0.05 + 0.62 * math.pow(r, 1.2)) * g)).toColor();
  }

  /// Stellt den Bildschirm heller. Meldet sich, sobald man Farben unterscheiden kann.
  Zwillingsding? stelleHell(double v) {
    final war = zuDunkel;
    hell = v.clamp(0.06, 1.0);
    notifyListeners();
    return war && !zuDunkel ? Zwillingsding.hell : null;
  }

  /// Schiebt einen Regler. Kommt er dabei an der Einstellung von jemandem vorbei, fällt das auf.
  Zwillingsding? schiebe(Zwillingsregler r, double v) {
    if (geschafft || r.sitzt) return null;
    final a = r.wert, b = v.clamp(0.0, 100.0);
    r.wert = b;
    notifyListeners();
    for (final p in leute) {
      if (p.erkannt || p.was != r.was || math.max(a, b) < p.ab || math.min(a, b) > p.bis) continue;
      p.erkannt = true;
      zuletzt = p;
      return Zwillingsding.erkannt;
    }
    return null;
  }

  Zwillingsding? lass(Zwillingsregler r) {
    if (geschafft || r.sitzt) return null;
    if ((r.wert - r.ziel).abs() > spielraum) return null;
    r
      ..wert = r.ziel
      ..sitzt = true;
    zuletztFest = r.was;
    return _sitzt();
  }

  void mische(Offset v) {
    if (geschafft || farbeSitzt) return;
    farbe = v.distance > 1 ? v / v.distance : v;
    notifyListeners();
  }

  Zwillingsding? lassFarbe() {
    if (geschafft || farbeSitzt) return null;
    if (zuDunkel) return Zwillingsding.dunkel;
    if ((farbe - farbziel).distance > farbraum) return null;
    farbe = farbziel;
    farbeSitzt = true;
    zuletztFest = 'farbe';
    return _sitzt();
  }

  Zwillingsding _sitzt() {
    if (alleSitzen && leute.isEmpty) geschafft = true;
    notifyListeners();
    return geschafft ? Zwillingsding.geschafft : (alleSitzen ? Zwillingsding.alles : Zwillingsding.sitzt);
  }

  /// Wessen Handy ist es? Erst, wenn alles passt, sonst hört man nur, was man von ihm schon weiß.
  Zwillingsding? waehle(Zwillingsgast p) {
    if (geschafft) return null;
    zuletzt = p;
    if (!alleSitzen) return Zwillingsding.erst;
    glimmt = false;
    if (!p.richtig) {
      fehler++;
      notifyListeners();
      return Zwillingsding.falsch;
    }
    geschafft = true;
    notifyListeners();
    return Zwillingsding.geschafft;
  }

  /// Stellt das Nächste von selbst richtig ein. Am Schluss leuchtet erst das richtige Gesicht, dann ist es gewählt.
  Zwillingsding? tipp() {
    if (geschafft || faehrt != null) return null;
    tipps++;
    if (alleSitzen) {
      if (glimmt) return waehle(leute.firstWhere((p) => p.richtig));
      glimmt = true;
    } else {
      faehrt = !farbeSitzt && zuDunkel ? 'hell' : (farbeSitzt ? regler.firstWhere((r) => !r.sitzt).was : 'farbe');
    }
    notifyListeners();
    return null;
  }

  void schritt(double dt, void Function(Zwillingsding) melde) {
    void sag(Zwillingsding? w) => w == null ? null : melde(w);
    switch (faehrt) {
      case 'hell':
        sag(stelleHell(hell + dt * 1.1));
        if (hell >= 0.95) faehrt = null;
      case 'farbe':
        final weg = farbziel - farbe;
        if (weg.distance < dt * 0.9) {
          farbe = farbziel;
          faehrt = null;
          sag(lassFarbe());
        } else {
          mische(farbe + weg / weg.distance * dt * 0.9);
        }
      case final was?:
        final r = der(was)!, weg = r.ziel - r.wert;
        sag(schiebe(r, weg.abs() < dt * 60 ? r.ziel : r.wert + weg.sign * dt * 60));
        if (r.wert == r.ziel) {
          faehrt = null;
          sag(lass(r));
        }
      case _:
        break;
    }
    if (alleSitzen) nahtlos += dt;
    if (!geschafft || fertig) return;
    seit += dt;
    if (seit < 1.7) return;
    fertig = true;
    melde(Zwillingsding.fertig);
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: true, guete: math.max(1, 3 - (fehler + tipps > 2 ? 1 : 0) - (fehler + tipps > 6 ? 1 : 0)), gefunden: const {});
}
