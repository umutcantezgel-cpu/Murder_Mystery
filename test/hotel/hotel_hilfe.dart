import 'dart:convert';
import 'dart:io';

import 'package:mordakte/hotel/vorrat.dart';

/// Alle Zimmer, von der Platte gelesen.
Hotelvorrat hotelvorrat([String sprache = 'de']) => Hotelvorrat(jsonDecode(File('content/hotel/zimmer.json').readAsStringSync()) as Map<String, dynamic>, sprache);
