import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/gen/app_localizations.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'rechner_datei_web.dart' if (dart.library.io) 'rechner_datei.dart';
import 'sitzung.dart';

L get _de => oberflaeche;

/// Teilkarte eines geschlossenen Falls (M8): ohne Täter und ohne Lösung, damit
/// sie niemandem den Fall verdirbt. Akte, Urteil, Punkte und Ende; gibt es einen
/// Fall-Code, lädt er ein, denselben Fall zu spielen.
class TeilKarte extends StatelessWidget {
  const TeilKarte({
    super.key,
    required this.akte,
    required this.akteId,
    required this.richtig,
    required this.urteil,
    required this.punkte,
    required this.ende,
    this.code,
  });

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
    final farbe = richtig ? const Color(0xFF2F6B37) : MRoh.stempelRot;
    final stil = AkteStil.fuer(akteId);
    return Container(
      width: groesse.width,
      height: groesse.height,
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(stil.hintergrund, MRoh.grund, 0.3)!, MRoh.grund]),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _de.appTitle.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: MRohSchrift.anzeige,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              fontVariations: [FontVariation('wght', 800)],
              letterSpacing: 6,
              color: MRoh.messingHell,
            ),
          ),
          const Spacer(),
          MAktenmappe(
            reiter: akte,
            farbe: farbe,
            siegel: stil.sigel,
            blaetter: 2,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_de.teilen_marke, style: MPapierSchrift.zwischentitel.copyWith(color: MRoh.stempelRot)),
                const SizedBox(height: 6),
                MGanzeWorte(ende, stil: MPapierSchrift.titel.copyWith(fontSize: 26), minimum: 16),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: Text(punkte, style: MPapierSchrift.maschine.copyWith(fontSize: 20))),
                    MStempel(text: urteil, farbe: farbe, groesse: 17, winkel: -0.14),
                  ],
                ),
                const SizedBox(height: 22),
                if (code case final c?) ...[
                  Text(_de.teilen_code_aufruf, style: MPapierSchrift.hand.copyWith(fontSize: 19)),
                  const SizedBox(height: 2),
                  Text(c, style: MPapierSchrift.maschine.copyWith(fontSize: 22, letterSpacing: 2.4)),
                ] else
                  Text(_de.teilen_aufruf, style: MPapierSchrift.hand.copyWith(fontSize: 19)),
              ],
            ),
          ),
          const Spacer(),
          Text(
            _de.teilen_fuss,
            textAlign: TextAlign.center,
            style: MRohSchrift.leise.copyWith(color: MRoh.messingHell.withValues(alpha: 0.8), fontSize: 12),
          ),
        ],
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

/// Nach dem Teilen am Rechner: die Karte in groß und wo Bild und Text liegen.
/// So lässt sie sich auch gleich als Screenshot aufnehmen.
class TeilBlatt extends StatelessWidget {
  const TeilBlatt({super.key, required this.karte, this.pfad});

  final TeilKarte karte;

  /// Ablageort des Bildes; `null`, wenn es sich nicht speichern ließ.
  final String? pfad;

  @override
  Widget build(BuildContext context) {
    final ort = pfad?.split(RegExp(r'[/\\]'));
    final breit = MRahmen.doppelseite(context);
    final bild = Center(
      child: FittedBox(
        child: DecoratedBox(
          decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 14, offset: Offset(0, 6))]),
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
        Text(_de.teilen_rechner_text, style: MPapierSchrift.text),
      ],
    );
    return MKarteikartenDialog(
      titel: _de.teilen_rechner_titel,
      hoechstBreite: breit ? 820 : 460,
      linien: false,
      inhalt: breit
          ? Row(children: [SizedBox(width: 400, height: 500, child: bild), const SizedBox(width: MMass.s32), Expanded(child: hinweise)])
          : Column(children: [SizedBox(height: 360, child: bild), const SizedBox(height: MMass.s16), hinweise]),
      aktionen: [
        if (pfad case final p?) MKnopf(text: _de.teilen_rechner_oeffnen, art: MKnopfArt.zweit, icon: Icons.open_in_new_rounded, onPressed: () => unawaited(dateiOeffnen(p))),
        MKnopf(text: _de.common_close, onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }
}

/// Zeichnet [kind] abseits des Bildschirms in der Größe [groesse] und liefert
/// ein PNG. Thema und Farben kommen aus [context]; Texte bringt [kind] selbst mit.
Future<Uint8List?> widgetAlsPng(BuildContext context, Widget kind, {required Size groesse, double pixel = 3}) async {
  final grenze = RenderRepaintBoundary();
  final ansicht = RenderView(
    view: View.of(context),
    child: RenderPositionedBox(child: grenze),
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(groesse),
      physicalConstraints: BoxConstraints.tight(groesse * pixel),
      devicePixelRatio: pixel,
    ),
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
/// stillschweigend herunter. [ursprung] ist der Knopf (iPad: Ort des Fensters).
Future<void> abendTeilen(BuildContext context, PartySitzung s, {Rect? ursprung}) async {
  if (_teiltGerade) return;
  _teiltGerade = true;
  try {
    final text = teilText(s);
    final name = 'mordakte-${s.daten.fall}.png';
    Uint8List? png;
    if (!kIsWeb) {
      try {
        png = await widgetAlsPng(context, teilKarteFuer(s), groesse: TeilKarte.groesse);
      } catch (e) {
        debugPrint('TEILEN bild fehler $e');
      }
    }
    if (amRechner) {
      // Am Rechner gibt es kein Teilen-Menü: Das Bild liegt in „Downloads“, der Text in der Zwischenablage.
      // Beides sagt ein Blatt im Spiel; ein fremdes Fenster über dem Vollbild ginge am Fernseher unter.
      await Clipboard.setData(ClipboardData(text: text));
      final pfad = png == null ? null : await dateiAblegen(name, png, oeffnen: false);
      if (context.mounted) await showDialog<void>(context: context, builder: (_) => TeilBlatt(karte: teilKarteFuer(s), pfad: pfad));
      return;
    }
    await teilenUeber(
      ShareParams(
        text: text,
        subject: _de.teilen_betreff(s.kanon.fall['titel'] as String),
        files: png == null ? null : [XFile.fromData(png, mimeType: 'image/png', name: name)],
        fileNameOverrides: png == null ? null : [name],
        sharePositionOrigin: ursprung,
      ),
    );
  } catch (e) {
    debugPrint('TEILEN fehler $e');
  } finally {
    _teiltGerade = false;
  }
}

/// Teilt [text] über das Teilen des Systems. `false`, wenn das Gerät oder der Browser keines hat;
/// ein Abbruch ist kein Fehler.
Future<bool> nachrichtTeilen(String text, {required String betreff, Rect? ursprung}) async {
  try {
    final r = await teilenUeber(ShareParams(text: text, subject: betreff, sharePositionOrigin: ursprung));
    return r.status != ShareResultStatus.unavailable;
  } catch (e) {
    debugPrint('TEILEN nachricht fehler $e');
    return false;
  }
}
