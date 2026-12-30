import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'altesfoto.dart';
import 'dinge.dart';
import 'farben.dart';
import 'klaenge.dart';

/// Ein Ding auf hellem Grund, etwa für die Zeitung.
class Dingbild extends CustomPainter {
  const Dingbild(this.nr, {this.grund = const Color(0xFFDCD2BC)});
  final int? nr;
  final Color? grund;

  @override
  void paint(Canvas c, Size g) {
    if (grund case final f?) c.kasten(Offset.zero & g, f, 4);
    maleDing(c, nr, Offset(g.width / 2, g.height * 0.88), g.shortestSide / 134);
  }

  @override
  bool shouldRepaint(Dingbild old) => old.nr != nr || old.grund != grund;
}

/// Ein altes Foto mit weißem Rand und Omas Handschrift darunter. Wem hinten der Mann auffällt, der erfährt etwas.
class Fotoblatt extends StatefulWidget {
  const Fotoblatt({super.key, required this.nr, required this.text, required this.mann, required this.gefunden, required this.onFund});
  final int nr;
  final String text, mann;
  final bool gefunden;
  final VoidCallback? onFund;

  @override
  State<Fotoblatt> createState() => _FotoblattState();
}

class _FotoblattState extends State<Fotoblatt> {
  late bool _da = widget.gefunden;

  void _finde() {
    if (_da) return;
    final fund = nachtklang('fund');
    Klang.instanz.spiele(fund, laut: 0.8);
    setState(() => _da = true);
    widget.onFund?.call();
  }

  void _tippt(Offset wo, double breit) {
    final (m, g) = mannAuf(widget.nr);
    final p = wo * (fotomass.width / breit);
    if ((p - m).distance < 92 * g) _finde();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), hand = MDruckSchrift.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.35);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Transform.rotate(
          angle: (widget.nr.isEven ? -1 : 1) * 0.008,
          child: DecoratedBox(
            decoration: const BoxDecoration(color: Color(0xFFFCF7EA), boxShadow: [BoxShadow(color: Color(0x77000000), blurRadius: 9, offset: Offset(0, 4))]),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, box) => Semantics(
                      label: l.ein_foto_beschreibung,
                      child: GestureDetector(
                        onTapUp: (d) => _tippt(d.localPosition, box.maxWidth),
                        child: RepaintBoundary(child: CustomPaint(size: Size(box.maxWidth, box.maxWidth * fotomass.height / fotomass.width), painter: _Foto(widget.nr, _da))),
                      ),
                    ),
                  ),
                  const SizedBox(height: 11),
                  Text(widget.text, style: hand),
                  if (_da)
                    Semantics(liveRegion: true, child: Padding(padding: const EdgeInsets.only(top: 9), child: Text(widget.mann, style: hand.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFF7A2E3A)))))
                  else ...[
                    const SizedBox(height: 6),
                    // Mit Tasten und Bildschirmleser kommt man auch ohne Zielen hin.
                    MTipp(
                      key: ValueKey('nacht-foto-${widget.nr}'),
                      onTap: _finde,
                      child: Semantics(
                        button: true,
                        label: l.ein_foto_suchen,
                        excludeSemantics: true,
                        child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l.ein_foto_tipp, style: hand.copyWith(fontSize: hand.fontSize! - 2, color: const Color(0xFF6B5B45)))),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Foto extends CustomPainter {
  const _Foto(this.nr, this.da);
  final int nr;
  final bool da;

  @override
  void paint(Canvas c, Size g) {
    c.save();
    c.scale(g.width / fotomass.width);
    maleFoto(c, nr);
    if (da) {
      // Mit Buntstift eingekreist, zweimal herum.
      final (m, s) = mannAuf(nr);
      final r = Rect.fromCenter(center: m + Offset(0, nr == 11 ? 0 : -8 * s), width: nr == 11 ? 176 : 104 * s, height: nr == 11 ? 200 : 206 * s);
      c.drawArc(r, -1.9, 6.0, false, stift(const Color(0xFFD9483B), 3.4));
      c.drawArc(r.inflate(4), 1.2, 4.9, false, stift(const Color(0xCCD9483B), 2.4));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Foto old) => old.nr != nr || old.da != da;
}

/// Ein kleines Bild fürs Album: hell, wenn das Ding zurück ist, sonst nur die leere Ecke.
class Fotochen extends StatelessWidget {
  const Fotochen({super.key, required this.nr, required this.da, required this.gefunden});
  final int nr;
  final bool da, gefunden;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(color: Color(0xFFFCF7EA), boxShadow: [BoxShadow(color: Color(0x55000000), blurRadius: 4, offset: Offset(0, 2))]),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(5, 5, 5, 9),
      child: AspectRatio(
        aspectRatio: fotomass.width / fotomass.height,
        child: da ? RepaintBoundary(child: CustomPaint(painter: _Foto(nr, gefunden))) : const ColoredBox(color: Color(0xFFCDBFA2), child: Center(child: Icon(Icons.lock_rounded, size: 30, color: Color(0xFF7D6C50)))),
      ),
    ),
  );
}
