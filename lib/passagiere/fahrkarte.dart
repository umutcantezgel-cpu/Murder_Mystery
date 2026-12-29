import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import 'abend.dart';
import 'reise.dart';
import 'stimme.dart';
import 'tafel.dart';
import 'teile.dart';
import 'vorrat.dart';
import 'zeichen.dart';

/// Eine Seite, die sich über den Tisch legt.
class Ueberblatt extends StatelessWidget {
  const Ueberblatt({super.key, required this.titel, this.onZu, required this.child, this.knoepfe = const []});
  final String titel;
  final VoidCallback? onZu;
  final Widget child;
  final List<Widget> knoepfe;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: const Color(0xE602090C),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, rand.top + 8, 16, rand.bottom + 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: breit ? MainAxisSize.min : MainAxisSize.max,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(titel, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 38 : 27, height: 1.1, color: f.papier))),
                    if (onZu case final zu?) ZuKnopf(onZu: zu),
                  ],
                ),
                const SizedBox(height: 10),
                Flexible(fit: breit ? FlexFit.loose : FlexFit.tight, child: SingleChildScrollView(child: child)),
                if (knoepfe.isNotEmpty) const SizedBox(height: 12),
                for (final k in knoepfe) Padding(padding: const EdgeInsets.only(top: 6), child: k),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Vor dem Essen: wie das Wetter ist und was für Leute ohne Karte am Tisch sitzen.
class Vorspann extends StatelessWidget {
  const Vorspann({super.key, required this.abend, required this.wetter, required this.titel, required this.onZu});
  final Abend abend;
  final Wetter wetter;
  final String titel;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), v = abend.vorrat, liste = gezaehlt(abend.tisch.vorgabe), text = MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 19 : 16.5, height: 1.3), sagt = v.kapitaeninSagt['anfang']!;
    return Ueberblatt(
      titel: titel,
      onZu: onZu,
      knoepfe: [MKnopf(key: const ValueKey('pass-vorspann-zu'), text: abend.stand.gehoert.isEmpty ? l.pass_zu_tisch : l.pass_weiter, gross: true, icon: Icons.dinner_dining_rounded, onPressed: onZu)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Kapitaenswort(sagt[abend.saat.abs() % sagt.length]),
          const SizedBox(height: 16),
          Text(l.pass_vorspann(abend.n), style: text),
          const SizedBox(height: 10),
          for (final t in liste) Padding(padding: const EdgeInsets.only(bottom: 8), child: Bildzeile.icon(trickbild(t.trick), trickzahl(l, v, t), v.tricks[t.trick]!.regel, farbe: const Color(0xFFB84530))),
          if (wetter != Wetter.klar) Padding(padding: const EdgeInsets.only(bottom: 8), child: Bildzeile.icon(wetterbild(wetter), v.wetter[wetter]!.name, v.wetter[wetter]!.regel, farbe: const Color(0xFF6FB3BF))),
          const SizedBox(height: 4),
          Text(l.pass_grundregel, style: text),
        ],
      ),
    );
  }
}

/// „Die Fahrkarte, bitte!“: Entweder kommt eine Karte auf den Tisch oder ein Geständnis.
class Kartenszene extends StatelessWidget {
  const Kartenszene({super.key, required this.abend, required this.platz, required this.wie, this.knoepfe, required this.onWeiter});
  final Abend abend;
  final int platz;
  final Frage wie;
  final List<Widget> Function(BuildContext context)? knoepfe;
  final VoidCallback onWeiter;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), a = abend, v = a.vorrat, p = a.person(platz), ohne = wie == Frage.ohneKarte, breit = MRahmen.doppelseite(context), saat = a.saat.abs() + platz * 7 + a.stand.falsch;
    String eins(List<String> x) => x[saat % x.length];
    final spruch = ohne ? eins(v.ertappt) : eins(v.empoert);
    return Ueberblatt(
      titel: ohne ? l.pass_ohne_titel : l.pass_mit_titel,
      knoepfe: knoepfe?.call(context) ?? [MKnopf(key: const ValueKey('pass-karte-weiter'), text: l.pass_weiter, gross: true, icon: Icons.arrow_forward_rounded, onPressed: onWeiter)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TweenAnimationBuilder(
            tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.0, end: 1.0),
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutBack,
            builder: (context, t, kind) => Transform.translate(offset: Offset(0, 60 * (1 - t)), child: Transform.rotate(angle: 0.03 * (1 - t) - 0.012, child: kind)),
            child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: Fahrkarte(person: p, beruf: a.berufsname(platz), ohne: ohne, hafen: l.pass_kapitaenstisch))),
          ),
          const SizedBox(height: 16),
          Blatt(rand: ohne ? Saal.ohne : Saal.mit, child: Text(spruch, style: papierschrift(context, plus: 1).copyWith(fontWeight: FontWeight.w700))),
          const SizedBox(height: 10),
          if (ohne)
            Gastwort(p.stimme, [spruch, p.grund], child: Blatt(rand: Saal.ohne, child: Text(p.grund, style: papierschrift(context, plus: 1))))
          else
            Kapitaenswort(
              wie == Frage.geschuetzt ? l.pass_geschuetzt : (a.geduld <= 0 ? v.kapitaeninSagt['aus']!.first : (a.geduld == 1 ? v.kapitaeninSagt['letzte']!.first : eins(v.kapitaeninSagt['falsch']!))),
              streng: wie != Frage.geschuetzt,
              davor: [(wer: p.stimme, text: spruch)],
              unten: wie == Frage.geschuetzt
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: DecoratedBox(decoration: BoxDecoration(color: Saal.tinte, borderRadius: BorderRadius.circular(6)), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), child: Row(children: [Geduldsanker(math.max(0, a.geduld), von: a.geduld + 1, groesse: breit ? 26 : 22)]))),
                    ),
            ),
        ],
      ),
    );
  }
}

/// Die Fahrkarte selbst, mit Bild und Stempel. Wer keine hat, bekommt einen leeren Abriss.
class Fahrkarte extends StatelessWidget {
  const Fahrkarte({super.key, required this.person, required this.beruf, required this.ohne, required this.hafen, this.stempel});
  final Person person;
  final String beruf, hafen;
  final bool ohne;
  final String? stempel;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), g = breit ? 150.0 : 104.0;
    return AlsBild(
      rand: 14,
      child: CustomPaint(
        painter: _Kartenpapier(ohne),
        child: Padding(
          padding: EdgeInsets.all(breit ? 22 : 16),
          child: Row(
            children: [
              Container(
                width: g,
                height: g * 1.12,
                decoration: BoxDecoration(color: const Color(0xFF17323A), border: Border.all(color: const Color(0xFFFFFFFF), width: 4), boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 4, offset: Offset(0, 2))]),
                child: ClipRect(child: OverflowBox(maxHeight: g * 1.12, alignment: Alignment.bottomCenter, child: Portrait(look: person.look, size: g * 1.06, stimmung: ohne ? PortraitStimmung.erschrocken : PortraitStimmung.misstrauisch))),
              ),
              SizedBox(width: breit ? 20 : 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.pass_schiff, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 17 : 14.5, height: 1.1, fontWeight: FontWeight.w700, color: const Color(0xFF2C7F8C))),
                    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(person.name, style: MRohSchrift.titel.copyWith(fontSize: breit ? 36 : 27, height: 1.12, color: Saal.tinte))),
                    Text(person.wer, style: papierschrift(context, plus: -1).copyWith(height: 1.15)),
                    const SizedBox(height: 8),
                    Transform.rotate(
                      angle: -0.07,
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(9, 2, 9, 3),
                        decoration: BoxDecoration(border: Border.all(color: ohne ? const Color(0xFFB8301F) : const Color(0xFF1F7A5A), width: 2.6), borderRadius: BorderRadius.circular(5)),
                        child: FittedBox(fit: BoxFit.scaleDown, child: Text(stempel ?? (ohne ? l.pass_stempel_ohne : l.pass_stempel_mit), style: MRohSchrift.titel.copyWith(fontSize: breit ? 27 : 21, height: 1.15, color: ohne ? const Color(0xFFB8301F) : const Color(0xFF1F7A5A)))),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Kartenpapier extends CustomPainter {
  const _Kartenpapier(this.ohne);
  final bool ohne;

  @override
  void paint(Canvas c, Size s) {
    // Rundum gezahnt wie von der Rolle gerissen.
    const zahn = 9.0;
    final form = Path()..addRect(Offset.zero & s);
    final loecher = Path();
    for (var y = zahn; y < s.height; y += zahn * 1.9) {
      loecher
        ..addOval(Rect.fromCircle(center: Offset(0, y), radius: zahn * 0.42))
        ..addOval(Rect.fromCircle(center: Offset(s.width, y), radius: zahn * 0.42));
    }
    c
      ..drawPath(form.shift(const Offset(0, 5)), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6))
      ..save()
      ..clipPath(form)
      ..drawRect(Offset.zero & s, Paint()..color = ohne ? const Color(0xFFE9E2D2) : const Color(0xFFF7E3B0));
    final welle = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1..color = const Color(0x332C7F8C);
    for (var y = 8.0; y < s.height + 12; y += 13) {
      final w = Path()..moveTo(0, y);
      for (var x = 0.0; x < s.width; x += 24) {
        w.quadraticBezierTo(x + 6, y - 5, x + 12, y);
        w.quadraticBezierTo(x + 18, y + 5, x + 24, y);
      }
      c.drawPath(w, welle);
    }
    c
      ..drawPath(loecher, Paint()..color = const Color(0xFF060F12))
      ..drawRect((Offset.zero & s).deflate(8), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0x882C7F8C))
      ..restore();
  }

  @override
  bool shouldRepaint(_Kartenpapier alt) => alt.ohne != ohne;
}

/// Wer es war und wer nur Unsinn geredet hat, wenn der Abend vorbei ist.
class Aufklaerung extends StatelessWidget {
  const Aufklaerung({super.key, required this.abend});
  final Abend abend;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), a = abend, t = a.tisch, breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 17.5 : 15.5, height: 1.25);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < a.n; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(shape: BoxShape.circle, color: t.arten[i] == null ? Saal.mit : Saal.ohne),
                  child: AlsBild(child: Portrait(look: a.person(i).look, size: 46, circle: true, stimmung: PortraitStimmung.freundlich)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${a.name(i)}: ${t.arten[i] == null ? (t.sagtFalsches(i) ? (t.krank.contains(i) ? l.pass_war_seekrank : l.pass_war_verwirrt) : l.pass_war_mit) : a.vorrat.tricks[t.arten[i]!]!.name}',
                        style: text.copyWith(fontWeight: FontWeight.w800, color: t.arten[i] == null ? (t.sagtFalsches(i) ? const Color(0xFFFFD58A) : const Color(0xFFB5E8CF)) : const Color(0xFFFFB09C)),
                      ),
                      if (t.aussagen[i] case final s?) Text(a.vorrat.satz(s, t.berufe[i], a.name), style: text.copyWith(color: MFarben.von(context).papier.withValues(alpha: 0.85))),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
