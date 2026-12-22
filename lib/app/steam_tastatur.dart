import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// Öffnet die Bildschirmtastatur von Steam (Steam Deck, Big Picture). Nur wenn
/// Steam das Spiel gestartet hat; sonst passiert nichts und die Antwort ist `false`.
bool oeffneSteamTastatur() {
  if (!Platform.environment.containsKey('SteamAppId') && !Platform.environment.containsKey('SteamDeck')) return false;
  const adresse = 'steam://open/keyboard';
  final (programm, argumente) = switch (Platform.operatingSystem) {
    'windows' => ('rundll32', ['url.dll,FileProtocolHandler', adresse]),
    'macos' => ('open', [adresse]),
    _ => ('xdg-open', [adresse]),
  };
  unawaited(
    Process.start(programm, argumente, mode: ProcessStartMode.detached).then<void>((_) {}, onError: (Object e) => debugPrint('STEAM tastatur fehler $e')),
  );
  return true;
}
