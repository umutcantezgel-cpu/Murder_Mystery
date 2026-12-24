import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/router.dart';
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../ermittlung/rueckblick.dart' show zeigeRueckblick;
import '../ermittlung/siegel.dart' show Goldsiegel;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/haptics.dart';
import 'postkarte.dart';
import 'schattenriss.dart' show EulenZeichen;

/// Ein Sofortbild an der Wand: ein Kapitel oder eine Folge des Nachtradios.
sealed class Wandbild {
  const Wandbild({required this.schluessel, required this.titel, required this.text, required this.onTap});

  final Key schluessel;
  final String titel;

  /// Was ein Bildschirmleser dazu sagt.
  final String text;
  final VoidCallback? onTap;

  /// Hängt schon am roten Faden.
  bool get dran;
}

class Kapitelbild extends Wandbild {
  const Kapitelbild({required super.schluessel, required super.titel, required super.text, required super.onTap, required this.id, required this.nr, required this.offen, required this.naechstes, this.frisch = false, this.sterne, this.siegel = false});

  /// Kennung des Kapitels, zugleich der Name seines Fotos.
  final String id;
  final int nr;
  final bool offen, naechstes;

  /// Noch nie aufgeschlagen: Das Foto entwickelt sich vor den Augen.
  final bool frisch;

  /// Sterne aus dem Bericht, wenn das Kapitel gelöst ist.
  final int? sterne;

  /// Unter goldenem Siegel gelöst.
  final bool siegel;

  static String pfad(String id) => 'assets/kapitel/$id.webp';

  @override
  bool get dran => offen;
}

class Radiobild extends Wandbild {
  const Radiobild({required super.schluessel, required super.titel, required super.text, required super.onTap, required this.neu});

  final bool neu;

  @override
  bool get dran => true;
}

/// Die Kapitel eines Teils als Sofortbilder, von Nadel zu Nadel läuft der rote Faden. Gelöste tragen ihre
/// Sterne, das nächste entwickelt sich gerade, was noch kommt, ist noch dunkel und ohne Aufschrift.
class Kapitelwand extends StatelessWidget {
  const Kapitelwand(this.bilder, {super.key});

  final List<Wandbild> bilder;

  static const _winkel = [-0.03, 0.022, -0.012, 0.03, -0.024, 0.014, 0.026, -0.018];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          final spalten = (w / 168).floor().clamp(2, 4);
          final luecke = w < 480 ? 14.0 : 22.0;
          final breite = (w - (spalten - 1) * luecke) / spalten;
          final hoehe = _Sofortbild.hoehe(context, breite);
          // Jede Spalte hängt etwas tiefer: Der Blick läuft mit dem Faden nach rechts unten.
          final stufe = w < 480 ? 26.0 : 14.0;
          final zeile = hoehe + (w < 480 ? 26 : 24);
          Offset ort(int i) => Offset((i % spalten) * (breite + luecke), (i ~/ spalten) * zeile + (i % spalten) * stufe);
          final nadeln = [for (final (i, b) in bilder.indexed) if (b.dran) ort(i) + Offset(breite / 2, _Sofortbild.nadel)];
          final reihen = (bilder.length / spalten).ceil();
          final letzte = bilder.isEmpty ? 0 : (bilder.length - 1) % spalten;
          return SizedBox(
            height: bilder.isEmpty ? 0 : (reihen - 1) * zeile + hoehe + (reihen > 1 ? spalten - 1 : letzte) * stufe + 10,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Der Weg zurück an den Zeilenanfang läuft hinter den Bildern entlang.
                Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Faden(nadeln, spalten: spalten, vorn: false)))),
                for (final (i, b) in bilder.indexed)
                  Positioned(
                    left: ort(i).dx,
                    top: ort(i).dy,
                    width: breite,
                    height: hoehe,
                    child: _Sofortbild(b, key: b.schluessel, winkel: _winkel[i % _winkel.length]),
                  ),
                Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Faden(nadeln, spalten: spalten, vorn: true)))),
              ],
            ),
          );
        },
      );
}

class _Faden extends CustomPainter {
  const _Faden(this.nadeln, {required this.spalten, required this.vorn});

  final List<Offset> nadeln;
  final int spalten;
  final bool vorn;

  static const _rot = Color(0xFFD23344);

  @override
  void paint(Canvas canvas, Size size) {
    final weg = Path();
    for (var i = 1; i < nadeln.length; i++) {
      final a = nadeln[i - 1], b = nadeln[i];
      if ((b.dx > a.dx) != vorn) continue;
      weg.moveTo(a.dx, a.dy);
      final m = (a + b) / 2;
      weg.quadraticBezierTo(m.dx, m.dy + 12, b.dx, b.dy);
    }
    // Am letzten Bild hängt das Ende lose herunter, bis es weitergeht.
    if (vorn && nadeln.isNotEmpty) {
      final p = nadeln.last;
      weg
        ..moveTo(p.dx, p.dy)
        ..cubicTo(p.dx + 10, p.dy + 16, p.dx + 26, p.dy + 4, p.dx + 24, p.dy + 26)
        ..cubicTo(p.dx + 23, p.dy + 38, p.dx + 34, p.dy + 40, p.dx + 36, p.dy + 32);
    }
    canvas
      ..drawPath(weg.shift(const Offset(1, 4)), Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0x59000000))
      ..drawPath(weg, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..strokeCap = StrokeCap.round..color = _rot);
    if (!vorn) return;
    for (final p in nadeln) {
      canvas
        ..drawCircle(p + const Offset(1.5, 3), 6.5, Paint()..color = const Color(0x66000000))
        ..drawCircle(p, 6.5, Paint()..color = _rot)
        ..drawCircle(p + const Offset(-1.8, -2), 2.2, Paint()..color = const Color(0xCCFFFFFF));
    }
  }

  @override
  bool shouldRepaint(_Faden alt) => alt.vorn != vorn || alt.spalten != spalten || alt.nadeln.length != nadeln.length || (nadeln.isNotEmpty && alt.nadeln.last != nadeln.last);
}

class _Sofortbild extends StatefulWidget {
  const _Sofortbild(this.bild, {super.key, required this.winkel});

  final Wandbild bild;
  final double winkel;

  static const nadel = 5.0;
  static const _rand = 7.0;

  static double _schrift(double breite) => breite < 190 ? 19 : 22;
  static double _unterschrift(BuildContext context, double breite) => MediaQuery.textScalerOf(context).scale(_schrift(breite)) * 1.05 * 2 + 12;
  static double hoehe(BuildContext context, double breite) => _rand + (breite - 2 * _rand) / 1.5 + _unterschrift(context, breite);

  @override
  State<_Sofortbild> createState() => _SofortbildState();
}

class _SofortbildState extends State<_Sofortbild> {
  bool _an = false;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final b = widget.bild;
    final naechstes = b is Kapitelbild && b.naechstes;
    final zu = b.onTap == null;
    final an = _an && !zu;
    return Semantics(
      button: !zu,
      enabled: !zu,
      label: b.text,
      excludeSemantics: true,
      onTap: b.onTap,
      child: AnimatedRotation(
        turns: (an ? 0 : widget.winkel) / (2 * math.pi),
        alignment: Alignment.topCenter,
        duration: MBewegung.schnell(context),
        curve: Curves.easeOutBack,
        child: AnimatedScale(
          scale: an ? 1.05 : 1,
          alignment: Alignment.topCenter,
          duration: MBewegung.schnell(context),
          curve: Curves.easeOutCubic,
          child: AlsBild(
            rand: 40,
            feinheit: 1.5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: zu ? const Color(0xFFB9B2A6) : const Color(0xFFF7F3EA),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: an ? 0.65 : 0.5), blurRadius: an ? 22 : 10, offset: Offset(2, an ? 12 : 6)),
                  if (an || naechstes) BoxShadow(color: f.signal, spreadRadius: 3),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: b.onTap,
                  onHover: (x) => setState(() => _an = x),
                  onFocusChange: (x) => setState(() => _an = x),
                  hoverColor: Colors.transparent,
                  focusColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: LayoutBuilder(
                    builder: (context, box) => Padding(
                      padding: const EdgeInsets.fromLTRB(_Sofortbild._rand, _Sofortbild._rand, _Sofortbild._rand, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AspectRatio(aspectRatio: 1.5, child: switch (b) { final Kapitelbild k => _foto(context, k), Radiobild(:final neu) => _radio(neu) }),
                          Expanded(
                            child: zu
                                ? const SizedBox.shrink()
                                : Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 2),
                                    child: Center(
                                      child: Text(
                                        b.titel,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: MDruckSchrift.hand.copyWith(fontSize: MKlareSchrift.an ? _Sofortbild._schrift(box.maxWidth) - 4 : _Sofortbild._schrift(box.maxWidth), height: 1.05, color: MDruck.tinte),
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _foto(BuildContext context, Kapitelbild k) {
    final f = MFarben.von(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        Kapitelfoto(k.id, entwickelt: k.offen, frisch: k.frisch),
        Positioned(
          left: 0,
          top: 0,
          child: DecoratedBox(
            decoration: ShapeDecoration(color: k.offen ? f.signal : const Color(0xFF3A3436), shape: const MSchraege(schraege: 7)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(9, 1, 15, 2),
              child: Text('${k.nr}', textScaler: TextScaler.noScaling, style: MPapierSchrift.titel.copyWith(fontSize: 21, height: 1.15, color: k.offen ? f.signalAuf : const Color(0xFFB9B2A6))),
            ),
          ),
        ),
        if (k.sterne case final n?) Positioned(right: 5, bottom: 4, child: Sternreihe(n, groesse: 21)),
        if (k.siegel) const Positioned(right: 4, top: 4, child: Goldsiegel(groesse: 38)),
        if (k.naechstes)
          Positioned(
            left: 0,
            bottom: 7,
            child: DecoratedBox(
              decoration: ShapeDecoration(color: f.signal, shape: const MSchraege(schraege: 8)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 3, 18, 3),
                child: Text(L.of(context).geschichte_als_naechstes, textScaler: TextScaler.noScaling, style: MPapierSchrift.marke.copyWith(fontSize: 14, color: f.signalAuf)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _radio(bool neu) => DecoratedBox(
        decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -0.1), radius: 0.9, colors: [Color(0xFF33407A), Color(0xFF12142B)])),
        child: Stack(alignment: Alignment.center, children: [
          const EulenZeichen(groesse: 74),
          if (neu) const Positioned(right: 8, top: 8, child: CircleAvatar(radius: 6, backgroundColor: Color(0xFFFFC44D))),
        ]),
      );
}

/// Die drei Sterne eines gelösten Kapitels, mit dunklem Rand, damit sie auf jedem Foto stehen.
class Sternreihe extends StatelessWidget {
  const Sternreihe(this.sterne, {super.key, this.groesse = 20});

  final int sterne;
  final double groesse;

  @override
  Widget build(BuildContext context) => Semantics(
        label: L.of(context).ermittlung_sterne(sterne),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var n = 1; n <= 3; n++)
            Icon(
              n <= sterne ? Icons.star_rounded : Icons.star_outline_rounded,
              size: groesse,
              color: n <= sterne ? const Color(0xFFFFC44D) : const Color(0xFFF7F3EA),
              shadows: const [Shadow(blurRadius: 5), Shadow(blurRadius: 2)],
            ),
        ]),
      );
}

/// Das Foto eines Kapitels: ein Blick auf seinen Schauplatz. Unentwickelt ist es fast schwarz.
class Kapitelfoto extends StatelessWidget {
  const Kapitelfoto(this.id, {super.key, this.entwickelt = true, this.frisch = false});

  final String id;
  final bool entwickelt, frisch;

  @override
  Widget build(BuildContext context) {
    final bild = Image.asset(Kapitelbild.pfad(id), fit: BoxFit.cover, isAntiAlias: true, filterQuality: FilterQuality.medium, excludeFromSemantics: true, errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF241E21)));
    if (!entwickelt) return _unter(bild, 0.93);
    if (!frisch || MBewegung.ruhig(context)) return bild;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.97, end: 0),
      duration: const Duration(milliseconds: 2600),
      curve: const Interval(0.12, 1, curve: Curves.easeInOutSine),
      builder: (context, v, kind) => _unter(kind!, v),
      child: bild,
    );
  }

  Widget _unter(Widget bild, double deckung) => Stack(fit: StackFit.expand, children: [
        bild,
        if (deckung > 0)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [
                Color.lerp(const Color(0xFF2B2329), const Color(0xFF6B4A2C), 1 - deckung)!.withValues(alpha: deckung),
                Color.lerp(const Color(0xFF120E12), const Color(0xFF3A2A20), 1 - deckung)!.withValues(alpha: deckung),
              ]),
            ),
          ),
      ]);
}

/// Ein Sofortbild für sich allein, mit dem Titel des Kapitels auf dem Rand.
class Fotoabzug extends StatelessWidget {
  const Fotoabzug(this.id, {super.key, required this.titel, required this.breite, this.sterne, this.siegel = false, this.frisch = false, this.winkel = -0.018});

  final String id, titel;
  final double breite, winkel;
  final int? sterne;
  final bool frisch, siegel;

  @override
  Widget build(BuildContext context) {
    final rand = (breite * 0.032).clamp(6.0, 14.0);
    final schrift = (breite * 0.078).clamp(17.0, 32.0);
    return Transform.rotate(
      angle: winkel,
      child: AlsBild(
        rand: breite * 0.2,
        feinheit: 1.5,
        child: Container(
          width: breite,
          padding: EdgeInsets.fromLTRB(rand, rand, rand, 0),
          decoration: BoxDecoration(color: const Color(0xFFF7F3EA), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.7), blurRadius: breite * 0.08, offset: Offset(4, breite * 0.04))]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            AspectRatio(
              aspectRatio: 1.5,
              child: Stack(fit: StackFit.expand, children: [
                Kapitelfoto(id, frisch: frisch),
                if (sterne case final n?) Positioned(right: 10, bottom: 8, child: Sternreihe(n, groesse: 34)),
                if (siegel) Positioned(right: 10, top: 10, child: Goldsiegel(groesse: breite * 0.17)),
              ]),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(4, rand, 4, rand * 1.3),
              child: Semantics(header: true, child: Text(titel, textAlign: TextAlign.center, style: MDruckSchrift.hand.copyWith(fontSize: MKlareSchrift.an ? schrift * 0.8 : schrift, height: 1.05, color: MDruck.tinte))),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Nimmt ein Sofortbild von der Wand: groß in der Hand, dazu worum es geht und wie lange es dauert.
Future<void> zeigeKapitelbild(BuildContext context, {required Kapitelbild bild, required String untertitel, required String dauer, required bool angefangen, required VoidCallback onLos}) {
  Klang.instanz.spiele('karte', laut: 0.6);
  Haptics.light();
  final farben = Theme.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.78),
    transitionDuration: MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 320),
    transitionBuilder: (context, an, _, kind) {
      final v = Curves.easeOutCubic.transform(an.value);
      return Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 40 * (1 - v)), child: Transform.scale(scale: 0.9 + 0.1 * v, child: kind)));
    },
    pageBuilder: (context, _, _) => Theme(data: farben, child: Material(type: MaterialType.transparency, child: _InDerHand(bild: bild, untertitel: untertitel, dauer: dauer, angefangen: angefangen, onLos: onLos))),
  );
}

class _InDerHand extends StatelessWidget {
  const _InDerHand({required this.bild, required this.untertitel, required this.dauer, required this.angefangen, required this.onLos});

  final Kapitelbild bild;
  final String untertitel, dauer;
  final bool angefangen;
  final VoidCallback onLos;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final g = MediaQuery.sizeOf(context);
    final breite = math.min(g.width - 48, math.min(560.0, g.height * 0.72));
    void zu() => Navigator.of(context).pop();
    return MFokusFang(
      onZurueck: zu,
      child: SafeArea(
        child: Stack(children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 56),
              child: SizedBox(
                width: breite,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Fotoabzug(bild.id, titel: bild.titel, breite: breite, sterne: bild.sterne, siegel: bild.siegel),
                    const SizedBox(height: MMass.s32),
                    Text('${l.geschichte_kapitel_zu(bild.nr)}  ·  $dauer', style: MPapierSchrift.marke.copyWith(color: f.akzentHell)),
                    const SizedBox(height: MMass.s8),
                    Text(untertitel, style: MPapierSchrift.erzaehler.copyWith(color: f.papier)),
                    const SizedBox(height: MMass.s24),
                    MKnopf(
                      text: bild.sterne != null ? l.geschichte_nochmal : (angefangen ? l.geschichte_weiter : l.geschichte_aufschlagen),
                      icon: Icons.play_arrow_rounded,
                      gross: true,
                      breit: true,
                      onPressed: () {
                        zu();
                        onLos();
                      },
                    ),
                    if (bild.sterne case final sterne?) ...[
                      const SizedBox(height: MMass.s16),
                      _Werkzeugleiste([
                        (l.ermittlung_rueck, Icons.theaters_rounded, () => zeigeRueckblick(Navigator.of(context), bild.id)),
                        (
                          l.wege_knopf,
                          Icons.alt_route_rounded,
                          () {
                            final weg = GoRouter.of(context);
                            zu();
                            weg.go('${Routes.geschichteWege}?kapitel=${bild.id}');
                          },
                        ),
                        (l.postkarte_teilen, Icons.ios_share_rounded, () => zeigePostkarte(context, id: bild.id, nr: bild.nr, titel: bild.titel, sterne: sterne, siegel: bild.siegel)),
                      ]),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Positioned(top: MMass.s8, right: MMass.s8, child: ZuKnopf(onZu: zu)),
        ]),
      ),
    );
  }
}

/// Was man mit einem gelösten Kapitel sonst noch tun kann: Zeichen über Wort, nebeneinander. Bei großer
/// Schrift stehen die Knöpfe untereinander.
class _Werkzeugleiste extends StatelessWidget {
  const _Werkzeugleiste(this.knoepfe);
  final List<(String, IconData, VoidCallback)> knoepfe;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    if (MediaQuery.textScalerOf(context).scale(10) > 13) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (text, zeichen, tut) in knoepfe) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: MKnopf(text: text, icon: zeichen, art: MKnopfArt.zweit, breit: true, onPressed: tut)),
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (text, zeichen, tut)) in knoepfe.indexed) ...[
            if (i > 0) const SizedBox(width: MMass.s8),
            Expanded(
              child: Semantics(
                button: true,
                child: Material(
                  color: f.flaecheHoch.withValues(alpha: 0.9),
                  child: InkWell(
                    onTap: tut,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(6, 12, 6, 10),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(zeichen, color: f.akzentHell, size: 26),
                        const SizedBox(height: 6),
                        Text(text, textAlign: TextAlign.center, style: MSchrift.von(context).text.copyWith(fontSize: 14.5, height: 1.15, color: f.papier)),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
