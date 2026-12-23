/// Übersetzungen der Inhalte (`content/sprachen/`). Reines Dart, ohne Dateizugriff.
///
/// Der Inhalt einer Akte bleibt deutsch und ist die einzige Quelle für Kennungen, Zahlen und Regeln.
/// Eine Tafel ordnet jedem deutschen Text seine Übersetzung zu; beim Laden werden nur die Textfelder
/// ersetzt. Fehlt eine Zeile, etwa weil sich der deutsche Text geändert hat, bleibt dort Deutsch stehen.
library;

/// Eigene Schauplätze der Ermittlungen: aufgebaut wie eine Akte.
const _orte = 'content/ermittlung/orte/';

/// Felder, die Text für Menschen tragen (`content/sprachen/felder.json`).
class Sprachfelder {
  static const format = 'sprachfelder/1';

  final Set<String> felder;

  /// Je Ordner die Felder, die dort Kennungen sind.
  final Map<String, Set<String>> ausnahmen;

  /// Je Sprache die vorhandenen Tafeln: die übersetzten Akten und [Sprachtafel.gemeinsam].
  final Map<String, Set<String>> tafeln;

  const Sprachfelder(this.felder, this.ausnahmen, this.tafeln);

  factory Sprachfelder.ausJson(Map<String, Object?> j) {
    if (j['format'] != format) throw FormatException('Sprachfelder: Format ${j['format']} statt $format');
    return Sprachfelder(
      {...(j['felder'] as List).cast<String>()},
      _mengen(j['ausnahmen']),
      _mengen(j['tafeln']),
    );
  }

  static Map<String, Set<String>> _mengen(Object? j) =>
      {for (final e in (j as Map).entries) e.key as String: {...(e.value as List).cast<String>()}};

  /// Die Textfelder der Datei [pfad]; `null`: Jedes Feld kann Text tragen. So ist es im Kammerspiel,
  /// dessen Beschriftungen ihren Schlüssel als Feldnamen haben, in den Kapiteln der Ermittlungen und
  /// in der großen Geschichte, deren Zustellungen dieselben Rätsel tragen.
  Set<String>? fuer(String pfad) {
    if (pfad.startsWith('content/kammerspiel/') || pfad.startsWith('content/geschichte/') || pfad.startsWith('content/ermittlung/') && !pfad.startsWith(_orte)) return null;
    final gesperrt = {for (final e in ausnahmen.entries) if (pfad.startsWith(e.key)) ...e.value};
    return gesperrt.isEmpty ? felder : felder.difference(gesperrt);
  }
}

/// Die Übersetzungen einer Akte in eine Sprache (`content/sprachen/<sprache>/<akte>.json`).
class Sprachtafel {
  static const format = 'sprachtafel/1';

  /// Name der Tafel mit den Texten aller Akten.
  static const gemeinsam = 'gemeinsam';

  /// Name der Tafel mit den kurzen Fällen aus `content/tagesfall/`.
  static const tagesfall = 'tagesfall';

  /// Name der Tafel mit der großen Geschichte (`content/geschichte/`) und ihren eigenen Orten.
  static const geschichte = 'geschichte';

  /// Neben dem übersetzten `name` eines Möbels steht hier sein deutscher Name:
  /// Aus ihm liest die Szene, wie das Möbel aussieht.
  static const urname = 'name@de';

  final Map<String, String> texte;
  const Sprachtafel(this.texte);

  factory Sprachtafel.ausJson(Map<String, Object?> j) {
    if (j['format'] != format) throw FormatException('Sprachtafel: Format ${j['format']} statt $format');
    return Sprachtafel((j['texte'] as Map).cast<String, String>());
  }

  /// Diese Tafel, ergänzt um die Zeilen von [rest], die ihr fehlen.
  Sprachtafel mit(Sprachtafel rest) => Sprachtafel({...rest.texte, ...texte});

  /// Kopie von [json], in der die Texte der Felder [felder] übersetzt sind, ohne [felder] alle Texte.
  Object? uebersetze(Object? json, Set<String>? felder) => _wert(json, '', felder);

  Object? _wert(Object? wert, String feld, Set<String>? felder) => switch (wert) {
        final String s => felder == null || felder.contains(feld) ? texte[s] ?? s : s,
        final Map<Object?, Object?> m => <String, Object?>{
            for (final e in m.entries) e.key as String: _wert(e.value, e.key as String, felder),
            if (m['typ'] is String && m['name'] is String && (felder?.contains('name') ?? false)) urname: m['name'],
          },
        final List<Object?> l => <Object?>[for (final w in l) _wert(w, feld, felder)],
        _ => wert,
      };

  /// Kopie eines klassischen Falls (`content/scenarios/`), in der neben jedem `de` die Übersetzung
  /// unter [kuerzel] steht. Diese Fälle tragen ihre Sprachen in jedem Text selbst.
  Object? ergaenze(Object? json, String kuerzel) => switch (json) {
        {'de': final String de} => <String, Object?>{for (final e in json.entries) e.key as String: e.value, kuerzel: ?texte[de]},
        final Map<Object?, Object?> m => <String, Object?>{for (final e in m.entries) e.key as String: ergaenze(e.value, kuerzel)},
        final List<Object?> l => <Object?>[for (final w in l) ergaenze(w, kuerzel)],
        _ => json,
      };

  /// Die Tafel des klassischen Falls [id].
  static String klassik(String id) => 'klassik_$id';

  /// Die Tafel des Kammerspiels zum Ausdrucken der Akte [id].
  static String kammer(String id) => 'kammer_$id';

  static final RegExp _ermittlung = RegExp(r'^content/ermittlung/([a-z0-9_]+)/');

  static final RegExp _kammer = RegExp(r'^content/kammerspiel/([a-z0-9_]+)/');
  static final RegExp _akte = RegExp(r'^content/(?:party/zusatz|party|welt|erzaehlung)/([a-z0-9_]+)/|^content/(?:karten|handgriffe)/([a-z0-9_]+)\.json$');

  /// Die Akte, zu der die Inhaltsdatei [pfad] gehört; [gemeinsam] für Texte aller Akten,
  /// `null` für Dateien ohne übersetzbaren Text.
  static String? akteVon(String pfad) {
    if (pfad == 'content/party/akten.json' || pfad.startsWith('content/party/basis-ui/')) return gemeinsam;
    if (pfad.startsWith('content/tagesfall/')) return tagesfall;
    if (pfad.startsWith('content/geschichte/')) return geschichte;
    if (pfad.startsWith(_orte)) return geschichte;
    if (_ermittlung.firstMatch(pfad) case final k?) return 'ermittlung_${k.group(1)!}';
    if (_kammer.firstMatch(pfad) case final k?) return kammer(k.group(1)!);
    final m = _akte.firstMatch(pfad);
    final id = m?.group(1) ?? m?.group(2);
    return id == 'mordakte' ? gemeinsam : id;
  }
}
