import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'bausteine.dart';
import 'kapitel.dart';
import 'stand.dart';

/// Eine Stelle nach dem ersten Blick: was sich dort noch tun lässt.
class StellenFenster extends StatelessWidget {
  const StellenFenster({super.key, required this.stand, required this.stelle, required this.onGriff, required this.onZu});
  final ErmittlungsStand stand;
  final Stelle stelle;
  final void Function(Handgriff h) onGriff;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context);
    return ErmittlungsFenster(titel: stelle.titel, onZu: onZu, kinder: [
      for (final z in stelle.text) Padding(padding: const EdgeInsets.only(bottom: MMass.s8), child: Text(z.text, style: s.text)),
      for (final h in stand.handgriffe(stelle))
        WahlZeile(h.text, icon: h.raetsel == null ? Icons.pan_tool_alt_outlined : Icons.extension_outlined, erledigt: stand.griffGetan(stelle, h), onTap: () => onGriff(h)),
    ]);
  }
}

/// Gespräch mit einer Person: fragen, etwas zeigen, zur Rede stellen.
class GespraechsFenster extends StatelessWidget {
  const GespraechsFenster({super.key, required this.stand, required this.person, required this.sprecher, required this.onThema, required this.onZeigen, required this.onVerhoer, required this.onZu});
  final ErmittlungsStand stand;
  final String person;
  final Sprecher sprecher;
  final void Function(Thema t) onThema;
  final VoidCallback onZeigen;
  final void Function(Verhoer v) onVerhoer;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final themen = stand.themen(person);
    final verhoer = stand.verhoerMit(person);
    return ErmittlungsFenster(
      titel: sprecher.name,
      unter: sprecher.rolle,
      look: sprecher.look,
      onZu: onZu,
      kinder: [
        for (final t in themen.where((t) => !stand.gefragt(t))) WahlZeile(t.frage, icon: Icons.chat_bubble_outline_rounded, onTap: () => onThema(t)),
        for (final t in themen.where(stand.gefragt)) WahlZeile(t.frage, erledigt: true, onTap: () => onThema(t)),
      ],
      knoepfe: [
        if (stand.gespraechMit(person) != null) MKnopf(text: l.ermittlung_zeigen, art: MKnopfArt.zweit, icon: Icons.back_hand_outlined, onPressed: onZeigen),
        if (verhoer != null) MKnopf(text: l.ermittlung_verhoer, art: MKnopfArt.gefahr, icon: Icons.gavel_rounded, onPressed: () => onVerhoer(verhoer)),
      ],
    );
  }
}

/// Verhör: einen Satz wählen, nachhaken oder mit einem Fakt widerlegen.
class VerhoerFenster extends StatefulWidget {
  const VerhoerFenster({super.key, required this.stand, required this.verhoer, required this.sprecher, required this.onNachhaken, required this.onWidersprechen, required this.onZu});
  final ErmittlungsStand stand;
  final Verhoer verhoer;
  final Sprecher sprecher;
  final void Function(int satz) onNachhaken, onWidersprechen;
  final VoidCallback onZu;

  @override
  State<VerhoerFenster> createState() => _VerhoerFensterState();
}

class _VerhoerFensterState extends State<VerhoerFenster> {
  int? _satz;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final v = widget.verhoer;
    final st = widget.stand.verhoerStand(v);
    final r = v.runden[st.runde];
    final hilfeId = 'verhoer:${v.id}.${st.runde}';
    final satz = _satz != null && _satz! < r.behauptungen.length ? _satz : null;
    return ErmittlungsFenster(
      titel: v.titel,
      unter: l.ermittlung_runde(st.runde + 1, v.runden.length),
      look: widget.sprecher.look,
      onZu: widget.onZu,
      kinder: [
        Semantics(
          label: l.ermittlung_geduld(st.geduld, v.geduld),
          child: Row(children: [
            for (var i = 0; i < v.geduld; i++)
              Padding(padding: const EdgeInsets.only(right: 4), child: Icon(i < st.geduld ? Icons.circle : Icons.circle_outlined, size: 12, color: i < st.geduld ? f.akzentHell : f.papierLeise)),
            const SizedBox(width: MMass.s8),
            Expanded(child: Text(l.ermittlung_verhoer_anleitung, style: s.leise)),
          ]),
        ),
        for (final (i, b) in r.behauptungen.indexed)
          WahlZeile('„${b.text}“'.zitat(l), gewaehlt: satz == i, unter: st.gehoert.contains(i) && b.mehr.isNotEmpty ? b.mehr.map((z) => z.text).join(' ') : null, onTap: () => setState(() => _satz = satz == i ? null : i)),
        if (widget.stand.hilfenGelesen(hilfeId) > 0) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Text(r.hilfe, style: s.erzaehler)),
      ],
      knoepfe: [
        if (widget.stand.hilfenGelesen(hilfeId) == 0) MKnopf(text: l.ermittlung_hilfe, art: MKnopfArt.leise, onPressed: () => widget.stand.hilfGelesen(hilfeId)),
        MKnopf(text: l.ermittlung_nachhaken, art: MKnopfArt.zweit, onPressed: satz == null || r.behauptungen[satz].mehr.isEmpty ? null : () => widget.onNachhaken(satz)),
        MKnopf(text: l.ermittlung_widersprechen, onPressed: satz == null ? null : () => widget.onWidersprechen(satz)),
      ],
    );
  }
}

extension on String {
  /// Anführungszeichen der Sprache.
  String zitat(L l) => l.tagesfall_zitat(substring(1, length - 1));
}

/// Das Notizbuch: alles, was der Detektiv weiß. Mit [onWahl] sucht man etwas zum
/// Vorlegen aus; sonst kann man lesen, Schriftstücke prüfen und Fakten verbinden.
class NotizbuchFenster extends StatefulWidget {
  const NotizbuchFenster({super.key, required this.stand, required this.onZu, required this.onErtrag, this.onWahl, this.frage});
  final ErmittlungsStand stand;
  final VoidCallback onZu;
  final void Function(Ertrag e) onErtrag;
  final void Function(String fakt)? onWahl;

  /// Worum es beim Vorlegen geht.
  final String? frage;

  @override
  State<NotizbuchFenster> createState() => _NotizbuchFensterState();
}

class _NotizbuchFensterState extends State<NotizbuchFenster> {
  FaktArt? _art;
  String? _offen;
  Set<String>? _verbinden;
  final Set<int> _zeilen = {};
  String? _meldung;

  void _verbinde() {
    final e = widget.stand.verbinde(_verbinden!);
    setState(() {
      _meldung = e == null ? L.of(context).ermittlung_passt_nicht : null;
      _verbinden = e == null ? {} : null;
    });
    if (e != null) widget.onErtrag(e);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final stand = widget.stand;
    final offen = _offen == null ? null : stand.fakt(_offen!);
    if (offen != null) return _detail(l, offen);
    final alle = stand.notizbuch.reversed.toList();
    final sicht = [for (final x in alle) if (_art == null || x.art == _art) x];
    final verbinden = _verbinden;
    final s = MSchrift.von(context);
    return ErmittlungsFenster(
      titel: widget.frage ?? l.ermittlung_notizbuch,
      unter: verbinden != null ? l.ermittlung_verbinden_anleitung : (widget.onWahl != null ? l.ermittlung_womit : null),
      onZu: widget.onZu,
      kinder: [
        Wrap(spacing: MMass.s8, runSpacing: MMass.s4, children: [
          for (final a in [null, ...FaktArt.values])
            if (a == null || alle.any((x) => x.art == a))
              ChoiceChip(
                label: Text(switch (a) { null => l.ermittlung_alles, FaktArt.ding => l.ermittlung_dinge, FaktArt.aussage => l.ermittlung_aussagen, FaktArt.schrift => l.ermittlung_schriften, FaktArt.gedanke => l.ermittlung_gedanken }),
                selected: _art == a,
                onSelected: (_) => setState(() => _art = a),
              ),
        ]),
        if (_meldung case final m?) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Semantics(liveRegion: true, child: Text(m, style: s.erzaehler))),
        if (alle.isEmpty) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Text(l.ermittlung_notizbuch_leer, style: s.text)),
        for (final x in sicht)
          WahlZeile(
            x.titel,
            key: ValueKey('fakt-${x.id}'),
            icon: faktZeichen(x.art),
            unter: widget.onWahl != null || verbinden != null ? x.text : null,
            neu: stand.neu(x.id),
            gewaehlt: verbinden?.contains(x.id) ?? false,
            onTap: () {
              if (widget.onWahl case final w?) return w(x.id);
              if (verbinden != null) {
                return setState(() {
                  _meldung = null;
                  if (!verbinden.remove(x.id)) verbinden.add(x.id);
                });
              }
              stand.gelesen(x.id);
              setState(() {
                _offen = x.id;
                _zeilen.clear();
                _meldung = null;
              });
            },
          ),
      ],
      knoepfe: [
        if (widget.onWahl == null)
          if (verbinden == null)
            MKnopf(text: l.ermittlung_verbinden, art: MKnopfArt.zweit, icon: Icons.hub_outlined, onPressed: alle.length < 2 ? null : () => setState(() => _verbinden = {}))
          else ...[
            MKnopf(text: l.ermittlung_abbrechen, art: MKnopfArt.leise, onPressed: () => setState(() => _verbinden = null)),
            MKnopf(text: l.ermittlung_passt_zusammen, icon: Icons.hub_outlined, onPressed: verbinden.length < 2 ? null : _verbinde),
          ],
      ],
    );
  }

  Widget _detail(L l, Fakt x) {
    final s = MSchrift.von(context);
    final p = x.pruefung;
    final pruefbar = widget.stand.pruefbar(x.id);
    return ErmittlungsFenster(
      titel: x.titel,
      onZu: () => setState(() => _offen = null),
      kinder: [
        if (x.text.isNotEmpty) Text(x.text, style: s.text),
        if (x.zeilen.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: MMass.s12),
            child: MTafel(
              papier: true,
              padding: const EdgeInsets.all(MMass.s16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final (i, z) in x.zeilen.indexed) _schriftzeile(i, z, pruefbar, p),
              ]),
            ),
          ),
        if (p != null && widget.stand.geprueft(x.id)) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Text(p.text, style: s.erzaehler)),
        if (pruefbar) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Text(p!.frage, style: s.ueberschrift.copyWith(fontSize: 17))),
        if (_meldung case final m?) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Semantics(liveRegion: true, child: Text(m, style: s.erzaehler))),
      ],
      knoepfe: [
        if (pruefbar)
          MKnopf(
            text: l.ermittlung_anstreichen,
            icon: Icons.edit_outlined,
            onPressed: _zeilen.isEmpty
                ? null
                : () {
                    final e = widget.stand.pruefe(x.id, _zeilen);
                    setState(() {
                      _meldung = e == null ? l.ermittlung_nicht_die_stelle : null;
                      _zeilen.clear();
                    });
                    if (e != null) widget.onErtrag(e);
                  },
          ),
      ],
    );
  }

  Widget _schriftzeile(int i, String z, bool pruefbar, Pruefung? p) {
    final angestrichen = _zeilen.contains(i) || (p != null && widget.stand.geprueft(_offen!) && p.loesung.contains(i));
    return Semantics(
      button: pruefbar,
      selected: angestrichen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: pruefbar ? () => setState(() => _zeilen.contains(i) ? _zeilen.remove(i) : _zeilen.add(i)) : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: pruefbar ? 40 : 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: DecoratedBox(
              decoration: BoxDecoration(color: angestrichen ? MRoh.stempelRot.withValues(alpha: 0.16) : null, border: angestrichen ? const Border(left: BorderSide(color: MRoh.stempelRot, width: 3)) : null),
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), child: Text(z, style: MPapierSchrift.maschine)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ziele des Kapitels mit Hilfen von vage bis deutlich.
class ZieleFenster extends StatelessWidget {
  const ZieleFenster({super.key, required this.stand, required this.onZu});
  final ErmittlungsStand stand;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final (da, alle) = stand.amRand;
    return ErmittlungsFenster(titel: stand.kapitel.titel, unter: l.ermittlung_ziele, onZu: onZu, kinder: [
      for (final z in stand.ziele)
        Padding(
          padding: const EdgeInsets.only(top: MMass.s12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(stand.erreicht(z) ? Icons.check_circle_outline_rounded : Icons.radio_button_unchecked_rounded, size: 22, color: stand.erreicht(z) ? f.papierLeise : f.akzentHell),
            const SizedBox(width: MMass.s12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(z.text, style: s.text.copyWith(color: stand.erreicht(z) ? f.papierLeise : null)),
                if (!stand.erreicht(z)) ...[
                  for (final h in stand.hilfen(z)) Padding(padding: const EdgeInsets.only(top: MMass.s4), child: Text(h, style: s.erzaehler)),
                  if (stand.mehrHilfe(z))
                    MKnopf(text: stand.hilfen(z).isEmpty ? l.ermittlung_hilfe : l.ermittlung_mehr_hilfe, art: MKnopfArt.leise, icon: Icons.lightbulb_outline_rounded, onPressed: () => stand.hilf(z)),
                ],
              ]),
            ),
          ]),
        ),
      if (stand.offeneSchluesse > 0) Padding(padding: const EdgeInsets.only(top: MMass.s16), child: Text(l.ermittlung_offene_schluesse(stand.offeneSchluesse), style: s.leise)),
      if (alle > 0) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(l.ermittlung_am_rand(da, alle), style: s.leise)),
    ]);
  }
}

/// Räume der Karte zum schnellen Wechseln: wer dort ist und ob es noch etwas gibt.
class OrteFenster extends StatelessWidget {
  const OrteFenster({super.key, required this.raeume, required this.onGeh, required this.onZu});
  final List<({String id, String name, bool hier, List<String> leute, List<({String name, VoidCallback los})> wege, bool offen})> raeume;
  final void Function(String raum) onGeh;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return ErmittlungsFenster(titel: l.ermittlung_wohin, onZu: onZu, kinder: [
      for (final r in raeume) ...[
        WahlZeile(r.name, icon: r.hier ? Icons.my_location_rounded : Icons.place_outlined, unter: r.leute.isEmpty ? null : r.leute.join(', '), neu: r.offen, gewaehlt: r.hier, onTap: r.hier ? null : () => onGeh(r.id)),
        if (r.wege.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: MMass.s32, top: MMass.s4),
            child: Wrap(spacing: MMass.s8, children: [for (final w in r.wege) MKnopf(text: w.name, art: MKnopfArt.leise, onPressed: w.los)]),
          ),
      ],
    ]);
  }
}

/// Eine Entscheidung. Schließen gibt es nicht: Die Geschichte wartet.
class WahlFenster extends StatelessWidget {
  const WahlFenster({super.key, required this.wahl, required this.onWahl});
  final Wahl wahl;
  final void Function(WahlOption o) onWahl;

  @override
  Widget build(BuildContext context) => ErmittlungsFenster(titel: wahl.frage, unter: L.of(context).ermittlung_entscheidung, kinder: [
        for (final o in wahl.optionen) WahlZeile(o.text, icon: Icons.call_split_rounded, onTap: () => onWahl(o)),
      ]);
}

/// Der Bericht: Lücken antippen und mit Wörtern aus dem Fall füllen.
class BerichtFenster extends StatefulWidget {
  const BerichtFenster({super.key, required this.stand, required this.onRichtig, required this.onZu});
  final ErmittlungsStand stand;
  final VoidCallback onRichtig, onZu;

  @override
  State<BerichtFenster> createState() => _BerichtFensterState();
}

class _BerichtFensterState extends State<BerichtFenster> {
  late String? _luecke = _ersteFreie;
  String? _meldung;

  static final _marke = RegExp(r'\{([a-z0-9_]+)\}');

  /// Die erste leere Lücke in der Reihenfolge, in der man liest.
  String? get _ersteFreie => [
        for (final satz in widget.stand.kapitel.bericht!.saetze) ..._marke.allMatches(satz).map((m) => m.group(1)!),
      ].where((k) => widget.stand.eingesetzt(k) == null).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final stand = widget.stand;
    final b = stand.kapitel.bericht!;
    final hilfen = stand.hilfenGelesen('bericht');
    return ErmittlungsFenster(
      titel: b.titel,
      unter: l.ermittlung_bericht_anleitung,
      onZu: widget.onZu,
      kinder: [
        for (final satz in b.saetze) ...[
          Padding(
            padding: const EdgeInsets.only(top: MMass.s8),
            child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
              for (final (i, teil) in _teile(satz).indexed)
                if (i.isEven)
                  for (final w in teil.split(' ').where((w) => w.isNotEmpty)) Text('$w ', style: s.text)
                else
                  _feld(teil, b, f, s),
            ]),
          ),
          // Die Wörter zur offenen Lücke stehen gleich unter ihrem Satz.
          if (_luecke case final offen? when satz.contains('{$offen}'))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: MMass.s8),
              child: Wrap(spacing: MMass.s8, runSpacing: MMass.s8, children: [
                for (final (i, w) in stand.woerter(b.luecken[offen]!.liste))
                  ChoiceChip(
                    label: Text(w.text),
                    selected: stand.eingesetzt(offen) == i,
                    onSelected: (_) => setState(() {
                      stand.setzeEin(offen, i);
                      _meldung = null;
                      _luecke = _ersteFreie;
                    }),
                  ),
              ]),
            ),
        ],
        if (_meldung case final m?) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Semantics(liveRegion: true, child: Text(m, style: s.erzaehler.copyWith(color: f.warnung)))),
        for (final h in b.hilfen.take(hilfen)) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(h, style: s.erzaehler)),
      ],
      knoepfe: [
        if (hilfen < b.hilfen.length) MKnopf(text: hilfen == 0 ? l.ermittlung_hilfe : l.ermittlung_mehr_hilfe, art: MKnopfArt.leise, onPressed: () => stand.hilfGelesen('bericht')),
        MKnopf(
          text: l.ermittlung_einreichen,
          icon: Icons.task_alt_rounded,
          onPressed: !stand.berichtVoll
              ? null
              : () {
                  final falsch = stand.reicheEin();
                  if (falsch == 0) return widget.onRichtig();
                  setState(() => _meldung = l.ermittlung_bericht_falsch(falsch));
                },
        ),
      ],
    );
  }

  static List<String> _teile(String satz) {
    final aus = <String>[];
    var ab = 0;
    for (final m in _marke.allMatches(satz)) {
      aus
        ..add(satz.substring(ab, m.start))
        ..add(m.group(1)!);
      ab = m.end;
    }
    return aus..add(satz.substring(ab));
  }

  Widget _feld(String luecke, Bericht b, MFarben f, MSchrift s) {
    final i = widget.stand.eingesetzt(luecke);
    final wort = i == null ? null : b.listen[b.luecken[luecke]!.liste]![i].text;
    final offen = _luecke == luecke;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
      child: Material(
        color: offen ? f.akzentSchwach : f.flaecheHoch,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4), side: BorderSide(color: offen ? f.akzent : f.linieStark)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('luecke-$luecke'),
          onTap: () => setState(() => _luecke = offen ? null : luecke),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40, minWidth: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text(wort ?? '…', semanticsLabel: wort ?? L.of(context).ermittlung_luecke, textAlign: TextAlign.center, style: s.text.copyWith(color: f.akzentHell)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Das Kapitel ist geschafft: Sterne, Zeit, was am Rand noch lag.
class EndeFenster extends StatelessWidget {
  const EndeFenster({super.key, required this.stand, required this.onWeiter, required this.onZurueck, this.onRadio});
  final ErmittlungsStand stand;

  /// Nächstes Kapitel; `null`, wenn es keines gibt.
  final VoidCallback? onWeiter;

  /// Nach einer Akte läuft erst das Nachtradio, dann geht es weiter.
  final VoidCallback? onRadio;
  final VoidCallback onZurueck;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final (da, alle) = stand.amRand;
    return ErmittlungsFenster(
      titel: l.ermittlung_geschafft(stand.kapitel.titel),
      kinder: [
        Semantics(
          label: l.ermittlung_sterne(stand.sterne),
          child: Row(children: [for (var i = 0; i < 3; i++) Icon(i < stand.sterne ? Icons.star_rounded : Icons.star_outline_rounded, size: 44, color: f.akzentHell)]),
        ),
        const SizedBox(height: MMass.s12),
        Text(l.ermittlung_dauer((stand.sekunden / 60).round()), style: s.text),
        if (alle > 0) Text(l.ermittlung_am_rand(da, alle), style: s.text),
      ],
      knoepfe: [
        MKnopf(text: l.ermittlung_zur_uebersicht, art: onWeiter == null && onRadio == null ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: onZurueck),
        if (onRadio != null)
          MKnopf(text: l.geschichte_einschalten, icon: Icons.radio_rounded, onPressed: onRadio)
        else if (onWeiter != null)
          MKnopf(text: l.ermittlung_naechstes, icon: Icons.chevron_right_rounded, onPressed: onWeiter),
      ],
    );
  }
}
