import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../alibi/teile.dart' show Tischseite;
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../klang/spielmusik.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show Blatt, papierschrift;
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import 'album.dart';
import 'buehne.dart';
import 'farben.dart';
import 'hausbild.dart';
import 'klaenge.dart';
import 'leute.dart';
import 'nacht.dart';
import 'schicht.dart';
import 'stimme.dart';
import 'vorrat.dart';
import 'wachbild.dart';

/// Eine Nacht von Omas Küche bis zum nächsten Morgen, für alle gleich: allein mit Oma oder jeder am eigenen Gerät.
/// Ändert sich der [Nachttisch], ruft die Seite davor [NachtspielState.neu], kommt ein Wink, [NachtspielState.wink].
class Nachtspiel extends StatefulWidget {
  const Nachtspiel({
    super.key,
    required this.vorrat,
    required this.tisch,
    required this.platz,
    required this.looks,
    required this.zieh,
    required this.winke,
    required this.onRaus,
    required this.schlussknoepfe,
    this.schluss,
    this.kopf,
    this.ungeduldig = false,
    this.onFund,
    this.gefunden,
    this.spricht = _immer,
  });
  final Nachtvorrat vorrat;
  final Nachttisch Function() tisch;
  final int platz;
  final List<LookDef> looks;
  final void Function(int platz, List<Object?> was) zieh;
  final void Function(List<Object?> was) winke;
  final VoidCallback onRaus;

  /// Was man am Morgen danach tun kann.
  final List<Widget> Function(BuildContext context) schlussknoepfe;

  /// Steht unter dem Ergebnis.
  final Widget? schluss, kopf;
  final bool ungeduldig;

  /// Der Mann auf dem alten Foto.
  final ValueChanged<int>? onFund;
  final bool Function(int nr)? gefunden;

  /// Liest dieses Gerät vor? Sitzen mehrere zusammen, soll es nur eines sein.
  final bool Function() spricht;
  static bool _immer() => true;

  @override
  State<Nachtspiel> createState() => NachtspielState();
}

class NachtspielState extends State<Nachtspiel> {
  Schicht? schicht;
  Auftrag? _auftrag;
  (int, String, int)? _spiel;

  /// Der Satz nach der Antwort bleibt einen Augenblick stehen, bevor es weitergeht.
  int? _nachhall;
  Timer? _nachhallUhr;
  Nachtphase? _zuletzt;
  final _stimmen = Nachtstimmen();
  (int, bool)? _druck;

  Nachttisch get n => widget.tisch();
  Auftrag get auftrag => _auftrag!;

  /// Nur für Tests: Die Zeit nach der Antwort.
  static Duration nachhall = const Duration(milliseconds: 2600);

  @override
  void initState() {
    super.initState();
    _pruefe();
  }

  @override
  void didUpdateWidget(Nachtspiel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pruefe();
  }

  @override
  void dispose() {
    _nachhallUhr?.cancel();
    schicht?.dispose();
    _stimmen.dispose();
    super.dispose();
  }

  void _klang(String name, double laut) => Klang.instanz.spiele(nachtklang(name), laut: laut);

  void neu() {
    if (!mounted) return;
    _pruefe();
    setState(() {});
  }

  void wink(int platz, List<Object?> was) => schicht?.wink(platz, was);

  void _pruefe() {
    final t = n;
    if (t.phase == Nachtphase.aufbau) return;
    if ((t.spiel, t.plan.kennung, t.plan.saat) case final dieses when _spiel != dieses) {
      _spiel = dieses;
      _auftrag = widget.vorrat.auftrag(t.plan);
      _lasse();
      _nachhall = null;
    }
    final s = schicht;
    if (s != null) {
      final vorher = s.geschafft;
      s.pruefe();
      if (!vorher && s.geschafft) {
        _klang('geschafft', 0.9);
        if (t.allein) s.omaSagt('geschafft');
      }
    }
    if (_zuletzt == Nachtphase.wach && t.phase == Nachtphase.spiel && t.antwort != null) {
      _nachhall = t.antwort;
      _nachhallUhr?.cancel();
      _nachhallUhr = Timer(nachhall, () {
        if (!mounted) return;
        _klang('ruhe', 0.6);
        setState(() => _nachhall = null);
        _rede();
      });
    } else if (_zuletzt != Nachtphase.wach && t.phase == Nachtphase.wach) {
      _klang('wach', 0.9);
    }
    _zuletzt = t.phase;
    if (t.phase == Nachtphase.spiel && schicht == null) {
      final neue = schicht = Schicht(vorrat: widget.vorrat, tisch: widget.tisch, platz: widget.platz, looks: widget.looks, auftrag: auftrag, zieh: widget.zieh, winke: widget.winke, klang: _klang);
      neue.addListener(() => _stimmen.zimmer(neue, n, auftrag));
      if (t.allein) neue.omaSagt('los');
      _stimmen.zimmer(neue, t, auftrag);
    }
    _rede();
  }

  /// Wer gerade dran ist: Oma, die Zeitung oder jemand, der aufrecht im Bett sitzt. In einer Runde redet ein Gerät für alle.
  void _rede() {
    final t = n, a = auftrag, s = schicht;
    // Die zweite Spur der Musik wächst mit dem Lärm. Erst nach dem Bild, dann läuft schon das richtige Stück.
    if ((t.laerm, s == null) case final d when _druck != d) {
      _druck = d;
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? Musikregie.instanz.spieldruck((t.laerm / Nachttisch.grenze).clamp(0.0, 1.0)) : null);
    }
    if (!widget.spricht()) return;
    if (s != null && !s.geschafft && (t.phase == Nachtphase.wach || _nachhall != null)) {
      final ruf = widget.vorrat.wach[t.weckruf % widget.vorrat.wach.length], wer = 'wirt${wirte.indexOf(a.gesicht)}';
      _stimmen.seite(('wach', _spiel, t.weckruf, _nachhall), () => [(wer, _nachhall == null ? ruf.frage : ruf.antworten[_nachhall!].dann)]);
    } else if (s != null) {
      return;
    } else if (t.phase == Nachtphase.vorher) {
      _stimmen.seite(('vorher', _spiel), () => [for (final x in a.vor) ('oma', x)]);
    } else if (t.phase == Nachtphase.morgen) {
      _stimmen.seite(('morgen', _spiel), () => [('oma', a.da), for (final x in a.morgen) ('bote', x), if (a.nr != null) ...[for (final x in a.warum) ('oma', x), ('oma', a.foto)]]);
    } else {
      _stimmen.seite(('karte', _spiel, t.station), () => [('oma', a.stationen[t.station].text)]);
    }
  }

  void _lasse() {
    schicht?.dispose();
    schicht = null;
  }

  /// Das Zimmer ist geschafft und gefeiert.
  void _fertig() {
    _lasse();
    neu();
  }

  /// In der Küche läuft Omas Lied, im Haus dasselbe von hinten nach vorn. Sitzt jemand im Bett, hält alles den Atem an.
  String get _ort => switch (n.phase) {
    _ when schicht != null => !schicht!.geschafft && (n.phase == Nachtphase.wach || _nachhall != null) ? rueckwaertsWach : rueckwaertsImHaus,
    Nachtphase.vorher || Nachtphase.morgen => rueckwaertsInDerKueche,
    _ => rueckwaertsImHaus,
  };

  void _zieh(String was, [List<Object?> mit = const []]) => widget.zieh(widget.platz, [was, n.schritt, ...mit]);

  @override
  Widget build(BuildContext context) {
    final t = n, s = schicht;
    return SpielMusik(
      ort: _ort,
      child: s != null
          ? _spiele(context, t, s)
          : switch (t.phase) {
              Nachtphase.vorher => _vorher(context, t),
              Nachtphase.morgen => _morgen(context, t),
              _ => _karte(context, t),
            },
    );
  }

  String _name(int platz) => n.leute[platz].$2;

  Widget _spiele(BuildContext context, Nachttisch t, Schicht s) {
    final wach = !s.geschafft && (t.phase == Nachtphase.wach || _nachhall != null);
    return Stack(
      fit: StackFit.expand,
      children: [
        Nachtbuehne(
          key: ValueKey('nacht-buehne-${t.spiel}-${s.station}'),
          schicht: s,
          namen: [for (final l in t.leute) l.$2],
          wirt: auftrag.gesicht,
          steht: wach || t.ruht,
          onFertig: _fertig,
          onRaus: widget.onRaus,
          onHilfe: Nachtvorrat.istUebung(t.plan.kennung) ? null : () => _zieh('hilfe'),
        ),
        if (wach)
          Wachbild(
            key: ValueKey('nacht-wach-${t.weckruf}'),
            wirt: auftrag.gesicht,
            ruf: widget.vorrat.wach[t.weckruf % widget.vorrat.wach.length],
            antwort: _nachhall,
            onAntwort: (i) => _zieh('sag', [i]),
            ruhe: widget.vorrat.ruhe[t.weckruf % widget.vorrat.ruhe.length],
          ),
      ],
    );
  }

  /// Bereit, und auf wen man noch wartet.
  List<Widget> _bereit(BuildContext context, Nachttisch t, String text, IconData icon) {
    final l = L.of(context), fertig = !t.fehlen.contains(widget.platz);
    return [
      if (fertig && widget.ungeduldig) MKnopf(key: const ValueKey('nacht-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => _zieh('ohne')),
      MKnopf(
        key: ValueKey('nacht-bereit-${t.phase.name}'),
        text: fertig ? l.ein_wartet([for (final p in t.fehlen) _name(p)].join(', ')) : text,
        icon: fertig ? Icons.hourglass_top_rounded : icon,
        gross: true,
        onPressed: fertig
            ? null
            : () {
                _klang('ruf', 0.6);
                _zieh('bereit');
              },
      ),
    ];
  }

  TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.35);

  Widget _vorher(BuildContext context, Nachttisch t) {
    final l = L.of(context), a = auftrag;
    return Tischseite(
      key: ValueKey('nacht-vorher-${t.spiel}'),
      marke: l.ein_titel,
      titel: a.titel,
      text: '${a.wirt}. ${a.haus}.',
      onZu: widget.onRaus,
      kopf: widget.kopf,
      knoepfe: _bereit(context, t, l.ein_hin, Icons.back_hand_rounded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: Kuechenbild(nr: a.nr)),
          const SizedBox(height: MMass.s16),
          Omaworte(a.vor),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _karte(BuildContext context, Nachttisch t) {
    final l = L.of(context), a = auftrag, st = a.stationen[t.station], r = t.rolle(widget.platz), drin = {t.wer(0), t.wer(1)};
    final text = _text(context);
    return Tischseite(
      key: ValueKey('nacht-karte-${t.spiel}-${t.station}'),
      marke: l.ein_zimmer_von(t.station + 1, t.plan.stationen.length),
      titel: st.ort,
      onZu: widget.onRaus,
      kopf: widget.kopf,
      knoepfe: _bereit(context, t, l.ein_tuer, Icons.sensor_door_rounded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Hausbild(
              key: ValueKey('haus-${t.spiel}-${t.station}'),
              zimmer: [for (final z in a.stationen) z.art],
              station: t.station,
              wirt: a.gesicht,
              leute: widget.looks,
              drin: {for (final p in drin) if (t.leute[p].$1 != Nachttisch.oma) p},
              nr: a.nr,
              laerm: t.laerm / Nachttisch.grenze,
            ),
          ),
          const SizedBox(height: MMass.s16),
          Omaworte([st.text]),
          const SizedBox(height: MMass.s16),
          Rollenzettel(titel: r > 1 ? l.ein_wache : widget.vorrat.name(st.art), zeichen: r > 1 ? Icons.bedtime_rounded : zeichenFuer(st.art), text: r > 1 ? l.ein_wache_text : widget.vorrat.anleitung(st.art, r)),
          const SizedBox(height: MMass.s12),
          Text(r > 1 ? l.ein_zusammen(_name(t.wer(0)), _name(t.wer(1))) : l.ein_andere(_name(t.wer(1 - r))), style: text.copyWith(fontSize: text.fontSize! - 1, color: MFarben.von(context).papierLeise)),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _morgen(BuildContext context, Nachttisch t) {
    final l = L.of(context), a = auftrag, text = _text(context), uebung = Nachtvorrat.istUebung(a.kennung), letzte = a.nr == Nachtvorrat.naechte - 1;
    final zeile = [if (t.weckt == 0) l.ein_still else l.ein_geweckt(t.weckt), if (t.hilfen > 0) l.ein_geholfen(t.hilfen)].join(' ');
    return Tischseite(
      key: ValueKey('nacht-morgen-${t.spiel}'),
      marke: uebung ? l.ein_uebung : l.ein_morgen,
      titel: uebung ? widget.vorrat.name(a.stationen.first.art) : (letzte ? l.ein_ende_titel : a.titel),
      text: uebung ? null : a.da,
      onZu: widget.onRaus,
      kopf: widget.kopf,
      knoepfe: widget.schlussknoepfe(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Sterne(t.sterne, groesse: 54)),
          const SizedBox(height: 4),
          Text(zeile, textAlign: TextAlign.center, style: text.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: MMass.s16),
          if (letzte) ...[
            ClipRRect(borderRadius: BorderRadius.circular(12), child: const Kuechenbild(ende: true)),
            const SizedBox(height: MMass.s16),
            for (final m in a.morgen) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: Blatt(child: Text(m, style: papierschrift(context)))),
          ] else if (a.morgen.isNotEmpty)
            Morgenblatt(nr: a.nr, ding: a.ding, saetze: a.morgen),
          if (a.nr case final nr?) ...[
            const SizedBox(height: MMass.s20),
            Text(l.ein_warum, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15)),
            const SizedBox(height: MMass.s12),
            Omaworte(a.warum),
            const SizedBox(height: MMass.s16),
            Fotoblatt(nr: nr, text: a.foto, mann: a.mann, gefunden: widget.gefunden?.call(nr) ?? false, onFund: () {
              if (widget.spricht()) _stimmen.sagt('oma', a.mann);
              widget.onFund?.call(nr);
            }),
          ],
          ?widget.schluss,
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}

/// Oma erzählt: ihr Kopf, daneben ein Blatt je Satz.
class Omaworte extends StatelessWidget {
  const Omaworte(this.saetze, {super.key});
  final List<String> saetze;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Omakopf(groesse: 66),
      const SizedBox(width: 12),
      Expanded(
        child: Blatt(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final (i, s) in saetze.indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 9), child: Text(s, style: papierschrift(context)))],
          ),
        ),
      ),
    ],
  );
}

/// Was man selbst in diesem Zimmer tut, groß und zum Merken.
class Rollenzettel extends StatelessWidget {
  const Rollenzettel({super.key, required this.titel, required this.zeichen, required this.text});
  final String titel, text;
  final IconData zeichen;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), s = MSchrift.von(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: Nacht.wand, borderRadius: BorderRadius.circular(12), border: Border.all(color: Nacht.lampe, width: 2.5)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(zeichen, size: breit ? 46 : 38, color: Nacht.lampe),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.ein_du, style: s.text.copyWith(fontSize: 15, height: 1.2, color: Nacht.blass)),
                  Text(titel, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 24, height: 1.15, color: Nacht.papier)),
                  const SizedBox(height: 6),
                  Text(text, style: s.text.copyWith(fontSize: breit ? 20 : 17.5, height: 1.35, color: Nacht.papier)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Die Titelseite vom nächsten Tag.
class Morgenblatt extends StatelessWidget {
  const Morgenblatt({super.key, required this.nr, required this.ding, required this.saetze});
  final int? nr;
  final String ding;
  final List<String> saetze;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context);
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFFF4EFE2), boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 4))]),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.zeitung_titel, textAlign: TextAlign.center, style: MDruckSchrift.titel.copyWith(fontSize: breit ? 30 : 24, height: 1.1)),
            const SizedBox(height: 6),
            Container(height: 3, color: const Color(0xFF2A241C)),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.ein_blatt, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.1)),
                      const SizedBox(height: 8),
                      for (final s in saetze) Padding(padding: const EdgeInsets.only(bottom: 7), child: Text(s, style: MDruckSchrift.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.35))),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Semantics(label: l.ein_zurueck(ding), child: CustomPaint(size: Size.square(breit ? 150 : 104), painter: Dingbild(nr))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

