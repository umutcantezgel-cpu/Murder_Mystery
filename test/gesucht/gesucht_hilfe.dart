import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/geraet/schwerkraft.dart';
import 'package:mordakte/gesucht/vorrat.dart';

/// Alle Begriffe und die Gesichter, von der Platte gelesen.
Gesuchtvorrat gesuchtvorrat([String sprache = 'de']) => Gesuchtvorrat(jsonDecode(File('content/gesucht/vorrat.json').readAsStringSync()) as Map<String, dynamic>, sprache);
Alibivorrat gesichter([String sprache = 'de']) => Alibivorrat(jsonDecode(File('content/alibi/vorrat.json').readAsStringSync()) as Map<String, dynamic>, sprache);

/// Ein Handy an der Stirn, quer gehalten, die rechte Kante oben.
class Handy {
  Handy() {
    Schwerkraft.statt = _strom.stream;
  }
  final _strom = StreamController<Oben>.broadcast(sync: true);

  static const aufrecht = (x: 1.0, y: 0.0, z: 0.0), boden = (x: 0.4, y: 0.0, z: -0.9), decke = (x: 0.4, y: 0.0, z: 0.9), hand = (x: 0.0, y: 0.7, z: 0.7);

  /// Hält es so lange so, dass der Sensor es glaubt.
  void halte(Oben oben, [int messungen = 15]) {
    for (var i = 0; i < messungen; i++) {
      _strom.add(oben);
    }
  }

  void weg() {
    Schwerkraft.statt = null;
    unawaited(_strom.close());
  }
}
