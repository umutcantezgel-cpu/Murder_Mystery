import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Zeichen eines Eintrags im Menü am App-Symbol. Die Bilder dazu liegen auf Android in `res/drawable/sprung_*.xml`,
/// auf dem iPhone kommen sie vom System (`AppDelegate.swift`).
enum SprungBild { weiter, abend, geschichte, tag, mitspielen }

/// Ein Eintrag im Menü, das ein langer Druck auf das App-Symbol öffnet. [ziel] ist eine Route des Spiels.
@immutable
class Sprung {
  const Sprung(this.bild, this.titel, this.ziel, {this.dazu});

  final SprungBild bild;
  final String titel;
  final String? dazu;
  final String ziel;

  Map<String, String> get _angaben => {
    'id': bild.name,
    'titel': titel,
    'dazu': ?dazu,
    'adresse': '${AppAdresse.anfang}$ziel',
  };

  @override
  bool operator ==(Object other) =>
      other is Sprung && other.bild == bild && other.titel == titel && other.dazu == dazu && other.ziel == ziel;

  @override
  int get hashCode => Object.hash(bild, titel, dazu, ziel);
}

/// Schreibt das Menü am App-Symbol. Android und iPhone behalten es, bis die App es ändert.
class Schnellstart {
  Schnellstart._();

  static final instanz = Schnellstart._();
  static const kanal = MethodChannel('mordakte/geraet');

  List<Sprung>? _zuletzt;

  @visibleForTesting
  void vergessen() => _zuletzt = null;

  /// Nur Android und iPhone haben dieses Menü.
  static bool get gibtEs => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Höchstens vier, die wichtigsten zuerst: Mehr zeigen beide Systeme nicht sicher an.
  void setzen(List<Sprung> spruenge) {
    if (!gibtEs) return;
    final liste = spruenge.take(4).toList();
    if (listEquals(liste, _zuletzt)) return;
    _zuletzt = liste;
    unawaited(
      kanal
          .invokeMethod<void>('spruenge', [for (final s in liste) s._angaben])
          .catchError((Object e) => debugPrint('GERAET spruenge fehler $e')),
    );
  }
}

/// Adressen, die von außen in die App führen: `mordakte://app/beitreten?raum=ABC-DEF` aus dem Browser oder vom
/// App-Symbol, später auch die Adresse der Web-Fassung selbst (`https://…/#/beitreten?raum=…`).
abstract final class AppAdresse {
  static const anfang = 'mordakte://app';

  /// Nur diese Seiten darf eine Adresse von außen öffnen. Alles andere (Entwicklerseiten, unbekannte Pfade) führt an
  /// den Start.
  static const _offen = {'/weiter', '/heute', '/kasse', '/beitreten', '/abend/neu', '/sammlung', '/profile', '/gemeinsam', '/buehne', '/geschichte', '/tagesfall', '/puppenhaus', '/ohrenzeuge', '/auf-sendung', '/stummfilm', '/kabinett', '/zeitung', '/peilwagen', '/passagiere', '/elstern', '/vogelfrei', '/rueckwaerts', '/butler', '/handschuh', '/maulwurf', '/bunterabend', '/generalprobe', '/geruecht', '/alibi', '/augenzeuge', '/unruh', '/unruh/handbuch', '/hotel', '/gesucht', '/stammrunde'};

  /// Wohin eine Adresse von außen führt, oder `null`, wenn sie von innen kommt.
  static String? ziel(Uri adresse) {
    final Uri innen;
    if (adresse.scheme == 'mordakte') {
      innen = adresse;
    } else if (!kIsWeb && (adresse.scheme == 'https' || adresse.scheme == 'http')) {
      innen = Uri.tryParse(adresse.fragment) ?? Uri(path: '/');
    } else {
      return null;
    }
    if (!_offen.contains(innen.path)) return '/';
    return Uri(path: innen.path, queryParameters: innen.hasQuery ? innen.queryParameters : null).toString();
  }
}
