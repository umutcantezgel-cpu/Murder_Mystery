import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'bausteine.dart';
import 'beweiskarte.dart' show kartenPapier;
import 'kapitel.dart';
import 'stand.dart';

/// Das Zeichen zu einem Handgriff, aus seinem Wortlaut gelesen (deutsch und englisch).
IconData griffZeichen(String text) {
  final t = text.toLowerCase();
  bool da(String muster) => RegExp(muster).hasMatch(t);
  if (da(r'^[„“"]|sagen|sprech|frag|\bsay\b|\btell\b|\bask\b|speak')) return Icons.chat_bubble_outline_rounded;
  if (da(r'nummer|anruf|telefon|\bdial|\bcall\b|phone')) return Icons.call_outlined;
  if (da(r'lausch|horch|hören|listen|hear')) return Icons.hearing_rounded;
  if (da(r'riech|schnupper|smell|sniff')) return Icons.air_rounded;
  if (da(r'aufschreib|notier|abschreib|write|note down|copy')) return Icons.edit_outlined;
  if (da(r'lesen|aufschlag|blätter|\bread|leaf|open the book')) return Icons.menu_book_rounded;
  if (da(r'mess|zähl|zollstock|measure|count')) return Icons.straighten_rounded;
  if (da(r'vergrößer|lupe|genauer|magnif|enlarge|closer')) return Icons.zoom_in_rounded;
  if (da(r'licht|lampe|kerze|light|lamp|candle')) return Icons.lightbulb_outline_rounded;
  if (da(r'versteck|hide')) return Icons.visibility_off_outlined;
  if (da(r'schloss|schlüssel|aufschließ|haarnadel|\block|\bkey|hairpin')) return Icons.key_rounded;
  if (da(r'seh|schau|anseh|betracht|look|see|watch|examine')) return Icons.visibility_outlined;
  if (da(r'such|search')) return Icons.search_rounded;
  if (da(r'dreh|kurbel|kipp|turn|crank|tilt')) return Icons.rotate_right_rounded;
  if (da(r'drück|läut|klopf|klingel|press|ring|knock')) return Icons.touch_app_outlined;
  return Icons.back_hand_outlined;
}

/// Eine Stelle aus der Nähe: Die Karte dahinter rückt heran, und was man tun kann, hängt an Schnüren
/// als Anhänger daran.
class StellenFenster extends StatefulWidget {
  const StellenFenster({super.key, required this.stand, required this.stelle, required this.onGriff, required this.onZu, this.punkt});
  final ErmittlungsStand stand;
  final Stelle stelle;
  final void Function(Handgriff h) onGriff;
  final VoidCallback onZu;

  /// Wo die Stelle in einem Fenster dieser Größe zu sehen ist; ohne Angabe die Mitte des freien Bilds.
  final Offset Function(Size fenster)? punkt;

  /// So viel Platz nimmt die Tafel: unten auf dem Handy, rechts am PC.
  static const tafelBreit = 620.0, tafelHoch = 0.5;

  @override
  State<StellenFenster> createState() => _StellenFensterState();
}

class _StellenFensterState extends State<StellenFenster> with TickerProviderStateMixin {
  late final _auftritt = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final _griff = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
  final _ganz = GlobalKey();
  final Map<String, GlobalKey> _loecher = {};
  final _nah = ValueNotifier<String?>(null);
  Handgriff? _gewaehlt;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MBewegung.ruhig(context)) {
      _auftritt.value = 1;
    } else if (_auftritt.value == 0) {
      _auftritt.forward();
    }
  }

  @override
  void dispose() {
    _auftritt.dispose();
    _griff.dispose();
    _nah.dispose();
    super.dispose();
  }

  void _greife(Handgriff h) {
    if (_gewaehlt != null) return;
    Klang.instanz.spiele('karte', laut: 0.6);
    Haptics.light();
    if (MBewegung.ruhig(context)) return widget.onGriff(h);
    setState(() => _gewaehlt = h);
    _griff.forward().whenComplete(() {
      if (mounted) widget.onGriff(h);
    });
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final alle = widget.stand.handgriffe(widget.stelle);
    // Neues zuerst.
    final griffe = [...alle.where((h) => !widget.stand.griffGetan(widget.stelle, h)), ...alle.where((h) => widget.stand.griffGetan(widget.stelle, h))];
    return MFokusFang(
      onZurueck: widget.onZu,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight;
          final tafel = breit ? math.min(StellenFenster.tafelBreit, w * 0.5) : w;
          final unten = breit ? 0.0 : h * StellenFenster.tafelHoch;
          final mitte = widget.punkt?.call(box.biggest) ?? Offset(breit ? (w - tafel) / 2 : w / 2, breit ? h / 2 : rand.top + (h - unten - rand.top) / 2);
          return Stack(
            key: _ganz,
            fit: StackFit.expand,
            children: [
              // Ein Lichtkegel um die Stelle, der Rest tritt zurück.
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(mitte.dx / w * 2 - 1, mitte.dy / h * 2 - 1),
                      radius: breit ? 0.72 : 0.62,
                      colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.18), f.grund.withValues(alpha: 0.82)],
                      stops: const [0, 0.45, 1],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: breit ? null : 0,
                right: 0,
                top: breit ? 0 : null,
                bottom: 0,
                width: breit ? tafel + 120 : null,
                height: breit ? null : unten + 60,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: breit ? Alignment.centerLeft : Alignment.topCenter,
                        end: breit ? Alignment.centerRight : Alignment.bottomCenter,
                        colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.95), f.grund.withValues(alpha: 0.97)],
                        stops: const [0, 0.36, 1],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _Schnuere(ganz: _ganz, loecher: [for (final g in griffe) (id: g.id, key: _loecher[g.id] ??= GlobalKey())], mitte: mitte, breit: breit, farbe: f.signal, an: _auftritt, nah: _nah, gewaehlt: _gewaehlt?.id),
                  ),
                ),
              ),
              Positioned(
                left: breit ? null : 0,
                right: 0,
                top: breit ? 0 : h - unten,
                bottom: 0,
                width: breit ? tafel : null,
                child: Padding(
                  padding: EdgeInsets.only(top: breit ? rand.top + 72 : 0, bottom: breit ? rand.bottom + 24 : 0),
                  child: Align(
                    alignment: breit ? Alignment.centerLeft : Alignment.topLeft,
                    child: RollFlaeche(
                      padding: EdgeInsets.fromLTRB(breit ? 72 : MMass.s20, MMass.s16, breit ? 56 : MMass.s20, rand.bottom + MMass.s20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const MSignalstrich(),
                          const SizedBox(height: 8),
                          Semantics(header: true, child: MGanzeWorte(widget.stelle.titel, minimum: 20, stil: s.titel.copyWith(fontSize: breit ? 50 : 31, height: 1.02))),
                          const SizedBox(height: MMass.s8),
                          for (final z in widget.stelle.text)
                            Padding(padding: const EdgeInsets.only(bottom: MMass.s8), child: Text(z.text, style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.32, color: f.papierLeise))),
                          const SizedBox(height: MMass.s8),
                          for (final (i, g) in griffe.indexed) _anhaenger(i, g, griffe.length, breit),
                          // Alles angesehen: Dieselbe Taste führt weiter, statt das Letzte zu wiederholen.
                          if (griffe.every((g) => widget.stand.griffGetan(widget.stelle, g)))
                            Padding(
                              padding: const EdgeInsets.only(top: MMass.s8),
                              child: MKnopf(key: const ValueKey('weitergehen'), text: L.of(context).ermittlung_weitergehen, taste: 'E', icon: Icons.directions_walk_rounded, onPressed: widget.onZu),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: rand.top + (breit ? MMass.s20 : MMass.s8),
                right: breit ? MMass.s20 : MMass.s8,
                child: ZuKnopf(onZu: widget.onZu),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _anhaenger(int i, Handgriff g, int n, bool breit) => AnimatedBuilder(
        animation: Listenable.merge([_auftritt, _griff]),
        builder: (context, kind) {
          final an = Curves.easeOutBack.transform((_auftritt.value * 2 - 0.16 * math.min(i, 5)).clamp(0.0, 1.0));
          final ich = _gewaehlt == g;
          final v = Curves.easeOut.transform(_griff.value);
          return Opacity(
            opacity: (an.clamp(0.0, 1.0) * (_gewaehlt == null || ich ? 1 : 1 - v)).clamp(0.0, 1.0),
            child: Transform.rotate(
              alignment: Alignment.centerLeft,
              angle: (1 - an) * 0.5 + (i.isEven ? -0.008 : 0.01),
              child: Transform.scale(alignment: Alignment.centerLeft, scale: ich ? 1 + 0.05 * v : 1, child: kind),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.only(bottom: breit ? 14 : 10),
          child: Anhaenger(
            key: ValueKey('griff-${g.id}'),
            loch: _loecher[g.id] ??= GlobalKey(),
            text: g.text,
            zeichen: g.raetsel == null ? griffZeichen(g.text) : Icons.extension_outlined,
            getan: widget.stand.griffGetan(widget.stelle, g),
            breit: breit,
            onNah: (an) => _nah.value = an ? g.id : null,
            onTap: () => _greife(g),
          ),
        ),
      );
}

/// Ein Anhänger aus Karton mit Öse.
class Anhaenger extends StatefulWidget {
  const Anhaenger({super.key, required this.loch, required this.text, required this.zeichen, required this.getan, required this.breit, required this.onNah, required this.onTap});
  final GlobalKey loch;
  final String text;
  final IconData zeichen;
  final bool getan, breit;
  final ValueChanged<bool> onNah;
  final VoidCallback onTap;

  @override
  State<Anhaenger> createState() => _AnhaengerState();
}

class _AnhaengerState extends State<Anhaenger> {
  bool _an = false;

  void _setze(bool an) {
    if (an == _an) return;
    setState(() => _an = an);
    widget.onNah(an);
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    const tinte = Color(0xFF211B17);
    final farbe = _an ? f.signal : (widget.getan ? Color.lerp(kartenPapier, f.grund, 0.38)! : kartenPapier);
    final schrift = _an ? f.signalAuf : tinte;
    final hoch = widget.breit ? 64.0 : 54.0;
    return Semantics(
      button: true,
      checked: widget.getan ? true : null,
      child: AnimatedContainer(
        duration: MBewegung.schnell(context),
        constraints: BoxConstraints(minHeight: hoch),
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          color: farbe,
          shape: const BeveledRectangleBorder(borderRadius: BorderRadius.horizontal(left: Radius.circular(17), right: Radius.circular(3))),
          shadows: [BoxShadow(color: Colors.black.withValues(alpha: _an ? 0.6 : 0.45), blurRadius: _an ? 18 : 8, offset: const Offset(1, 5))],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            onHover: _setze,
            onFocusChange: _setze,
            onHighlightChanged: _setze,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 12, 0),
                  child: Container(
                    key: widget.loch,
                    width: 15,
                    height: 15,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF120D0A), border: Border.all(color: const Color(0xFFB08A4E), width: 3)),
                  ),
                ),
                Icon(widget.zeichen, size: widget.breit ? 28 : 24, color: _an ? schrift : const Color(0xFF8A3B22)),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 9, 16, 10),
                    child: Text(widget.text, style: TextStyle(fontFamily: MSchriftFamilie.maschine, fontSize: widget.breit ? 20 : 16.5, height: 1.18, fontWeight: FontWeight.w700, color: schrift)),
                  ),
                ),
                if (widget.getan) Padding(padding: const EdgeInsets.only(right: 14), child: Icon(Icons.check_rounded, size: 20, color: schrift)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Die Schnüre von der Stelle zu den Ösen, leicht durchhängend.
class _Schnuere extends CustomPainter {
  _Schnuere({required this.ganz, required this.loecher, required this.mitte, required this.breit, required this.farbe, required this.an, required this.nah, required this.gewaehlt}) : super(repaint: Listenable.merge([an, nah]));
  final GlobalKey ganz;
  final List<({String id, GlobalKey key})> loecher;
  final Offset mitte;
  final bool breit;
  final Color farbe;
  final Animation<double> an;
  final ValueNotifier<String?> nah;
  final String? gewaehlt;

  @override
  void paint(Canvas canvas, Size size) {
    final feld = ganz.currentContext?.findRenderObject();
    final v = Curves.easeOutCubic.transform(((an.value - 0.25) / 0.75).clamp(0.0, 1.0));
    if (feld == null || v == 0) return;
    // Die Schlinge um die Stelle.
    final schlinge = breit ? 58.0 : 44.0;
    final ring = Rect.fromCenter(center: mitte, width: schlinge * 2 * (1.25 - 0.25 * v), height: schlinge * 1.24 * (1.25 - 0.25 * v));
    canvas
      ..drawOval(ring.shift(const Offset(1, 2.5)), _stift(Colors.black.withValues(alpha: 0.5 * v), 3))
      ..drawOval(ring, _stift(farbe.withValues(alpha: v), 2.6));
    for (final (i, l) in loecher.indexed) {
      final loch = l.key.currentContext?.findRenderObject();
      if (loch is! RenderBox || !loch.hasSize) continue;
      final z = loch.localToGlobal(loch.size.center(Offset.zero), ancestor: feld);
      // Am Handy laufen alle links herunter, am PC fächern sie sich auf.
      final richtung = z - mitte;
      final start = mitte + (breit ? Offset(ring.width / 2 * math.cos(math.atan2(richtung.dy, richtung.dx)), ring.height / 2 * math.sin(math.atan2(richtung.dy, richtung.dx))) : Offset(-ring.width / 2 * 0.72, ring.height / 2 * 0.7));
      final ende = Offset.lerp(start, z, v)!;
      final fest = nah.value == l.id || gewaehlt == l.id;
      final weg = Path();
      if (breit) {
        weg.moveTo(start.dx, start.dy);
        final haengt = fest ? 6.0 : 34.0 + (z.dy - mitte.dy).abs() * 0.08;
        weg.quadraticBezierTo((start.dx + ende.dx) / 2, (start.dy + ende.dy) / 2 + haengt * v, ende.dx, ende.dy);
      } else {
        // Am Rand neben Titel und Text hinunter, dann von links in die Öse.
        final x = 13.0 - math.min(i, 3) * 3, knick = Offset(x, start.dy + (size.height * StellenFenster.tafelHoch - start.dy) * 0.94);
        final strecke = Path()
          ..moveTo(start.dx, start.dy)
          ..cubicTo(start.dx - 14, start.dy + (knick.dy - start.dy) * 0.62, x, start.dy + (knick.dy - start.dy) * 0.42, x, knick.dy)
          ..lineTo(x, z.dy - 18)
          ..quadraticBezierTo(x, z.dy, z.dx, z.dy);
        final m = strecke.computeMetrics().first;
        weg.addPath(m.extractPath(0, m.length * v), Offset.zero);
      }
      canvas
        ..drawPath(weg.shift(const Offset(1, 2.5)), _stift(Colors.black.withValues(alpha: 0.4), 2.6))
        ..drawPath(weg, _stift(fest ? farbe : Color.lerp(farbe, const Color(0xFFE8D9BC), 0.35)!, fest ? 3 : 1.9));
    }
  }

  static Paint _stift(Color farbe, double breite) => Paint()
    ..color = farbe
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = breite;

  @override
  bool shouldRepaint(_Schnuere alt) => true;
}
