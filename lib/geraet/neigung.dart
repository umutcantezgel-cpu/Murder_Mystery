import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Wie das Gerät gerade gekippt ist: x nach rechts, y zur Person hin, je −1 bis 1.
///
/// Null ist, wie die Person das Gerät eben hält; wer sich zurücklehnt, hat nach
/// ein paar Sekunden wieder die Mitte. Der Sensor läuft nur, solange jemand
/// zuhört und die App vorn ist. Am PC und im Browser bleibt der Wert null.
/// Gebraucht von `TiefenBuehne` (tiefe.dart).
class Neigung extends ChangeNotifier implements ValueListenable<Offset> {
  Neigung({this._sensor, bool? kippt})
      : _kippt = kippt ?? (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS));

  static final Neigung instanz = Neigung();

  /// So weit muss man für den vollen Ausschlag kippen (Bogenmaß, rund 14 Grad).
  static const _voll = 0.25;

  /// Anteil je Messung (50 in der Sekunde): glättet das Zittern der Hand.
  static const _glatt = 0.12;

  /// Anteil je Messung, mit dem die Mitte der Haltung folgt (Halbwertszeit rund 3 s).
  static const _mitteFolgt = 0.0045;

  final Stream<Object?>? _sensor;
  final bool _kippt;
  StreamSubscription<Object?>? _lauf;
  AppLifecycleListener? _leben;
  Offset? _mitte;
  Offset _wert = Offset.zero;

  @override
  Offset get value => _wert;

  @override
  void addListener(VoidCallback listener) {
    final erster = !hasListeners;
    super.addListener(listener);
    if (erster && _kippt) {
      _leben = AppLifecycleListener(onHide: _halt, onShow: _los);
      _los();
    }
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (hasListeners) return;
    _leben?.dispose();
    _leben = null;
    _halt();
  }

  void _los() => _lauf ??= (_sensor ?? _vomGeraet()).listen(_messung, onError: (Object e) {
        // Kein Sensor im Gerät: Das Bild steht still.
        debugPrint('NEIGUNG $e');
      });

  /// Wie [EventChannel.receiveBroadcastStream]; fehlt die Gegenstelle (Tests), bleibt es still,
  /// statt dass Flutter einen Fehler meldet.
  Stream<Object?> _vomGeraet() {
    const technik = MethodChannel('mordakte/neigung');
    late final StreamController<Object?> strom;
    Future<void> rufe(String was) async {
      try {
        await technik.invokeMethod<void>(was);
      } on MissingPluginException {
        // Kein Sensor auf dieser Plattform.
      } on PlatformException catch (e) {
        if (!strom.isClosed) strom.addError(e);
      }
    }

    strom = StreamController<Object?>(
      onListen: () {
        ServicesBinding.instance.defaultBinaryMessenger.setMessageHandler(technik.name, (nachricht) async {
          if (nachricht == null) return null;
          try {
            strom.add(technik.codec.decodeEnvelope(nachricht));
          } on PlatformException catch (e) {
            strom.addError(e);
          }
          return null;
        });
        unawaited(rufe('listen'));
      },
      onCancel: () {
        ServicesBinding.instance.defaultBinaryMessenger.setMessageHandler(technik.name, null);
        unawaited(rufe('cancel'));
      },
    );
    return strom.stream;
  }

  void _halt() {
    unawaited(_lauf?.cancel());
    _lauf = null;
    _mitte = null;
  }

  /// Schwerkraft [x, y, z] in g, bezogen auf den Bildschirm, wie er gerade steht:
  /// flach auf dem Tisch [0, 0, 1], aufrecht [0, 1, 0].
  void _messung(Object? roh) {
    if (roh is! List || roh.length != 3) return;
    final [x, y, z] = [for (final w in roh) (w as num).toDouble()];
    final winkel = Offset(math.asin(x.clamp(-1, 1)), math.atan2(y, math.max(z.abs(), 0.05) * (z < 0 ? -1 : 1)));
    final mitte = _mitte ??= winkel;
    // Das Gerät lag anders herum oder wurde gedreht: neue Mitte statt eines langen Schwenks.
    if ((winkel - mitte).distance > 1) {
      _mitte = winkel;
      return;
    }
    _mitte = Offset.lerp(mitte, winkel, _mitteFolgt);
    _naehere(Offset(_weich(-(winkel.dx - mitte.dx) / _voll), _weich((winkel.dy - mitte.dy) / _voll)));
  }

  /// Wird zum Rand hin träge, statt hart anzuschlagen.
  static double _weich(double w) => w / math.sqrt(1 + w * w);

  void _naehere(Offset ziel) {
    final neu = Offset.lerp(_wert, ziel, _glatt)!;
    if ((neu - _wert).distanceSquared < 1e-7) return;
    _wert = neu;
    notifyListeners();
  }
}
