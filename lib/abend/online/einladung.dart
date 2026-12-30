import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

import '../../geraet/fernseher.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';

/// Das Teilen-Fenster gehört zu Handy und Tablet; am Rechner ist Kopieren der kürzere Weg.
bool get einladungTeilbar => !kIsWeb && !Fernseher.ist && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

/// Das Teilen des Systems; Tests setzen hier einen Zeugen ein.
@visibleForTesting
Future<ShareResult> Function(ShareParams) einladungUeber = (p) => SharePlus.instance.share(p);

/// Schickt Link und Raumcode an eine Person oder Gruppe. [context] ist der Knopf:
/// Das iPad hängt das Fenster an seinen Ort.
Future<void> einladungTeilen(BuildContext context, String link, String code, {String? text}) async {
  final l = L.of(context);
  final kasten = context.findRenderObject() as RenderBox?;
  try {
    await einladungUeber(ShareParams(
      text: text ?? l.online_einladung_text(link, code),
      subject: l.online_einladung_betreff,
      sharePositionOrigin: kasten == null ? null : kasten.localToGlobal(Offset.zero) & kasten.size,
    ));
  } catch (e) {
    debugPrint('ONLINE einladung fehler $e');
  }
}

/// Am Handy geht die Einladung mit einem Tipp in den Familien-Chat.
class EinladungKnopf extends StatelessWidget {
  const EinladungKnopf({super.key, required this.link, required this.code});

  final String link;
  final String code;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: MMass.s16),
        child: Builder(
          builder: (knopf) => MKnopf(
            text: L.of(context).online_einladung_teilen,
            icon: Icons.ios_share_rounded,
            onPressed: () => unawaited(einladungTeilen(knopf, link, code)),
          ),
        ),
      );
}
