import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:mordakte_core/mordakte_core.dart';

import '../game/game_view.dart';
import '../game/szenen_erweiterung.dart' show SzenenUmgebung;
import '../klang/tat_ton.dart';
import '../stil/schonung.dart';
import '../stil/stil.dart';
import 'karte_session.dart';
import 'rueckblende_regie.dart';
import 'rueckblendebilder.dart' show FilmTaste, RueckblendeBilder, RueckblendeRahmen;
import 'sitzung.dart';

/// Rückblende im Finale (F4-ORCH-03, Master 7.13): Zeitraffer der Tatmatrix
/// des aktiven Pfads. Im Dunkeln nur Umrisse, hervorgehoben sind die Person
/// mit dem Schlag und Herr Schneider; das Licht folgt dem Stromausfall (B-04).
/// Erst nach dem Finale verwenden (die Sitzung prüft das).
class RueckblendeAnsicht extends StatefulWidget {
  const RueckblendeAnsicht({super.key, required this.sitzung, this.onFertig, this.rahmen});

  final PartySitzung sitzung;

  /// Wird einmal aufgerufen, wenn der Zeitraffer am Ende ist.
  final VoidCallback? onFertig;

  /// Ohne Angabe steht die Bedienung über dem Bild.
  final RueckblendeRahmen? rahmen;

  @override
  State<RueckblendeAnsicht> createState() => _RueckblendeAnsichtState();
}

class _RueckblendeAnsichtState extends State<RueckblendeAnsicht> {
  /// Nur bei Akten mit Simulation; sonst erzählen Bilder die Rückblende ([RueckblendeBilder]).
  PartyKartenSession? _session;
  TatTon? _ton;

  @override
  void initState() {
    super.initState();
    if (!widget.sitzung.hatRueckblende) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onFertig?.call();
      });
      return;
    }
    final session = _session = PartyKartenSession(widget.sitzung, rueckblendeModus: true, zeitraffer: widget.sitzung.zeitraffer, mitRegie: true)
      // Im Browser entsteht das Haus erst nach und nach: Der Film beginnt, wenn es zu sehen ist.
      ..wartet = Schonung.an;
    session.fertig.addListener(_fertig);
    _ton = TatTon(session.zeit, widget.sitzung.rueckblende.ablauf.matrix.ereignisse);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _session?.bewegungReduziert = MediaQuery.disableAnimationsOf(context);
  }

  void _fertig() {
    if (_session?.fertig.value == true) widget.onFertig?.call();
  }

  @override
  void dispose() {
    _ton?.dispose();
    _session?.fertig.removeListener(_fertig);
    _session?.dispose();
    super.dispose();
  }

  /// Uhr und Wiederholen stehen über dem Bild, nicht darauf: Sie verdecken so
  /// keine Figur und keinen Ring (E-038, B9).
  @override
  Widget build(BuildContext context) {
    final session = _session;
    return session == null ? const SizedBox.shrink() : _zeitraffer(session);
  }

  /// Uhr und Wiederholen stehen hell über dem dunklen Film, darunter die Zeitleiste.
  Widget _zeitraffer(PartyKartenSession session) {
    final uhr = Row(
      children: [
        ValueListenableBuilder<Uhrzeit?>(
          valueListenable: session.zeit,
          builder: (context, t, _) => ExcludeSemantics(
            child: CustomPaint(size: const Size.square(40), painter: _KleineUhr(t?.sekunden ?? 0)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ValueListenableBuilder<Uhrzeit?>(
            valueListenable: session.zeit,
            // Die Uhr liegt im festen Bildkasten: Sie wächst mit der Schrift nur
            // begrenzt, damit die Szene sichtbar bleibt.
            builder: (context, t, _) => t == null
                ? const SizedBox.shrink()
                : MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.4,
                    // Schmal wird die Uhrzeit kleiner, statt auf mehrere Zeilen zu brechen und den Film zu verdrängen.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.sitzung.ui('ui.allgemein.uhrzeit', {'uhrzeit': t.mitSekunden}),
                        style: MRohSchrift.knopf.copyWith(
                          fontSize: 22,
                          color: MRoh.papier,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 10)],
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        // Schmales Handy mit sehr großer Schrift: Der Knopf wird kleiner, statt aus dem Bild zu laufen.
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            heightFactor: 1,
            child: FittedBox(fit: BoxFit.scaleDown, child: FilmTaste(text: widget.sitzung.ui('ui.rueckblende.nochmal'), icon: Icons.replay_rounded, onTap: session.neuStarten)),
          ),
        ),
      ],
    );
    final leiste = switch (session.regie) {
      final regie? => _Zeitleiste(session: session, regie: regie),
      null => null,
    };
    // Die Szene malt sonst über ihren Rand in die Kopfzeile mit der Uhr (F6-SPIEL-01).
    final film = ClipRect(child: GameView(session: session, steuerung: false, umgebung: SzenenUmgebung.nacht, onBereit: (da) => session.wartet = !da));
    if (widget.rahmen case final r?) return r(context, film, Column(mainAxisSize: MainAxisSize.min, children: [uhr, ?leiste]));
    return ColoredBox(
      color: const Color(0xFF0B0A0E),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Padding(padding: const EdgeInsets.fromLTRB(10, 2, 6, 2), child: uhr), Expanded(child: film), ?leiste],
      ),
    );
  }
}

/// Kleine Standuhr der Tatnacht; ihre Zeiger rasen im Zeitraffer und schleichen
/// in der Zeitlupe.
class _KleineUhr extends CustomPainter {
  const _KleineUhr(this.sekunden);

  /// Sekunden seit Mitternacht.
  final int sekunden;

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.center(Offset.zero), r = size.shortestSide / 2 - 1.5;
    canvas.drawCircle(m, r, Paint()..color = const Color(0xFFF2E8D2));
    canvas.drawCircle(m, r, Paint()..color = MRoh.messingMitte..style = PaintingStyle.stroke..strokeWidth = 2.6);
    final tinte = Paint()
      ..color = const Color(0xFF2A1D14)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6;
      final d = Offset(math.sin(w), -math.cos(w));
      canvas.drawLine(m + d * (r - 3.2), m + d * (r - (i % 3 == 0 ? 6 : 4.6)), tinte..strokeWidth = i % 3 == 0 ? 1.5 : 0.8);
    }
    void zeiger(double umlauf, double lang, double dick, Color farbe) {
      final w = umlauf * math.pi * 2;
      canvas.drawLine(m, m + Offset(math.sin(w), -math.cos(w)) * lang, tinte
        ..color = farbe
        ..strokeWidth = dick);
    }

    zeiger(sekunden / 43200, r * 0.5, 2.6, const Color(0xFF2A1D14));
    zeiger(sekunden / 3600, r * 0.74, 1.9, const Color(0xFF2A1D14));
    zeiger(sekunden / 60, r * 0.78, 1, MRoh.stempelRot);
    canvas.drawCircle(m, 1.8, tinte..color = const Color(0xFF2A1D14));
  }

  @override
  bool shouldRepaint(_KleineUhr alt) => alt.sekunden != sekunden;
}

/// Zeitleiste unter dem Film: Wendepunkte der Nacht als Zeichen, dazu der
/// Läufer. Ziehen oder Tippen springt an jede Stelle. Mit Tasten und Controller:
/// links und rechts spulen, Eingabe springt zum nächsten Wendepunkt.
class _Zeitleiste extends StatelessWidget {
  const _Zeitleiste({required this.session, required this.regie});

  final PartyKartenSession session;
  final RueckblendeRegie regie;

  static const _rand = 18.0;

  void _spule(double weg) => session.springe((session.fortschritt.value + weg).clamp(0.0, 1.0));

  void _naechsterMoment() {
    final jetzt = session.fortschritt.value + 0.01;
    final weiter = [for (final m in regie.momente.values) regie.echtZu(m) / regie.gesamt].where((x) => x > jetzt);
    session.springe(weiter.isEmpty ? 0 : weiter.reduce(math.min));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      double anteil(double x) => ((x - _rand) / math.max(1, box.maxWidth - 2 * _rand)).clamp(0.0, 1.0);
      return ExcludeSemantics(
        child: FocusableActionDetector(
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.arrowLeft): _SpulIntent(-0.04),
            SingleActivator(LogicalKeyboardKey.arrowRight): _SpulIntent(0.04),
          },
          actions: {
            _SpulIntent: CallbackAction<_SpulIntent>(onInvoke: (i) => _spule(i.weg)),
            ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _naechsterMoment()),
          },
          child: GestureDetector(
            key: const ValueKey('rueckblende-zeitleiste'),
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => session.springe(anteil(d.localPosition.dx)),
            onHorizontalDragUpdate: (d) => session.springe(anteil(d.localPosition.dx), halten: true),
            onHorizontalDragEnd: (_) => session.springe(session.fortschritt.value),
            onHorizontalDragCancel: () => session.springe(session.fortschritt.value),
            child: ValueListenableBuilder<double>(
              valueListenable: session.fortschritt,
              builder: (context, stand, _) => CustomPaint(
                size: Size(box.maxWidth, 36),
                painter: _ZeitleistenMaler(stand, {for (final m in regie.momente.entries) m.key: regie.echtZu(m.value) / regie.gesamt}, _rand),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _SpulIntent extends Intent {
  const _SpulIntent(this.weg);

  /// Anteil der Vorführung, negativ zurück.
  final double weg;
}

class _ZeitleistenMaler extends CustomPainter {
  const _ZeitleistenMaler(this.stand, this.momente, this.rand);

  final double stand;
  final Map<RueckblendeMoment, double> momente;
  final double rand;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2, b = size.width - 2 * rand;
    double x(double anteil) => rand + b * anteil;
    final linie = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    canvas.drawLine(Offset(x(0), y), Offset(x(1), y), linie..color = const Color(0xFF39404F));
    // Solange der Strom weg ist, liegt die Leiste im Blauen.
    final aus = momente[RueckblendeMoment.stromAus], an = momente[RueckblendeMoment.stromAn];
    if (aus != null && an != null) canvas.drawLine(Offset(x(aus), y), Offset(x(an), y), linie..color = const Color(0xFF3F5878));
    canvas.drawLine(Offset(x(0), y), Offset(x(stand), y), linie..color = MRoh.messingMitte);
    for (final m in momente.entries) {
      final o = Offset(x(m.value), y), war = stand >= m.value;
      canvas.drawCircle(o, 10.5, Paint()..color = war ? const Color(0xFF5A3A12) : const Color(0xFF161B28));
      canvas.drawCircle(o, 10.5, Paint()
        ..color = war ? const Color(0xFFF2C25B) : const Color(0xFF7D8798)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4);
      _zeichen(canvas, o, m.key, war ? const Color(0xFFFFEDB8) : const Color(0xFFB4BCCA));
    }
    final o = Offset(x(stand), y);
    canvas.drawCircle(o.translate(0, 1), 7.5, Paint()..color = const Color(0x80000000));
    canvas.drawCircle(o, 6.5, Paint()..color = const Color(0xFFFFF3D0));
    canvas.drawCircle(o, 6.5, Paint()..color = MRoh.messingDunkel..style = PaintingStyle.stroke..strokeWidth = 1.6);
  }

  static void _zeichen(Canvas c, Offset o, RueckblendeMoment m, Color farbe) {
    final voll = Paint()..color = farbe;
    final strich = Paint()
      ..color = farbe
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    switch (m) {
      case RueckblendeMoment.schlag:
        final p = Path();
        for (var i = 0; i < 16; i++) {
          final w = i * math.pi / 8 - 0.2, r = i.isEven ? 7.2 : 3.6;
          final q = o + Offset(math.cos(w) * r, math.sin(w) * r);
          i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
        }
        c.drawPath(p..close(), voll);
      case RueckblendeMoment.stromAus || RueckblendeMoment.stromAn:
        final an = m == RueckblendeMoment.stromAn;
        c.drawCircle(o.translate(0, -1.4), 3.6, an ? voll : strich);
        c.drawLine(o.translate(-1.6, 3.6), o.translate(1.6, 3.6), strich);
        c.drawLine(o.translate(-1, 5.4), o.translate(1, 5.4), strich);
        if (an) {
          for (final w in const [-2.4, -1.57, -0.74]) {
            final d = Offset(math.cos(w), math.sin(w));
            c.drawLine(o.translate(0, -1.4) + d * 5.2, o.translate(0, -1.4) + d * 7, strich);
          }
        } else {
          c.drawLine(o.translate(-5.6, 5.2), o.translate(5.6, -6.4), strich);
        }
    }
  }

  @override
  bool shouldRepaint(_ZeitleistenMaler alt) => alt.stand != stand || alt.momente.length != momente.length;
}

