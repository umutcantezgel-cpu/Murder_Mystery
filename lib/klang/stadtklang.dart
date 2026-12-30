import 'package:flutter/foundation.dart';

import 'geschichte.dart' show Kapitelszene;
import 'regie.dart' show Klangbild;

/// Was jemand auf der Straße gerade tut, soweit man es hören kann.
typedef Hoerbar = ({String id, double x, double y, bool geht, String? tut, String? moment});

/// Die Altstadt ohne Fall: Musik und Straße je nach Tageszeit und Wetter, und
/// Leute, die man hört, bevor man sie sieht. Wer Ilja sucht, geht der Geige
/// nach; Gustl pfeift ein Lied, dessen Schluss er vergessen hat, und erst beim
/// Lichterfest hört man, wie es geht.
abstract final class Stadtklang {
  /// Handys haben das Stück für den Regen nicht dabei (`musikNurGross`).
  static bool get _handy => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Kennung für `KapitelMusik.kapitel`: [zeit] `tag`, `daemmerung` oder `abend`,
  /// [wetter] `clear`, `rain`, `fog` oder `snow`. [fest] heißt: Es wird gerade
  /// gefeiert. [danach] heißt: Es wurde schon gefeiert, die Leute kennen das Lied.
  static String lage({required String zeit, required String wetter, bool fest = false, bool danach = false}) => '$zeit/$wetter/${fest ? 'fest' : danach ? 'danach' : '-'}';

  /// Wie die Straße klingt.
  static String strasse(String? lage) => switch (lage?.split('/') ?? const []) {
        [_, _, 'fest'] => 'atmo_lichterfest',
        [_, 'rain', ...] => 'atmo_altstadt_regen',
        [_, 'snow', ...] => 'atmo_altstadt_schnee',
        ['abend' || 'daemmerung', ...] => 'atmo_altstadt_abend',
        _ => 'atmo_altstadt',
      };

  /// Musik zum Herumlaufen. Beim Reden läuft dasselbe Stück leiser weiter, denn
  /// die meisten Gespräche dauern keine Minute.
  static Klangbild bild(String? lage, Kapitelszene s) {
    final (musik, wechsel) = switch (lage?.split('/') ?? const []) {
      [_, _, 'fest'] => ('lichterfest', const <String>[]),
      [_, 'rain', ...] when !_handy => ('altstadt_regen', const ['altstadt']),
      [_, 'snow', ...] || ['abend' || 'daemmerung', ...] => ('altstadt_abend', [if (lage!.endsWith('danach')) 'lichterfest', 'detektei_abend']),
      [_, _, 'danach'] => ('altstadt', ['lichterfest', if (!_handy) 'altstadt_regen']),
      _ => ('altstadt', [if (!_handy) 'altstadt_regen', 'detektei']),
    };
    final reden = s == Kapitelszene.gespraech;
    return Klangbild(musik: musik, pegel: reden ? 0.5 : 0.75, atmosphaere: strasse(lage), ortGilt: true, pausen: wechsel.isNotEmpty, wechsel: wechsel);
  }

  /// Wer einem folgt, geht im selben Takt. [druck] heißt: Er hat sich umgedreht.
  static Klangbild folgen(String? lage, double druck) => Klangbild(musik: 'beschattung', zweispurig: true, pegel: 0.65, spannung: druck, atmosphaere: strasse(lage), ortGilt: true);

  /// Boule im Park. [druck] von 0 bis 1 sagt, wie knapp es steht: Dann ist der Stadtpark ein Western.
  static Klangbild boule(String? lage, double druck) => Klangbild(musik: 'spiel_boule', zweispurig: true, pegel: 0.55, spannung: druck, atmosphaere: strasse(lage), ortGilt: true);

  // Der Kanal ist lang. Man hört das Stück, neben dem man geht.
  static const _kanal = (links: 9.0, rechts: 33.0, y: 34.0);

  /// Alles, was an einem Fleck klingt, für [Klangquellen.lebendes]: Orte der
  /// Karte und die [leute], die gerade etwas Hörbares tun. [x] ist die Stelle
  /// der eigenen Figur.
  static Iterable<(String, double, double)> laute(Iterable<Hoerbar> leute, {required double x, required String lage}) sync* {
    final [zeit, wetter, stand] = lage.split('/');
    final hell = zeit != 'abend';
    // Bei Frost steht der Brunnen, und nachts sind die Enten im Schilf.
    if (wetter != 'snow') yield ('quelle_marktbrunnen', 21.5, 17.5);
    if (hell && wetter != 'snow') yield ('quelle_teich', 44.5, 19.5);
    yield ('quelle_haltestelle', 34.5, 18.5);
    yield ('quelle_kanal', x.clamp(_kanal.links, _kanal.rechts), _kanal.y);
    if (zeit == 'tag' && stand != 'fest') {
      yield ('quelle_marktstand', 14.5, 15.5);
      yield ('quelle_marktstand', 29.5, 20.5);
    }
    for (final l in leute) {
      if (_vonJemandem(l, zeit) case final name?) yield (name, l.x, l.y);
    }
  }

  static String? _vonJemandem(Hoerbar l, String zeit) => switch (l) {
        (moment: 'geige', geht: false, x: _, y: _, id: _, tut: _) => 'quelle_geige',
        (moment: 'kasper', geht: false, x: _, y: _, id: _, tut: _) => 'quelle_kasper',
        (id: 'gustl', x: _, y: _, geht: _, tut: _, moment: _) when zeit == 'tag' => 'quelle_fegen',
        (tut: 'tanz', x: _, y: _, id: 'albert' || 'rosa', geht: _, moment: _) => 'quelle_walzerschritte',
        (id: 'timo' || 'mila', geht: false, x: _, y: _, tut: _, moment: _) when zeit == 'tag' => 'quelle_kinder',
        _ => null,
      };
}
