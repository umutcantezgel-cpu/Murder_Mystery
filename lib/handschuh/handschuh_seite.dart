import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard;
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../abend/online/qr_bild.dart';
import '../alibi/teile.dart' show Tischseite;
import '../app/wartebild.dart';
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../bunterabend/nummern/loesung.dart';
import '../butler/vorrat.dart';
import '../detektei/name_dialog.dart';
import '../ermittlung/zitat.dart';
import '../geraet/in_der_app.dart';
import '../kabinett/verschicken.dart' show gibWeiter, spielAdresse;
import '../kabinett/werkstatt.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../passagiere/teile.dart' show Bildzeile, Blatt, papierschrift;
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart' show PortraitStimmung;
import 'bild.dart';
import 'club.dart';
import 'duell.dart';
import 'spiel.dart';
import 'stand.dart';
import 'teile.dart';
import 'vorrat.dart';
import 'waffe.dart';

enum HandschuhWo { anfang, kaputt, ankunft, duell, koffer, vor, kampf, nach, wurf, club, gegner, brief, beweise, verdacht, geloest, ende }

/// „Der Fehdehandschuh“ (Route `/handschuh`): ein Duell in fünf kurzen Runden, das als Adresse hin und her fliegt, dazu der
/// Fechtclub Blauer Fleck für alle, die gerade niemanden zum Streiten haben.
class HandschuhSeite extends StatefulWidget {
  const HandschuhSeite({super.key, required this.zurueck, this.post, this.club = false, this.vorrat, this.butler, this.werkstatt, this.saat});
  final String zurueck;

  /// Ein Handschuh aus einer Nachricht (`?h=`).
  final String? post;

  /// Gleich in den Fechtclub (`?club=1`).
  final bool club;

  /// Nur für Tests und Bilder.
  final Handschuhvorrat? vorrat;
  final Butlervorrat? butler;
  final Werkstatt? werkstatt;
  final int? saat;

  static String adresse(Duell d, {Uri? seite}) => spielAdresse('/handschuh?h=${d.code}', seite);

  @override
  State<HandschuhSeite> createState() => HandschuhSeiteState();
}

class HandschuhSeiteState extends State<HandschuhSeite> with Inhaltholer<HandschuhSeite> {
  Handschuhvorrat? _v;
  late Butlervorrat _butler;
  late Werkstatt _werkstatt;
  late final _z = math.Random(widget.saat);
  late final MetaStore _meta = context.read<MetaStore>();
  Handschuhstand get _stand => _meta.handschuh;

  HandschuhWo _wo = HandschuhWo.anfang;
  HandschuhWo get wo => _wo;

  /// Das Duell, um das es gerade geht.
  Hausduell? _d;
  Hausduell? get duell => _d;

  /// Nur zum Ansehen: Diesen Handschuh hat hier nie jemand aufgehoben.
  bool _nurSchauen = false;
  Fehlpost _fehler = Fehlpost.kaputt;

  /// Welche Runde auf der Ergebnisseite steht.
  int _runde = 0;
  bool _qr = false;
  List<int> _spitzen = const [];
  int _spitze = 0;
  final _wurf = GlobalKey<WurfplatzState>();

  Clubmitglied? _gegner;
  int _staerke = 1;

  /// Gerade zum ersten Mal besiegt: Danach kommt der Brief.
  bool _brief = false;

  @override
  void initState() {
    super.initState();
    if ((widget.vorrat, widget.butler, widget.werkstatt) case (final v?, final b?, final w?)) {
      _anfang(v, b, w);
    } else {
      hole(() async {
        final (v, b, w) = await (Handschuhvorrat.laden(sprache.value), Butlervorrat.laden(sprache.value), Werkstatt.laden(sprache.value)).wait;
        if (mounted) setState(() => _anfang(v, b, w));
      });
    }
  }

  void _anfang(Handschuhvorrat v, Butlervorrat b, Werkstatt w) {
    _v = v;
    _butler = b;
    _werkstatt = w;
    if (widget.club) _wo = HandschuhWo.club;
    // Gespeichert wird erst, wenn die Seite steht.
    if (widget.post case final p?) scheduleMicrotask(() => mounted ? _kommt(p) : null);
  }

  @override
  void didUpdateWidget(HandschuhSeite oldWidget) {
    super.didUpdateWidget(oldWidget);
    final p = widget.post;
    if (p != null && p != oldWidget.post && _v != null) scheduleMicrotask(() => mounted ? _kommt(p) : null);
  }

  Fechter get _ich => Fechter.aus(_meta.name ?? L.of(context).name_default, _meta.loadout);
  String _name(int seite) => seite == _d!.du && _mitglied != null ? _mitglied!.name : (_d!.duell.wer(seite)?.name ?? L.of(context).hand_niemand);

  // --- Wege ------------------------------------------------------------------------

  void _geh(HandschuhWo wo) => setState(() => _wo = wo);

  /// Nur für Bilder: gleich auf diese Seite.
  void geh(HandschuhWo wo, {Hausduell? duell, String? gegner, int? runde, bool qr = false}) => setState(() {
    _wo = wo;
    _d = duell ?? _d;
    _gegner = gegner == null ? _gegner : _v!.mitglied(gegner);
    _runde = runde ?? _runde;
    _qr = qr;
    if (wo == HandschuhWo.wurf) _mische();
  });

  void _zurueck() => switch (_wo) {
    HandschuhWo.anfang => context.go(widget.zurueck),
    HandschuhWo.vor when _d!.anlauf == 0 && _d!.duell.dran == _d!.ich && _d!.duell.offen!.werte == (null, null) => _legZurueck(),
    HandschuhWo.koffer when _d!.duell.runden.isNotEmpty => _geh(HandschuhWo.duell),
    HandschuhWo.koffer || HandschuhWo.vor || HandschuhWo.nach when _gegner != null => _geh(HandschuhWo.gegner),
    HandschuhWo.vor || HandschuhWo.nach || HandschuhWo.wurf => _geh(HandschuhWo.duell),
    HandschuhWo.gegner || HandschuhWo.brief || HandschuhWo.beweise || HandschuhWo.verdacht || HandschuhWo.geloest || HandschuhWo.ende => _geh(HandschuhWo.club),
    HandschuhWo.duell when _gegner != null => _geh(HandschuhWo.club),
    _ => setState(() {
      _wo = HandschuhWo.anfang;
      _gegner = null;
    }),
  };

  /// Die Waffe war doch nicht die richtige.
  void _legZurueck() => setState(() {
    final d = _d!.duell;
    _d = _d!.mit(duell: d.mit(runden: d.runden.sublist(0, d.runden.length - 1)));
    _wo = HandschuhWo.koffer;
  });

  void _lege(Hausduell d) {
    _d = d;
    _stand.leg(d);
  }

  void _kommt(String code) {
    try {
      final (d: haus, :neu, :nurSchauen) = _stand.nimmAn(Duell.lies(code), _ich, _z);
      setState(() {
        _d = haus;
        _gegner = null;
        _nurSchauen = nurSchauen;
        _wo = neu ? HandschuhWo.ankunft : HandschuhWo.duell;
      });
    } on Fehlpost catch (f) {
      setState(() {
        _fehler = f;
        _wo = HandschuhWo.kaputt;
      });
    }
  }

  Future<void> _brauchtName() async {
    if (_meta.name == null) await showNameDialog(context);
  }

  Future<void> _fordere() async {
    await _brauchtName();
    if (!mounted) return;
    setState(() {
      _gegner = null;
      _nurSchauen = false;
      _d = Hausduell(duell: Duell(nummer: Duell.neueNummer(_z), a: _ich), ich: 0);
      _wo = HandschuhWo.koffer;
    });
  }

  Future<void> _hebAuf() async {
    if (_meta.name == null) {
      await _brauchtName();
      if (!mounted) return;
      final d = _d!.duell;
      if (!_nurSchauen) _lege(_d!.mit(duell: _d!.ich == 0 ? d.mit(a: _ich) : d.mit(b: _ich)));
    }
    _dran();
  }

  /// Weiter mit dem, was in diesem Duell als Nächstes kommt.
  void _dran() => _geh(!_d!.dran || _nurSchauen ? HandschuhWo.duell : (_d!.duell.braucht ? HandschuhWo.koffer : HandschuhWo.vor));

  void waehle(Waffe w) => setState(() {
    _d = _d!.mit(duell: _d!.duell.waehle(w, Waffe.neueSaat(_z)), anlauf: 0);
    _wo = HandschuhWo.vor;
  });

  void _los() {
    _lege(_d!.mit(anlauf: _d!.anlauf + 1));
    _geh(HandschuhWo.kampf);
  }

  void schlag(int wert) {
    final g = _gegner, davor = g == null ? 0 : _stand.besiegt(g.id);
    var d = _d!.mit(duell: _d!.duell.schlage(_d!.ich, wert), anlauf: 0, geworfen: false);
    if (g != null && d.duell.offen != null) d = d.mit(duell: _antwortet(d.duell, d.du));
    _lege(d);
    final r = d.duell.runden.last;
    if (g != null && r.sieger == d.ich && g.schwach.contains(r.waffe)) _stand.merkeSchwaeche(g.id, r.waffe);
    if (g != null) _brief = davor == 0 && _stand.besiegt(g.id) > 0;
    setState(() {
      _runde = d.duell.runden.length - 1;
      _wo = HandschuhWo.nach;
    });
  }

  /// Wer im Club gegenübersteht, schlägt gleich zurück.
  Duell _antwortet(Duell d, int seite) {
    final r = d.offen!;
    return d.schlage(seite, r.waffe.ausgedacht(r.saat, _gegner!.schlag(r.waffe, _d!.staerke, _z), _z));
  }

  void _weiter() {
    final d = _d!, g = _gegner;
    if (g != null) {
      if (d.vorbei) return _geh(HandschuhWo.duell);
      if (d.duell.braucht && !d.dran) {
        final neu = d.duell.waehle(g.greiftZu(d.duell.uebrig, _z), Waffe.neueSaat(_z));
        _lege(d.mit(duell: _antwortet(neu, d.du)));
      }
      return _dran();
    }
    if (d.dran) return _dran();
    _zumWurf();
  }

  void _zumWurf() => setState(() {
    _mische();
    _qr = false;
    _wo = HandschuhWo.wurf;
  });

  /// Drei Bemerkungen zur Auswahl, möglichst welche, die lange nicht dran waren.
  void _mische() {
    final alle = [for (var i = 0; i < _v!.spitzen.length; i++) i], frisch = [for (final i in alle) if (!_stand.gesagt.contains(i) && !_spitzen.contains(i)) i];
    _spitzen = ((frisch.length < 3 ? alle : frisch)..shuffle(_z)).take(3).toList();
    _spitze = _spitzen.first;
  }

  Hausduell _mitSpitze() {
    final d = _d!.mit(duell: _d!.duell.mit(spitze: _spitze), geworfen: true);
    _stand.merkeGesagt(_spitze);
    _lege(d);
    return d;
  }

  String _nachricht(L l, Hausduell d) {
    final ich = d.duell.wer(d.ich)!.name, s = zitat(l, _v!.spitze(d.duell.spitze)), x = d.duell;
    if (x.vorbei) return l.hand_post_ende(x.a.name, _name(1), x.siege(0), x.siege(1), s);
    return x.b == null ? l.hand_post_neu(ich, s) : l.hand_post_zurueck(ich, s);
  }

  Future<void> _verschicke(BuildContext knopf, {bool nochmal = false}) async {
    final l = L.of(context), d = nochmal ? _d! : _mitSpitze();
    if (!nochmal) _geh(HandschuhWo.duell);
    await gibWeiter(context, '${_nachricht(l, d)}\n${HandschuhSeite.adresse(d.duell)}', betreff: l.hand_titel);
  }

  Future<void> _loeseEin() async {
    final l = L.of(context), text = await showDialog<String>(context: context, barrierColor: const Color(0xCC000000), builder: (_) => const _Einloesen());
    if (text == null || !mounted) return;
    final code = Duell.codeIn(text);
    if (code == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l.hand_kein_code)));
    } else {
      _kommt(code);
    }
  }

  // --- Club --------------------------------------------------------------------------

  void _zumGegner(Clubmitglied m) => setState(() {
    _gegner = m;
    _staerke = (_stand.besiegt(m.id) + 1).clamp(1, 3);
    _d = _stand.imClub(m.id);
    _wo = HandschuhWo.gegner;
  });

  void _aufDiePlanche() {
    final g = _gegner!;
    if (_stand.imClub(g.id) case final d?) {
      _d = d;
      return _dran();
    }
    setState(() {
      _nurSchauen = false;
      _d = Hausduell(duell: Duell(nummer: Duell.neueNummer(_z), a: _ich, b: Fechter(Fechter.kurz(g.name), const Loadout())), ich: 0, gegner: g.id, staerke: _staerke);
      _wo = HandschuhWo.koffer;
    });
  }

  // --- Seiten -----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) => AkteThema(
    akte: 'handschuh',
    child: Builder(
      builder: (context) {
        final v = _v;
        if (v == null) return wartebild(() => context.go(widget.zurueck));
        if (_wo == HandschuhWo.kampf) {
          final r = _d!.duell.offen!;
          return Waffengang(key: ValueKey('kampf-${r.saat}'), waffe: r.waffe, saat: r.saat, butler: _butler, werkstatt: _werkstatt, marke: v.waffe(r.waffe), onFertig: schlag, onRaus: () => _geh(HandschuhWo.vor));
        }
        return MZurueck(
          onZurueck: _zurueck,
          child: switch (_wo) {
            HandschuhWo.kaputt => _kaputt(context),
            HandschuhWo.ankunft => _ankunft(context, v),
            HandschuhWo.duell => _duell(context, v),
            HandschuhWo.koffer => _koffer(context, v),
            HandschuhWo.vor => _vor(context, v),
            HandschuhWo.nach => _nach(context, v),
            HandschuhWo.wurf => _wurfseite(context, v),
            HandschuhWo.club => Clubseite(
              vorrat: v,
              stand: context.watch<MetaStore>().handschuh,
              onZu: () => widget.club ? context.go(widget.zurueck) : _geh(HandschuhWo.anfang),
              onGegner: _zumGegner,
              onBeweise: () => _geh(HandschuhWo.beweise),
              onVerdacht: () => _geh(HandschuhWo.verdacht),
            ),
            HandschuhWo.gegner => Gegnerseite(
              vorrat: v,
              wer: _gegner!,
              stand: context.watch<MetaStore>().handschuh,
              staerke: _staerke,
              onStaerke: (s) => setState(() => _staerke = s),
              onZu: _zurueck,
              onLos: _aufDiePlanche,
              onAufgeben: () {
                _stand.wegwerfen(_stand.imClub(_gegner!.id)!.duell.nummer);
                setState(() => _d = null);
              },
            ),
            HandschuhWo.brief => Briefseite(vorrat: v, wer: _gegner!, name: _ich.name, nr: v.club.where((m) => _stand.besiegt(m.id) > 0).length, onZu: _zurueck),
            HandschuhWo.beweise => Beweisseite(vorrat: v, stand: _stand, onZu: _zurueck),
            HandschuhWo.verdacht => Verdachtseite(
              vorrat: v,
              stand: _stand,
              onZu: _zurueck,
              onRichtig: () {
                _stand.merkeGeloest();
                Klang.instanz.spiele('bunt_jubel', laut: 0.7);
                _geh(HandschuhWo.geloest);
              },
            ),
            HandschuhWo.geloest => Geschichtsseite(key: const ValueKey('hand-geloest'), vorrat: v, titel: v.meisterin.name, zeilen: v.worte('geloest'), look: v.meisterin.look, onZu: _zurueck, knopf: L.of(context).hand_letztes, onWeiter: () => _zumGegner(v.meisterin)),
            HandschuhWo.ende => Geschichtsseite(key: const ValueKey('hand-ende'), vorrat: v, titel: L.of(context).hand_ende, zeilen: [...v.worte('ende'), ...v.worte('danach')], onZu: _zurueck, knopf: L.of(context).hand_in_den_club, onWeiter: _zurueck),
            _ => _start(context, v),
          },
        );
      },
    ),
  );

  TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.3);
  TextStyle _ueber(BuildContext context) => MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15);

  Widget _start(BuildContext context, Handschuhvorrat v) {
    final l = L.of(context), st = context.watch<MetaStore>().handschuh, meine = st.duelle.where((d) => d.gegner == null).toList();
    int rang(Hausduell d) => d.dran ? 0 : (d.wirfbar ? 1 : (d.vorbei ? 3 : 2));
    final sortiert = [...meine]..sort((a, b) => rang(a) != rang(b) ? rang(a) - rang(b) : b.wann - a.wann);
    final besiegt = v.club.where((m) => st.besiegt(m.id) > 0).length;
    return Tischseite(
      key: const ValueKey('hand-start-seite'),
      titel: l.hand_titel,
      text: l.hand_unter,
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('hand-fordern'), text: l.hand_fordern, icon: Icons.back_hand_rounded, gross: true, onPressed: () => unawaited(_fordere()))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Malfeld(
              masse: const Size(400, 200),
              beschreibung: l.hand_titel,
              male: (c) {
                maleSaal(c, const Rect.fromLTWH(0, 0, 400, 225));
                maleFehdehandschuh(c, const Offset(200, 120), dreh: -0.16);
              },
            ),
          ),
          const SizedBox(height: MMass.s16),
          for (final d in sortiert.take(12))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _Duellzeile(key: ValueKey('hand-duell-${d.duell.nummer}'), duell: d, onTap: () => _oeffne(d)),
            ),
          if (sortiert.isNotEmpty) const SizedBox(height: MMass.s8),
          Bildzeile(
            key: const ValueKey('hand-club'),
            bild: SizedBox.square(dimension: 54, child: Malfeld(masse: const Size(150, 150), male: (c) => maleWappen(c, const Offset(75, 72), 1))),
            titel: v.worte('club').first,
            text: st.geloest ? l.hand_club_offen(st.clubsterne, v.club.length * 3) : (besiegt == 0 ? l.hand_club_neu : l.hand_club_text(besiegt, v.club.length - 1)),
            onTap: () => _geh(HandschuhWo.club),
          ),
          const SizedBox(height: 8),
          Bildzeile.icon(Icons.content_paste_rounded, l.hand_einloesen, l.hand_einloesen_text, key: const ValueKey('hand-einloesen'), onTap: () => unawaited(_loeseEin())),
          if (st.feinde.isNotEmpty) ...[
            const SizedBox(height: MMass.s24),
            Text(l.hand_rechnungen, style: _ueber(context)),
            const SizedBox(height: MMass.s8),
            for (final (name, f) in st.feinde.take(8))
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(children: [Expanded(child: Text(name, style: _text(context).copyWith(fontWeight: FontWeight.w700))), Text(l.hand_bilanz(f.siege, f.pleiten), style: _text(context))]),
              ),
          ],
          const SizedBox(height: MMass.s24),
          Schritte([l.hand_1, l.hand_2, l.hand_3]),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  void _oeffne(Hausduell d) => setState(() {
    _d = d;
    _gegner = null;
    _nurSchauen = false;
    _wo = HandschuhWo.duell;
  });

  Widget _kaputt(BuildContext context) {
    final l = L.of(context), neuer = _fehler == Fehlpost.neuer;
    return Tischseite(
      key: const ValueKey('hand-kaputt'),
      marke: l.hand_titel,
      titel: neuer ? l.hand_neuer : l.hand_kaputt,
      text: neuer ? l.hand_neuer_text : l.hand_kaputt_text,
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('hand-kaputt-zu'), text: l.hand_fordern, icon: Icons.back_hand_rounded, gross: true, onPressed: () => unawaited(_fordere()))],
      child: Center(child: Handschuhbild(null, breite: MRahmen.doppelseite(context) ? 260 : 190)),
    );
  }

  Widget _ankunft(BuildContext context, Handschuhvorrat v) {
    final l = L.of(context), d = _d!, breit = MRahmen.doppelseite(context), von = d.duell.wer(d.du), neu = d.duell.stand <= 3 && d.ich == 1;
    final titel = d.vorbei ? _ausgang(l, d) : (neu ? l.hand_wirft(von?.name ?? '') : l.hand_wirft_zurueck(von?.name ?? ''));
    return Tischseite(
      key: const ValueKey('hand-ankunft'),
      marke: l.hand_titel,
      titel: titel,
      text: neu ? l.hand_wirft_text : null,
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('hand-aufheben'), text: d.vorbei ? l.hand_ansehen : l.hand_aufheben, icon: Icons.back_hand_rounded, gross: true, onPressed: () => unawaited(_hebAuf()))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Einschlag(key: ValueKey(d.duell.code), duell: d.duell, hoehe: breit ? 380 : 270, beschreibung: titel),
          const SizedBox(height: MMass.s16),
          if (von != null) Sprechzeile(look: von.look, name: von.name, text: zitat(l, v.spitze(d.duell.spitze)), stimmung: PortraitStimmung.aergerlich),
          const SizedBox(height: MMass.s16),
          if (widget.post case final p?) Center(child: InDerAppOeffnen(route: '/handschuh?h=$p')),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  String _ausgang(L l, Hausduell d) {
    final x = d.duell, ich = x.siege(d.ich), du = x.siege(d.du);
    if (_nurSchauen && x.sieger != null) return l.hand_fremd_sieg(_name(x.sieger!), math.max(ich, du), math.min(ich, du));
    return x.sieger == null ? l.hand_remis(ich) : (x.sieger == d.ich ? l.hand_gewonnen(ich, du) : l.hand_verloren(du, ich));
  }

  Clubmitglied? get _mitglied => _d?.gegner == null ? null : _v!.mitglied(_d!.gegner!);

  /// In der Rüstung aus der Ecke sieht man erst nach dem Duell, wer drinsteckt.
  bool _verhuellt(Clubmitglied? m) => m != null && m.ruestung && _stand.besiegt(m.id) == 0;

  Widget _duell(BuildContext context, Handschuhvorrat v) {
    final l = L.of(context), d = _d!, x = d.duell, m = _mitglied, breit = MRahmen.doppelseite(context), andere = _name(d.du), gewonnen = x.sieger == d.ich;
    final (titel, text) = d.vorbei
        ? (_ausgang(l, d), null)
        : _nurSchauen
        ? (l.hand_fremd_titel(_name(0), _name(1)), l.hand_fremd_text)
        : d.dran
        ? (x.braucht ? (l.hand_du_waehlst, l.hand_du_waehlst_text) : (l.hand_vorgelegt(andere), l.hand_vorgelegt_text(v.waffe(x.offen!.waffe))))
        : d.wirfbar
        ? (l.hand_bereit, l.hand_bereit_text)
        : (x.b == null ? (l.hand_unterwegs, l.hand_unterwegs_text) : (l.hand_wartet(andere), l.hand_wartet_text));
    final kopf = breit ? 150.0 : 92.0;
    Widget fechter(int seite) => Fechterkopf(
      name: _name(seite),
      look: seite == d.du && m != null ? m.look : x.wer(seite)?.look,
      farbe: fechtfarben[seite],
      groesse: kopf,
      ruestung: seite == d.du && _verhuellt(m),
      stimmung: !x.vorbei || x.sieger == null ? PortraitStimmung.ruhig : (x.sieger == seite ? PortraitStimmung.freundlich : PortraitStimmung.traurig),
    );
    return Tischseite(
      key: const ValueKey('hand-duell-seite'),
      marke: m == null ? l.hand_titel : v.worte('club').first,
      titel: titel,
      text: text,
      onZu: _zurueck,
      knoepfe: [
        if (_nurSchauen)
          MKnopf(key: const ValueKey('hand-selbst'), text: l.hand_fordern, icon: Icons.back_hand_rounded, gross: true, onPressed: () => unawaited(_fordere()))
        else if (d.vorbei && m == null) ...[
          if (d.wirfbar) MKnopf(key: const ValueKey('hand-bescheid'), text: l.hand_bescheid, icon: Icons.send_rounded, gross: true, onPressed: _zumWurf),
          MKnopf(key: const ValueKey('hand-revanche'), text: l.hand_revanche, icon: Icons.replay_rounded, gross: !d.wirfbar, art: d.wirfbar ? MKnopfArt.zweit : MKnopfArt.haupt, onPressed: () => unawaited(_fordere())),
        ] else if (d.vorbei) ...[
          if (_brief && m!.platz < v.club.length - 1)
            MKnopf(key: const ValueKey('hand-zum-brief'), text: l.hand_brief_ansehen, icon: Icons.mail_rounded, gross: true, onPressed: () => _geh(HandschuhWo.brief))
          else if (_brief)
            MKnopf(key: const ValueKey('hand-zum-ende'), text: l.hand_weiter, icon: Icons.arrow_forward_rounded, gross: true, onPressed: () => _geh(HandschuhWo.ende))
          else ...[
            MKnopf(key: const ValueKey('hand-zum-club'), text: l.hand_in_den_club, art: gewonnen ? MKnopfArt.haupt : MKnopfArt.zweit, icon: Icons.shield_rounded, onPressed: () => _geh(HandschuhWo.club)),
            if (!gewonnen) MKnopf(key: const ValueKey('hand-nochmal'), text: l.hand_nochmal, icon: Icons.replay_rounded, gross: true, onPressed: _aufDiePlanche),
          ],
        ] else if (d.dran)
          MKnopf(key: const ValueKey('hand-dran'), text: x.braucht ? l.hand_waffe : l.hand_antworten, icon: Icons.back_hand_rounded, gross: true, onPressed: _dran)
        else if (d.wirfbar)
          MKnopf(key: const ValueKey('hand-werfen'), text: l.hand_werfen, icon: Icons.send_rounded, gross: true, onPressed: _zumWurf)
        else
          Builder(builder: (knopf) => MKnopf(key: const ValueKey('hand-erinnern'), text: l.hand_erinnern, art: MKnopfArt.zweit, icon: Icons.ios_share_rounded, onPressed: () => unawaited(_verschicke(knopf, nochmal: true)))),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              fechter(0),
              Expanded(child: Center(child: Handschuhbild(x, breite: breit ? 230 : 136, beschreibung: l.hand_stand(x.siege(0), x.siege(1))))),
              fechter(1),
            ],
          ),
          const SizedBox(height: MMass.s16),
          if (d.vorbei && m != null) ...[
            Sprechzeile(look: m.look, name: m.name, text: m.wort(gewonnen ? 'verliert' : 'siegt'), stimmung: gewonnen ? PortraitStimmung.traurig : PortraitStimmung.freundlich),
            const SizedBox(height: MMass.s16),
          ] else if (d.vorbei) ...[
            Sprechzeile(look: v.meisterin.look, name: v.meisterin.name, text: v.eins(x.sieger == null ? 'remis' : (gewonnen ? 'sieg' : 'pleite'), x.wurf)),
            const SizedBox(height: MMass.s16),
          ],
          for (final (i, r) in x.runden.indexed) Rundenzeile(key: ValueKey('runde-$i'), runde: r, vorrat: v, ich: d.ich),
          if (m == null && !_nurSchauen && x.b != null && _stand.feindschaft(andere) != (siege: 0, pleiten: 0, remis: 0)) ...[
            const SizedBox(height: MMass.s16),
            Text(l.hand_bilanz_gegen(andere, _stand.feindschaft(andere).siege, _stand.feindschaft(andere).pleiten), textAlign: TextAlign.center, style: _text(context)),
          ],
          if (m == null && !_nurSchauen) ...[
            const SizedBox(height: MMass.s16),
            Center(
              child: MKnopf(
                key: const ValueKey('hand-weg'),
                text: l.hand_wegwerfen,
                art: MKnopfArt.leise,
                icon: Icons.delete_outline_rounded,
                onPressed: () {
                  _stand.wegwerfen(x.nummer);
                  _geh(HandschuhWo.anfang);
                },
              ),
            ),
          ],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _koffer(BuildContext context, Handschuhvorrat v) {
    final l = L.of(context), d = _d!, m = _mitglied, kennt = m != null && _stand.besiegt(m.id) > 0;
    return Tischseite(
      key: const ValueKey('hand-koffer'),
      marke: l.hand_finger(d.duell.runden.length + 1),
      titel: l.hand_waffe,
      text: l.hand_koffer_text,
      onZu: _zurueck,
      knoepfe: const [],
      child: Padding(
        padding: const EdgeInsets.only(bottom: MMass.s24),
        child: Koffer(vorrat: v, uebrig: d.duell.uebrig, onWahl: waehle, mag: m == null ? null : (w) => _stand.kenntSchwaeche(m.id, w) ? false : (kennt && m.gut.contains(w) ? true : null)),
      ),
    );
  }

  Widget _vor(BuildContext context, Handschuhvorrat v) {
    final l = L.of(context), d = _d!, r = d.duell.offen!, m = _mitglied, breit = MRahmen.doppelseite(context), aus = d.anlauf >= Hausduell.anlaeufe, gelegt = r.von(d.du) != null;
    return Tischseite(
      key: ValueKey('hand-vor-${r.saat}'),
      marke: l.hand_finger(d.duell.runden.length),
      titel: v.waffe(r.waffe),
      text: v.anleitung(r.waffe),
      onZu: _zurueck,
      knoepfe: [
        if (aus)
          MKnopf(key: const ValueKey('hand-aufgeben'), text: l.hand_aufgeben, icon: Icons.flag_rounded, gross: true, onPressed: () => schlag(Duellrunde.weg))
        else
          MKnopf(key: const ValueKey('hand-los'), text: l.hand_los, icon: Icons.bolt_rounded, gross: true, onPressed: _los),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              gradient: const RadialGradient(center: Alignment(0, -0.1), radius: 0.8, colors: [Color(0xFF9A2C46), Color(0xFF4E1022)]),
              borderRadius: BorderRadius.circular(MMass.r6),
              border: Border.all(color: const Color(0xFFC79A4A), width: 1.6),
            ),
            child: Center(child: Waffenbild(r.waffe, groesse: breit ? 260 : 176)),
          ),
          const SizedBox(height: MMass.s16),
          if (gelegt) ...[
            Row(
              children: [
                Icon(Icons.visibility_off_rounded, color: MFarben.von(context).akzent, size: 28),
                const SizedBox(width: 12),
                Expanded(child: Text(l.hand_gelegt(_name(d.du)), style: _text(context))),
              ],
            ),
            const SizedBox(height: MMass.s12),
          ],
          if (d.anlauf > 0) ...[Text(aus ? l.hand_zu_oft : l.hand_letzter_versuch, style: _text(context).copyWith(fontWeight: FontWeight.w700)), const SizedBox(height: MMass.s12)],
          if (m != null && d.duell.runden.length == 1)
            Sprechzeile(look: m.look, name: m.name, text: m.wort('hallo'), ruestung: _verhuellt(m))
          else
            Sprechzeile(look: v.meisterin.look, name: v.meisterin.name, text: v.eins('los', r.saat)),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _nach(BuildContext context, Handschuhvorrat v) {
    final l = L.of(context), d = _d!, r = d.duell.runden[_runde], m = _mitglied, breit = MRahmen.doppelseite(context), mein = r.von(d.ich)!, s = r.sieger, andere = _name(d.du);
    final titel = !r.ganz ? (mein == Duellrunde.weg ? l.hand_weg : r.waffe.wort(l, mein)) : (s == null ? l.hand_runde_gleich : (s == d.ich ? l.hand_runde_du : (m == null ? l.hand_runde_er(andere) : l.hand_getroffen)));
    final (LookDef, LookDef) looks = (d.duell.a.look, m?.look ?? d.duell.b?.look ?? d.duell.a.look);
    final art = r.waffe.nummer, abgaben = [
      for (final seite in [s ?? 0, 1 - (s ?? 0)])
        if (r.von(seite) case final x? when x != Duellrunde.weg && (r.ganz || seite == d.ich) && (seite == d.ich || !(r.waffe == Waffe.monokel && _verhuellt(m)))) (look: seite == 0 ? looks.$1 : looks.$2, farbe: fechtfarben[seite], saat: r.saat, antwort: x),
    ];
    return Tischseite(
      key: ValueKey('hand-nach-$_runde-${d.duell.nummer}'),
      marke: '${l.hand_finger(_runde + 1)}  ·  ${v.waffe(r.waffe)}',
      titel: titel,
      text: r.ganz ? null : (d.duell.b == null ? l.hand_vorlage_offen : l.hand_vorlage(andere)),
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('hand-weiter'), text: d.vorbei ? l.hand_ausgang : (d.dran && d.duell.braucht ? l.hand_waffe : (m == null ? l.hand_werfen : l.hand_weiter)), icon: Icons.arrow_forward_rounded, gross: true, onPressed: _weiter)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (r.ganz) ...[
            Klingen(key: ValueKey('klingen-$_runde'), duell: d.duell, runde: _runde, namen: (_name(0), _name(1)), looks: looks, ruestung: _verhuellt(m)),
            const SizedBox(height: MMass.s16),
            Rundenzeile(runde: r, vorrat: v, ich: d.ich),
            const SizedBox(height: MMass.s16),
            if (m != null && s != null)
              Sprechzeile(look: m.look, name: m.name, text: m.worte(s == d.ich ? 'ach' : 'hat')[_runde % 2], stimmung: s == d.ich ? PortraitStimmung.aergerlich : PortraitStimmung.freundlich, ruestung: _verhuellt(m))
            else
              Sprechzeile(look: v.meisterin.look, name: v.meisterin.name, text: v.eins(s == null ? 'gleich' : (s == d.ich ? 'treffer' : 'daneben'), r.saat)),
            const SizedBox(height: MMass.s16),
          ],
          if (art != null && r.waffe != Waffe.glocke && abgaben.isNotEmpty) Center(child: loesung(l, art, abgaben, saat: r.saat, stufe: Waffe.stufe, einGeraet: false, breit: breit).bild) else if (!r.ganz) Center(child: Waffenbild(r.waffe, groesse: breit ? 240 : 170)),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _wurfseite(BuildContext context, Handschuhvorrat v) {
    final l = L.of(context), d = _d!, breit = MRahmen.doppelseite(context), hoch = MediaQuery.sizeOf(context).height, neu = d.duell.b == null;
    return Tischseite(
      key: const ValueKey('hand-wurf'),
      marke: l.hand_titel,
      titel: d.vorbei ? _ausgang(l, d) : (neu ? l.hand_wurf_neu : l.hand_wurf_zurueck(_name(d.du))),
      text: d.vorbei ? l.hand_wurf_ende(_name(d.du)) : (neu ? l.hand_wurf_neu_text : l.hand_wurf_text),
      onZu: _zurueck,
      knoepfe: [
        MKnopf(
          key: const ValueKey('hand-qr'),
          text: _qr ? l.hand_qr_zu : l.hand_qr,
          art: MKnopfArt.zweit,
          icon: Icons.qr_code_2_rounded,
          onPressed: () => setState(() {
            if (!_qr) _mitSpitze();
            _qr = !_qr;
          }),
        ),
        Builder(
          builder: (knopf) => MKnopf(
            key: const ValueKey('hand-wirf'),
            text: l.hand_werfen,
            icon: Icons.send_rounded,
            gross: true,
            onPressed: () => _qr || _wurf.currentState == null ? unawaited(_verschicke(knopf)) : unawaited(_wurf.currentState!.wirf()),
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_qr) ...[
            Center(child: QrBild(daten: HandschuhSeite.adresse(d.duell), semantik: l.hand_qr, groesse: breit ? 330 : 260)),
            const SizedBox(height: MMass.s12),
            Text(l.hand_qr_text, textAlign: TextAlign.center, style: _text(context)),
          ] else
            Builder(builder: (platz) => Wurfplatz(key: _wurf, duell: d.duell, hoehe: breit ? 360 : (hoch * 0.34).clamp(200, 300), hinweis: l.hand_wisch, onWeg: () => unawaited(_verschicke(platz)))),
          const SizedBox(height: MMass.s16),
          Row(
            children: [
              Expanded(child: Text(l.hand_spitze, style: _ueber(context).copyWith(fontSize: breit ? 24 : 20))),
              MKnopf(key: const ValueKey('hand-andere'), text: l.hand_andere, art: MKnopfArt.leise, icon: Icons.casino_rounded, onPressed: () => setState(_mische)),
            ],
          ),
          const SizedBox(height: MMass.s8),
          for (final i in _spitzen)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                button: true,
                selected: i == _spitze,
                child: MTipp(
                  key: ValueKey('hand-spitze-$i'),
                  onTap: () => setState(() => _spitze = i),
                  child: Opacity(
                    opacity: i == _spitze ? 1 : 0.62,
                    child: Blatt(rand: i == _spitze ? fechtfarben[d.ich] : const Color(0xFFB9AE98), child: Text(zitat(l, v.spitze(i)), style: papierschrift(context))),
                  ),
                ),
              ),
            ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}

/// Ein Duell in der Liste: gegen wen, wie es steht, wer dran ist.
class _Duellzeile extends StatelessWidget {
  const _Duellzeile({super.key, required this.duell, required this.onTap});
  final Hausduell duell;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), d = duell, x = d.duell, wer = x.wer(d.du);
    return Bildzeile(
      bild: Handschuhbild(x, breite: 52),
      titel: wer?.name ?? l.hand_unterwegs,
      text: d.vorbei
          ? (x.sieger == null ? l.hand_remis(x.siege(d.ich)) : (x.sieger == d.ich ? l.hand_gewonnen(x.siege(d.ich), x.siege(d.du)) : l.hand_verloren(x.siege(d.du), x.siege(d.ich))))
          : (d.dran ? l.hand_du_bist_dran : (d.wirfbar ? l.hand_bereit : (wer == null ? l.hand_unterwegs_text : l.hand_wartet(wer.name)))),
      gewaehlt: d.dran || d.wirfbar,
      leise: d.vorbei && !d.wirfbar,
      onTap: onTap,
    );
  }
}

/// Für einen Link, der woanders angekommen ist: hineinkopieren und aufheben.
class _Einloesen extends StatefulWidget {
  const _Einloesen();
  @override
  State<_Einloesen> createState() => _EinloesenState();
}

class _EinloesenState extends State<_Einloesen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _fertig() => Navigator.of(context).pop(_text.text);

  Future<void> _einfuegen() async {
    final t = (await Clipboard.getData('text/plain'))?.text;
    if (!mounted || t == null) return;
    setState(() => _text.text = t);
    if (Duell.codeIn(t) != null) _fertig();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context);
    return MDialogTafel(
      titel: l.hand_einloesen,
      aktionen: [
        MKnopf(key: const ValueKey('hand-einfuegen'), text: l.hand_einfuegen, art: MKnopfArt.zweit, icon: Icons.content_paste_rounded, onPressed: () => unawaited(_einfuegen())),
        MKnopf(key: const ValueKey('hand-einloesen-ok'), text: l.hand_aufheben, icon: Icons.back_hand_rounded, onPressed: _fertig),
      ],
      child: TextField(
        key: const ValueKey('hand-einloesen-feld'),
        controller: _text,
        minLines: 2,
        maxLines: 4,
        style: MSchrift.von(context).text.copyWith(color: f.papier),
        decoration: InputDecoration(hintText: l.hand_einloesen_text, filled: true, fillColor: f.flaeche),
        onSubmitted: (_) => _fertig(),
      ),
    );
  }
}
