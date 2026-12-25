part of 'portrait.dart';

/// Gemütslage einer Büste. Sie folgt aus dem Gespräch, nie aus der Lösung.
enum PortraitStimmung { ruhig, freundlich, aergerlich, traurig, erschrocken, misstrauisch, schlafend }

/// Was ein Gesicht gerade tut, stufenlos zwischen zwei Stimmungen mischbar.
@immutable
class Miene {
  const Miene({
    this.innen = 0,
    this.aussen = 0,
    this.hoch = 0,
    this.schief = 0,
    this.weite = 1,
    this.zu = 0,
    this.unterlid = 0,
    this.pupille = 1,
    this.blick = Offset.zero,
    this.winkel = 0,
    this.breite = 1,
    this.offen = 0,
    this.schmal = 0,
    this.roete = 0,
  });

  factory Miene.fuer(PortraitStimmung s) => switch (s) {
    PortraitStimmung.ruhig => const Miene(),
    PortraitStimmung.freundlich => const Miene(hoch: 0.5, aussen: 0.35, weite: 0.92, unterlid: 0.5, winkel: 1, breite: 1.1, roete: 0.5),
    PortraitStimmung.aergerlich => const Miene(innen: 1.7, aussen: -0.7, hoch: -0.5, weite: 0.8, unterlid: 0.35, winkel: -0.7, breite: 0.96, schmal: 0.5, roete: 0.8, pupille: 0.94),
    PortraitStimmung.traurig => const Miene(innen: -1.7, aussen: 1.0, hoch: 0.2, weite: 0.8, unterlid: 0.1, winkel: -0.85, breite: 0.92, schmal: 0.15, blick: Offset(0, 0.45)),
    PortraitStimmung.erschrocken => const Miene(innen: -0.7, hoch: 1.9, weite: 1.42, unterlid: -0.25, winkel: -0.25, breite: 0.78, offen: 0.6, pupille: 0.76),
    PortraitStimmung.misstrauisch => const Miene(innen: 0.6, hoch: -0.1, schief: 1, weite: 0.68, unterlid: 0.55, winkel: -0.3, breite: 0.94, schmal: 0.35, blick: Offset(0.55, 0)),
    PortraitStimmung.schlafend => const Miene(zu: 1, hoch: 0.25, innen: -0.25, winkel: 0.15, breite: 0.94, offen: 0.06),
  };

  /// Augenbrauen: innen und außen nach unten, im Ganzen nach oben, eine hoch.
  final double innen, aussen, hoch, schief;

  /// Lider: wie weit offen, wie weit das untere hochzieht.
  final double weite, unterlid, pupille;

  /// Geschlossene Augen, solange jemand schläft (0 bis 1).
  final double zu;

  /// Blick zur Seite (positiv: in Blickrichtung des Kopfs) und nach unten.
  final Offset blick;

  /// Mundwinkel hoch, Mundbreite, offen (0 bis 1), zusammengepresst.
  final double winkel, breite, offen, schmal;
  final double roete;

  static Miene mische(Miene a, Miene b, double t) {
    double m(double x, double y) => x + (y - x) * t;
    return Miene(
      innen: m(a.innen, b.innen),
      aussen: m(a.aussen, b.aussen),
      hoch: m(a.hoch, b.hoch),
      schief: m(a.schief, b.schief),
      weite: m(a.weite, b.weite),
      zu: m(a.zu, b.zu),
      unterlid: m(a.unterlid, b.unterlid),
      pupille: m(a.pupille, b.pupille),
      blick: Offset.lerp(a.blick, b.blick, t)!,
      winkel: m(a.winkel, b.winkel),
      breite: m(a.breite, b.breite),
      offen: m(a.offen, b.offen),
      schmal: m(a.schmal, b.schmal),
      roete: m(a.roete, b.roete),
    );
  }

  /// Dieselbe Miene mit dem Mund mindestens so weit offen und anderem Blick.
  Miene mit({double? offen, Offset? blick}) => Miene(
    innen: innen,
    aussen: aussen,
    hoch: hoch,
    schief: schief,
    weite: weite,
    zu: zu,
    unterlid: unterlid,
    pupille: pupille,
    blick: blick ?? this.blick,
    winkel: winkel,
    breite: breite,
    offen: offen ?? this.offen,
    schmal: schmal,
    roete: roete,
  );

  @override
  bool operator ==(Object other) =>
      other is Miene &&
      other.innen == innen &&
      other.aussen == aussen &&
      other.hoch == hoch &&
      other.schief == schief &&
      other.weite == weite &&
      other.zu == zu &&
      other.unterlid == unterlid &&
      other.pupille == pupille &&
      other.blick == blick &&
      other.winkel == winkel &&
      other.breite == breite &&
      other.offen == offen &&
      other.schmal == schmal &&
      other.roete == roete;

  @override
  int get hashCode => Object.hash(innen, aussen, hoch, schief, weite, zu, unterlid, pupille, blick, winkel, breite, offen, schmal, roete);
}
