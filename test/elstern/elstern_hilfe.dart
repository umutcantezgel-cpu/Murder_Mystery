import 'dart:convert';
import 'dart:io';

import 'package:mordakte/elstern/vorrat.dart';

Map<String, Object?> _lies(String name) => jsonDecode(File('content/elstern/$name.json').readAsStringSync()) as Map<String, Object?>;

/// Karte und Texte, von der Platte gelesen.
Elsternvorrat elsternvorrat([String sprache = 'de']) => Elsternvorrat(_lies('vorrat'), sprache, _lies('karte'));
