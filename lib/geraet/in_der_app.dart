import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'app_oeffnen_stub.dart' if (dart.library.js_interop) 'app_oeffnen_web.dart';
import 'schnellstart.dart';

/// Wer mit der Kamera einen QR-Code scannt, landet im Browser. Ist die App schon da, geht es mit einem Tipp dorthin,
/// samt Raumcode, damit Erfahrung und Karten im eigenen Profil landen. Nur im Browser auf Handy und Tablet zu sehen.
///
/// Android führt ohne App in den Play Store. Das iPhone meldet dann nur einen Fehler, deshalb fragt der Text danach.
class InDerAppOeffnen extends StatelessWidget {
  const InDerAppOeffnen({super.key, required this.route});

  final String route;

  /// Beim Prüfen zeigt sich der Knopf auch außerhalb des Browsers.
  @visibleForTesting
  static bool immer = false;

  static bool get _zeigen =>
      immer || (kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS));

  /// Android versteht `intent:` mit dem Namen der App und findet damit auch den Play Store.
  @visibleForTesting
  static String adresse(String route, {required bool android}) => android
      ? 'intent://app$route#Intent;scheme=mordakte;package=de.codayweb.mordakte;end'
      : '${AppAdresse.anfang}$route';

  @override
  Widget build(BuildContext context) {
    if (!_zeigen) return const SizedBox.shrink();
    final l = L.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l.app_oeffnen_frage, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: MMass.s8),
        MKnopf(
          key: const ValueKey('in-der-app'),
          text: l.app_oeffnen,
          icon: Icons.open_in_new_rounded,
          art: MKnopfArt.zweit,
          onPressed: () => adresseOeffnen(adresse(route, android: defaultTargetPlatform == TargetPlatform.android)),
        ),
      ],
    );
  }
}
