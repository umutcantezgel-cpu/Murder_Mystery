// Was man in einem Kapitel an einem Stand gerade tun kann: gemeinsam für alle Werkzeuge, die Kapitel von selbst spielen.
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/stand.dart';

/// Ein Zug und, wo man dafür stehen muss: an einer Stelle oder bei einer Person.
typedef Zug = ({Stelle? stelle, String? person, void Function() tu});

/// Alles, was an diesem Stand gerade etwas Neues bringt. [gezeigt] merkt sich, was schon vorgelegt wurde.
List<Zug> zuege(ErmittlungsStand s, Set<String> gezeigt) {
  Zug frei(void Function() tu) => (stelle: null, person: null, tu: tu);
  if (s.anstehend case final e?) return [frei(() => s.geschieht(e))];
  if (s.entschieden case (final e, final o)?) return [frei(() => s.waehle(e, o))];
  final k = s.kapitel;
  if (s.offeneWahl case final e?) return [for (final o in e.wahl!.optionen) frei(() => s.waehle(e, o))];
  return [
    for (final st in s.stellen) ...[
      if (!s.weiss('stelle:${st.id}')) (stelle: st, person: null, tu: () => s.untersuche(st)),
      for (final h in s.handgriffe(st))
        if (!s.griffGetan(st, h) && (h.braucht == null || s.weiss(h.braucht!)))
          (
            stelle: st,
            person: null,
            tu: () {
              if (h.raetsel case final r? when !s.raetselGeloest(r)) s.loese(k.raetselVon[r]!, gefunden: k.raetselVon[r]!.funde.keys.toSet());
              s.greife(st, h);
            },
          ),
    ],
    for (final d in k.dinge.values)
      if (!s.weiss('ding:${d.id}') && !s.verschlossen(d.id)) frei(() => s.benutze(d.id)),
    for (final p in s.personen.keys) ...[
      if (!s.gegruesst(p)) (stelle: null, person: p, tu: () => s.gruesse(p)),
      for (final t in s.themen(p))
        if (!s.gefragt(t)) (stelle: null, person: p, tu: () => s.frage(t)),
      for (final (i, r) in (s.gespraechMit(p)?.reaktionen ?? const <Reaktion>[]).indexed)
        if (r.fakten.where(s.weiss).firstOrNull case final f? when gilt(r.wenn, s.weiss) && !gezeigt.contains('${s.gespraechMit(p)?.id}:$i'))
          (
            stelle: null,
            person: p,
            tu: () {
              gezeigt.add('${s.gespraechMit(p)?.id}:$i');
              s.zeige(p, f);
            },
          ),
      if (s.verhoerMit(p) case final v?)
        for (final (i, b) in v.runden[s.verhoerStand(v).runde].behauptungen.indexed)
          (
            stelle: null,
            person: p,
            tu: switch (b.bricht.where(s.weiss).firstOrNull) { final f? => () => s.widersprich(v, i, f), null => () => s.nachhaken(v, i) },
          ),
    ],
    for (final f in s.notizbuch)
      if (f.pruefung case final p? when !s.weiss('geprueft:${f.id}') && gilt(p.wenn, s.weiss)) frei(() => s.pruefe(f.id, p.loesung)),
    for (final x in k.schluesse)
      if (!s.verbunden(x) && x.aus.every(s.weiss)) frei(() => s.verbinde(x.aus)),
    if (s.berichtOffen)
      frei(() {
        for (final e in k.bericht!.luecken.entries) {
          s.setzeEin(e.key, e.value.wort);
        }
        s.reicheEin();
      }),
  ];
}
