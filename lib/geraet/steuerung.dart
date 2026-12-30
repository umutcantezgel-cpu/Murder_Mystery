import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../app/steuergeraet.dart';
import '../stil/eingabe.dart';
import 'fernseher.dart';

/// Controller an Handy und Tablet, am Fernseher auch die Fernbedienung. `Steuerung.kt` und `AppDelegate.swift` melden
/// jede Änderung in derselben Form wie das Fenster am PC; [Steuergeraet] macht daraus die Tasten des Spiels.
abstract final class Steuerung {
  static const _kanal = MethodChannel('mordakte/steuerung'), _geraet = MethodChannel('mordakte/geraet');

  static void starten() {
    if (kIsWeb || (defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS)) return;
    _kanal.setMethodCallHandler((aufruf) async {
      if (aufruf.method == 'pad') Steuergeraet.instanz.empfange((aufruf.arguments as List).cast<int>());
    });
    // Am Fernseher gibt es nichts anderes: Hinweise und Rahmen stehen von Anfang an da.
    if (Fernseher.ist) {
      Eingabe.fernbedienung.value = true;
      Eingabe.pad.value = true;
    }
    if (defaultTargetPlatform == TargetPlatform.android) Eingabe.pad.addListener(_tastaturDesSystems);
  }

  /// Mit dem Controller schreibt die Schreibmaschine des Spiels (`lib/app/schreibmaschine.dart`). Die Tastatur von Android
  /// bliebe sonst davor stehen und nähme das Kreuz an sich.
  static void _tastaturDesSystems() => unawaited(
    _geraet.invokeMethod<void>('tastatur', !Eingabe.pad.value).catchError((Object e) => debugPrint('STEUERUNG tastatur fehler $e')),
  );
}
