import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../bilderreihe_spiel.dart';
import 'bilderreihe.dart';
import 'geraet.dart' show maleHolz;
import 'stift.dart';

/// Geräusche, die man sieht: im Dunkeln als Linien aus Licht, auf dem Schirm als Tonspur, auf der Papiertischdecke mit Filzstift.
abstract final class Reihentoene {
  /// Was das Geräusch macht, als Strichzeichnung in einem Feld von 26 mal 17. `O` ist ein Oval: Mitte, Breite, Höhe.
  static const _striche = {
    'knall': 'M 0 -8.5 L 1.8 -3.6 L 6.6 -6.4 L 4.6 -1.6 L 10.5 -0.4 L 5 1.8 L 7.6 6.6 L 2 4.2 L 0 8.5 L -1.9 4.2 L -7.4 6.8 L -5 1.8 L -10.5 0.2 L -4.6 -1.8 L -6.8 -6.6 L -1.8 -3.6 Z M 10 -6 L 12 -7.4 M -10.4 -6 L -12.4 -7.4 M 11 4.6 L 12.8 5.6 M -11 5 L -12.8 6',
    'stecker': 'M -11 2 L 11 2 L 11 8 L -11 8 Z O -6.6 5 3.6 3.6 O 0 5 3.6 3.6 O 6.6 5 3.6 3.6 M 1.6 -8.5 L -2.2 -3.2 L 0.6 -3.2 L -1.2 1.2 L 3.4 -4.6 L 0.6 -4.6 L 3.2 -8.5 M 5.4 -2 L 8 -3.4 M 5 -6 L 7.4 -7.8 M -4.6 -2 L -7.2 -3.4 M -3.8 -6 L -6 -7.8 M 11 5 Q 13 5 12.8 8',
    'tuer': 'M -9 8.5 L -9 -2.4 C -9 -10 3 -10 3 -2.4 L 3 8.5 M -9 -2.4 L -1.4 -5 L -1.4 8.9 L -9 8.5 M -9 -0.6 L -3.4 -1.6 M -9 5 L -3.4 5.2 O -3 2 1.6 2 M 5.6 -4.6 Q 7 -6.6 8.2 -4.6 Q 9.4 -2.6 10.6 -4.6 Q 11.6 -6.4 12.6 -5 M 5.6 0 Q 6.8 -1.6 7.8 0 Q 8.8 1.6 9.8 0 Q 10.8 -1.4 11.6 0 M 5.6 4.6 Q 6.4 3.4 7.2 4.6 Q 8 5.8 8.8 4.6',
    'klimpern': 'O -1 1 14 4 M -8 1 L -8 7 C -8 9.2 6 9.2 6 7 L 6 1 M -8 4 C -8 6 6 6 6 4 O 3 -5 5 5 O 3 -5 3 3 M 8 -2 L 10.4 -3.4 M 7.4 -7 L 9.4 -8.6 M -2 -4 L -4.2 -5.6 M -3.4 -1.6 L -6 -2.4 M 9 1 L 11.6 1',
    'ruf': 'O -6.4 0 9 13 M -10 -2.6 Q -6.4 -1 -2.8 -2.6 M -9.4 3.8 Q -6.4 0.6 -3.4 3.8 M -6.4 2.3 L -6.4 4.6 M 1 -3.4 Q 3 0 1 3.4 M 4.6 -5.6 Q 7.8 0 4.6 5.6 M 8.2 -7.8 Q 12.8 0 8.2 7.8',
    'halt': 'M -9.6 1.6 L -9.6 -4.4 Q -8.7 -6 -7.8 -4.4 L -7.8 -1 L -7.4 -6.8 Q -6.4 -8.4 -5.4 -6.8 L -5.2 -1.2 L -4.8 -7.4 Q -3.8 -9 -2.8 -7.4 L -2.6 -1 L -2 -5.8 Q -1.1 -7.2 -0.3 -5.8 L -0.4 2.4 Q 1.8 -0.4 3 0.6 Q 3.4 1.6 1.4 4 Q -0.8 8.4 -4.6 8.4 Q -9.6 8.4 -9.6 1.6 M 5.4 -4 Q 7.4 -0.4 5.4 3.4 M 8.2 -5.8 Q 11 -0.4 8.2 5.2 M 11 -7.6 Q 14.4 -0.4 11 7',
    'dosen': 'M -10.4 -0.6 L -4.4 -4.4 L -1.4 0.6 L -7.4 4.4 Z O -8.9 1.9 2.6 5.8 M -8.8 -1.6 L -5.8 3.4 M 3 2 L 9.4 0.4 L 10.6 5.8 L 4.2 7.4 Z O 10 3.1 2.4 5.6 M 5 1.5 L 6.2 6.9 M -12.6 8.5 L 12.6 8.5 M 0.6 -6 L 1.6 -8.5 M 3.2 -4.2 L 5.8 -5.8 M 3.8 -1.6 L 6.6 -2 M -12.4 3 L -10.8 4 M -12.8 6 L -9 6',
    'ketten': 'O -10 -5 5 3 O -6.2 -2.2 3 5 O -2.4 0.6 5 3 O 1.6 1 3 5 O 5.4 -1 5 3 O 9.4 -4 3 5 M -11 4 Q -10 2.6 -9 4 Q -8 5.4 -7 4 Q -6 2.6 -5 4 M 3 7 Q 4 5.6 5 7 Q 6 8.4 7 7 Q 8 5.6 9 7 M -12.6 -8 L -11 -7 M 12 -7.6 L 10.8 -6.8',
    'fuesse': 'O -9 -4 4 6 O -9.4 1 3 3 O -4 0.4 4 6 O -4.4 5.4 3 3 O 3 -4.4 3.4 5 O 2.8 -0.2 2.6 2.6 O 7.6 0 3.4 5 O 7.4 4.2 2.6 2.6 M -12.6 5 L -12.6 7.6 M -1.4 -7 L -1.4 -4.6 M 11 -5 L 11 -2.4 M 11 6 L 11 8.2',
    'leuchter': 'M -7.6 8.5 L 1.4 5 M -3.2 6.6 L -5 -4.8 M -10 0.6 C -9.6 5.4 0.8 1.6 -0.8 -3 M -11.8 1 L -8.4 0 L -9.2 -4.4 L -11.4 -3.8 Z M -6.8 -4.4 L -3.2 -5.4 L -4 -8.6 L -6.4 -8 Z M -2.8 -2.4 L 0.8 -3.4 L 0 -7.4 L -2.2 -6.8 Z M 4 8.4 L 12.6 8.4 M 5 4 L 8.4 2.6 M 4.6 0 L 8 -2.6 M 4 -4 L 6.4 -7.2 M 9 6 L 12.4 5.6',
    'schluessel': 'O -6.4 -3.4 8 8 M -4 0 L 0.4 7.6 M -1.6 4.2 L -3.6 5.4 M -0.4 6.2 L -2.4 7.4 M -2.6 -1.6 L 6 3.6 M 3 1.8 L 2 3.8 M 5 3 L 4 5 M -2.4 -3.6 L 7.6 -3.2 M 4.4 -3.4 L 4.4 -1.2 M 6.8 -3.2 L 6.8 -1 M 9.4 -7 L 12 -8.4 M 10.4 -1.6 L 12.8 -1 M 8.6 5 L 10.8 7',
    'schlurf': 'M -11 2 C -11 -1.4 -7 -1.2 -6 0.6 C -4.4 1.6 -1.6 1.4 -1.4 3 Q -1.4 4.2 -3 4.2 L -10 4.2 Q -11 4 -11 2 M -2 7 C -2 3.8 1.6 4 2.6 5.6 C 4.2 6.4 7 6.2 7.2 7.6 Q 7.2 8.6 5.6 8.6 L -1 8.6 Q -2 8.4 -2 7 M -12.8 6 Q -11 5 -9.4 6 Q -7.6 7 -6 6 M 3 -2.6 L 9.8 -7.2 L 11 -5.4 L 4.2 -0.8 L 1.6 -0.4 Z M 9 -6.6 L 10.2 -4.8 M -4 -6 Q -2.4 -7.6 -0.8 -6 Q 0.6 -4.8 2 -6',
    'kratzen': 'M 1.4 3.4 L 2.6 0 L 8 -7.6 L 10 -6.2 L 4.6 1.4 Z M 2.6 0 L 4.6 1.4 M -11.4 3 Q -10.4 0 -9.4 3 Q -8.6 5.6 -7.6 3 Q -6.6 0.4 -5.6 3 Q -4.8 5.4 -3.8 3 Q -2.8 0.6 -1.8 3 Q -1 4.8 0.6 3.8 M -11.4 8.4 L 5.8 8.4 L 5.8 4 M 8 2 L 10.6 1.4 M 8 4.6 L 10.6 5.4',
    'blatt': 'M -9 -7.6 L 3 -7.6 L 3 8.4 L -9 8.4 Z M -7 -4.6 L -0.4 -4.6 M -7 -1.8 L 0.6 -1.8 M -7 1 L -2 1 O -0.4 4.6 1.4 1.4 O -0.4 4.6 0.5 0.5 M 1 3.2 L 5.4 -5.4 L 7.6 -4.4 L 2.6 4 Z M 5.6 5 L 8.6 5.6 M 5.4 2.4 L 8.6 1 M 4.6 7.4 L 6.8 9 M 9.6 -7 L 9.6 -3 M 9.6 -1.6 L 9.6 -1.2',
    'nagel': 'M -9 -3.4 L 3 -4.6 L 4.2 7 L -7.8 8.2 Z M -6 -5.4 L 6.4 -4.2 L 5.4 7.6 M -5.6 0 L 1 -0.6 M -5.2 2.8 L 0 2.3 M -4.9 5.4 L 1.6 4.8 O -0.4 -7.4 3.6 1.4 M -0.4 -6.8 L -0.4 -2 M 9 1 L 9 -5 L 12 -6 L 12 0 O 8 1 2 1.4 O 11 0 2 1.4',
    'kichern': 'M -7.4 -3 Q -5 -6.6 -2.6 -3 M 2.6 -3 Q 5 -6.6 7.4 -3 M -6.6 1.4 Q 0 3 6.6 1.4 Q 5 8 0 8 Q -5 8 -6.6 1.4 M -3.4 6.6 Q 0 4.2 3.4 6.6 M -10.6 -1 L -12.4 -2 M -10.8 1.6 L -12.8 1.8 M 10.6 -1 L 12.4 -2 M 10.8 1.6 L 12.8 1.8 M -9 0.6 L -8 -0.4 M 9 0.6 L 8 -0.4',
    'ritsch': 'M -8 0.6 L -8 -8 L 4 -8 L 4 -0.6 L 2 1 L 0 -0.8 L -2 1.4 L -4 -0.2 L -6 1.6 Z M -6 -5.6 L 1.6 -5.6 M -6 -3 L 0 -3 M -5.4 4.4 L -3.6 2.6 L -1.4 4.4 L 0.8 2.2 L 2.8 4 L 5 2.4 L 6.4 7 L -4.2 8.8 Z M 7.6 -6 L 11 -7.6 M 8 -3 L 12 -3.4 M 8 0 L 11.4 0.8',
    'glocke': 'M -6.4 4.6 Q -4.8 2.4 -4.8 -2 C -4.8 -8 4.8 -8 4.8 -2 Q 4.8 2.4 6.4 4.6 Z O 0 6.4 2.6 2.6 M -1 -6.6 L -1 -8.4 L 1 -8.4 L 1 -6.6 M -8.4 -5 Q -10.4 -1.6 -8.6 1.6 M 8.4 -5 Q 10.4 -1.6 8.6 1.6 M -11 -6.6 Q -13.6 -1.6 -11.4 3 M 11 -6.6 Q 13.6 -1.6 11.4 3',
    'hund': 'M -8 -1 Q -9.6 -7.6 -6.4 -7.4 Q -4.4 -7 -3.6 -4.8 Q 0 -6 2 -3.6 L 6.4 -2.4 Q 7.4 -0.6 5.6 0.2 L 1.4 0.6 L 5 3 Q 4 5 1 4.6 Q -1 5 -2 8 L -9 8 Q -10.6 2 -8 -1 O -0.8 -2.6 0.8 0.8 O 6.2 -1.8 1 0.8 M 8.6 2 L 11.8 0.8 M 8.4 4.4 L 12 4.8 M 7.6 6.6 L 10.4 8.4',
    'kuckuck': 'M -8 0 L 0 -8.4 L 8 0 L 6 0 L 6 8.4 L -6 8.4 L -6 0 Z O 0 3 6.6 6.6 M 0 3 L 0 0.6 M 0 3 L 1.6 4 O 0 -3.6 3 3 M 1.4 -3.6 L 4.2 -3.2 M 10 -5 Q 11.6 -3.4 10 -1.8 M -10 -5 Q -11.6 -3.4 -10 -1.8',
    'kauz': 'M -5.6 8 Q -8 0 -5.6 -5 L -6 -8.4 L -2.6 -6.6 Q 0 -7.4 2.6 -6.6 L 6 -8.4 L 5.6 -5 Q 8 0 5.6 8 Z O -2.4 -2.4 4 4 O 2.4 -2.4 4 4 O -2.4 -2.4 1 1 O 2.4 -2.4 1 1 M -0.7 0 L 0 1.6 L 0.7 0 M -3 4 Q -2 5.4 -1 4 M 1 4 Q 2 5.4 3 4 M -12 8.5 L 12 8.5',
    'niesen': 'M -9.6 8.4 Q -11.6 -1 -7.6 -6 Q -3 -9.6 0.6 -5.6 L 1.4 -2.4 L 3.6 0.2 L 1.6 1 L 2 3.2 L -0.8 3 L -1.4 6 Q -3 7 -4.4 8.4 M -4.4 -3.4 Q -2.8 -2.4 -1.4 -3.4 M 5.6 2 L 12.4 0 M 5.6 3.6 L 12.8 4 M 5 5.2 L 11.6 8 O 7.6 0 0.8 0.8 O 9.6 2.2 0.8 0.8 O 8.6 6 0.8 0.8',
    'streichholz': 'M -9.6 8 L 2 -0.6 M -8.8 9 L 2.8 0.4 M 2 -0.6 Q 0.2 -3.8 3 -8.5 Q 4 -5.4 6.6 -4.2 Q 8.4 -0.4 5 1.2 Q 3.4 1.6 2.8 0.4 M 3.4 -1.4 Q 3 -3 4.2 -4.4 Q 5.6 -2.4 4.8 -0.8 M 9 -6 L 11 -7.6 M 10 -2.4 L 12.6 -2.8 M 9 1.2 L 11.4 2.4 M -1.4 -5 L -3.4 -6.6',
    'ski': 'M -11 7.4 L 6.2 -5.6 Q 8.4 -7.2 10 -5.8 M -10 8.6 L 7.2 -4.4 M 11 7.4 L -6.2 -5.6 Q -8.4 -7.2 -10 -5.8 M 10 8.6 L -7.2 -4.4 M -2.6 -7.4 L -1.8 -5.4 M 2.6 -7.4 L 1.8 -5.4 M 0 -8.6 L 0 -6 M -12.6 2 L -11 1 M 12.6 2 L 11 1',
    'tablett': 'M -11.4 5 L 11.4 5 Q 10.8 7.6 8.8 7.6 L -8.8 7.6 Q -10.8 7.6 -11.4 5 M -7.4 5 Q -9.6 -1.6 -4 -2 Q 1.6 -1.6 -0.6 5 M -5.6 -2 Q -4 -4.6 -2.4 -2 M -8.4 1.4 Q -11 0.8 -11.8 -2 M 0.2 0 Q 3 0.6 2 3.2 Q 1.4 4.2 0 3.8 M 4.4 1.2 L 9.4 1.2 Q 9 5 6.9 5 Q 4.8 5 4.4 1.2 M 9.2 2 Q 11.2 2.4 8.7 4 M 4.4 -1 Q 5.4 -2.4 6.4 -1 Q 7.4 0.4 8.4 -1 M 5.4 -4 Q 6.4 -5.4 7.4 -4 Q 8.4 -2.6 9.4 -4',
    'maschine': 'M -8 1.4 L 8 1.4 L 10 8.4 L -10 8.4 Z M -9.6 -1.8 L 9.6 -1.8 L 9.6 1 L -9.6 1 Z M -5 -1.8 L -5 -8.6 L 5 -8.6 L 5 -1.8 M -3 -6.4 L 3 -6.4 M -3 -4.2 L 0.6 -4.2 O -5.4 3.8 1.3 1.3 O -1.8 3.8 1.3 1.3 O 1.8 3.8 1.3 1.3 O 5.4 3.8 1.3 1.3 O -3.6 6.3 1.3 1.3 O 0 6.3 1.3 1.3 O 3.6 6.3 1.3 1.3 M 11.2 -3.4 L 12.8 -4.4 M -11.2 -3.4 L -12.8 -4.4 M 11.6 -0.4 L 13 -0.4 M -11.6 -0.4 L -13 -0.4',
    'klopft': 'M 3 -8.6 L 3 8.6 M -11.6 1.8 L -6.4 1.2 Q -6.6 -3.6 -3.6 -4.2 L 0.2 -3.8 Q 1.6 -3 0.8 -1.7 Q 1.8 -0.8 0.8 0.5 Q 1.6 1.6 0.4 2.5 Q 0.6 4 -1 4 L -5.4 4.4 L -11.2 5.4 M 0.4 -1.6 L -2.4 -1.6 M 0.4 0.5 L -2.4 0.5 M 0 2.5 L -2.2 2.5 M 4.8 -5.4 L 6.8 -7.2 M 5.4 -2.4 L 8 -2.8 M 7 8.4 L 12.4 8.4 M 9.7 8.4 L 9.7 4.4 M 7.6 4.4 L 11.8 4.4 M 8.8 4.4 L 8.8 0.6 L 10.6 0.6 L 10.6 4.4 M 12.2 2.6 L 13.2 2 M 7 2.4 L 6 1.8',
    'ruck': 'M -11.4 -4.4 L 6.2 -6 L 7 3.4 L -10.6 5 Z M -8.8 -2.2 L -5.8 -2.5 L -5.6 0 L -8.6 0.3 Z M -3.6 -2.7 L -0.6 -3 L -0.4 -0.4 L -3.4 -0.2 Z M 1.6 -3.2 L 4.6 -3.4 L 4.8 -0.9 L 1.8 -0.7 Z O -7.2 6.8 3 3 O 3.4 5.9 3 3 M 9 -6.6 L 12.6 -8.6 M 9.4 -3.4 L 12.4 -4 M 9.6 0 L 13 0.2 M 9.4 3.2 L 12.8 5',
    'laterne': 'M -4 -3 L 4 -3 L 5 5.6 L -5 5.6 Z M -3 -3 Q 0 -6.4 3 -3 M -5.8 5.6 L 5.8 5.6 L 5.8 7.8 L -5.8 7.8 Z M -2.6 -4.4 Q 0 -11.4 2.6 -4.4 M 0 4 Q -2.6 2 0 -1.6 Q 2.6 2 0 4 M -8 -3.6 Q -10.2 0.4 -8.4 4.4 M 8 -3.6 Q 10.2 0.4 8.4 4.4 M -10.6 -5.2 Q -13.4 0.4 -11 6 M 10.6 -5.2 Q 13.4 0.4 11 6',
    'spieluhr': 'M -9 8.4 L 9 8.4 L 8 1.4 L -8 1.4 Z O 0 -3.4 7.4 7.4 M 0 -3.4 L 0 -6 M 0 -3.4 L 1.8 -2.4 M 9 5 L 11.4 5 L 11.4 2.4 L 13 2.4 M -4 5 L -4 5.2 M 0 5 L 0 5.2 M 4 5 L 4 5.2 M -10.6 -2 L -10.6 -7 L -8 -7.8 L -8 -3 O -11.4 -1.8 2 1.6 O -8.8 -2.8 2 1.6 M 8 -3 L 8 -8 Q 10.4 -7.4 10.4 -5 O 7.2 -2.8 2 1.6',
    'muenzen': 'O -5 4.6 9 4 M -9.5 4.6 L -9.5 6.6 Q -5 9.6 -0.5 6.6 L -0.5 4.6 M -9.5 4.6 L -9.5 2.6 M -0.5 4.6 L -0.5 2.6 O -5 2.4 9 4 O 5 -3.6 6 6.6 O 5 -3.6 3.4 4 M 9.4 -6.6 L 11.6 -8 M 9.8 -3 L 12.4 -2.6 M 1 -7 L -0.8 -8.4 M 4 5.6 L 9 7.4 M 7.6 4 L 11 4.8',
    'ruder': 'M -11 -7.6 L 3.6 1.6 M -10.2 -8.8 L 4.4 0.4 M 3.2 2.4 L 5 -0.4 L 11 3.4 Q 11 6 8.6 6.4 Z M -12 6.6 Q -10 4.8 -8 6.6 Q -6 8.4 -4 6.6 Q -2 4.8 0 6.6 Q 2 8.4 4 6.6 M 8 9 Q 10 7.4 12 9 M 11.4 0 L 12.8 -2 M 8.4 -1.4 L 9 -3.6',
    'tau': 'M -12 -1.4 Q -7 -2.6 -2.6 -1 M -12 1.4 Q -7 0.4 -3 1.8 M -10 -1.6 L -8.6 1 M -7.4 -1.8 L -6 0.8 M -5 -1.6 L -3.8 1.2 M -2.6 -1 L -0.4 -2.6 M -2.8 0.4 L -0.2 0.2 M -3 1.8 L -0.6 3.2 M 12 -1.4 Q 8 -3 4 -1.4 M 12 1.6 Q 8 0.2 4 1.4 M 10 -2 L 8.8 0.6 M 7.4 -2.2 L 6.2 0.4 M 4 -1.4 L 2 -3.4 M 4 0 L 1.6 0.2 M 4 1.4 L 2.2 3.4 M 0.6 -5 L 0.6 -8 M -2.4 -5.4 L -4 -7.8 M 3.6 -5.4 L 5.2 -7.8 M 0.8 5.4 L 0.8 8',
    'anstoss': 'M -12 -4 L 3 -4.8 Q 1.6 3.4 -3.6 4.2 L -12 4.4 M -11 -1.2 L 1.6 -1.8 M 7 -8.6 L 7 8.6 M 10 -8.6 L 10 8.6 M 7 -5 L 10 -6.6 M 7 -1.4 L 10 -3 M 7 2.2 L 10 0.6 M 7 5.8 L 10 4.2 M 4.4 -6.4 L 3.4 -8.4 M 5 1 L 3.8 2.2 M 5.2 -2 L 4 -1.8 M -12 7.4 Q -9 5.8 -6 7.4 Q -3 9 0 7.4 Q 2 6.4 4 7.4',
    'ente': 'M -10.6 0.6 Q -8 2 -5.4 1.4 Q -3 -0.4 -1.4 -1.4 Q -3 -7.8 1.6 -8 Q 5.4 -7.8 5 -4.4 L 9.4 -4.6 Q 9.6 -2.8 5 -2.4 Q 4.4 -1 4.6 0.8 Q 4.6 5.4 -1.4 5.8 Q -8.6 5.8 -10.6 0.6 O 2.2 -5.4 0.9 0.9 M -5 2.8 Q -2.4 4.6 0.6 2.4 M 8 -7.8 L 10.4 -9 M 10.6 -6.6 L 13 -6.8 M 10.4 -1.4 L 12.6 -0.4 M -12.6 8 Q -10 6.6 -7.4 8 Q -4.8 9.4 -2.2 8 Q 0.4 6.6 3 8 Q 5.6 9.4 8.2 8',
  };

  static Iterable<String> get motive => _striche.keys;

  static final _pfade = <String, Path>{};

  static Path _pfad(String motiv) => _pfade[motiv] ??= () {
    final w = _striche[motiv]!.split(' '), p = Path();
    var i = 0;
    double z() => double.parse(w[i++]);
    while (i < w.length) {
      switch (w[i++]) {
        case 'M':
          p.moveTo(z(), z());
        case 'L':
          p.lineTo(z(), z());
        case 'Q':
          p.quadraticBezierTo(z(), z(), z(), z());
        case 'C':
          p.cubicTo(z(), z(), z(), z(), z(), z());
        case 'O':
          p.addOval(Rect.fromCenter(center: Offset(z(), z()), width: z(), height: z()));
        default:
          p.close();
      }
    }
    return p;
  }();

  /// Farben der Spuren auf dem Schirm.
  static const _spuren = [Color(0xFF5FD0C5), Color(0xFFF2B84B), Color(0xFFF08A6C), Color(0xFFA99BF0), Color(0xFFA8D65C), Color(0xFF6FB7F2), Color(0xFFF29AC0), Color(0xFFE6E07A)];

  static Color _farbe(Reihenart art, int i) => switch (art) {
    Reihenart.dunkel => const Color(0xFFFFDD9A),
    Reihenart.spur => _spuren[(i * 3 + 1) % _spuren.length],
    Reihenart.notiz => const Color(0xFF45454E),
    Reihenart.nebel => const Color(0xFF6A3A1E),
    _ => const Color(0xFF274C9A),
  };

  static void _linie(Canvas c, Path p, Color f, double b, [double weich = 0]) => c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = b
      ..color = f
      ..maskFilter = weich > 0 ? MaskFilter.blur(BlurStyle.normal, weich) : null,
  );

  /// Eine Karte. Was darauf ist, sieht man erst, wenn man es gehört hat ([offen]).
  static void karte(Canvas c, Reihenart art, Reihenbild b, int i, {required bool offen}) {
    final s = Stift(c, 90 + i), g = art.ganz, f = _farbe(art, i), r = Rect.fromCenter(center: Offset.zero, width: g.width - 1, height: g.height - 1);
    switch (art) {
      case Reihenart.dunkel:
        final p = Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)));
        c.drawPath(p, Paint()..shader = ui.Gradient.radial(const Offset(0, -3), 24, offen ? const [Color(0xFF3A3650), Color(0xFF1C2136)] : const [Color(0xFF272C44), Color(0xFF181C2E)]));
        _linie(c, p, offen ? const Color(0x88FFDD9A) : const Color(0x558A9AC8), 0.4);
      case Reihenart.spur:
        final p = Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.8)));
        s.koerper(p, const Color(0xFF28313A), h: 0.8, glanz: 0.1);
        c
          ..save()
          ..clipPath(p)
          ..drawRect(Rect.fromLTRB(r.left, r.top, r.right, r.top + 2.2), Paint()..color = f)
          ..restore();
        for (final x in const [-1.0, 1.0]) {
          s.koerper(eckPfad(Offset(x * (r.width / 2 - 1.2), 4), 0.9, 6, 0.4), ton(f, -0.1), h: 0.2);
        }
      case Reihenart.notiz:
        // Eine Seite aus dem Dienstbuch, mitten in der Nacht herausgerissen.
        final p = s.blatt(r.width, r.height, wellig: 0.2);
        s.papier(p, const Color(0xFFF3EDDA), h: 0.8, fasern: 40);
        c
          ..save()
          ..clipPath(p);
        for (var y = r.top + 5.4; y < r.bottom; y += 3.4) {
          s.strich(Offset(r.left, y), Offset(r.right, y), const Color(0x445A86A8), 0.14);
        }
        s.strich(Offset(r.left + 3.6, r.top), Offset(r.left + 3.6, r.bottom), const Color(0x55C05A4A), 0.16);
        c.restore();
        for (var x = r.left + 2; x < r.right - 1; x += 2.4) {
          s.kreis(Offset(x, r.top + 1.5), 0.62, const Color(0xFF8C8474));
        }
      case Reihenart.nebel:
        pralinenpapier(s, r, i);
      default:
        // Eine Papierserviette, einmal gefaltet gewesen.
        s.papier(s.blatt(r.width, r.height, wellig: 0.24), const Color(0xFFFFFDF4), h: 0.7, fasern: 40);
        s
          ..strich(Offset(0, r.top + 1), Offset(0, r.bottom - 1), const Color(0x18604020), 0.3)
          ..strich(Offset(r.left + 1, 0), Offset(r.right - 1, 0), const Color(0x18604020), 0.3);
        for (var x = r.left + 1.4; x < r.right - 1; x += 1.5) {
          s
            ..kreis(Offset(x, r.top + 1), 0.2, const Color(0x226A8A9A))
            ..kreis(Offset(x, r.bottom - 1), 0.2, const Color(0x226A8A9A));
        }
    }
    c
      ..save()
      ..translate(0, art == Reihenart.spur ? -3.2 : -4);
    if (offen) {
      final p = _pfad(b.motiv);
      switch (art) {
        case Reihenart.dunkel:
          _linie(c, p, f.withValues(alpha: 0.5), 1.8, 1.1);
          _linie(c, p, f, 0.62);
          _linie(c, p, const Color(0xCCFFFFFF), 0.2);
        case Reihenart.spur:
          _linie(c, p, const Color(0xFFF2F4F0), 0.62);
        case Reihenart.notiz:
          // Bleistift, im Halbschlaf und bei hundert Sachen: jeder Strich zweimal, keiner genau.
          _linie(c, p, f.withValues(alpha: 0.8), 0.58);
          _linie(c, p.transform((Matrix4.identity()..rotateZ(0.025)..scaleByDouble(1.02, 0.98, 1, 1)).storage), f.withValues(alpha: 0.42), 0.4);
        default:
          _linie(c, p, f, 0.8);
          _linie(c, p.shift(const Offset(0.1, 0.1)), const Color(0x33101840), 0.8);
      }
    } else {
      // Noch nicht gehört: ein Ohr.
      _linie(
        c,
        Path()
          ..moveTo(-3.6, -1.4)
          ..cubicTo(-4, -8.4, 5, -8.4, 4.2, -1.8)
          ..cubicTo(3.8, 1, 1.4, 1.4, 1, 4)
          ..cubicTo(0.6, 6.8, -2.8, 6.6, -2.8, 3.8)
          ..moveTo(-1.4, -1.8)
          ..cubicTo(-1.4, -5, 2.4, -5, 2, -2)
          ..cubicTo(1.6, -0.2, -0.6, -0.4, 0, 1.6),
        switch (art) { Reihenart.dunkel => const Color(0x889AAAD8), Reihenart.spur => const Color(0x88DDE6EA), Reihenart.notiz => const Color(0x7745454E), Reihenart.nebel => const Color(0x776A3A1E), _ => const Color(0x66274C9A) },
        0.7,
      );
    }
    c.restore();
    welle(c, art, b, i, -1);
  }

  /// Der Umriss des Geräuschs unten auf der Karte. [bis] sagt, wie weit es schon geklungen hat; unter null steht es still.
  static void welle(Canvas c, Reihenart art, Reihenbild b, int i, double bis) {
    final w = b.welle, breit = art.ganz.width - 7, y = art.ganz.height / 2 - 5.4, f = _farbe(art, i);
    for (var n = 0; n < w.length; n++) {
      final u = (n + 0.5) / w.length, h = 0.35 + 3 * w[n], dran = bis >= 0 && u <= bis;
      if (bis >= 0 && !dran) continue;
      final farbe = bis < 0
          ? switch (art) { Reihenart.dunkel => const Color(0xFF6F82BC), Reihenart.spur => f.withValues(alpha: 0.75), Reihenart.notiz => const Color(0xFF7A8AA0), Reihenart.nebel => const Color(0xFFB08A4A), _ => const Color(0xFFB9584A) }
          : switch (art) { Reihenart.dunkel || Reihenart.spur => const Color(0xFFFFFFFF), _ => const Color(0xFFE8452C) };
      c.drawLine(Offset(-breit / 2 + breit * u, y - h), Offset(-breit / 2 + breit * u, y + h), Paint()
        ..strokeWidth = breit / w.length * 0.62
        ..strokeCap = StrokeCap.round
        ..color = farbe);
    }
  }

  // ------------------------------------------------------------------ Wo man zuhört

  static void raum(Canvas c, Stift s, Rect r, Reihenplan p) {
    switch (p.art) {
      case Reihenart.dunkel:
        _keller(c, s, r);
      case Reihenart.spur:
        _schirm(c, s, r, p);
      case Reihenart.notiz:
        _abteil(c, s, r);
      case Reihenart.nebel:
        _weiss(c, s, r);
      default:
        _tischdecke(c, s, r, p);
    }
    // Der Faden, an dem die zwei Minuten hängen: von Platz zu Platz.
    final f = switch (p.art) { Reihenart.dunkel => const Color(0x55FFDD9A), Reihenart.spur => const Color(0x447FD0C8), Reihenart.notiz => const Color(0x6645454E), Reihenart.nebel => const Color(0x556A3A1E), _ => const Color(0xAA274C9A) };
    final weg = Path()..moveTo(p.zahlBei(0).dx, p.zahlBei(0).dy);
    for (var i = 1; i < p.zahl; i++) {
      final a = p.zahlBei(i - 1), e = p.zahlBei(i);
      if (i % p.spalten == 0) {
        final m = Offset((a.dx + e.dx) / 2, a.dy + 3.4 * p.mass);
        weg
          ..quadraticBezierTo(a.dx + 3, m.dy, m.dx, m.dy)
          ..quadraticBezierTo(e.dx - 7 * p.mass, m.dy, e.dx - p.art.ganz.width * p.mass * 0.42, m.dy + 7 * p.mass)
          ..quadraticBezierTo(e.dx - p.art.ganz.width * p.mass * 0.46, e.dy - 2, e.dx, e.dy);
      } else {
        weg.lineTo(e.dx, e.dy);
      }
    }
    _linie(c, weg, f, p.art == Reihenart.tischtuch ? 0.6 : 0.4);
  }

  /// Die zwei Minuten: fast nichts, nur ein Bogen, eine Treppe und der Spalt unter einer Tür.
  static void _keller(Canvas c, Stift s, Rect r) {
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(r.width * 0.5, r.height * 0.4), r.longestSide * 0.7, const [Color(0xFF1A2036), Color(0xFF0B0E1A), Color(0xFF06070D)], const [0, 0.6, 1]));
    for (var y = r.top, i = 0; y < r.bottom; y += 9, i++) {
      for (var x = r.left - (i.isEven ? 0 : 9); x < r.right; x += 18) {
        _linie(c, eckPfad(Offset(x + 9, y + 4.5), 17.4, 8.4, 1.2), const Color(0x12A8B8E8), 0.3);
      }
    }
    final m = Offset(r.width * 0.5, r.height), h = r.height * 0.92, b = math.min(r.width * 0.46, 60.0);
    _linie(c, Path()..moveTo(m.dx - b, m.dy)..lineTo(m.dx - b, m.dy - h * 0.6)..cubicTo(m.dx - b, m.dy - h, m.dx + b, m.dy - h, m.dx + b, m.dy - h * 0.6)..lineTo(m.dx + b, m.dy), const Color(0x22B8C8F0), 1.6);
    for (var i = 0; i < 40; i++) {
      s.kreis(Offset(s.z.naechste() * r.width, s.z.naechste() * r.height), 0.12, const Color(0x44FFE8C0));
    }
    s.hauch(Offset(r.width * 0.5, r.height * 0.9), 26, const Color(0x22FFC878));
  }

  /// Ein glatt gestrichenes Pralinenpapier: gezackter Rand, eine goldene Kante und innen Platz für einen Satz.
  static void pralinenpapier(Stift s, Rect r, int i, {double rand = 2.4}) {
    const farben = [Color(0xFFB9466A), Color(0xFF6B5AA8), Color(0xFF3F8A78), Color(0xFFC98A2E), Color(0xFF4F7FB0), Color(0xFFB05A3A)];
    final f = farben[i % farben.length], p = Path(), nx = (r.width / 1.5).round(), ny = (r.height / 1.5).round();
    p.moveTo(r.left, r.top);
    void zacken(Offset a, Offset b, Offset hin, int n) {
      for (var j = 0; j < n; j++) {
        final m = Offset.lerp(a, b, (j + 0.5) / n)! + hin * rand * 0.29, e = Offset.lerp(a, b, (j + 1) / n)!;
        p
          ..lineTo(m.dx, m.dy)
          ..lineTo(e.dx, e.dy);
      }
    }

    zacken(r.topLeft, r.topRight, const Offset(0, 1), nx);
    zacken(r.topRight, r.bottomRight, const Offset(-1, 0), ny);
    zacken(r.bottomRight, r.bottomLeft, const Offset(0, -1), nx);
    zacken(r.bottomLeft, r.topLeft, const Offset(1, 0), ny);
    p.close();
    s
      ..papier(p, f, h: 0.7, fasern: 0)
      ..linie(Path()..addRect(r.deflate(rand * 0.62)), const Color(0xFFE9C46A), rand * 0.14)
      ..papier(Path()..addRect(r.deflate(rand)), const Color(0xFFFBF4E2), h: 0.1, fasern: 30);
    // Die Falten, in denen die Praline saß.
    final m = r.center;
    for (var j = 0; j < 14; j++) {
      final w = j / 14 * 2 * math.pi + 0.2, d = Offset(math.cos(w), math.sin(w)), a = m + d * (r.shortestSide * 0.3), e = m + d * (r.shortestSide * (j.isEven ? 0.44 : 0.4));
      s
        ..strich(a, e, const Color(0x18604020), 0.3)
        ..strich(a + const Offset(0.3, 0.2), e + const Offset(0.3, 0.2), const Color(0x55FFFFFF), 0.24);
    }
  }

  /// Der Probiersaal im Nebel: Man ahnt ein Feuer und zwei Palmen, sonst nichts.
  static void _weiss(Canvas c, Stift s, Rect r) {
    final kamin = Offset(r.width * 0.24, r.height * 0.62);
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFFDADDE0), Color(0xFFEFEDE8), Color(0xFFD3CDC6)], const [0, 0.55, 1]))
      ..drawCircle(kamin, r.longestSide * 0.42, Paint()..shader = ui.Gradient.radial(kamin, r.longestSide * 0.42, const [Color(0x99FFC078), Color(0x44FFD8A8), Color(0x00FFE8C8)], const [0, 0.4, 1]));
    for (final (x, y, g) in const [(0.07, 0.94, 1.0), (0.92, 0.98, 1.3)]) {
      final o = Offset(r.width * x, r.height * y), k = r.shortestSide * 0.42 * g;
      for (var i = 0; i < 9; i++) {
        final w = -math.pi / 2 + (i - 4) * 0.36, e = o + Offset(math.cos(w), math.sin(w)) * k * (1 - (i - 4).abs() * 0.06);
        _linie(c, Path()..moveTo(o.dx, o.dy)..quadraticBezierTo((o.dx + e.dx) / 2, o.dy - k * 0.9, e.dx, e.dy + k * 0.16), const Color(0x3A6E7C70), k * 0.07, k * 0.03);
      }
    }
    for (var i = 0; i < 26; i++) {
      s.hauch(Offset(s.z.zwischen(-0.05, 1.05) * r.width, s.z.zwischen(0, 1) * r.height), s.z.zwischen(9, 26), i % 3 == 0 ? const Color(0x33C9CCD0) : const Color(0x55FFFFFF));
    }
  }

  /// Ein Tisch im Speisewagen, morgens um eins: Leinen, eine kleine Lampe und draußen nur Schnee.
  static void _abteil(Canvas c, Stift s, Rect r) {
    c.drawRect(r, Paint()..color = const Color(0xFFD9D0BC));
    // Das Gewebe, und die Falten vom Mangeln.
    for (var x = 0.0; x < r.width; x += 0.9) {
      s.strich(Offset(x, 0), Offset(x, r.height), const Color(0x0C5A4420), 0.3);
    }
    for (var y = 0.0; y < r.height; y += 0.9) {
      s.strich(Offset(0, y), Offset(r.width, y), const Color(0x0CFFFFFF), 0.3);
    }
    for (var x = r.width * 0.25; x < r.width; x += r.width * 0.25) {
      s
        ..strich(Offset(x, 0), Offset(x, r.height), const Color(0x225A4420), 0.4)
        ..strich(Offset(x + 0.4, 0), Offset(x + 0.4, r.height), const Color(0x33FFFFFF), 0.3);
    }
    // Eine grüne Borte läuft um den Rand.
    final b = r.deflate(2.4);
    s
      ..linie(Path()..addRect(b), const Color(0xFF3F6A54), 0.8)
      ..linie(Path()..addRect(b.deflate(1.5)), const Color(0xAA3F6A54), 0.24);
    // Untertasse mit Löffel, halb vom Tisch.
    final o = Offset(r.width * (r.height > r.width ? 0.9 : 0.95), r.height * 0.94);
    s
      ..koerper(kreisPfad(o, 9), const Color(0xFFF4F0E6), h: 0.8)
      ..linie(kreisPfad(o, 8), const Color(0xFFB08A3C), 0.3)
      ..koerper(kreisPfad(o, 5), const Color(0xFFF4F0E6), h: 0.5)
      ..kreis(o, 4.2, const Color(0xFF8A4E24))
      ..kreis(o - const Offset(1.2, 1.2), 1.2, const Color(0x55FFD8A0))
      ..metall(gedreht(eckPfad(const Offset(0, 4), 0.8, 7, 0.3), 1.1, o + const Offset(-4, 3)), const Color(0xFFC8CCD0));
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(r.width * 0.3, r.height * 0.25), r.longestSide * 0.85, const [Color(0x22FFD890), Color(0x33201408), Color(0xB3141020)], const [0, 0.5, 1]));
  }

  /// Der Schirm von Rojdas Rekorder, mit Raster, Kabel und einem halben Kopfhörer.
  static void _schirm(Canvas c, Stift s, Rect r, Reihenplan p) {
    maleHolz(s, Path()..addRect(r), const Color(0xFF4E3626), h: 0.1);
    final b = Rect.fromLTRB(p.raum.left - 1.6, p.raum.top - 2.4, p.raum.right + 1.6, p.raum.bottom + 2);
    // Das Kabel und der Hörer, den man selbst behält.
    s.strang(Path()..moveTo(r.right + 2, b.bottom + 2)..cubicTo(r.right - 16, b.bottom + 12, r.width * 0.4, b.bottom + 3, r.width * 0.2, r.bottom + 2), const Color(0xFF17181C), 0.9);
    s
      ..koerper(eckPfad(b.center, b.width + 3, b.height + 3, 2.4), const Color(0xFF1B1D22), h: 1.6, glanz: 0.25)
      ..koerper(eckPfad(b.center, b.width, b.height, 1.2), const Color(0xFF12181E), h: 0, glanz: 0);
    c
      ..save()
      ..clipPath(eckPfad(b.center, b.width, b.height, 1.2));
    for (var x = b.left; x < b.right; x += 6) {
      s.strich(Offset(x, b.top), Offset(x, b.bottom), const Color(0x147FD0C8), 0.18);
    }
    for (var y = b.top; y < b.bottom; y += 6) {
      s.strich(Offset(b.left, y), Offset(b.right, y), const Color(0x147FD0C8), 0.18);
    }
    c
      ..drawPath(vieleck([b.topLeft, b.topLeft + Offset(b.width * 0.34, 0), b.topLeft + Offset(b.width * 0.1, b.height), b.bottomLeft]), Paint()..color = const Color(0x08FFFFFF))
      ..restore();
  }

  /// Die Papiertischdecke, umgedreht. Links ist das Licht aus, rechts ist es an.
  static void _tischdecke(Canvas c, Stift s, Rect r, Reihenplan p) {
    c.drawRect(r, Paint()..color = const Color(0xFFF1ECDD));
    s.koernung(Path()..addRect(r), 700, const Color(0x33FFFFFF), const Color(0x14806040), r: 0.16);
    for (var x = 13.0; x < r.width; x += 26) {
      s.strich(Offset(x, 0), Offset(x, r.height), const Color(0x16604020), 0.4);
    }
    for (var y = 17.0; y < r.height; y += 34) {
      s.strich(Offset(0, y), Offset(r.width, y), const Color(0x16604020), 0.4);
    }
    // Wo Teegläser standen.
    for (final (x, y, w) in const [(0.12, 0.9, 5.0), (0.86, 0.16, 4.4), (0.74, 0.94, 5.0)]) {
      c.drawArc(Rect.fromCircle(center: Offset(r.width * x, r.height * y), radius: w), x * 9, 5.2, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = const Color(0x33905020));
    }
    void birne(Offset o, bool an) {
      // Halb unter einer Karte sähe sie nach einem Versehen aus.
      final breit = p.art.ganz.width * p.mass / 2 + 1, hoch = p.art.ganz.height * p.mass / 2 + 1;
      if ([for (var i = 0; i < p.zahl; i++) p.platz(i) - o].any((d) => d.dx.abs() < breit && d.dy.abs() < hoch)) return;
      const f = Color(0xFF274C9A);
      if (an) s.hauch(o, 7, const Color(0x99FFD860));
      _linie(c, Path()..moveTo(o.dx - 1.1, o.dy + 2.6)..cubicTo(o.dx - 1.2, o.dy + 1.2, o.dx - 2.6, o.dy + 0.6, o.dx - 2.6, o.dy - 1.2)..cubicTo(o.dx - 2.6, o.dy - 4.6, o.dx + 2.6, o.dy - 4.6, o.dx + 2.6, o.dy - 1.2)..cubicTo(o.dx + 2.6, o.dy + 0.6, o.dx + 1.2, o.dy + 1.2, o.dx + 1.1, o.dy + 2.6)..close()..moveTo(o.dx - 1, o.dy + 3.6)..lineTo(o.dx + 1, o.dy + 3.6), f, 0.5);
      if (an) {
        for (var i = -2; i <= 2; i++) {
          final w = i * 0.62 - math.pi / 2, d = Offset(math.cos(w), math.sin(w));
          _linie(c, Path()..moveTo(o.dx + d.dx * 4.2, o.dy - 1 + d.dy * 4.2)..lineTo(o.dx + d.dx * 5.8, o.dy - 1 + d.dy * 5.8), f, 0.5);
        }
      } else {
        _linie(c, Path()..moveTo(o.dx - 3.6, o.dy + 3.4)..lineTo(o.dx + 3.6, o.dy - 5), const Color(0xFFC03A2C), 0.6);
      }
    }

    // Neben den Karten, wo Platz ist: hochkant links und rechts der letzten, sonst vor der ersten und hinter der letzten.
    final a = p.platz(0), e = p.platz(p.zahl - 1), w = p.art.ganz.width * p.mass / 2 + 6;
    birne(r.height > r.width ? Offset(math.max(6, e.dx - w - 8), e.dy) : Offset(math.max(5, a.dx - w), a.dy), false);
    birne(r.height > r.width ? Offset(math.min(r.width - 6, e.dx + w + 8), e.dy) : Offset(math.min(r.width - 5, e.dx + w), e.dy), true);
  }
}
