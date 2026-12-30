import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../ohrenzeuge/band.dart' show Satz;
import '../stil/stil.dart';
import 'film.dart';
import 'gespraech.dart' show Kopfbild;
import 'vorstellung.dart';

/// Was beim Dreh neben dem Film noch dazugehört: welche Klappen es schon gibt und Vilma, die zu jeder etwas sagt.
class Drehregie {
  const Drehregie({required this.stimme, required this.gesehen, required this.fertig, this.live = false});
  final Kapitelstimme stimme;

  /// Vor vollem Saal: Da gibt es keine zweite Klappe.
  final bool live;

  /// Blätter, mit denen die Szene schon einmal gedreht wurde.
  final Set<String> Function(int szene) gesehen;

  /// Eine Klappe ist im Kasten.
  final void Function(int szene, String blatt) fertig;
}

const _tinte = Color(0xFF231712), _papier = Color(0xFFF1E5C8), _kreide = Color(0xFFF4ECD6);

/// Eine Seite aus Vilmas Drehbuch. Steht auf der Leinwand, bis ein Blatt gewählt ist.
class Drehbuchblatt extends StatelessWidget {
  const Drehbuchblatt({super.key, required this.nr, required this.auftrag, this.titel});
  final int nr;
  final Satz auftrag;
  final String? titel;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final g = box.maxWidth, s = MSchrift.von(context);
          return ColoredBox(
            color: const Color(0xFF0C0908),
            child: Center(
              child: Transform.rotate(
                angle: -0.012,
                child: Container(
                  width: g * 0.84,
                  constraints: BoxConstraints(maxHeight: box.maxHeight * 0.9),
                  padding: EdgeInsets.fromLTRB(g * 0.075, g * 0.035, g * 0.05, g * 0.045),
                  decoration: const BoxDecoration(color: _papier, boxShadow: [BoxShadow(color: Color(0x99000000), blurRadius: 18, offset: Offset(0, 8))]),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (titel case final t?) Text(t, style: s.marke.copyWith(fontSize: (g * 0.026).clamp(13, 20), color: const Color(0xFFB4281C))),
                        Text(L.of(context).kino_dreh_seite(nr), style: s.ueberschrift.copyWith(fontSize: (g * 0.036).clamp(17, 30), height: 1.2, color: _tinte)),
                        Container(height: 2, margin: EdgeInsets.symmetric(vertical: g * 0.014), color: _tinte.withValues(alpha: 0.75)),
                        Text(auftrag.text, style: s.text.copyWith(fontSize: (g * 0.046).clamp(18, 38), height: 1.3, color: _tinte)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}

/// Die Klappe nach einer Szene: Nummer, wie sie heißt und ob es so im Drehbuch stand.
class Klappentafel extends StatelessWidget {
  const Klappentafel({super.key, required this.szene, required this.wievielte, required this.klappe});
  final int szene, wievielte;
  final Klappe klappe;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final l = L.of(context), g = math.min(box.maxWidth, box.maxHeight * 4 / 3), s = MSchrift.von(context);
          return ColoredBox(
            color: const Color(0xFF0C0908),
            child: Center(
              child: SizedBox(
                width: g * 0.76,
                height: g * 0.56,
                child: TweenAnimationBuilder(
                  key: ObjectKey(klappe),
                  tween: Tween(begin: MBewegung.ruhig(context) ? 0.0 : 0.5, end: 0.0),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeInQuad,
                  builder: (context, offen, kind) => CustomPaint(painter: _Klappe(offen), child: kind),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(g * 0.05, g * 0.15, g * 0.05, g * 0.03),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.kino_dreh_szene(szene, wievielte), style: s.marke.copyWith(fontSize: (g * 0.036).clamp(15, 28), color: const Color(0xFFE9B85A))),
                          SizedBox(height: g * 0.012),
                          Text(klappe.kurz.text, style: s.titel.copyWith(fontSize: (g * 0.075).clamp(25, 60), height: 1.04, color: _kreide)),
                          SizedBox(height: g * 0.03),
                          Transform.rotate(
                            angle: -0.03,
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: g * 0.022, vertical: g * 0.008),
                              decoration: BoxDecoration(border: Border.all(color: klappe.gut ? const Color(0xFF9CCB8B) : const Color(0xFFE58F6C), width: 2.5), borderRadius: BorderRadius.circular(5)),
                              child: Text(klappe.gut ? l.kino_dreh_wie : l.kino_dreh_anders, style: s.ueberschrift.copyWith(fontSize: (g * 0.03).clamp(14, 23), color: klappe.gut ? const Color(0xFFB9DFAB) : const Color(0xFFF1AD90))),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}

/// Tafel und Schlagholz. [offen] ist der Winkel, bevor es zuschlägt.
class _Klappe extends CustomPainter {
  const _Klappe(this.offen);
  final double offen;

  @override
  void paint(Canvas c, Size g) {
    final h = g.height * 0.13, f = Paint()..isAntiAlias = true;
    void holz() {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, g.width, h), const Radius.circular(3)), f..color = _kreide);
      c.save();
      c.clipRect(Rect.fromLTWH(0, 0, g.width, h));
      for (var x = -h; x < g.width; x += h * 2) {
        c.drawPath(
            Path()
              ..moveTo(x, h)
              ..lineTo(x + h, h)
              ..lineTo(x + h * 1.9, 0)
              ..lineTo(x + h * 0.9, 0)
              ..close(),
            f..color = const Color(0xFF171010));
      }
      c.restore();
    }

    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, h * 0.9, g.width, g.height - h * 0.9), const Radius.circular(6)), f..color = const Color(0xFF1D1614));
    c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(2, h * 0.9 + 2, g.width - 4, g.height - h * 0.9 - 4), const Radius.circular(5)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = const Color(0xFF5C4634));
    c.save();
    c.translate(0, h);
    c.rotate(-offen);
    c.translate(0, -h);
    holz();
    c.restore();
  }

  @override
  bool shouldRepaint(_Klappe alt) => alt.offen != offen;
}

/// Neben der Klappe: Vilma sagt, was sie davon hält, und man nimmt sie oder spielt noch einmal.
class Klappenpult extends StatefulWidget {
  const Klappenpult({super.key, required this.v, required this.klappe, required this.regie, required this.weit});
  final Vorstellung v;
  final Klappe klappe;
  final Drehregie regie;
  final bool weit;

  @override
  State<Klappenpult> createState() => _KlappenpultState();
}

class _KlappenpultState extends State<Klappenpult> with SingleTickerProviderStateMixin {
  late final _mund = AnimationController(vsync: this);

  /// Welche Klappe in den Film kommt: zuerst die letzte, aber eine frühere geht auch.
  late Klappe _wahl = widget.klappe;

  void _nimmLieber(Klappe k) {
    Klang.instanz.spiele('kino_klebt', laut: 0.5);
    widget.regie.fertig(widget.v.nr, k.blatt);
    setState(() => _wahl = k);
  }

  @override
  void initState() {
    super.initState();
    final text = widget.klappe.sagt.text;
    if (widget.regie.stimme.hat('vilma', text)) {
      _mund.duration = widget.regie.stimme.dauer('vilma', text);
      unawaited(_mund.forward());
      unawaited(widget.regie.stimme.sprich('vilma', text));
    }
  }

  @override
  void dispose() {
    widget.regie.stimme.stopp();
    _mund.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), v = widget.v, weit = widget.weit, da = widget.regie.gesehen(v.nr), alle = v.szenen[v.nr].klappen;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  RepaintBoundary(child: CustomPaint(size: weit ? const Size(116, 145) : const Size(76, 95), painter: Kopfbild('vilma', an: true, mund: MBewegung.ruhig(context) ? null : _mund))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(weit ? 15 : 10),
                      decoration: BoxDecoration(color: _papier, borderRadius: BorderRadius.circular(6)),
                      child: Semantics(liveRegion: true, child: Text(widget.klappe.sagt.text, style: s.text.copyWith(fontSize: weit ? 19 : 16.5, height: 1.25, color: _tinte))),
                    ),
                  ),
                ],
              ),
              SizedBox(height: weit ? 18 : 10),
              for (final k in widget.regie.live ? const <Klappe>[] : alle)
                Semantics(
                  selected: k == _wahl,
                  child: InkWell(
                    key: ValueKey('klappe-${k.blatt}'),
                    borderRadius: BorderRadius.circular(6),
                    onTap: da.contains(k.blatt) && k != _wahl ? () => _nimmLieber(k) : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                      child: Row(
                        children: [
                          Icon(k == _wahl ? Icons.check_circle_rounded : da.contains(k.blatt) ? Icons.movie_rounded : Icons.movie_outlined, size: 23, color: k == _wahl ? const Color(0xFFE9B85A) : const Color(0xFFDCC9A6).withValues(alpha: da.contains(k.blatt) ? 1 : 0.55)),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              da.contains(k.blatt) ? k.kurz.text : l.kino_dreh_offen,
                              style: s.text.copyWith(fontSize: weit ? 18 : 16, height: 1.2, fontWeight: k == _wahl ? FontWeight.w700 : null, color: const Color(0xFFF7E9CF).withValues(alpha: da.contains(k.blatt) ? 1 : 0.7)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              SizedBox(height: weit ? 18 : 10),
              MKnopf(key: const ValueKey('klappe-nehmen'), text: widget.regie.live ? l.kino_naechster : l.kino_dreh_nimm, icon: widget.regie.live ? Icons.chevron_right_rounded : Icons.check_rounded, onPressed: v.nimm),
              if (!widget.regie.live) const SizedBox(height: 8),
              if (!widget.regie.live) MKnopf(key: const ValueKey('klappe-nochmal'), text: l.kino_dreh_noch, art: MKnopfArt.zweit, icon: Icons.replay_rounded, onPressed: v.nochEinmal),
            ],
          ),
        ),
      ),
    );
  }
}
