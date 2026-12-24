import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../detektei/filmplakat.dart';
import '../l10n/gen/app_localizations.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'druck_speichern.dart';
import 'kopieren.dart';
import 'rechner_datei_web.dart' if (dart.library.io) 'rechner_datei.dart';
import 'sitzung.dart';

L get _de => oberflaeche;

/// Teilkarte eines geschlossenen Falls (M8): ohne Täter und ohne Lösung, damit
/// sie niemandem den Fall verdirbt. Akte, Urteil, Punkte und Ende; gibt es einen
/// Fall-Code, lädt er ein, denselben Fall zu spielen.
class TeilKarte extends StatelessWidget {
  const TeilKarte({super.key, required this.akte, required this.akteId, required this.richtig, required this.urteil, required this.punkte, required this.ende, this.code});

  final String akte;
  final String akteId;
  final bool richtig;
  final String urteil;
  final String punkte;
  final String ende;
  final String? code;

  /// Format der Karte (Hochformat 4:5, gut für Nachrichten und Status).
  static const groesse = Size(360, 450);

  @override
  Widget build(BuildContext context) {
    final stil = AkteStil.fuer(akteId);
    final grund = Color.lerp(stil.hintergrund, Colors.black, 0.35)!;
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: groesse.width,
        height: groesse.height,
        child: ColoredBox(
          color: grund,
          child: Stack(
            children: [
              Positioned(left: 0, right: 0, top: 0, height: 270, child: Kulissenbild(akte: akteId)),
              Positioned(left: 0, right: 0, top: 22, height: 210, child: Plakatfiguren(akte: akteId)),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [grund.withValues(alpha: 0.7), grund.withValues(alpha: 0), grund.withValues(alpha: 0), grund, grund],
                      stops: const [0, 0.16, 0.26, 0.54, 1],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _de.appTitle.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: MRohSchrift.marke.copyWith(color: Colors.white, letterSpacing: 5),
                      ),
                      const SizedBox(height: 146),
                      SizedBox(
                        height: 66,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: 316,
                            child: MAktentitel(akte: akteId, titel: akte, groesse: 44, zentriert: true, fugen: false),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(_de.teilen_marke.toUpperCase(), style: MRohSchrift.marke.copyWith(color: stil.akzent)),
                      const SizedBox(height: 2),
                      MGanzeWorte(ende, stil: MRohSchrift.titel.copyWith(fontSize: 31, color: Colors.white), minimum: 16),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          DecoratedBox(
                            decoration: ShapeDecoration(color: richtig ? stil.signal : Colors.white.withValues(alpha: 0.18), shape: const MSchraege(schraege: 10)),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 4, 20, 5),
                              child: Text(urteil.toUpperCase(), style: MRohSchrift.knopf.copyWith(fontSize: 19, color: richtig ? stil.signalAuf : Colors.white)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(punkte, style: MRohSchrift.fliesstext.copyWith(fontSize: 17, color: Colors.white)),
                          ),
                        ],
                      ),
                      const Spacer(),
                      if (code case final c?) ...[
                        Text(_de.teilen_code_aufruf, style: MRohSchrift.fliesstext.copyWith(fontSize: 14, color: Colors.white.withValues(alpha: 0.8))),
                        Text(c, style: MRohSchrift.knopf.copyWith(fontSize: 25, letterSpacing: 2.4, color: stil.akzent)),
                      ] else
                        Text(_de.teilen_aufruf, style: MRohSchrift.fliesstext.copyWith(fontSize: 14, color: Colors.white.withValues(alpha: 0.8))),
                      const SizedBox(height: 6),
                      Text(_de.teilen_fuss, style: MRohSchrift.leise.copyWith(color: Colors.white.withValues(alpha: 0.6), fontSize: 11.5)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Die Teilkarte eines beendeten Abends (erst nach dem Finale).
TeilKarte teilKarteFuer(PartySitzung s) {
  final ende = s.ende;
  return TeilKarte(
    akte: s.kanon.fall['titel'] as String,
    akteId: s.daten.fall,
    richtig: ende.richtig,
    urteil: ende.richtig ? _de.verdict_stamp_solid : _de.verdict_stamp_wrong,
    punkte: s.ui('ui.aufloesung.punkte', {'punkte': '${s.spiel.punkte}'}),
    ende: ende.name,
    code: s.daten.kanon.festeLoesung ? null : s.fallCode.code,
  );
}

/// Der Begleittext zur Teilkarte, ebenfalls ohne Täter.
String teilText(PartySitzung s) {
  final akte = s.kanon.fall['titel'] as String;
  final punkte = s.ui('ui.aufloesung.punkte', {'punkte': '${s.spiel.punkte}'});
  return s.daten.kanon.festeLoesung ? _de.teilen_text(akte, s.ende.name, punkte) : _de.teilen_text_code(akte, s.ende.name, punkte, s.fallCode.code);
}

/// Nach dem Teilen am Rechner und in Browsern ohne Teilen-Menü: die Karte in groß
/// und wo Bild und Text liegen. So lässt sie sich auch gleich als Screenshot aufnehmen.
class TeilBlatt extends StatelessWidget {
  const TeilBlatt({super.key, required this.karte, this.pfad, this.speichern, this.selbst});

  final TeilKarte karte;

  /// Ablageort des Bildes; `null`, wenn es sich nicht speichern ließ.
  final String? pfad;

  /// Speichert das Bild auf Knopfdruck (im Browser: ein Download); `null`, wenn es schon liegt.
  final VoidCallback? speichern;

  /// Der Text zum Markieren, wenn er sich nicht kopieren ließ.
  final String? selbst;

  @override
  Widget build(BuildContext context) {
    final ort = pfad?.split(RegExp(r'[/\\]'));
    final breit = MRahmen.doppelseite(context);
    final bild = Center(
      child: FittedBox(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 14, offset: Offset(0, 6))],
          ),
          child: karte,
        ),
      ),
    );
    final hinweise = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (ort != null && ort.length > 1) ...[
          Text(_de.teilen_rechner_bild(ort[ort.length - 2]), style: MPapierSchrift.text),
          const SizedBox(height: MMass.s4),
          Text(ort.last, style: MPapierSchrift.maschine.copyWith(fontSize: 14, color: MRoh.tinteLeise)),
          const SizedBox(height: MMass.s16),
        ],
        if (selbst case final t?) SelbstKopieren(t) else Text(_de.teilen_rechner_text, style: MPapierSchrift.text),
      ],
    );
    return MKarteikartenDialog(
      titel: _de.teilen_rechner_titel,
      hoechstBreite: breit ? 820 : 460,
      inhalt: breit
          ? Row(
              children: [
                SizedBox(width: 400, height: 500, child: bild),
                const SizedBox(width: MMass.s32),
                Expanded(child: hinweise),
              ],
            )
          : Column(
              children: [
                SizedBox(height: 360, child: bild),
                const SizedBox(height: MMass.s16),
                hinweise,
              ],
            ),
      aktionen: [
        if (pfad case final p?) MKnopf(text: _de.teilen_rechner_oeffnen, art: MKnopfArt.zweit, icon: Icons.open_in_new_rounded, onPressed: () => unawaited(dateiOeffnen(p))),
        if (speichern case final tun?) MKnopf(text: _de.teilen_bild_speichern, art: MKnopfArt.zweit, icon: Icons.download_rounded, onPressed: tun),
        MKnopf(text: _de.common_close, onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }
}

/// Zeichnet [kind] abseits des Bildschirms in der Größe [groesse] und liefert
/// ein PNG. Thema und Farben kommen aus [context]; Texte bringt [kind] selbst mit.
/// [bilder] werden vorher geladen, sonst fehlten sie auf der Aufnahme.
Future<Uint8List?> widgetAlsPng(BuildContext context, Widget kind, {required Size groesse, double pixel = 3, List<ImageProvider> bilder = const []}) async {
  await Future.wait([for (final b in bilder) precacheImage(b, context, onError: (_, _) {})]);
  if (!context.mounted) return null;
  final grenze = RenderRepaintBoundary();
  final ansicht = RenderView(
    view: View.of(context),
    child: RenderPositionedBox(child: grenze),
    configuration: ViewConfiguration(logicalConstraints: BoxConstraints.tight(groesse), physicalConstraints: BoxConstraints.tight(groesse * pixel), devicePixelRatio: pixel),
  );
  final pipeline = PipelineOwner()..rootNode = ansicht;
  ansicht.prepareInitialFrame();
  final fokus = FocusManager();
  final bau = BuildOwner(focusManager: fokus);
  final wurzel = RenderObjectToWidgetAdapter<RenderBox>(
    container: grenze,
    child: InheritedTheme.captureAll(
      context,
      MediaQuery(
        data: MediaQueryData(size: groesse, devicePixelRatio: pixel),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Material(type: MaterialType.transparency, child: kind),
        ),
      ),
    ),
  ).attachToRenderTree(bau);
  bau.buildScope(wurzel);
  bau.finalizeTree();
  pipeline
    ..flushLayout()
    ..flushCompositingBits()
    ..flushPaint();
  try {
    final bild = await grenze.toImage(pixelRatio: pixel);
    try {
      final daten = await bild.toByteData(format: ui.ImageByteFormat.png);
      return daten?.buffer.asUint8List();
    } finally {
      bild.dispose();
    }
  } finally {
    // Den Baum abseits des Bildschirms wieder abbauen: ohne Kind neu anhängen,
    // dann räumt finalizeTree die Elemente ab; der FocusManager meldet sich ab.
    RenderObjectToWidgetAdapter<RenderBox>(container: grenze).attachToRenderTree(bau, wurzel);
    bau.finalizeTree();
    fokus.dispose();
    pipeline
      ..rootNode = null
      ..dispose();
  }
}

/// Das Teilen des Systems; Tests setzen hier einen Zeugen ein.
@visibleForTesting
Future<ShareResult> Function(ShareParams) teilenUeber = (p) => SharePlus.instance.share(p);

bool _teiltGerade = false;

/// Teilt den beendeten Abend: Karte als Bild und Text über das Teilen des
/// Systems, immer nur einmal zur Zeit (Doppeltipp). Im Browser nur den Text:
/// Viele Browser können keine Dateien teilen und laden das Bild sonst
/// stillschweigend herunter. Gibt es gar kein Teilen (Firefox am Rechner), liegt
/// der Text in der Zwischenablage, und ein Blatt bietet das Bild an.
/// [ursprung] ist der Knopf (iPad: Ort des Fensters).
Future<void> abendTeilen(BuildContext context, PartySitzung s, {Rect? ursprung}) async {
  if (_teiltGerade) return;
  _teiltGerade = true;
  try {
    final text = teilText(s);
    final name = 'mordakte-${s.daten.fall}.png';
    Uint8List? png;
    if (!kIsWeb) {
      try {
        png = await widgetAlsPng(context, teilKarteFuer(s), groesse: TeilKarte.groesse, bilder: plakatBilder(s.daten.fall));
      } catch (e) {
        debugPrint('TEILEN bild fehler $e');
      }
    }
    if (amRechner) {
      // Am Rechner gibt es kein Teilen-Menü: Das Bild liegt in „Downloads“, der Text in der Zwischenablage.
      // Beides sagt ein Blatt im Spiel; ein fremdes Fenster über dem Vollbild ginge am Fernseher unter.
      final kopiert = await inDieAblage(text);
      final pfad = png == null ? null : await dateiAblegen(name, png, oeffnen: false);
      if (context.mounted) await showDialog<void>(context: context, builder: (_) => TeilBlatt(karte: teilKarteFuer(s), pfad: pfad, selbst: kopiert ? null : text));
      return;
    }
    try {
      await teilenUeber(
        ShareParams(
          text: text,
          subject: _de.teilen_betreff(s.kanon.fall['titel'] as String),
          files: png == null ? null : [XFile.fromData(png, mimeType: 'image/png', name: name)],
          fileNameOverrides: png == null ? null : [name],
          sharePositionOrigin: ursprung,
          mailToFallbackEnabled: false,
        ),
      );
    } catch (e) {
      debugPrint('TEILEN kein Teilen auf diesem Gerät: $e');
      final kopiert = await inDieAblage(text);
      if (!context.mounted) return;
      final bild = png ?? await widgetAlsPng(context, teilKarteFuer(s), groesse: TeilKarte.groesse, bilder: plakatBilder(s.daten.fall));
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => TeilBlatt(
          karte: teilKarteFuer(s),
          selbst: kopiert ? null : text,
          speichern: bild == null || !dateiWege(name, typ: 'image/png').contains(DateiWeg.herunterladen) ? null : () => unawaited(dateiAnbieten(name, bild, typ: 'image/png', weg: DateiWeg.herunterladen)),
        ),
      );
    }
  } catch (e) {
    debugPrint('TEILEN fehler $e');
  } finally {
    _teiltGerade = false;
  }
}

/// Teilt [text] über das Teilen des Systems. `false`, wenn das Gerät oder der Browser keines hat;
/// ein Abbruch ist kein Fehler. Ohne den Umweg über ein leeres Mail-Fenster, den das Paket sonst
/// nimmt: Wer hier `false` bekommt, legt den Text in die Zwischenablage und sagt es.
Future<bool> nachrichtTeilen(String text, {required String betreff, Rect? ursprung}) async {
  try {
    final r = await teilenUeber(ShareParams(text: text, subject: betreff, sharePositionOrigin: ursprung, mailToFallbackEnabled: false));
    return r.status != ShareResultStatus.unavailable;
  } catch (e) {
    debugPrint('TEILEN nachricht fehler $e');
    return false;
  }
}
