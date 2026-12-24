import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../ermittlung/bausteine.dart';
import '../ermittlung/beweishand.dart';
import '../ermittlung/fenster.dart' show HilfeSatz;
import '../ermittlung/gespraech.dart' show Fragestreifen;
import '../ermittlung/kapitel.dart';
import '../ermittlung/laden.dart';
import '../ermittlung/stand.dart';
import '../ermittlung/zitat.dart';
import '../game/detektiv_look.dart';
import '../klang/geschichte.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/gespraechsbuehne.dart' show Bauchbinde;
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'abzeichen.dart';
import 'gericht_bilder.dart';
import 'schattenriss.dart';
import 'verhandlung.dart';

/// „Vor Gericht“: Nach einer gelösten Akte hören zwölf Geschworene nur halbe Sätze. Wer sie ergänzt,
/// die richtigen Zeugen das Richtige fragt und am Ende den passenden Ton trifft, gibt ihnen Gesichter.
class GerichtSeite extends StatefulWidget {
  const GerichtSeite({super.key, required this.akte});
  final String akte;

  @override
  State<GerichtSeite> createState() => _GerichtSeiteState();
}

class _GerichtSeiteState extends State<GerichtSeite> {
  late final MetaStore _meta = context.read<MetaStore>();
  Verhandlung? _v;
  late LookDef _ich;
  late Prozess _p;
  bool _zu = false;

  /// Was gerade gesprochen wird und was danach geschieht.
  List<Zeile>? _lesung;
  VoidCallback? _danach;
  int _nr = 0;

  /// Der eben ergänzte Satz; er bleibt liegen, bis man weitergeht.
  ({HalberSatz satz, Ergaenzung mit})? _ergaenzt;

  /// Was die Anklage zum falschen Beweis sagt.
  String? _spott;
  Zeuge? _zeuge;

  /// Erst sehen, wer sich umgedreht hat, dann weiter.
  bool _halt = false, _vorbei = false;
  List<Stuhl> _neu = const [];
  Stuhl? _weg, _schau;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final da = (await Verhandlung.vorladungen()).where((x) => x.akte == widget.akte && _meta.ermittlungFertig(x.nach) != null).isNotEmpty;
    final v = da ? await Verhandlung.laden(_meta, widget.akte) : null;
    if (v != null) {
      final kanon = (await Ermittlungen.ort(widget.akte)).kanon;
      _ich = detektivLook(kanon.figur((kanon.figurenJson['detektiv'] as Map)['id'] as String)!, null);
    }
    if (!mounted) return;
    setState(() {
      _zu = v == null;
      _v = v;
    });
    if (v != null) _eroeffne(_meta.prozess(widget.akte));
  }

  void _eroeffne(Map<String, Object?>? stand) {
    _p = Prozess(_v!, stand: stand);
    _vorbei = false;
    _neu = const [];
    _weg = _schau = null;
    _p.frisch ? _lies([...?_v!.szenen['auftakt'], ...?_v!.szenen['regeln']], _geheWeiter) : _geheWeiter();
  }

  void _lies(List<Zeile> zeilen, VoidCallback danach) {
    if (zeilen.isEmpty) return danach();
    setState(() {
      _nr++;
      _lesung = zeilen;
      _danach = danach;
    });
  }

  void _gelesen() {
    final danach = _danach;
    setState(() => _lesung = _danach = null);
    danach?.call();
  }

  /// Schlägt auf, was als Nächstes dran ist.
  void _geheWeiter() {
    setState(() {
      _ergaenzt = null;
      _spott = null;
      _halt = false;
    });
    switch (_p.teil) {
      case Prozessteil.halbe:
        _lies(_p.satz.auftakt, () {});
      case Prozessteil.zeugen:
        if (_p.gerufen.isEmpty) _lies(_v!.szenen['zeugen']!, () {});
      case Prozessteil.schluss:
        if (_p.gesagt.isEmpty) _lies(_v!.szenen['schluss']!, () {});
      case Prozessteil.urteil:
        _lies([...?_v!.szenen['letztes'], ..._p.urteil.zeilen], _urteile);
    }
  }

  void _merke() => _meta.merkeProzess(widget.akte, _p.stand);

  void _urteile() {
    final n = _p.gewonnen.length;
    _meta.merkeProzess(widget.akte, null, stuehle: n);
    if (n == _v!.stuehle.length) _meta.setzeGeschichte(Abzeichen.gericht.tat);
    Kapitelton.sterne(n == _v!.stuehle.length ? 3 : (n * 3 >= _v!.stuehle.length * 2 ? 2 : 1));
    setState(() {
      _vorbei = true;
      _neu = const [];
      _weg = null;
    });
  }

  void _lege(String fakt) {
    final satz = _p.satz;
    final r = _p.lege(fakt);
    _merke();
    if (r.antwort case final a?) {
      a.stark ? Kapitelton.haelfte() : Kapitelton.treffer();
      return setState(() {
        _ergaenzt = (satz: satz, mit: a);
        _spott = null;
        _zeigeStuehle(r.neu, null);
      });
    }
    Kapitelton.daneben();
    if (r.vorbei) return _lies([Zeile(satz.falsch, wer: 'anklage'), Zeile(L.of(context).gericht_weitergeht)], _geheWeiter);
    setState(() => _spott = satz.falsch);
  }

  void _zeigeStuehle(List<Stuhl> neu, Stuhl? weg) {
    _neu = neu;
    _weg = weg;
    _schau = null;
  }

  /// Nach einer Frage oder einem Satz: Wer sich bewegt hat, dreht sich vor aller Augen um.
  void _bewege(({Stuhl? neu, Stuhl? weg}) r, Prozessteil teil) {
    _merke();
    if (r.neu != null) Kapitelton.treffer();
    if (r.weg != null) Kapitelton.daneben();
    setState(() {
      _zeuge = null;
      _zeigeStuehle([?r.neu], r.weg);
      _halt = _p.teil != teil;
    });
  }

  void _rufe(Zeuge z) => _lies(z.auftakt, () => z.fragen.isEmpty ? _bewege(_p.frage(z, null), Prozessteil.zeugen) : setState(() => _zeuge = z));
  void _frage(Zeuge z, Zeugenfrage f) => _lies([Zeile(f.text, wer: 'ich'), ...f.zeilen], () => _bewege(_p.frage(z, f), Prozessteil.zeugen));
  void _sage(int i) => _lies([Zeile(_v!.saetze[i].text, wer: 'ich'), ..._v!.saetze[i].zeilen], () => _bewege(_p.sage(i), Prozessteil.schluss));

  void _raus() => context.canPop() ? context.pop() : context.go(Routes.geschichteTeil(widget.akte));

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final v = _v;
    if (v == null) {
      return Scaffold(body: MRahmen(titel: l.gericht_titel, untertitel: _zu ? l.gericht_zu : l.abend_laedt, aktionen: [MKnopf(text: l.gericht_zurueck, onPressed: _raus)], child: const SizedBox.shrink()));
    }
    return KapitelMusik(
      akte: v.akte,
      szene: _vorbei || _p.frisch && _lesung != null ? Kapitelszene.titel : Kapitelszene.verhoer,
      druck: _p.teil == Prozessteil.schluss ? 0.6 : 0.2,
      child: Material(
        color: const Color(0xFF14100D),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Mit jedem überzeugten Stuhl rückt das Licht ein Stück weiter.
            RepaintBoundary(
              child: TweenAnimationBuilder(
                tween: Tween<double>(end: _p.gewonnen.length.toDouble()),
                duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 1600),
                curve: Curves.easeInOutCubic,
                builder: (_, stand, _) => CustomPaint(painter: Gerichtssaal(art: Saalart.values.byName(v.saal), stand: stand)),
              ),
            ),
            // Während jemand spricht, wartet der Saal, wie er ist.
            Offstage(
              offstage: _lesung != null,
              child: ExcludeFocus(excluding: _lesung != null, child: MFokusFang(onZurueck: _raus, child: _saal(context, v))),
            ),
            if (_lesung case final zeilen?)
              Lesung(
                key: ValueKey(_nr),
                marke: v.titel,
                zeilen: zeilen,
                sprecher: (wer) => v.leute[wer],
                ich: (name: l.ermittlung_du, rolle: '', look: _ich),
                onFertig: _gelesen,
              ),
          ],
        ),
      ),
    );
  }

  Widget _saal(BuildContext context, Verhandlung v) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    final platz = MediaQuery.sizeOf(context).height >= 640 && MediaQuery.textScalerOf(context).scale(10) <= 13 && !MediaQuery.accessibleNavigationOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final seite = breit ? 56.0 : MMass.s16;
        final weite = math.min(box.maxWidth - 2 * seite, 1240.0);
        final kopf = Padding(
          padding: EdgeInsets.fromLTRB(seite, rand.top + (breit ? 18 : 6), breit ? 16 : 6, breit ? 12 : 6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(header: true, child: Text(v.titel, maxLines: platz ? 1 : 3, overflow: TextOverflow.ellipsis, style: s.titel.copyWith(fontSize: breit ? 38 : 23, height: 1.1))),
                    Text('${_punkt(l)}${l.gericht_stuehle(_p.gewonnen.length)}', style: s.marke.copyWith(fontSize: breit ? 17 : 14.5)),
                  ],
                ),
              ),
              ZuKnopf(onZu: _raus),
            ],
          ),
        );
        final bank = Center(
          child: Geschworenenbank(
            stuehle: v.stuehle,
            gewonnen: _p.gewonnen,
            gewaehlt: _schau?.id,
            breite: weite,
            spalten: breit ? 12 : 6,
            onTap: (x) {
              Haptics.selection();
              setState(() => _schau = _schau?.id == x.id ? null : x);
            },
          ),
        );
        final zeile = Padding(
          padding: EdgeInsets.fromLTRB(seite, 8, seite, breit ? 12 : 8),
          child: Semantics(liveRegion: true, child: _stuhlzeile(context, breit)),
        );
        if (!platz) return RollFlaeche(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [kopf, bank, zeile, _inhalt(context, v, breit: breit, platz: false, seite: seite), SizedBox(height: rand.bottom + MMass.s24)]));
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [kopf, bank, zeile, Expanded(child: _inhalt(context, v, breit: breit, platz: true, seite: seite))]);
      },
    );
  }

  String _punkt(L l) {
    if (_p.teil != Prozessteil.halbe && _ergaenzt == null) return '';
    return '${l.gericht_punkt(math.min(_p.runde + (_ergaenzt == null ? 1 : 0), _v!.halbe.length), _v!.halbe.length)} · ';
  }

  /// Unter der Bank steht, wer sich gerade bewegt hat oder wen man angetippt hat.
  Widget _stuhlzeile(BuildContext context, bool breit) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final stil = s.text.copyWith(fontSize: breit ? 19 : 16, height: 1.25);
    final wer = _schau;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: breit ? 28 : 42),
      child: Align(
        alignment: breit ? Alignment.center : Alignment.centerLeft,
        child: Text.rich(
          TextSpan(children: [
            if (wer != null) ...[
              TextSpan(text: '${wer.name}. ', style: TextStyle(color: f.akzentHell)),
              TextSpan(text: '${wer.text} '),
              TextSpan(text: traut(l, wer), style: TextStyle(color: f.papierLeise)),
            ] else ...[
              for (final n in _neu) TextSpan(text: '${l.gericht_gewonnen(n.name)} ', style: TextStyle(color: f.akzentHell)),
              if (_weg case final w?) TextSpan(text: l.gericht_verloren(w.name), style: TextStyle(color: f.papierLeise)),
            ],
          ]),
          // Im Saal wird es mit jedem Stuhl heller; der Satz muss trotzdem lesbar bleiben.
          style: stil.copyWith(shadows: const [Shadow(color: Color(0xE6000000), blurRadius: 3), Shadow(color: Color(0xCC000000), blurRadius: 12)]),
        ),
      ),
    );
  }

  Widget _inhalt(BuildContext context, Verhandlung v, {required bool breit, required bool platz, required double seite}) {
    final l = L.of(context);
    final teil = _ergaenzt != null ? Prozessteil.halbe : _p.teil;
    if (_vorbei) return _Urteilsspruch(v: v, p: _p, beste: _meta.stuehle(v.akte) ?? 0, breit: breit, onNochmal: () => _eroeffne(null), onZurueck: _raus);
    if (_halt) return _rolle(platz, seite, breit, [Center(child: MKnopf(key: const ValueKey('gericht-weiter'), text: l.ermittlung_weiter, icon: Icons.chevron_right_rounded, onPressed: _geheWeiter))]);
    switch (teil) {
      case Prozessteil.halbe:
        return _Beweisfuehrung(
          key: ValueKey('punkt-${_ergaenzt?.satz.id ?? _p.satz.id}'),
          satz: _ergaenzt?.satz ?? _p.satz,
          mit: _ergaenzt?.mit,
          hand: _p.hand,
          anklage: v.leute['anklage'],
          spott: _spott,
          hilfe: _p.hilfe,
          breit: breit,
          platz: platz,
          seite: seite,
          onLege: _lege,
          onHilfe: () {
            _p.hilfGelesen();
            _merke();
            setState(() {});
          },
          onWeiter: () => _lies(_ergaenzt!.mit.zeilen, _geheWeiter),
        );
      case Prozessteil.zeugen:
        if (_zeuge case final z?) return _Zeugenstand(z: z, wer: v.leute[z.person]!, breit: breit, platz: platz, seite: seite, onFrage: (f) => _frage(z, f));
        return _rolle(platz, seite, breit, [
          _aufgabe(context, l.gericht_zeugen(v.aufrufe - _p.gerufen.length), breit),
          _Zeugenliste(v: v, gerufen: _p.gerufen, breit: breit, onRufe: _rufe),
        ]);
      case Prozessteil.schluss:
        // Immer dieselbe Reihenfolge, aber nicht die aus der Datei: Da stehen die falschen am Schluss.
        final folge = [for (var i = 0; i < v.saetze.length; i++) i]..shuffle(math.Random(7));
        return _rolle(platz, seite, breit, [
          _aufgabe(context, l.gericht_saetze(Verhandlung.schluss - _p.gesagt.length), breit),
          for (final i in folge)
            if (!_p.gesagt.contains(i))
              Padding(
                padding: EdgeInsets.only(bottom: breit ? 12 : 9),
                child: Fragestreifen(key: ValueKey('schluss-$i'), text: zitat(l, v.saetze[i].text), gefragt: false, breit: breit, onSchau: (_) {}, onTap: () => _sage(i)),
              ),
        ]);
      case Prozessteil.urteil:
        return const SizedBox.shrink();
    }
  }
}

Widget _rolle(bool platz, double seite, bool breit, List<Widget> kinder) {
  final inhalt = Padding(
    padding: EdgeInsets.fromLTRB(seite, breit ? 16 : 4, seite, MMass.s24),
    child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1000), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: kinder))),
  );
  return platz ? SafeArea(top: false, child: RollFlaeche(child: inhalt)) : inhalt;
}

Widget _aufgabe(BuildContext context, String text, bool breit) => Padding(
      padding: const EdgeInsets.only(bottom: MMass.s12),
      child: Text(text, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 26 : 20)),
    );

/// Halber Satz, Beweise in der Hand: ziehen oder antippen und vorlegen.
class _Beweisfuehrung extends StatefulWidget {
  const _Beweisfuehrung({super.key, required this.satz, this.mit, required this.hand, this.anklage, this.spott, required this.hilfe, required this.breit, required this.platz, required this.seite, required this.onLege, required this.onHilfe, required this.onWeiter});
  final HalberSatz satz;
  final Ergaenzung? mit;
  final List<Fakt> hand;
  final Sprecher? anklage;
  final String? spott;
  final bool hilfe, breit, platz;
  final double seite;
  final ValueChanged<String> onLege;
  final VoidCallback onHilfe, onWeiter;

  @override
  State<_Beweisfuehrung> createState() => _BeweisfuehrungState();
}

class _BeweisfuehrungState extends State<_Beweisfuehrung> with SingleTickerProviderStateMixin {
  /// Die Kartenreihe kennt nur Kapitel, also liegen die Beweise in einem leeren.
  static final _mappe = Kapitel(const {'format': 'ermittlung/1', 'id': 'gericht', 'akte': 'gericht', 'nr': 1, 'titel': '', 'untertitel': '', 'minuten': 1, 'start': [0, 0]});
  ErmittlungsStand _legeAus() => ErmittlungsStand(_mappe, mitgebracht: {for (final f in widget.hand) f.id: f});
  late var _hand = _legeAus();

  late final _flug = AnimationController(vsync: this)..addListener(_fliege);
  final _ort = ValueNotifier<({Offset mitte, double neigung, double groesse})>((mitte: Offset.zero, neigung: 0, groesse: 1));
  final _blatt = GlobalKey();
  final _blick = ValueNotifier<Offset?>(null);
  String? _karte, _gezogen;
  bool _ueber = false, _gibt = false;
  Offset _griff = Offset.zero, _von = Offset.zero, _nach = Offset.zero;
  late var _start = _ort.value;

  @override
  void didUpdateWidget(_Beweisfuehrung alt) {
    super.didUpdateWidget(alt);
    if (alt.hand.length != widget.hand.length) _hand = _legeAus();
    if (alt.spott != widget.spott || widget.mit != null) _karte = null;
  }

  @override
  void dispose() {
    _flug.dispose();
    _ort.dispose();
    _blick.dispose();
    super.dispose();
  }

  Offset _lokal(Offset global) => (context.findRenderObject()! as RenderBox).globalToLocal(global);

  void _hebe(String id, Offset finger, Offset mitte) {
    if (_gibt || widget.mit != null) return;
    _flug.stop();
    _von = _lokal(mitte);
    _griff = _von - _lokal(finger);
    _ort.value = (mitte: _von, neigung: 0, groesse: 1.05);
    Haptics.light();
    setState(() => _gezogen = id);
  }

  void _ziehe(Offset finger, Offset delta) {
    if (_gezogen == null || _gibt || !mounted) return;
    final wo = _lokal(finger), groesse = (context.findRenderObject()! as RenderBox).size;
    _ort.value = (mitte: wo + _griff, neigung: (_ort.value.neigung * 0.8 + delta.dx * 0.012).clamp(-0.28, 0.28), groesse: 1.05);
    _blick.value = Offset(((wo.dx - groesse.width * 0.8) / 400).clamp(-1.1, 1.1), ((wo.dy - groesse.height * 0.4) / 300).clamp(-0.5, 1));
    final feld = _blatt.currentContext?.findRenderObject();
    bool unter(Offset p) => feld is RenderBox && (Offset.zero & feld.size).inflate(8).contains(feld.globalToLocal(p));
    final ueber = unter(finger) || unter(finger + const Offset(0, -46));
    if (ueber == _ueber) return;
    if (ueber) Haptics.selection();
    setState(() => _ueber = ueber);
  }

  void _lass(Velocity v) {
    if (_gezogen == null || _gibt || !mounted) return;
    _blick.value = null;
    _ueber ? _knalle() : _fliegeNach(_von, 260);
  }

  void _knalle() {
    final feld = _blatt.currentContext!.findRenderObject()! as RenderBox;
    _gibt = true;
    Klang.instanz.spiele('karte');
    _fliegeNach(_lokal(feld.localToGlobal(feld.size.bottomCenter(const Offset(0, -30)))), 190);
  }

  void _fliegeNach(Offset nach, int ms) {
    _nach = nach;
    _start = _ort.value;
    _flug
      ..duration = MBewegung.ruhig(context) ? Duration.zero : Duration(milliseconds: ms)
      ..forward(from: 0).whenComplete(_gelandet);
  }

  void _fliege() {
    final t = (_gibt ? Curves.easeInCubic : Curves.easeOutCubic).transform(_flug.value);
    _ort.value = (mitte: Offset.lerp(_start.mitte, _nach, t)!, neigung: _start.neigung * (1 - t), groesse: _start.groesse + ((_gibt ? 0.72 : 1) - _start.groesse) * t);
  }

  void _gelandet() {
    if (!mounted) return;
    final id = _gezogen, gibt = _gibt;
    setState(() {
      _gibt = _ueber = false;
      _gezogen = null;
    });
    if (!gibt || id == null) return;
    Haptics.medium();
    widget.onLege(id);
  }

  void _nimm(String id) {
    if (widget.mit != null) return;
    Klang.instanz.spiele('karte', laut: 0.4);
    setState(() => _karte = _karte == id ? null : id);
  }

  void _spiele(String id) {
    if (_gibt) return;
    if (!widget.platz) return widget.onLege(id);
    final groesse = (context.findRenderObject()! as RenderBox).size;
    _ort.value = (mitte: Offset(groesse.width / 2, groesse.height - 40), neigung: 0, groesse: 1);
    setState(() {
      _gezogen = id;
      _ueber = true;
    });
    _knalle();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = widget.breit, mit = widget.mit, seite = widget.seite;
    final karte = _karte == null ? null : _hand.fakt(_karte!);
    final blatt = Padding(
      padding: EdgeInsets.fromLTRB(seite, 8, seite, 0),
      child: Schnittblatt(key: _blatt, satz: widget.satz.satz, rest: mit?.rest, wartet: _gezogen != null, getroffen: _ueber, breit: breit),
    );
    final spott = widget.spott;
    final unter = Padding(
      padding: EdgeInsets.fromLTRB(seite, MMass.s12, seite, MMass.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (mit == null) ...[
            AnimatedSwitcher(
              duration: MBewegung.schnell(context),
              layoutBuilder: mBlendstapel,
              child: SizedBox(
                key: ValueKey('${karte?.id}|$spott'),
                width: double.infinity,
                child: karte == null && spott != null
                    ? Semantics(
                        liveRegion: true,
                        child: Text.rich(
                          TextSpan(children: [TextSpan(text: '${widget.anklage?.name ?? ''}: ', style: TextStyle(color: f.akzentHell)), TextSpan(text: zitat(l, spott))]),
                          style: s.erzaehler.copyWith(fontSize: breit ? 21 : 17.5, height: 1.25),
                        ),
                      )
                    : Text(
                        karte == null ? l.gericht_aufgabe : (karte.text.isEmpty ? karte.titel : karte.text),
                        maxLines: widget.platz ? (breit ? 4 : 3) : null,
                        overflow: widget.platz ? TextOverflow.ellipsis : null,
                        style: s.text.copyWith(fontSize: breit ? 19 : 16, height: 1.28, color: karte == null ? f.papierLeise : f.papier),
                      ),
              ),
            ),
            if (widget.hilfe) HilfeSatz(widget.satz.hilfe),
            const SizedBox(height: MMass.s8),
          ],
          Wrap(
            spacing: MMass.s8,
            runSpacing: MMass.s8,
            children: [
              if (mit != null)
                MKnopf(key: const ValueKey('gericht-weiter'), text: l.ermittlung_weiter, icon: Icons.chevron_right_rounded, onPressed: widget.onWeiter)
              else ...[
                if (karte != null) MKnopf(key: const ValueKey('gericht-vorlegen'), text: l.gericht_vorlegen, onPressed: () => _spiele(karte.id)),
                if (!widget.hilfe) MKnopf(key: const ValueKey('gericht-hilfe'), text: l.ermittlung_hilfe, art: MKnopfArt.leise, onPressed: widget.onHilfe),
              ],
            ],
          ),
        ],
      ),
    );
    if (!widget.platz) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          blatt,
          unter,
          if (mit == null)
            for (final k in _hand.notizbuch.reversed)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: seite),
                child: WahlZeile(k.titel, key: ValueKey('karte-${k.id}'), icon: faktZeichen(k.art), unter: k.text.isEmpty ? null : k.text, gewaehlt: _karte == k.id, onTap: () => _nimm(k.id)),
              ),
        ],
      );
    }
    final rand = MediaQuery.paddingOf(context);
    final mass = breit ? 1.02 : 0.9;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth, h = box.maxHeight;
        final hand = (breit ? 168.0 : (h * 0.27).clamp(88.0, 142.0)) + rand.bottom;
        final figur = breit ? math.min(h * 0.86, w * 0.36) : math.min(h * 0.42, w * 0.56);
        final look = widget.anklage?.look;
        return Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            if (look != null)
              Positioned(
                right: breit ? w * 0.05 : -figur * 0.08,
                bottom: breit ? hand * 0.5 : hand * 0.72,
                width: figur,
                height: figur,
                child: ExcludeSemantics(
                  child: LebendesPortrait(look: look, size: figur, stimmung: mit != null ? PortraitStimmung.erschrocken : (spott != null ? PortraitStimmung.freundlich : PortraitStimmung.ruhig), spricht: false, schaut: _blick, kante: sprecherFarbe(look), accent: sprecherFarbe(look)),
                ),
              ),
            Positioned(
              left: 0,
              top: 0,
              width: breit ? w * 0.62 : w,
              bottom: hand + 4,
              child: RollFlaeche(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [blatt, unter])),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: hand,
              child: AnimatedOpacity(
                duration: MBewegung.schnell(context),
                opacity: mit != null ? 0.35 : (_gezogen == null ? 1 : 0.55),
                child: Beweishand(stand: _hand, sprecher: (_) => null, mass: mass, gewaehlt: _karte, gezogen: _gezogen, onTippen: _nimm, onHeben: _hebe, onZiehen: _ziehe, onLassen: _lass),
              ),
            ),
            if (_gezogen case final id? when _hand.fakt(id) != null)
              IgnorePointer(
                child: ValueListenableBuilder(
                  valueListenable: _ort,
                  child: Handkarte(_hand.fakt(id)!, stand: _hand, herkunft: const {}, sprecher: (_) => null, mass: mass, hell: true),
                  builder: (context, o, kind) => Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: o.mitte.dx - 78 * mass,
                        top: o.mitte.dy - Handkarte.hoehe(_hand.fakt(id)!, const {}, mass) / 2,
                        child: Transform.rotate(angle: o.neigung, child: Transform.scale(scale: o.groesse, child: kind)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Wen man aufrufen kann: Gesichter, wie sie auf den Bänken sitzen.
class _Zeugenliste extends StatelessWidget {
  const _Zeugenliste({required this.v, required this.gerufen, required this.breit, required this.onRufe});
  final Verhandlung v;
  final List<String> gerufen;
  final bool breit;
  final ValueChanged<Zeuge> onRufe;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    return LayoutBuilder(
      builder: (context, box) {
        final spalten = MediaQuery.textScalerOf(context).scale(10) > 15 ? 2 : 3;
        final b = (box.maxWidth - (spalten - 1) * 12) / spalten, bild = math.min(b, breit ? 170.0 : 104.0);
        return Wrap(
          spacing: 12,
          runSpacing: breit ? 18 : 12,
          children: [
            for (final z in v.zeugen)
              () {
                final war = gerufen.contains(z.person);
                return Semantics(
                  button: !war,
                  enabled: !war,
                  label: '${z.name}. ${z.rolle}',
                  excludeSemantics: true,
                  onTap: war ? null : () => onRufe(z),
                  child: Opacity(
                    opacity: war ? 0.35 : 1,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        key: ValueKey('zeuge-${z.person}'),
                        onTap: war ? null : () => onRufe(z),
                        child: SizedBox(
                          width: b,
                          child: Column(
                            children: [
                              DecoratedBox(
                                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF5A3A22), width: 7))),
                                child: switch (v.leute[z.person]) {
                                  final p? => Portrait(look: p.look, size: bild, background: false),
                                  // Von manchen kennt man nur den Umriss.
                                  null => SizedBox.square(dimension: bild, child: Center(child: Schattenriss(wer: z.person, breite: bild * 0.72))),
                                },
                              ),
                              const SizedBox(height: 6),
                              Text(z.name, textAlign: TextAlign.center, style: s.text.copyWith(fontSize: breit ? 20 : 16, height: 1.15, color: f.papier)),
                              Text(z.rolle, textAlign: TextAlign.center, style: s.leise.copyWith(fontSize: breit ? 16 : 14, height: 1.2)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }(),
          ],
        );
      },
    );
  }
}

/// Im Zeugenstand: ein Gesicht und eine einzige Frage.
class _Zeugenstand extends StatelessWidget {
  const _Zeugenstand({required this.z, required this.wer, required this.breit, required this.platz, required this.seite, required this.onFrage});
  final Zeuge z;
  final Sprecher wer;
  final bool breit, platz;
  final double seite;
  final ValueChanged<Zeugenfrage> onFrage;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final farbe = sprecherFarbe(wer.look);
    final fragen = _rolle(platz, seite, breit, [
      Bauchbinde(name: z.name, dazu: z.rolle, farbe: farbe),
      const SizedBox(height: MMass.s12),
      _aufgabe(context, l.gericht_frage, breit),
      for (final x in z.fragen)
        Padding(
          padding: EdgeInsets.only(bottom: breit ? 12 : 9),
          child: Fragestreifen(key: ValueKey('frage-${x.id}'), text: zitat(l, x.text), gefragt: false, breit: breit, onSchau: (_) {}, onTap: () => onFrage(x)),
        ),
    ]);
    Widget figur(double groesse) => ExcludeSemantics(child: LebendesPortrait(look: wer.look, size: groesse, stimmung: PortraitStimmung.ruhig, spricht: false, kante: farbe, accent: farbe));
    if (!platz) return Column(children: [Center(child: figur(180)), fragen]);
    return LayoutBuilder(
      builder: (context, box) => breit
          ? Row(children: [Expanded(flex: 11, child: Align(alignment: Alignment.bottomCenter, child: figur(math.min(box.maxHeight, box.maxWidth * 0.42)))), Expanded(flex: 13, child: Center(child: fragen))])
          : Column(children: [figur(math.min(box.maxHeight * 0.42, box.maxWidth * 0.8)), Expanded(child: fragen)]),
    );
  }
}

class _Urteilsspruch extends StatelessWidget {
  const _Urteilsspruch({required this.v, required this.p, required this.beste, required this.breit, required this.onNochmal, required this.onZurueck});
  final Verhandlung v;
  final Prozess p;
  final int beste;
  final bool breit;
  final VoidCallback onNochmal, onZurueck;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final n = p.gewonnen.length;
    final look = v.leute[v.angeklagt]!.look, farbe = sprecherFarbe(look);
    final bild = breit ? 250.0 : 190.0;
    return SafeArea(
      top: false,
      child: RollFlaeche(
        padding: EdgeInsets.fromLTRB(MMass.s20, breit ? 20 : 8, MMass.s20, MMass.s24),
        child: Column(
          children: [
            // Um wen es die ganze Zeit ging.
            SizedBox(
              width: double.infinity,
              height: bild,
              child: Center(
                child: ExcludeSemantics(
                  child: LebendesPortrait(look: look, size: bild, stimmung: n == v.stuehle.length ? PortraitStimmung.freundlich : (n >= 8 ? PortraitStimmung.ruhig : PortraitStimmung.traurig), spricht: false, kante: farbe, accent: farbe),
                ),
              ),
            ),
            const SizedBox(height: MMass.s12),
            Text(p.urteil.titel, textAlign: TextAlign.center, style: s.titel.copyWith(fontSize: breit ? 64 : 36, height: 1.05)),
            const SizedBox(height: MMass.s12),
            Text(l.gericht_stuehle(n), textAlign: TextAlign.center, style: s.ueberschrift.copyWith(color: f.akzentHell, fontSize: breit ? 30 : 22)),
            if (beste > n) Text(l.gericht_beste(beste), textAlign: TextAlign.center, style: s.leise.copyWith(fontSize: 17)),
            const SizedBox(height: MMass.s24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: MMass.s12,
              runSpacing: MMass.s12,
              children: [
                MKnopf(key: const ValueKey('gericht-zurueck'), text: l.gericht_zurueck, onPressed: onZurueck),
                MKnopf(key: const ValueKey('gericht-nochmal'), text: l.gericht_nochmal, art: MKnopfArt.zweit, onPressed: onNochmal),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
