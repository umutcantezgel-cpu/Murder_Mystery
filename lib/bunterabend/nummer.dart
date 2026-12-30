import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alibi/spiel.dart' show Rundenart;
import '../l10n/lookup.dart';

/// Was auf dem Programmzettel stehen kann.
enum Nummernart {
  verhoer('alibi', Icons.record_voice_over_rounded),
  geschichten('alibi', Icons.call_split_rounded),
  skizze('alibi', Icons.draw_rounded),
  zug('augenzeuge', Icons.train_rounded),
  wette('kabinett', Icons.timer_rounded),
  unruh('unruh', Icons.key_rounded),
  geruecht('geruecht', Icons.campaign_rounded),
  vonuns('bunterabend', Icons.how_to_vote_rounded),
  glas('bunterabend', Icons.bubble_chart_rounded),
  zwoelf('bunterabend', Icons.schedule_rounded),
  tat('bunterabend', Icons.flashlight_on_rounded),
  butler('butler', Icons.room_service_rounded),
  gesucht('gesucht', Icons.contact_support_rounded),
  hotel('hotel', Icons.hotel_rounded),
  teilen('bunterabend', Icons.cake_rounded),
  fehlt('bunterabend', Icons.search_rounded),
  monokel('bunterabend', Icons.panorama_fish_eye_rounded),
  applaus('bunterabend', Icons.back_hand_rounded);

  const Nummernart(this.akte, this.zeichen);

  /// Farben und Kulisse, siehe `AkteStil`.
  final String akte;
  final IconData zeichen;

  /// Ein ganzes Spiel. Alles andere ist eine kurze Zwischennummer.
  bool get gross => index <= geruecht.index || this == gesucht || this == hotel;

  /// Geht auch, wenn ein einziges Gerät reihum wandert.
  bool get reihum => this != wette && this != unruh;

  /// Nur mit mindestens drei Leuten lohnt sich das Schwindeln.
  Rundenart? get alibi => switch (this) { verhoer => Rundenart.verhoer, geschichten => Rundenart.geschichten, skizze => Rundenart.skizze, _ => null };

  String titel(L l) => switch (this) {
    verhoer => l.alibi_verhoer,
    geschichten => l.alibi_geschichten,
    skizze => l.alibi_skizze,
    zug => l.zeuge_titel,
    wette => l.wette_titel,
    unruh => l.unruh_titel,
    geruecht => l.geruecht_titel,
    vonuns => l.bunt_vonuns,
    glas => l.bunt_glas,
    zwoelf => l.bunt_zwoelf,
    tat => l.bunt_tat,
    butler => l.but_titel,
    gesucht => l.gesucht_titel,
    hotel => l.hotel_titel,
    teilen => l.bunt_teilen,
    fehlt => l.bunt_fehlt,
    monokel => l.bunt_monokel,
    applaus => l.bunt_applaus,
  };
}

/// Der Ablauf eines Abends: k ist eine kurze Nummer, g eine große. Es fängt klein an und hört groß auf.
enum Abendlaenge {
  kurz('kgkgg'),
  normal('kgkgkgkg'),
  lang('kggkggkgkgkg'),

  /// Ein Abend der Staffel: Nach jeder Nummer außer der letzten geht jemand hinter den Vorhang.
  staffel('kgkgkg');

  const Abendlaenge(this.muster);
  final String muster;

  /// Was man frei wählen kann.
  static const frei = [kurz, normal, lang];

  /// Grob geschätzt: Je mehr mitspielen, desto länger dauern die großen Nummern.
  int minuten(int leute, {bool einGeraet = false}) => muster.split('').fold(0, (n, m) => n + (m == 'g' ? 3 + leute : (einGeraet ? 1 + (leute + 1) ~/ 2 : 2)));

  /// Stellt das Programm für so viele Leute zusammen. Nichts kommt zweimal, bevor nicht alles einmal dran war.
  /// Mit nur einem Gerät fallen die Nummern weg, bei denen alle zugleich etwas tun müssen.
  List<Nummernart> programm(int leute, math.Random w, {bool einGeraet = false}) {
    final grosse = _Beutel([for (final n in Nummernart.values) if (n.gross && (n.alibi == null || leute >= 3) && (!einGeraet || n.reihum)) n], w);
    // Zum Aufwärmen fragt niemand nach Können.
    final kleine = _Beutel([for (final n in Nummernart.values) if (!n.gross) n], w, zuerst: Nummernart.vonuns);
    return [for (final m in muster.split('')) (m == 'g' ? grosse : kleine).zieh()];
  }
}

class _Beutel {
  _Beutel(this._alle, this._w, {Nummernart? zuerst}) {
    if (zuerst != null) _rest.addAll([..._alle.where((n) => n != zuerst).toList()..shuffle(_w), zuerst]);
  }
  final List<Nummernart> _alle;
  final math.Random _w;
  final List<Nummernart> _rest = [];
  Nummernart? _letzte;

  Nummernart zieh() {
    if (_rest.isEmpty) {
      _rest.addAll([..._alle]..shuffle(_w));
      if (_rest.length > 1 && _rest.last == _letzte) _rest.insert(0, _rest.removeLast());
    }
    return _letzte = _rest.removeLast();
  }
}
