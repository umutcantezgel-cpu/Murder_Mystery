import 'dart:math' as math;

/// Wie weit jemand am Kinoklavier ist. Liegt als eine Angabe im Spielstand (`MetaStore.kino`).
class Kinostand {
  Kinostand(this._j, [this._sichern]);

  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  static Map<String, int> _zahlen(Object? v, int hoechstens) => {
        if (v is Map)
          for (final e in v.entries)
            if (e.value case final num n) '${e.key}': n.toInt().clamp(0, hoechstens),
      };

  /// Sterne je Abend (`3`) und je Kurzfilm des Tages (`tag.2026-12-24`). Ein gespielter Abend ohne Stern steht mit 0 da.
  late final Map<String, int> _sterne = _zahlen(_j['sterne'], 3);

  int? sterne(int nr) => _sterne['$nr'];
  int? tag(String kennung) => _sterne['tag.$kennung'];
  Map<String, int> get tage => {for (final e in _sterne.entries) if (e.key.startsWith('tag.')) e.key.substring(4): e.value};
  int get alleSterne => _sterne.values.fold(0, (a, b) => a + b);

  /// Bis zu welchem Abend alles erzählt ist.
  int get fertig => switch (_j['fertig']) { final num n => n.toInt(), _ => 0 };

  /// Wo ein angefangener Abend stehen blieb: Nummer und Abschnitt.
  (int, int)? get mitten => switch (_j['mitten']) { [final num a, final num b] => (a.toInt(), b.toInt()), _ => null };

  /// Vilmas Film: bis zu welchem Drehtag alles erzählt ist, und wo ein angefangener stehen blieb.
  int get drehFertig => switch (_j['dreh']) { final num n => n.toInt(), _ => 0 };
  (int, int)? get drehMitten => switch (_j['drehMitten']) { [final num a, final num b] => (a.toInt(), b.toInt()), _ => null };

  Map<String, Object?> get _klappen => switch (_j['klappen']) { final Map<Object?, Object?> m => m.cast(), _ => const {} };

  /// Alle Blätter, mit denen die Szene schon gedreht wurde. Das letzte ist im Film.
  List<String> klappen(int tag, int szene) => switch (_klappen['$tag.$szene']) { final List<Object?> l => [for (final x in l) if (x is String) x], _ => const [] };
  int klappenAm(int tag) => [for (final e in _klappen.entries) if (e.key.startsWith('$tag.') && e.value is List) (e.value! as List).length].fold(0, (a, b) => a + b);

  void merkeKlappe(int tag, int szene, String blatt) => _setze({'klappen': {..._klappen, '$tag.$szene': [...klappen(tag, szene).where((b) => b != blatt), blatt]}});

  void merkeDrehstelle(int nr, int abschnitt) {
    if (nr > drehFertig) _setze({'drehMitten': [nr, abschnitt]});
  }

  void merkeDrehtag(int nr) => _setze({'dreh': math.max(drehFertig, nr), 'drehMitten': null});

  int get stufe => switch (_j['stufe']) { final num n => n.toInt().clamp(1, 3), _ => 2 };
  bool get geduldig => _j['geduldig'] == true;
  bool get selbst => _j['selbst'] == true;

  /// Eine Person kurbelt, eine spielt.
  bool get zuZweit => _j['zuZweit'] == true;

  /// Wie viele Filme überhaupt begleitet wurden.
  int get filme => switch (_j['filme']) { final num n => n.toInt(), _ => 0 };

  int get restefilme => switch (_j['reste']) { final num n => n.toInt(), _ => 0 };

  /// Selbst geklebte Filme als Codes (`Eigenfilm.code`), der jüngste zuerst.
  List<String> get eigene => switch (_j['eigene']) { final List<Object?> l => [for (final x in l) if (x is String) x], _ => const [] };
  static const eigeneHoechstens = 12;

  /// Legt [code] nach vorn. [statt] ist die Fassung davor, sie verschwindet.
  void merkeEigenen(String code, {String? statt}) => _setze({'eigene': [code, ...eigene.where((c) => c != code && c != statt)].take(eigeneHoechstens).toList()});

  void vergissEigenen(String code) => _setze({'eigene': [...eigene.where((c) => c != code)]});

  void _setze(Map<String, Object?> neu) => _sichern?.call({..._j, ...neu});

  void setze({int? stufe, bool? geduldig, bool? selbst, bool? zuZweit}) => _setze({'stufe': ?stufe, 'geduldig': ?geduldig, 'selbst': ?selbst, 'zuZweit': ?zuZweit});

  void merkeFilm(String kennung, int sterne) => _setze({'sterne': {..._sterne, kennung: math.max(_sterne[kennung] ?? 0, sterne)}, 'filme': filme + 1});

  /// Ein Restefilm: der des Tages mit Sternen, sonst zählt nur, dass er lief.
  void merkeReste(String? tag, int sterne) => _setze({if (tag != null) 'sterne': {..._sterne, tag: math.max(_sterne[tag] ?? 0, sterne)}, 'filme': filme + 1, 'reste': restefilme + 1});

  void merkeStelle(int nr, int abschnitt) {
    if (nr > fertig) _setze({'mitten': [nr, abschnitt]});
  }

  void merkeAbend(int nr) => _setze({'fertig': math.max(fertig, nr), 'mitten': null});
}
