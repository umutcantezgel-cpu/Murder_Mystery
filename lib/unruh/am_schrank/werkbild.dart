import 'package:flutter/material.dart';

import '../vorrat.dart';
import '../werk.dart';
import '../werke/ahnen.dart';
import '../werke/glocke.dart';
import '../werke/hebel.dart';
import '../werke/kommode.dart';
import '../werke/maus.dart';
import '../werke/mosaik.dart';
import '../werke/papagei.dart';
import '../werke/rohrpost.dart';
import '../werke/schnuere.dart';
import '../werke/spieluhr.dart';
import '../werke/wetterhaus.dart';
import '../werke/zeichen.dart';
import 'glocke.dart';
import 'maus.dart';
import 'schloss.dart';
import 'schnuere.dart';
import 'spielzeug.dart';
import 'tasten.dart';
import 'teile.dart';

IconData werkzeichen(Werk w) => switch (w) {
  Werk.schnuere => Icons.cable_rounded,
  Werk.zeichen => Icons.interests_rounded,
  Werk.papagei => Icons.record_voice_over_rounded,
  Werk.glocke => Icons.notifications_active_rounded,
  Werk.maus => Icons.pest_control_rodent_rounded,
  Werk.ahnen => Icons.portrait_rounded,
  Werk.kommode => Icons.dns_rounded,
  Werk.rohrpost => Icons.key_rounded,
  Werk.mosaik => Icons.grid_view_rounded,
  Werk.hebel => Icons.power_rounded,
  Werk.spieluhr => Icons.music_note_rounded,
  Werk.wetterhaus => Icons.nights_stay_rounded,
};

/// Das Werk zu diesem Fach, wie man es am Schrank vor sich hat.
Widget werkbild(Fach fach, {Key? key, required Unruhvorrat vorrat, required List<String> papagei, required ValueNotifier<int> rest, required Tat? letzte, required void Function(List<int> was) onTu}) => switch (fach) {
  final Schnurfach f => Schnurbild(key: key, fach: f, vorrat: vorrat, papagei: papagei, rest: rest, letzte: letzte, onTu: onTu),
  final Zeichenfach f => Zeichenbild(key: key, fach: f, vorrat: vorrat, papagei: papagei, rest: rest, letzte: letzte, onTu: onTu),
  final Papageienfach f => Kaefigbild(key: key, fach: f, vorrat: vorrat, papagei: papagei, rest: rest, letzte: letzte, onTu: onTu),
  final Glockenfach f => Glockenbild(key: key, fach: f, vorrat: vorrat, papagei: papagei, rest: rest, letzte: letzte, onTu: onTu),
  final Mausefach f => Mausebild(key: key, fach: f, vorrat: vorrat, papagei: papagei, rest: rest, letzte: letzte, onTu: onTu),
  final Ahnenfach f => Ahnenbild(key: key, fach: f, vorrat: vorrat, papagei: papagei, rest: rest, letzte: letzte, onTu: onTu),
  final Kommodenfach f => Kommodenbild(key: key, fach: f, vorrat: vorrat, papagei: papagei, rest: rest, letzte: letzte, onTu: onTu),
  final Rohrpostfach f => Schlossbild(key: key, fach: f, vorrat: vorrat, papagei: papagei, rest: rest, letzte: letzte, onTu: onTu),
  final Mosaikfach f => Mosaikbild(key: key, fach: f, vorrat: vorrat, papagei: papagei, rest: rest, letzte: letzte, onTu: onTu),
  final Hebelfach f => Hebelbild(key: key, fach: f, vorrat: vorrat, papagei: papagei, rest: rest, letzte: letzte, onTu: onTu),
  final Spieluhrfach f => Spieluhrbild(key: key, fach: f, vorrat: vorrat, papagei: papagei, rest: rest, letzte: letzte, onTu: onTu),
  final Wetterfach f => Wetterbild(key: key, fach: f, vorrat: vorrat, papagei: papagei, rest: rest, letzte: letzte, onTu: onTu),
  _ => throw StateError('Ohne Bild: ${fach.werk}'),
};
