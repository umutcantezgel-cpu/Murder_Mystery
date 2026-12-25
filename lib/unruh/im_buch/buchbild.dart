import 'package:flutter/material.dart';

import '../am_schrank/teile.dart' show Tat;
import '../handbuch.dart';
import '../vorrat.dart';
import '../werk.dart';
import 'bilder.dart';
import 'regeln.dart';

/// Die Seite des Handbuchs zu [w], ohne Überschrift.
Widget buchbild(Werk w, {Key? key, required Handbuch buch, required Unruhvorrat vorrat, required List<String> papagei, Fach? fach, Tat? letzte, void Function(List<int> was)? onTu}) => switch (w) {
  Werk.schnuere => Schnurseite(key: key, buch: buch, vorrat: vorrat, papagei: papagei),
  Werk.zeichen => Zeichenseite(key: key, buch: buch, vorrat: vorrat, papagei: papagei),
  Werk.papagei => Papageienseite(key: key, buch: buch, vorrat: vorrat, papagei: papagei),
  Werk.glocke => Glockenseite(key: key, buch: buch, vorrat: vorrat, papagei: papagei),
  Werk.maus => Mauseseite(key: key, buch: buch, vorrat: vorrat, papagei: papagei),
  Werk.ahnen => Ahnenseite(key: key, buch: buch, vorrat: vorrat, papagei: papagei),
  Werk.kommode => Kommodenseite(key: key, buch: buch, vorrat: vorrat, papagei: papagei),
  Werk.rohrpost => Brettseite(key: key, buch: buch, vorrat: vorrat, papagei: papagei, fach: fach, letzte: letzte, onTu: onTu),
  Werk.mosaik => Musterseite(key: key, buch: buch, vorrat: vorrat, papagei: papagei),
  Werk.hebel => Hebelseite(key: key, buch: buch, vorrat: vorrat, papagei: papagei, fach: fach, letzte: letzte, onTu: onTu),
  Werk.spieluhr => Liederseite(key: key, buch: buch, vorrat: vorrat, papagei: papagei),
  Werk.wetterhaus => Wetterseite(key: key, buch: buch, vorrat: vorrat, papagei: papagei),
};
