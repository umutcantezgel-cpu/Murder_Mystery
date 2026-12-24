import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart';
import '../ermittlung/beweishand.dart';
import '../ermittlung/beweiskarte.dart' show Beweiskarte;
import '../ermittlung/gemeinsam/runde.dart';
import '../ermittlung/gemeinsam/teile.dart';
import '../ermittlung/kapitel.dart';
import '../ermittlung/stand.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';

/// Karten brauchen einen Stand, also liegen sie in einem leeren Kapitel.
final _mappe = Kapitel(const {'format': 'ermittlung/1', 'id': 'gericht', 'akte': 'gericht', 'nr': 1, 'titel': '', 'untertitel': '', 'minuten': 1, 'start': [0, 0]});
ErmittlungsStand kartenstand(Iterable<Fakt> karten) => ErmittlungsStand(_mappe, mitgebracht: {for (final f in karten) f.id: f});

/// Ein einzelner Beweis als Karte.
class Einzelkarte extends StatelessWidget {
  const Einzelkarte(this.fakt, {super.key, required this.mass});
  final Fakt fakt;
  final double mass;

  @override
  Widget build(BuildContext context) => Handkarte(fakt, stand: kartenstand([fakt]), herkunft: const {}, sprecher: (_) => null, mass: mass, hell: true);
}

/// Die anderen auf der Bank: Wer einen Beweis hochhält, streckt ihn neben sich aus. Haken oder Kreuz sagen, was
/// jemand von der eigenen Karte hält.
class Mitbank extends StatelessWidget {
  const Mitbank({super.key, required this.leute, required this.fakt, this.eigene, required this.breit, required this.onSchau});
  final List<Mitspieler> leute;
  final Fakt? Function(String id) fakt;

  /// Die Karte, die man gerade selbst hochhält.
  final String? eigene;
  final bool breit;
  final void Function(Mitspieler m, Fakt f) onSchau;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    final bild = breit ? 72.0 : 46.0;
    double mass(Fakt f) => math.min(breit ? 0.62 : 0.38, bild * 1.25 / Handkarte.hoehe(f, const {}, 1));
    return Flex(
      direction: breit ? Axis.vertical : Axis.horizontal,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: breit ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        for (final m in leute)
          () {
            final f = switch (m.karte) { final k? => fakt(k.fakt), null => null };
            final meint = m.nicken?.fakt == eigene ? m.nicken?.ja : null;
            return Padding(
              padding: breit ? const EdgeInsets.only(bottom: 14, right: 8) : const EdgeInsets.only(right: 12),
              child: Semantics(
                button: f != null,
                label: [f == null ? m.name : l.gericht_haelt(m.name, f.titel), if (meint != null) meint ? l.gericht_passt : l.gericht_passt_nicht].join('. '),
                excludeSemantics: true,
                onTap: f == null ? null : () => onSchau(m, f),
                child: GestureDetector(
                  key: ValueKey('mit-${m.id}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: f == null ? null : () => onSchau(m, f),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Die Karte kommt hinter dem Bild hervor; daneben ist auch auf kleinen Handys Platz.
                      AnimatedContainer(
                        duration: MBewegung.schnell(context),
                        width: f == null ? bild : bild * 0.8 + Beweiskarte.breite * mass(f),
                        height: bild,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: bild * 0.8,
                              bottom: 0,
                              child: AnimatedSwitcher(
                                duration: MBewegung.normal(context),
                                transitionBuilder: (kind, t) => FadeTransition(opacity: t, child: SlideTransition(position: Tween(begin: const Offset(-0.4, 0), end: Offset.zero).animate(t), child: kind)),
                                child: f == null ? const SizedBox.shrink() : Transform.rotate(key: ValueKey(f.id), angle: 0.03 + (m.farbe % 3) * 0.02, child: Einzelkarte(f, mass: mass(f))),
                              ),
                            ),
                            Positioned(
                              left: 0,
                              bottom: 0,
                              child: RundenBild(
                                look: m.look,
                                farbe: m.farbe,
                                da: m.da,
                                groesse: bild,
                                zeichen: switch (meint) { true => Icons.check_rounded, false => Icons.close_rounded, null => tutZeichen(m.tut) },
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (breit) Padding(padding: const EdgeInsets.only(top: 3), child: Text(m.name, style: s.marke.copyWith(color: rundenFarbe(m.farbe), fontSize: 17))),
                    ],
                  ),
                ),
              ),
            );
          }(),
      ],
    );
  }
}

/// Wer an der Reihe ist oder wer noch zuhört, neben den Gesichtern der anderen.
class Reihenzeile extends StatelessWidget {
  const Reihenzeile({super.key, required this.leute, required this.text, required this.hell, required this.breit});
  final List<Mitspieler> leute;
  final String text;

  /// Man ist selbst gemeint.
  final bool hell, breit;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s12),
      child: Row(
        children: [
          for (final m in leute) Padding(padding: const EdgeInsets.only(right: 10), child: RundenBild(look: m.look, farbe: m.farbe, da: m.da, groesse: breit ? 52 : 38, zeichen: tutZeichen(m.tut))),
          const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(text, style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.22, color: hell ? f.akzentHell : f.papier, shadows: const [Shadow(color: Color(0xE6000000), blurRadius: 4)])),
            ),
          ),
        ],
      ),
    );
  }
}

/// An einer Antwort: die Gesichter derer, die sie nehmen würden.
class Zeigende extends StatelessWidget {
  const Zeigende({super.key, required this.leute, required this.breit, required this.child, this.oben = -10});
  final List<Mitspieler> leute;
  final bool breit;
  final double oben;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          // Allein in der Reihe füllt die Antwort die Breite wie sonst auch.
          SizedBox(width: double.infinity, child: child),
          Positioned(
            right: breit ? 26 : 14,
            top: oben,
            child: IgnorePointer(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final m in leute)
                    TweenAnimationBuilder<double>(
                      key: ValueKey('zeigt-${m.id}'),
                      tween: Tween(begin: MBewegung.ruhig(context) ? 1 : 0, end: 1),
                      duration: MBewegung.schnell(context),
                      curve: Curves.easeOutBack,
                      builder: (context, t, kind) => Transform.scale(scale: t, child: kind),
                      child: Padding(padding: const EdgeInsets.only(left: 5), child: Semantics(label: m.name, child: RundenBild(look: m.look, farbe: m.farbe, groesse: breit ? 40 : 32))),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
}

/// Was jemand hochhält, aus der Nähe: lesen und sagen, ob es passt.
class Kartenblick extends StatelessWidget {
  const Kartenblick({super.key, required this.name, required this.fakt, required this.onNicken, required this.onZu});
  final String name;
  final Fakt fakt;
  final ValueChanged<bool> onNicken;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    final groesse = MediaQuery.sizeOf(context);
    final mass = math.min(1.35, groesse.height * 0.4 / Handkarte.hoehe(fakt, const {}, 1));
    return ErmittlungsFenster(
      titel: l.gericht_zeigt(name),
      onZu: onZu,
      kinder: [
        ExcludeSemantics(child: Center(child: Einzelkarte(fakt, mass: mass))),
        const SizedBox(height: MMass.s16),
        Text(fakt.titel, style: s.ueberschrift),
        if (fakt.text.isNotEmpty) Text(fakt.text, style: s.text.copyWith(fontSize: 18, height: 1.3)),
      ],
      knoepfe: [
        MKnopf(key: const ValueKey('gericht-passt'), text: l.gericht_passt, icon: Icons.check_rounded, onPressed: () => onNicken(true)),
        MKnopf(key: const ValueKey('gericht-passt-nicht'), text: l.gericht_passt_nicht, icon: Icons.close_rounded, art: MKnopfArt.zweit, onPressed: () => onNicken(false)),
      ],
    );
  }
}
