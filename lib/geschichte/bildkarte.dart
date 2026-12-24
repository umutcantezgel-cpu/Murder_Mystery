import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../party/datei_knopf.dart';
import '../stil/stil.dart';

/// Zeigt eine Karte groß, so wie sie verschickt wird, darunter den Knopf dafür. [groesse] mal [schaerfe] ergibt die Punkte
/// des Bilds, [beschreibung] liest der Bildschirmleser vor. [vorher] läuft, bevor das Bild entsteht.
Future<void> zeigeBildkarte(
  BuildContext context, {
  required Widget karte,
  required Size groesse,
  required double schaerfe,
  required String beschreibung,
  required String knopf,
  required String datei,
  Future<void> Function()? vorher,
}) {
  Klang.instanz.spiele('foto', laut: 0.5);
  final farben = Theme.of(context);
  final bild = GlobalKey();
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.86),
    transitionDuration: MBewegung.normal(context),
    transitionBuilder: (_, an, _, kind) => FadeTransition(opacity: an, child: kind),
    pageBuilder: (seite, _, _) {
      void zu() => Navigator.of(seite).pop();
      return Theme(
        data: farben,
        child: Material(
          type: MaterialType.transparency,
          child: MFokusFang(
            onZurueck: zu,
            child: SafeArea(
              child: Stack(
                children: [
                  Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(MMass.s20, 60, MMass.s20, MMass.s20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(seite).height * 0.66, maxWidth: 460),
                            child: Semantics(
                              image: true,
                              label: beschreibung,
                              excludeSemantics: true,
                              child: DecoratedBox(
                                decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0xAA000000), blurRadius: 30, offset: Offset(0, 12))]),
                                child: AspectRatio(
                                  aspectRatio: groesse.aspectRatio,
                                  child: FittedBox(child: RepaintBoundary(key: bild, child: karte)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: MMass.s20),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: DateiKnopf(
                              text: knopf,
                              haupt: true,
                              kurz: true,
                              typ: 'image/png',
                              bauen: () async {
                                await vorher?.call();
                                final i = await (bild.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: schaerfe);
                                final daten = await i.toByteData(format: ui.ImageByteFormat.png);
                                i.dispose();
                                return (name: datei, bytes: daten!.buffer.asUint8List());
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(top: MMass.s8, right: MMass.s8, child: ZuKnopf(onZu: zu)),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
