import 'kapitel.dart';
import 'stand.dart';

/// Was für ein Zug es ist. Die Reihenfolge ist die, in der man sie jemandem nennt, der nicht weiterweiß.
enum ZugArt { erzaehlen, verbinden, pruefen, fragen, verhoeren, zeigen, ansehen, ausprobieren, berichten }

/// Ein Zug und, wo man dafür stehen muss: an einer Stelle oder bei einer Person. [id] bleibt gleich, solange man ihn nicht getan hat.
typedef Zug = ({ZugArt art, String id, Stelle? stelle, String? person, Fakt? fakt, void Function() tu});

/// Alles, was an diesem Stand gerade etwas Neues bringt. [gezeigt] merkt sich, was schon vorgelegt wurde.
///
/// Damit spielt sich ein Kapitel von selbst: für den nächsten Schritt (`weiter.dart`) und für die Proben.
Iterable<Zug> zuege(ErmittlungsStand s, Set<String> gezeigt) sync* {
  Zug frei(ZugArt art, String id, void Function() tu, {Fakt? fakt}) => (art: art, id: id, stelle: null, person: null, fakt: fakt, tu: tu);
  Zug bei(String p, ZugArt art, String id, void Function() tu, {Fakt? fakt}) => (art: art, id: id, stelle: null, person: p, fakt: fakt, tu: tu);
  Zug an(Stelle st, String id, void Function() tu) => (art: ZugArt.ansehen, id: id, stelle: st, person: null, fakt: null, tu: tu);
  if (s.anstehend case final e?) {
    yield frei(ZugArt.erzaehlen, 'ereignis:${e.id}', () => s.geschieht(e));
    return;
  }
  if (s.entschieden case (final e, final o)?) {
    yield frei(ZugArt.erzaehlen, 'wahl:${e.id}=${o.id}', () => s.waehle(e, o));
    return;
  }
  final k = s.kapitel;
  if (s.offeneWahl case final e?) {
    for (final o in e.wahl!.optionen) {
      yield frei(ZugArt.erzaehlen, 'wahl:${e.id}=${o.id}', () => s.waehle(e, o));
    }
    return;
  }

  for (final st in s.stellen) {
    if (!s.weiss('stelle:${st.id}')) yield an(st, 'stelle:${st.id}', () => s.untersuche(st));
    for (final h in s.handgriffe(st)) {
      if (s.griffGetan(st, h) || h.braucht != null && !s.weiss(h.braucht!)) continue;
      yield an(st, 'griff:${st.id}.${h.id}', () {
        if (h.raetsel case final r? when !s.raetselGeloest(r)) s.loese(k.raetselVon[r]!, gefunden: k.raetselVon[r]!.funde.keys.toSet());
        s.greife(st, h);
      });
    }
  }
  for (final d in k.dinge.values) {
    if (!s.weiss('ding:${d.id}') && !s.verschlossen(d.id)) yield frei(ZugArt.ausprobieren, 'ding:${d.id}', () => s.benutze(d.id));
  }
  for (final p in s.personen.keys) {
    if (!s.gegruesst(p)) yield bei(p, ZugArt.fragen, 'gruss:$p', () => s.gruesse(p));
    for (final t in s.themen(p)) {
      if (!s.gefragt(t)) yield bei(p, ZugArt.fragen, 'thema:${t.id}', () => s.frage(t));
    }
    if (s.gespraechMit(p) case final g?) {
      for (final (i, r) in g.reaktionen.indexed) {
        final id = '${g.id}:$i', f = gezeigt.contains(id) || !gilt(r.wenn, s.weiss) ? null : r.fakten.where(s.weiss).firstOrNull;
        // Vorgelegt und nichts Neues mehr darin: erledigt.
        if (f == null || s.weiss('gezeigt:$p:$f') && r.gibt.every(s.weiss)) continue;
        yield bei(p, ZugArt.zeigen, 'reaktion:$id', fakt: s.fakt(f), () {
          gezeigt.add(id);
          s.zeige(p, f);
        });
      }
    }
    if (s.verhoerMit(p) case final v?) {
      final st = s.verhoerStand(v);
      for (final (i, b) in v.runden[st.runde].behauptungen.indexed) {
        final id = 'verhoer:${v.id}.${st.runde}.$i';
        if (b.bricht.where(s.weiss).firstOrNull case final f?) {
          yield bei(p, ZugArt.verhoeren, id, () => s.widersprich(v, i, f));
        } else if (!st.gehoert.contains(i)) {
          yield bei(p, ZugArt.verhoeren, id, () => s.nachhaken(v, i));
        }
      }
    }
  }
  for (final f in s.notizbuch) {
    if (f.pruefung case final p? when !s.geprueft(f.id) && gilt(p.wenn, s.weiss)) yield frei(ZugArt.pruefen, 'geprueft:${f.id}', () => s.pruefe(f.id, p.loesung), fakt: f);
  }
  for (final x in k.schluesse) {
    if (!s.verbunden(x) && x.aus.every(s.weiss)) yield frei(ZugArt.verbinden, 'schluss:${x.aus.join('+')}', () => s.verbinde(x.aus));
  }
  if (s.berichtOffen) {
    yield frei(ZugArt.berichten, 'bericht', () {
      for (final e in k.bericht!.luecken.entries) {
        s.setzeEin(e.key, e.value.wort);
      }
      s.reicheEin();
    });
  }
}
