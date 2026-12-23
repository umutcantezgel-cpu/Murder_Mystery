import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:mordakte_core/runden.dart' show UhrAktion;

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../party/sitzung.dart';
import '../stil/stil.dart';
import '../ui/widgets/einstellungen.dart';

/// Wie es nach der Pause weitergeht.
enum PauseWahl {
  /// Der Abend geht an derselben Stelle weiter.
  weiter,

  /// Zurück in die Detektei; der Abend bleibt gespeichert.
  spaeter,

  /// Der Abend endet ohne Belohnung und wird gelöscht (schon bestätigt).
  abbrechen,
}

/// Die Pause des Abends (Solo und reihum) hält den Film an: groß das Pausenzeichen, die Ausgänge
/// und die Einstellungen. Solange sie offen ist, stehen die Rundenuhr und die Erzählerstimme.
/// „Zurück“ gilt als Weiterspielen.
Future<PauseWahl> zeigePause(BuildContext context, PartySitzung sitzung) async {
  Klang.instanz.spiele('blatt', laut: 0.7);
  final uhrLief = sitzung.uhrInPhase && sitzung.uhrSteuerbar && sitzung.uhr.laeuft;
  if (uhrLief) sitzung.uhrAktion(UhrAktion.pause);
  Klang.instanz.stimmeAnhalten(true);
  final wahl = await showDialog<PauseWahl>(
        context: context,
        barrierColor: Colors.transparent,
        useSafeArea: false,
        builder: (_) => PauseBild(solo: sitzung.solo),
      ) ??
      PauseWahl.weiter;
  if (wahl == PauseWahl.weiter) {
    Klang.instanz.stimmeAnhalten(false);
    if (uhrLief && !sitzung.uhr.laeuft) sitzung.uhrAktion(UhrAktion.weiter);
  }
  return wahl;
}

/// Das angehaltene Bild: der Abend dahinter unscharf und dunkel, davor Titel, Menü und Einstellungen.
class PauseBild extends StatelessWidget {
  const PauseBild({super.key, required this.solo});

  final bool solo;

  Future<void> _abbrechen(BuildContext context) async {
    final l = L.of(context);
    final ja = await frageKarteikarte(
      context,
      titel: l.abend_abbrechen_titel,
      text: l.abend_abbrechen_text,
      ja: l.abend_abbrechen_ja,
      nein: l.abend_abbrechen_nein,
      gefaehrlich: true,
    );
    if (context.mounted) Navigator.of(context).pop(ja ? PauseWahl.abbrechen : PauseWahl.weiter);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    void schliesse(PauseWahl w) => Navigator.of(context).pop(w);
    final menue = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Titel(l.abend_pause, gross: breit),
        const SizedBox(height: MMass.s16),
        Text(solo ? l.abend_pause_text_solo : l.abend_pause_text, style: s.text),
        const SizedBox(height: MMass.s24),
        MKnopf(text: l.abend_abbrechen_nein, icon: Icons.play_arrow_rounded, gross: true, breit: true, ganzeWorte: true, onPressed: () => schliesse(PauseWahl.weiter)),
        const SizedBox(height: MMass.s12),
        MKnopf(text: l.abend_pause_verlassen, icon: Icons.bookmark_rounded, art: MKnopfArt.zweit, breit: true, ganzeWorte: true, onPressed: () => schliesse(PauseWahl.spaeter)),
        const SizedBox(height: MMass.s12),
        MKnopf(text: l.abend_abbrechen, icon: Icons.stop_rounded, art: MKnopfArt.zweit, breit: true, ganzeWorte: true, onPressed: () => unawaited(_abbrechen(context))),
      ],
    );
    final inhalt = breit
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: 400, child: Center(child: SingleChildScrollView(padding: const EdgeInsets.symmetric(vertical: MMass.s32), child: menue))),
              const SizedBox(width: MMass.s32 * 2),
              const Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(vertical: MMass.s32),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: TonEinstellungen()),
                        SizedBox(width: MMass.s32 * 1.5),
                        Expanded(child: BildschirmEinstellungen()),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          )
        : RollFlaeche(
            padding: const EdgeInsets.symmetric(horizontal: MMass.s20, vertical: MMass.s32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [menue, const SizedBox(height: MMass.s32), const HandyEinstellungen()],
                ),
              ),
            ),
          );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: l.abend_pause,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [f.grund.withValues(alpha: 0.95), f.grund.withValues(alpha: breit ? 0.82 : 0.9)],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(child: Padding(padding: EdgeInsets.symmetric(horizontal: breit ? 64 : 0), child: inhalt)),
          ],
        ),
      ),
    );
  }
}

/// Das Pausenzeichen aus zwei schrägen Balken, daneben das Wort. Beides fährt von links ins Bild.
class _Titel extends StatelessWidget {
  const _Titel(this.text, {required this.gross});

  final String text;
  final bool gross;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final hoehe = gross ? 92.0 : 68.0;
    Widget balken(double verzug) => TweenAnimationBuilder<double>(
          tween: Tween(begin: MBewegung.ruhig(context) ? 1 : 0, end: 1),
          duration: Duration(milliseconds: 260 + (verzug * 160).round()),
          curve: Curves.easeOutCubic,
          builder: (context, t, kind) => Opacity(opacity: t, child: Transform.translate(offset: Offset(-40 * (1 - t), 0), child: kind)),
          child: DecoratedBox(
            decoration: ShapeDecoration(color: f.signal, shape: MSchraege(links: true, schraege: hoehe * 0.2)),
            child: SizedBox(width: hoehe * 0.42, height: hoehe),
          ),
        );
    return Row(
      children: [
        ExcludeSemantics(child: balken(0)),
        ExcludeSemantics(child: balken(1)),
        const SizedBox(width: MMass.s16),
        Expanded(
          child: Semantics(
            header: true,
            child: MGanzeWorte(text, stil: MSchrift.von(context).titel.copyWith(fontSize: hoehe * 1.12, height: 1), minimum: 30),
          ),
        ),
      ],
    );
  }
}
