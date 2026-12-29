import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Holt die Dateien des Spiels noch einmal, wenn das Netz gerade weg war.
///
/// Im Browser kommt jeder Text und jedes Bild erst übers Netz, wenn eine Seite es braucht. Bricht
/// ein einziger Abruf ab, merkt sich Flutter den Fehlschlag (`rootBundle` hebt auch gescheiterte
/// Texte auf), und die Seite blieb kaputt, bis jemand sie neu lud. Darum fragt dieser Bote nach
/// kurzen Pausen wieder, etwa eine Minute lang. Was gar nicht zum Spiel gehört, scheitert sofort.
class Nachholbote implements BinaryMessenger {
  Nachholbote(this._bote, {this.pausen = _pausen, Future<Set<String>> Function()? bestand, void Function(String)? vergiss})
      : _bestand = bestand ?? _ausDemVerzeichnis,
        _vergiss = vergiss ?? rootBundle.evict;

  final BinaryMessenger _bote;
  final List<Duration> pausen;

  /// Die Dateien, die in dieser Fassung stecken.
  final Future<Set<String>> Function() _bestand;
  final void Function(String datei) _vergiss;

  static const kanal = 'flutter/assets';
  static const _pausen = [Duration(milliseconds: 300), Duration(seconds: 1), Duration(seconds: 2), Duration(seconds: 4), Duration(seconds: 8), Duration(seconds: 15), Duration(seconds: 30)];

  static Future<Set<String>> _ausDemVerzeichnis() async => (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();

  @override
  Future<ByteData?>? send(String channel, ByteData? message) {
    if (channel != kanal || message == null) return _bote.send(channel, message);
    return _hole(message);
  }

  Future<ByteData?> _hole(ByteData frage) async {
    final erste = await _bote.send(kanal, frage);
    if (erste != null) return erste;
    final datei = Uri.decodeFull(utf8.decode(Uint8List.sublistView(frage)));
    // Das Verzeichnis selbst gibt es immer.
    if (!datei.startsWith('AssetManifest')) {
      final da = await _bestand().then((alle) => alle.contains(datei), onError: (_) => true);
      if (!da) return null;
    }
    for (final pause in pausen) {
      await Future<void>.delayed(pause);
      if (await _bote.send(kanal, frage) case final d?) {
        debugPrint('Nachgeholt: $datei');
        return d;
      }
    }
    // Der Nächste, der danach fragt, soll es wieder versuchen dürfen.
    Timer(const Duration(milliseconds: 100), () => _vergiss(datei));
    return null;
  }

  @override
  void setMessageHandler(String channel, MessageHandler? handler) => _bote.setMessageHandler(channel, handler);

  @override
  // ignore: deprecated_member_use
  Future<void> handlePlatformMessage(String channel, ByteData? data, PlatformMessageResponseCallback? callback) => _bote.handlePlatformMessage(channel, data, callback);
}
