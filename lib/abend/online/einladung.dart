import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/lookup.dart';

/// Das Teilen-Fenster gehört zu Handy und Tablet; am Rechner ist Kopieren der kürzere Weg.
bool get einladungTeilbar => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

/// Das Teilen des Systems; Tests setzen hier einen Zeugen ein.
@visibleForTesting
Future<ShareResult> Function(ShareParams) einladungUeber = (p) => SharePlus.instance.share(p);

/// Schickt Link und Raumcode an eine Person oder Gruppe. [context] ist der Knopf:
/// Das iPad hängt das Fenster an seinen Ort.
Future<void> einladungTeilen(BuildContext context, String link, String code) async {
  final l = L.of(context);
  final kasten = context.findRenderObject() as RenderBox?;
  try {
    await einladungUeber(ShareParams(
      text: l.online_einladung_text(link, code),
      subject: l.online_einladung_betreff,
      sharePositionOrigin: kasten == null ? null : kasten.localToGlobal(Offset.zero) & kasten.size,
    ));
  } catch (e) {
    debugPrint('ONLINE einladung fehler $e');
  }
}
