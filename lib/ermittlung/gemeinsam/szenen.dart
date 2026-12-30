import '../kapitel.dart';
import '../stand.dart';

/// Eine Szene, die jemand in der Runde gelesen hat, zum Mitlesen.
typedef GelesenSzene = ({
  /// Was derjenige getan hat, etwa die gestellte Frage; `null` bei Ereignissen.
  String? titel,

  /// Mit wem gesprochen wurde.
  String? person,
  List<Zeile> zeilen,

  /// Das Merkmal, das die Szene gesetzt hat, sofern es eines gibt.
  String? merkmal,
});

/// Was gerade erzählt wurde, als das Spiel endete ([ErmittlungsStand.offeneSzene]): auch Ereignisse,
/// Antworten auf Entscheidungen und gelöste Rätsel. [neu] sind die Funde, die man noch nicht angesehen hat.
({GelesenSzene szene, List<Fakt> neu, Platz? zu, int ab})? abgebrochen(ErmittlungsStand stand) {
  final kennung = stand.offeneSzene, k = stand.kapitel;
  if (kennung == null || !stand.weiss(kennung) && RegExp('^(stelle|griff|ding|gruss|thema|ereignis|wahl|raetsel):').hasMatch(kennung)) return null;
  final rest = kennung.substring(kennung.indexOf(':') + 1);
  ({GelesenSzene szene, List<Fakt> neu, Platz? zu, int ab})? szene(List<Zeile> zeilen, List<String> gibt, {String? titel, Platz? zu, int ab = 0}) => zeilen.isEmpty
      ? null
      : (szene: (titel: titel, person: null, zeilen: zeilen, merkmal: kennung), neu: [for (final g in gibt) if (stand.neu(g)) ?k.faktVon[g]], zu: zu, ab: ab);

  if (kennung.startsWith('ereignis:')) {
    final e = k.ereignisse.where((e) => e.id == rest).firstOrNull;
    return e == null ? null : szene(e.zeilen, e.gibt, titel: e.titel, zu: e.zu, ab: e.ab);
  }
  if (kennung.startsWith('wahl:')) {
    for (final e in k.wahlen) {
      for (final o in e.wahl!.optionen) {
        if ('${e.id}=${o.id}' == rest) return szene(o.zeilen, o.gibt, zu: o.zu);
      }
    }
    return null;
  }
  if (kennung.startsWith('raetsel:')) return szene(k.raetselVon[rest]?.geloest ?? const [], k.raetselVon[rest]?.gibt ?? const []);
  return switch (szeneZu(stand, kennung)) { null => null, final s => (szene: s, neu: const [], zu: null, ab: 0) };
}

/// Findet die Szene zu einer Kennung aus [ErmittlungsStand.beiSzene]. Über das
/// Netz geht nur diese Kennung; den Text hat jedes Gerät selbst, in seiner
/// Sprache. `null`, wenn es dort nichts zu lesen gibt.
GelesenSzene? szeneZu(ErmittlungsStand stand, String kennung) {
  final k = stand.kapitel;
  final schnitt = kennung.indexOf(':');
  if (schnitt < 0) return null;
  final art = kennung.substring(0, schnitt), rest = kennung.substring(schnitt + 1);
  final teile = rest.split(':');
  Verhoer? verhoer() => k.verhoere.where((v) => v.id == teile.first).firstOrNull;
  Gespraech? gespraech() => k.gespraeche.where((g) => g.id == teile.first).firstOrNull;
  int zahl(int i) => i < teile.length ? int.tryParse(teile[i]) ?? -1 : -1;
  T? an<T>(List<T> l, int i) => i >= 0 && i < l.length ? l[i] : null;
  GelesenSzene? szene(List<Zeile>? zeilen, {String? titel, String? person, String? merkmal}) =>
      zeilen == null || zeilen.isEmpty ? null : (titel: titel, person: person, zeilen: zeilen, merkmal: merkmal);
  String? gezeigt(int i) => i < teile.length ? stand.fakt(teile[i])?.titel : null;

  switch (art) {
    case 'stelle':
      final s = k.stellen.where((s) => s.id == rest).firstOrNull;
      return szene(s?.text, titel: s?.titel, merkmal: kennung);
    case 'griff':
      for (final s in k.stellen) {
        for (final h in s.handgriffe) {
          if ('${s.id}.${h.id}' != rest) continue;
          return szene([...?k.raetselVon[h.raetsel]?.geloest, ...h.zeilen], titel: '${s.titel}: ${h.text}', merkmal: kennung);
        }
      }
      return null;
    case 'ding':
      return szene(k.dinge[rest]?.zeilen, merkmal: kennung);
    case 'gruss':
      final g = gespraech();
      return szene(g?.gruss, person: g?.person, merkmal: kennung);
    case 'thema':
      for (final g in k.gespraeche) {
        for (final t in g.themen) {
          if (t.id == rest) return szene(t.zeilen, titel: t.frage, person: g.person, merkmal: kennung);
        }
      }
      return null;
    case 'reaktion':
      final g = gespraech();
      return szene(an(g?.reaktionen ?? const [], zahl(1))?.zeilen, titel: gezeigt(2), person: g?.person);
    case 'nichts':
      final g = gespraech();
      final z = an(g?.nichts ?? const [], zahl(1));
      return szene(z == null ? null : [z], titel: gezeigt(2), person: g?.person);
    case 'mehr' || 'bruch':
      final v = verhoer();
      final b = an(an(v?.runden ?? const [], zahl(1))?.behauptungen ?? const [], zahl(2));
      final letzte = v != null && zahl(1) == v.runden.length - 1;
      return szene(art == 'mehr' ? b?.mehr : [...?b?.bruch, if (letzte) ...v.ende], titel: b?.text, person: v?.person, merkmal: art == 'bruch' && letzte ? 'verhoer:${v.id}' : null);
    case 'verhoer':
      final v = verhoer();
      return szene([...?v?.runden.lastOrNull?.behauptungen.where((b) => b.bricht.isNotEmpty).lastOrNull?.bruch, ...?v?.ende], titel: v?.titel, person: v?.person, merkmal: kennung);
    case 'abbruch':
      final v = verhoer();
      return szene(v?.abbruch, titel: v?.titel, person: v?.person);
    case 'falsch':
      final v = verhoer();
      final z = an(v?.falsch ?? const [], zahl(1));
      return szene(z == null ? null : [z], titel: v?.titel, person: v?.person);
    case 'geprueft':
      final f = stand.fakt(rest);
      return szene(f?.pruefung == null ? null : [Zeile(f!.pruefung!.text)], titel: f?.titel, merkmal: kennung);
    case 'schluss':
      final s = k.schluesse.where((s) => (s.aus.toList()..sort()).join('+') == rest).firstOrNull;
      return szene(s?.zeilen, titel: s?.aus.map((f) => stand.fakt(f)?.titel ?? '').where((t) => t.isNotEmpty).join(' + '), merkmal: kennung);
    default:
      // Ereignisse, Entscheidungen und Rätsel zeigt jedes Gerät von selbst.
      return null;
  }
}
