import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/sprache.dart';
import '../../stil/schonung.dart';
import '../../stil/stil.dart';
import '../mordakte_game.dart';
import '../scene/wahl_zeichen.dart';

/// Runder Aktionsknopf (88 px). Reagiert auf rohe Pointer-Events, damit er
/// gleichzeitig mit dem Joystick bedient werden kann.
class ActionButton extends StatefulWidget {
  const ActionButton({super.key, required this.game, this.size = 88});

  final MordakteGame game;
  final double size;

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

/// Teilt eine lange Aufschrift am Leerzeichen, das der Mitte am nächsten liegt: Der Knopf ist rund und schmal.
String zweizeilig(String text) {
  if (text.length <= 10) return text;
  final mitte = text.length / 2;
  var bei = -1;
  for (var i = 0; i < text.length; i++) {
    if (text[i] == ' ' && (bei < 0 || (i - mitte).abs() < (bei - mitte).abs())) bei = i;
  }
  return bei < 0 ? text : '${text.substring(0, bei)}\n${text.substring(bei + 1)}';
}

class _ActionButtonState extends State<ActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    return ListenableBuilder(
      listenable: Listenable.merge([game.target, game.zumZiel]),
      builder: (context, _) {
        final target = _angebot(game);
        final enabled = target != null;
        final accent = game.palette.accent;
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (_) {
            if (!enabled) return;
            game.triggerAction();
            setState(() => _pressed = true);
          },
          onPointerUp: (_) => setState(() => _pressed = false),
          onPointerCancel: (_) => setState(() => _pressed = false),
          // Ohne Ziel tritt der Knopf zurück; kommt eines in Reichweite, springt er vor.
          child: AnimatedOpacity(
            // Halb durchsichtig kostet im Browser eine zweite Ebene über den ganzen Schirm.
            opacity: enabled ? 1 : (Schonung.an ? 0 : 0.45),
            duration: const Duration(milliseconds: 180),
            child: AnimatedScale(
              scale: _pressed
                  ? 0.9
                  : enabled
                  ? 1
                  : 0.8,
              duration: Duration(milliseconds: _pressed ? 90 : 260),
              curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: CustomPaint(
                  painter: _ButtonPainter(enabled: enabled, kind: target == null ? '' : _artVon(target), accent: accent, progress: game.channelProgress),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 34),
                      child: SizedBox(
                        width: widget.size * 0.7,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            zweizeilig(target?.label ?? ''),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: (target?.label.length ?? 0) > 9 ? 10 : 11.5,
                              height: 1.05,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                              color: enabled ? const Color(0xFFF3E9DC) : const Color(0x66F3E9DC),
                              shadows: const [Shadow(color: Color(0xAA000000), blurRadius: 2)],
                            ),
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
      },
    );
  }
}

/// Am PC steht statt des runden Knopfs eine Leiste wie oben im Bild: das
/// Bildchen, das Wort in lesbarer Größe und die Taste. Ohne Ziel ist sie weg.
class Aktionsleiste extends StatelessWidget {
  const Aktionsleiste({super.key, required this.game});

  final MordakteGame game;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([game.target, game.zumZiel]),
    builder: (context, _) {
      final ziel = _angebot(game);
      if (ziel == null) return const SizedBox.shrink();
      final f = MFarben.von(context), s = MSchrift.von(context);
      return ExcludeFocus(
        child: Semantics(
          // Ein eigener Eintrag für Vorleser. Sonst verschmilzt der Knopf mit der ganzen Seite: Sie wird selbst zum
          // Knopf, der Browser baut sie neu auf, und die Spielwelt verliert dabei die Tasten.
          container: true,
          button: true,
          label: ziel.label,
          excludeSemantics: true,
          onTap: game.triggerAction,
          child: Material(
            color: f.grund.withValues(alpha: 0.86),
            shape: MSchraege(schraege: 10, side: BorderSide(color: f.akzent)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: game.triggerAction,
              child: CustomPaint(
                painter: _Fortschritt(ziel.kind == 'cancel' ? game.channelProgress : null, f.akzent),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 24, 0),
                  child: SizedBox(
                    height: 56,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox.square(dimension: 28, child: CustomPaint(painter: _Bildchen(_artVon(ziel), f.papier))),
                        const SizedBox(width: 12),
                        Flexible(child: Text(ziel.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.marke.copyWith(color: f.papier, fontSize: 20))),
                        const SizedBox(width: 14),
                        ValueListenableBuilder<bool>(
                          valueListenable: Eingabe.pad,
                          builder: (context, amPad, _) => Text(Eingabe.fernbedienung.value ? 'OK' : (amPad ? 'A' : 'E'), style: s.marke.copyWith(color: f.akzent, fontSize: 20)),
                        ),
                      ],
                    ),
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

class _Bildchen extends CustomPainter {
  const _Bildchen(this.kind, this.farbe);
  final String kind;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) => _zeichne(canvas, size.center(Offset.zero), kind, farbe);

  @override
  bool shouldRepaint(_Bildchen alt) => alt.kind != kind || alt.farbe != farbe;
}

/// Wie weit die eigene Handlung schon ist, als Streifen am unteren Rand.
class _Fortschritt extends CustomPainter {
  _Fortschritt(this.stand, this.farbe) : super(repaint: stand);
  final ValueNotifier<double>? stand;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final p = stand?.value ?? 0;
    if (p > 0) canvas.drawRect(Rect.fromLTWH(0, size.height - 5, size.width * p.clamp(0.0, 1.0), 5), Paint()..color = farbe);
  }

  @override
  bool shouldRepaint(_Fortschritt alt) => alt.stand != stand || alt.farbe != farbe;
}

class _ButtonPainter extends CustomPainter {
  final bool enabled;
  final String kind;
  final Color accent;
  final ValueNotifier<double> progress;

  _ButtonPainter({required this.enabled, required this.kind, required this.accent, required this.progress}) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    WahlZeichen.knopf(canvas, c, r - 2, akzent: enabled ? accent : null);
    final p = progress.value;
    if (enabled && kind == 'cancel' && p > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r - 6),
        -math.pi / 2,
        math.pi * 2 * p.clamp(0.0, 1.0),
        false,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
    _zeichne(canvas, c.translate(0, kind.isEmpty ? 0 : -12), kind, enabled ? const Color(0xFFF3E9DC) : const Color(0x55F3E9DC));
  }

  @override
  bool shouldRepaint(_ButtonPainter old) => old.enabled != enabled || old.kind != kind || old.accent != accent;
}

/// Ein Schrank ist ein Möbel wie jedes andere, bis man sich darin verstecken kann.
/// Was die Taste gerade täte: das Ziel in Reichweite, sonst der Weg zum goldenen Zeichen.
ActionTarget? _angebot(MordakteGame game) =>
    game.target.value ??
    (game.zumZiel.value == null ? null : ActionTarget(id: '', label: game.freieWahl ? oberflaeche.ziel_naechste_spur : oberflaeche.ziel_zum_ziel, kind: 'weg', x: 0, y: 0));

String _artVon(ActionTarget z) => switch (z.label) {
      final l when l == oberflaeche.ziel_verstecken => 'hide',
      final l when l == oberflaeche.haende_anpacken => 'haende',
      _ => z.kind,
    };

/// Das Bildchen einer Handlung, auf dem runden Knopf wie in der Leiste am PC.
void _zeichne(Canvas canvas, Offset ic, String kind, Color farbe) {
  final ink = Paint()
    ..color = farbe
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.4
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final fill = Paint()..color = ink.color;
  switch (kind) {
    case 'search' || 'body' || 'blood' || 'trace':
      WahlZeichen.handlungsbild(canvas, ic, Handlungsbild.suchen, ink.color, groesse: 2.3);
      if (kind == 'trace') canvas.drawCircle(ic.translate(-3, -3), 2.5, Paint()..color = const Color(0xFFE04050));
    case 'lab':
      final flask = Path()
        ..moveTo(ic.dx - 3, ic.dy - 10)
        ..lineTo(ic.dx - 3, ic.dy - 3)
        ..lineTo(ic.dx - 9, ic.dy + 8)
        ..lineTo(ic.dx + 9, ic.dy + 8)
        ..lineTo(ic.dx + 3, ic.dy - 3)
        ..lineTo(ic.dx + 3, ic.dy - 10);
      canvas.drawPath(flask, ink);
      canvas.drawLine(ic.translate(-5, -10), ic.translate(5, -10), ink);
      canvas.drawCircle(ic.translate(-2, 4), 1.6, fill);
      canvas.drawCircle(ic.translate(3, 2), 1.2, fill);
    case 'haende':
      WahlZeichen.handlungsbild(canvas, ic, Handlungsbild.haende, ink.color, groesse: 2.3);
    case 'hide':
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: ic, width: 16, height: 21), const Radius.circular(2)), ink);
      canvas.drawLine(ic.translate(0, -10), ic.translate(0, 10), ink);
      canvas.drawCircle(ic.translate(-2.5, 1), 1.2, fill);
      canvas.drawCircle(ic.translate(2.5, 1), 1.2, fill);
    case 'npc':
      WahlZeichen.handlungsbild(canvas, ic, Handlungsbild.sprechen, ink.color, groesse: 2.2);
    case 'item':
      canvas.drawLine(ic.translate(0, -10), ic.translate(0, 4), ink);
      canvas.drawLine(ic.translate(-5, -1), ic.translate(0, 4), ink);
      canvas.drawLine(ic.translate(5, -1), ic.translate(0, 4), ink);
      canvas.drawLine(ic.translate(-9, 9), ic.translate(9, 9), ink);
    case 'revive':
      final heart = Path()
        ..moveTo(ic.dx, ic.dy + 9)
        ..cubicTo(ic.dx - 14, ic.dy - 1, ic.dx - 7, ic.dy - 12, ic.dx, ic.dy - 5)
        ..cubicTo(ic.dx + 7, ic.dy - 12, ic.dx + 14, ic.dy - 1, ic.dx, ic.dy + 9)
        ..close();
      canvas.drawPath(heart, Paint()..color = const Color(0xFFD8384A));
      canvas.drawLine(ic.translate(-4, -1), ic.translate(4, -1), ink..strokeWidth = 2);
      canvas.drawLine(ic.translate(0, -5), ic.translate(0, 3), ink);
    case 'weg':
      // Zwei Winkel wie auf einem Wegweiser.
      for (final x in const [-6.0, 3.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(ic.dx + x, ic.dy - 8)
            ..lineTo(ic.dx + x + 7, ic.dy)
            ..lineTo(ic.dx + x, ic.dy + 8),
          ink,
        );
      }
    case 'cancel':
      canvas.drawLine(ic.translate(-7, -7), ic.translate(7, 7), ink);
      canvas.drawLine(ic.translate(7, -7), ic.translate(-7, 7), ink);
    default:
      // Hand (nichts in Reichweite)
      final hand = RRect.fromRectAndRadius(Rect.fromCenter(center: ic.translate(0, 3), width: 14, height: 12), const Radius.circular(4));
      canvas.drawRRect(hand, ink);
      for (final dx in [-4.5, -1.5, 1.5, 4.5]) {
        canvas.drawLine(ic.translate(dx, -3), ic.translate(dx, -9 + dx.abs() * 0.4), ink..strokeWidth = 2.2);
      }
  }
}
