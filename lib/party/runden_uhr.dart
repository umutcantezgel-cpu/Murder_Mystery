import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/runden.dart' show RundenUhr, UhrAktion;

import '../klang/regie.dart';
import '../stil/stil.dart';
import 'aufloesungsblatt.dart' show Urteilsbalken;
import 'sitzung.dart';

/// Texte der Rundenuhr: am Tisch Bausteine der Sitzung ([RundenUhrTexte.sitzung]),
/// auf dem Gerät eines Gastes aus der ARB (`gast_uhr.dart`).
class RundenUhrTexte {
  const RundenUhrTexte({
    required this.titel,
    required this.start,
    required this.weiter,
    required this.pause,
    required this.plus,
    required this.zeitUm,
    required this.angehalten,
    required this.stellt,
  });

  /// Bausteine der Sitzung (`ui.runde.*`).
  factory RundenUhrTexte.sitzung(PartySitzung s) => RundenUhrTexte(
    titel: s.ui('ui.runde.uhr'),
    start: s.ui('ui.runde.start'),
    weiter: s.ui('ui.runde.weiterlaufen'),
    pause: s.ui('ui.runde.pause'),
    plus: s.ui('ui.runde.plus'),
    zeitUm: s.ui('ui.runde.zeit_um'),
    angehalten: s.ui('ui.runde.angehalten'),
    stellt: (name) => s.ui('ui.runde.stellt', {'name': name}),
  );

  final String titel, start, weiter, pause, plus, zeitUm, angehalten;

  /// „Die Uhr stellt …“ für Geräte ohne Knöpfe.
  final String Function(String name) stellt;
}

/// Zugabe des Knopfs „plus“ in Minuten.
const uhrZugabe = 5;

/// Die gemeinsame Rundenuhr (Langer Abend M4): die Restzeit groß wie ein Zeitcode,
/// darunter ein Balken, der kürzer wird; bei null der Satz, dass die Zeit um ist.
/// Daneben, wenn dieses Gerät die Uhr stellt ([steuern]), Start (nach einer
/// Pause: Weiter), Pause und plus fünf Minuten; sonst, wer sie stellt ([stellt]).
///
/// Die Uhr selbst ist reiner Zustand ([RundenUhr]): Hier tickt nur die Anzeige,
/// einmal je Sekunde, solange sie läuft. Die Restzeit kommt aus [jetzt], der
/// Abendzeit dieses Geräts (Gäste: mit dem Versatz zum Gastgeber). So zeigen
/// alle Geräte dieselbe Zeit, ohne dass ein Takt durchs Netz geht. Die Uhr
/// schaltet nie etwas weiter; das tut allein „Weiter“.
class RundenUhrAnzeige extends StatefulWidget {
  const RundenUhrAnzeige({super.key, required this.uhr, required this.jetzt, required this.texte, this.steuern, this.stellt, this.groesse = 320});

  final RundenUhr uhr;

  /// Abendzeit dieses Geräts in Millisekunden.
  final int Function() jetzt;

  final RundenUhrTexte texte;

  /// Aktion an der Uhr; `null`: Dieses Gerät stellt sie nicht.
  final void Function(UhrAktion aktion, {int? minuten})? steuern;

  /// Name dessen, der die Uhr stellt (nur ohne [steuern]); leer: kein Hinweis.
  final String? stellt;

  /// Wie viel Platz sie höchstens füllt; danach richtet sich die Größe der Ziffern.
  final double groesse;

  @override
  State<RundenUhrAnzeige> createState() => _RundenUhrAnzeigeState();
}

class _RundenUhrAnzeigeState extends State<RundenUhrAnzeige> {
  /// Takt der Anzeige, solange die Uhr läuft und noch Zeit übrig ist.
  Timer? _takt;

  @override
  void initState() {
    super.initState();
    _taktPruefen();
  }

  @override
  void didUpdateWidget(RundenUhrAnzeige alt) {
    super.didUpdateWidget(alt);
    _taktPruefen();
  }

  @override
  void dispose() {
    _takt?.cancel();
    super.dispose();
  }

  RundenUhr get _uhr => widget.uhr;

  void _taktPruefen() {
    final soll = _uhr.laeuft && !_uhr.abgelaufen(widget.jetzt());
    if (soll && _takt == null) {
      _takt = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {});
        // Nur das Gerät, das die Uhr stellt, klingt: Zwanzig Wecker am Tisch wären zu viel.
        if (widget.steuern != null) Musikregie.instanz.uhr(_uhr.rest(widget.jetzt()));
        if (_uhr.abgelaufen(widget.jetzt())) {
          _takt?.cancel();
          _takt = null;
        }
      });
    } else if (!soll) {
      _takt?.cancel();
      _takt = null;
    }
  }

  /// Restzeit im Format mm:ss, auf volle Sekunden aufgerundet (am Anfang die
  /// volle Dauer, null erst, wenn die Zeit um ist).
  static String zeit(int ms) {
    final sek = (ms / 1000).ceil();
    return '${(sek ~/ 60).toString().padLeft(2, '0')}:${(sek % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.texte;
    final jetzt = widget.jetzt();
    final rest = _uhr.rest(jetzt);
    final um = _uhr.abgelaufen(jetzt);
    final gesamt = _uhr.dauer;
    final steht = _uhr.gestartet && _uhr.pausiert;
    final steuern = widget.steuern;
    final stellt = widget.stellt?.trim() ?? '';
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final knoepfe = [
      if (steuern != null) ...[
        if (steht)
          _UhrKnopf(symbol: Icons.play_arrow_rounded, tipp: t.weiter, haupt: true, onPressed: () => steuern(UhrAktion.weiter))
        else if (!_uhr.laeuft || um)
          _UhrKnopf(symbol: Icons.play_arrow_rounded, tipp: t.start, haupt: true, onPressed: _uhr.laeuft ? null : () => steuern(UhrAktion.start)),
        if (_uhr.laeuft && !um) _UhrKnopf(symbol: Icons.pause_rounded, tipp: t.pause, onPressed: () => steuern(UhrAktion.pause)),
        _UhrKnopf(
          symbol: Icons.more_time_rounded,
          tipp: t.plus,
          onPressed: _uhr.dauer + uhrZugabe * RundenUhr.minute <= RundenUhr.hoechstDauer ? () => steuern(UhrAktion.plus, minuten: uhrZugabe) : null,
        ),
      ],
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final ziffern = math.min(box.maxWidth * 0.24, widget.groesse * 0.3).clamp(38.0, 104.0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t.titel, style: s.marke),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: MMass.s16,
              runSpacing: MMass.s8,
              children: [
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: Text(
                    zeit(rest),
                    key: const ValueKey('rundenuhr-zeit'),
                    style: s.titel.copyWith(fontSize: ziffern, height: 1.06, color: um ? f.signal : f.papier, fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                ),
                if (um) Urteilsbalken(text: t.zeitUm, gut: false),
                if (knoepfe.isNotEmpty)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (i, k) in knoepfe.indexed) ...[if (i > 0) const SizedBox(width: MMass.s8), k],
                    ],
                  ),
              ],
            ),
            const SizedBox(height: MMass.s8),
            ExcludeSemantics(
              child: SizedBox(height: 10, child: CustomPaint(painter: _RestMaler(gesamt <= 0 ? 0 : (rest / gesamt).clamp(0.0, 1.0), rest < 60000 ? f.signal : f.akzent))),
            ),
            if (steht && !um) ...[const SizedBox(height: MMass.s4), Text(t.angehalten, key: const ValueKey('rundenuhr-angehalten'), style: s.marke)],
            if (steuern == null && stellt.isNotEmpty) ...[const SizedBox(height: MMass.s4), Text(t.stellt(stellt), key: const ValueKey('rundenuhr-stellt'), style: s.leise)],
          ],
        );
      },
    );
  }
}

/// Die Restzeit als schräger Balken, der kürzer wird.
class _RestMaler extends CustomPainter {
  _RestMaler(this.anteil, this.farbe);

  final double anteil;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.height * 0.8;
    Path balken(double breite) => Path()
      ..moveTo(s, 0)
      ..lineTo(breite, 0)
      ..lineTo(breite - s, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(balken(size.width), Paint()..color = Colors.white.withValues(alpha: 0.18));
    if (anteil > 0) canvas.drawPath(balken(2 * s + (size.width - 2 * s) * anteil), Paint()..color = farbe);
  }

  @override
  bool shouldRepaint(_RestMaler alt) => alt.anteil != anteil || alt.farbe != farbe;
}

/// Knopf der Uhr; der Tooltip ist ein Baustein.
class _UhrKnopf extends StatelessWidget {
  const _UhrKnopf({required this.symbol, required this.tipp, required this.onPressed, this.haupt = false});

  final IconData symbol;
  final String tipp;
  final VoidCallback? onPressed;
  final bool haupt;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return IconButton(
      tooltip: tipp,
      onPressed: onPressed,
      icon: Icon(symbol, size: 30),
      style: IconButton.styleFrom(
        fixedSize: const Size(66, 54),
        foregroundColor: haupt ? f.signalAuf : f.papier,
        backgroundColor: haupt ? f.signal : f.flaeche.withValues(alpha: 0.9),
        disabledForegroundColor: f.papierLeise.withValues(alpha: 0.5),
        disabledBackgroundColor: f.flaeche.withValues(alpha: 0.6),
        shape: MSchraege(schraege: 12, side: haupt ? BorderSide.none : BorderSide(color: Colors.white.withValues(alpha: 0.3))),
      ),
    );
  }
}

/// Die Rundenuhr am Tisch (Rundenzentrale, Erzählerpult): Zustand und
/// Abendzeit aus der [sitzung], Knöpfe nur auf dem Gerät, das leitet. Im
/// langen Abend (M7b) gehört die Uhr zum ganzen Streifzug
/// ([PartySitzung.uhrInPhase]): Der Streifzug zeigt sie in den Gesprächen und
/// den Entscheidungen, es ist dieselbe Uhr.
class SitzungsUhr extends StatelessWidget {
  const SitzungsUhr({super.key, required this.sitzung, this.groesse = 320});

  final PartySitzung sitzung;
  final double groesse;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: sitzung,
    builder: (context, _) => RundenUhrAnzeige(
      uhr: sitzung.uhr,
      jetzt: sitzung.abendzeit,
      texte: RundenUhrTexte.sitzung(sitzung),
      steuern: sitzung.uhrSteuerbar ? (a, {minuten}) => sitzung.uhrAktion(a, minuten: minuten) : null,
      stellt: sitzung.uhrSteuerbar ? null : sitzung.uhrStellerName,
      groesse: groesse,
    ),
  );
}
