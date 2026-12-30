import 'dart:async';

import 'package:flutter/material.dart';

import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../klang/spielmusik.dart';
import '../l10n/lookup.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import 'flucht.dart';
import 'gegner.dart';
import 'klaenge.dart';
import 'rueckblick.dart';
import 'spieltisch.dart';
import 'stand.dart';
import 'vorrat.dart';

/// Eine Partie für eine Person. Die andere Seite spielt das Programm, sichtbar und in Ruhe, Zug für Zug.
class Einzelpartie extends StatefulWidget {
  const Einzelpartie({super.key, required this.vorrat, required this.partie, this.bisher = const [], required this.gegenueber, required this.onZug, required this.onEnde, required this.onZu, required this.nachwort, required this.knoepfe, this.sofort = false});
  final Fluchtvorrat vorrat;
  final Partie partie;

  /// Die Züge einer unterbrochenen Partie.
  final List<List<Object?>> bisher;

  /// Wer auf der anderen Seite sitzt.
  final String gegenueber;
  final void Function(List<List<Object?>> zuege) onZug;
  final void Function(Flucht t, int sterne) onEnde;
  final VoidCallback onZu;

  /// Was nach der Partie noch gesagt wird, und wie es weitergeht.
  final String? Function(Flucht t) nachwort;
  final List<Widget> Function(BuildContext context, Flucht t) knoepfe;

  /// Nur für Tests und Bilder: ohne Pausen.
  final bool sofort;

  @override
  State<Einzelpartie> createState() => EinzelpartieState();
}

class EinzelpartieState extends State<Einzelpartie> {
  static const _ich = 'ich', _andere = 'andere';
  late final Flucht t;
  late final Gegner gegner;
  late final List<List<Object?>> _zuege = [...widget.bisher];
  Timer? _uhr;
  bool _film = false, _liest = false;
  int _sterne = 0;

  bool get _elster => widget.partie.elster;
  bool get _ichDran => (t.phase == Fluchtphase.elster) == _elster;

  @override
  void initState() {
    super.initState();
    final p = widget.partie;
    t = Flucht(widget.vorrat.europa.netz, widget.vorrat.fassung)
      ..wende((von: _ich, was: const ['sitz', [_ich, _ich], [_andere, _andere]]))
      ..wende((von: _ich, was: ['los', p.saat, p.plan.alsListe(), 1, _elster ? 0 : 1, widget.vorrat.fassung]));
    for (final z in widget.bisher) {
      t.wende((von: _werZieht, was: z));
    }
    gegner = Gegner(t, schlau: p.schlau);
    if (t.laeuft) {
      _denk();
    } else {
      _film = true;
      _sterne = t.sterneFuer(elster: _elster);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _druck());
  }

  String get _werZieht => (t.phase == Fluchtphase.elster) == _elster ? _ich : _andere;

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  /// Je weniger Nächte und je mehr Beute, desto näher rückt die Musik.
  void _druck() {
    if (!mounted) return;
    final n = t.nacht / t.plan.naechte, b = t.gemeldeteBeute / t.plan.beute;
    Musikregie.instanz.spieldruck(t.laeuft ? (0.15 + 0.5 * (n > b ? n : b) + (t.tage.lastOrNull?.fast != null ? 0.3 : 0)).clamp(0.0, 1.0) : 0);
  }

  void _denk() {
    _uhr?.cancel();
    if (!mounted || !t.laeuft || _ichDran || _liest) return;
    final erster = t.phase == Fluchtphase.polizei && t.gefahren.isEmpty && t.gekonnt.isEmpty;
    _uhr = Timer(widget.sofort ? Duration.zero : Duration(milliseconds: t.phase == Fluchtphase.elster ? 1500 : erster ? 900 : 1300), () {
      if (!mounted || _liest || !t.laeuft || _ichDran) return;
      _zieh(gegner.zug());
    });
  }

  void _zieh(List<Object?> was) {
    final vorher = (t.phase, t.entwischt, t.beute), gekonnt = {...t.gekonnt};
    if (!t.wende((von: _werZieht, was: was))) return;
    _zuege.add(was);
    final klang = Klang.instanz;
    if (t.entwischt != vorher.$2) {
      klang.spiele('vogel_entwischt', laut: 0.9);
    } else if (was.first == 'fahr' || was.first == 'kann') {
      if (!klingtNachKoennen(t, gekonnt)) klang.spiele('rasten', laut: 0.45);
    } else if (was.first == 'flieg' && _elster && !klingtNachKniff(t.weg.last.kniff)) {
      klang.spiele(t.beute > vorher.$3 ? 'karte' : 'eigen_pfiff', laut: 0.5);
    }
    if (t.laeuft) {
      // Erst nach dem laufenden Bild: Der Zug kommt manchmal aus einem Aufbau heraus.
      scheduleMicrotask(() => widget.onZug(_zuege));
      setState(() {});
      _druck();
      _denk();
      return;
    }
    _sterne = t.sterneFuer(elster: _elster);
    klang.spiele(_sterne > 0 ? 'erfolg' : 'pech', laut: 0.8);
    setState(() {});
    _druck();
    scheduleMicrotask(() => widget.onEnde(t, _sterne));
    _uhr = Timer(Duration(milliseconds: widget.sofort ? 0 : 1600), () => mounted ? setState(() => _film = true) : null);
  }

  /// Ein Hinweis für die ersten Nächte der ersten beiden Abende.
  String? _rat(L l) {
    if (widget.partie.art != Partieart.abend || widget.partie.abend > 1) return null;
    final raete = _elster ? [l.vog_rat_e1, l.vog_rat_e2, l.vog_rat_e3, l.vog_rat_e4] : [l.vog_rat_p1, l.vog_rat_p2, l.vog_rat_p3, l.vog_rat_p4];
    return raete.elementAtOrNull(t.nacht - 1);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    if (_film) {
      final wort = widget.nachwort(t), text = s.text.copyWith(fontSize: MRahmen.doppelseite(context) ? 19 : 16, height: 1.3);
      return SpielMusik(
        ort: vogelImWartesaal,
        child: Rueckblick(
          vorrat: widget.vorrat,
          t: t,
          sofort: widget.sofort,
          titel: _sterne > 0 ? l.vog_gewonnen : l.vog_verloren,
          onZu: widget.onZu,
          knoepfe: widget.knoepfe(context, t),
          schluss: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_sterne > 0) Center(child: Sterne(_sterne, groesse: 44)),
              Text(ausgangssatz(l, t, widget.vorrat), style: text.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Schlusszahlen(t: t, vorrat: widget.vorrat),
              if (wort != null) ...[const SizedBox(height: 8), Durchsage(zeilen: [(null, wort)], nach: const Duration(milliseconds: 700), child: Text(wort, style: text))],
            ],
          ),
        ),
      );
    }
    return SpielMusik(
      ort: vogelAmBrett,
      child: Spieltisch(
        vorrat: widget.vorrat,
        t: t,
        elster: _elster,
        eigene: _elster ? const {} : {for (var i = 0; i < t.steht.length; i++) i},
        onZug: _zieh,
        onZu: widget.onZu,
        onZeitung: (offen) {
          _liest = offen;
          if (!offen) _denk();
        },
        notizbuch: !_elster && widget.partie.schlau < 3,
        rat: _rat(l),
        wartet: !t.laeuft ? ausgangstitel(l, t) : (_elster ? l.vog_polizei_zieht : l.vog_elster_zieht(widget.gegenueber)),
      ),
    );
  }
}
