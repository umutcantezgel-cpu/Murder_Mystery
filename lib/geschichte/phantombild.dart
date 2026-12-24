import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../ermittlung/laden.dart';
import '../ermittlung/zitat.dart';
import '../game/scene/figur_rig.dart' show FigurAussehen;
import '../game/scene/figure_painter.dart' show FigureLook, aussehenAus;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'abzeichen.dart';
import 'kartei.dart';

/// Ein Gesicht, das gesucht ist: für jeden der vier Streifen die Bilder zur Auswahl und das richtige darin.
typedef Phantomgesicht = ({Karteikarte wer, List<List<LookDef>> streifen, List<int> richtig});

/// Die Regeln des Phantombilds.
abstract final class Phantombild {
  /// Gesichter je Runde.
  static const gesichter = 5;

  /// Bilder je Streifen.
  static const auswahl = 5;

  /// So viele Leute muss man kennen, damit sich die Streifen mischen lassen.
  static const mindestens = 8;

  /// Hier sitzen die Augen, als Anteil der Bildbreite.
  static const augen = 0.46;

  /// Schnitte zwischen den Streifen: Haar, Augen, Mund, Kleidung.
  static const schnitte = [0.0, 0.385, 0.535, 0.69, 1.0];

  static FigurAussehen _aussehen(LookDef l) => aussehenAus(FigureLook.fromLook(l));

  /// Sehen zwei Leute auf dem Streifen [i] deutlich verschieden aus?
  static bool verschieden(LookDef a, LookDef b, int i) {
    final x = _aussehen(a), y = _aussehen(b);
    bool farbe(Color p, Color q, [double ab = 0.16]) => (p.r - q.r).abs() + (p.g - q.g).abs() + (p.b - q.b).abs() > ab * 2;
    return switch (i) {
      0 => x.hut != y.hut || x.frisur != y.frisur || farbe(x.haar, y.haar) || (x.hut != 'none' && farbe(x.hutFarbe, y.hutFarbe)),
      1 => x.brille != y.brille || x.weiblich != y.weiblich || farbe(x.haut, y.haut, 0.13),
      2 => x.bart != y.bart || x.weiblich != y.weiblich || farbe(x.haut, y.haut, 0.13) || (x.bart > 0 && farbe(x.haar, y.haar)),
      _ => farbe(x.mantel, y.mantel) || x.kleid != y.kleid || x.schal != y.schal,
    };
  }

  /// Mischt eine Runde aus den Leuten der Akte [reihe]; reichen sie nicht, kommen andere Akten dazu.
  /// `null`, solange man zu wenige kennt.
  static Future<List<Phantomgesicht>?> mische(MetaStore m, String reihe, {math.Random? zufall}) async {
    final leute = await bekannte(m, reihe);
    return leute == null ? null : rundeAus(leute, zufall ?? math.Random());
  }

  /// Wen man aus [reihe] kennt, notfalls aus anderen Akten aufgefüllt; `null`, wenn es zu wenige sind.
  /// Liest alle gespielten Kapitel der Akte, einmal reicht für beliebig viele Runden.
  static Future<List<Karteikarte>?> bekannte(MetaStore m, String reihe) async {
    final alle = await Ermittlungen.verzeichnis();
    final reihen = {reihe, ...{for (final k in Kartei.gespielt(m, alle.kapitel)) Kartei.reiheVon(k)}.toList().reversed};
    final leute = <String, Karteikarte>{};
    for (final r in reihen) {
      for (final k in await Kartei.laden(m, r)) {
        leute.putIfAbsent(k.wer.name, () => k);
      }
      if (leute.length >= mindestens) break;
    }
    return leute.length < mindestens ? null : leute.values.toList();
  }

  static List<Phantomgesicht> rundeAus(List<Karteikarte> leute, math.Random w) =>
      [for (final k in (leute.toList()..shuffle(w)).take(gesichter)) _gesicht(k, leute, w)];

  static Phantomgesicht _gesicht(Karteikarte wer, List<Karteikarte> pool, math.Random w) {
    final streifen = <List<LookDef>>[], richtig = <int>[];
    for (var i = 0; i < 4; i++) {
      final da = [wer.wer.look];
      final andere = [for (final k in pool.toList()..shuffle(w)) if (verschieden(wer.wer.look, k.wer.look, i)) k.wer.look];
      // Erst Bilder, die sich alle unterscheiden, dann notfalls ähnliche; das richtige bleibt eindeutig.
      for (final eigen in const [true, false]) {
        for (final x in andere) {
          if (da.length < auswahl && !da.contains(x) && (!eigen || da.every((y) => verschieden(x, y, i)))) da.add(x);
        }
      }
      da.shuffle(w);
      streifen.add(da);
      richtig.add(da.indexOf(wer.wer.look));
    }
    return (wer: wer, streifen: streifen, richtig: richtig);
  }
}

/// Öffnet eine Runde über der Seite.
Future<void> zeigePhantombild(BuildContext context, MetaStore meta, String reihe) {
  final farben = Theme.of(context);
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      transitionDuration: MBewegung.normal(context),
      pageBuilder: (seite, _, _) => Theme(data: farben, child: PhantombildSeite(meta: meta, reihe: reihe, onZu: () => Navigator.of(seite).pop())),
      transitionsBuilder: (_, auf, _, kind) => FadeTransition(opacity: auf, child: kind),
    ),
  );
}

const _papier = [Color(0xFFE9E2D2), Color(0xFFE1D9C7), Color(0xFFECE6D8), Color(0xFFDDD5C3)];

/// Vier Streifen Papier übereinander, jeder darf von jemand anderem sein.
class Streifenbild extends StatelessWidget {
  const Streifenbild(this.bilder, {super.key, required this.breite});
  final List<LookDef> bilder;
  final double breite;

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [for (final (i, b) in bilder.indexed) _Streifen(b, i, breite: breite)]);
}

class _Streifen extends StatelessWidget {
  const _Streifen(this.look, this.i, {required this.breite});
  final LookDef look;
  final int i;
  final double breite;

  static double hoehe(int i, double breite) => (Phantombild.schnitte[i + 1] - Phantombild.schnitte[i]) * breite;

  @override
  Widget build(BuildContext context) {
    final auge = PortraitPainter(look: look).augenhoehe(breite);
    return SizedBox(
      width: breite,
      height: hoehe(i, breite),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _papier[i],
          border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.75)), bottom: const BorderSide(color: Color(0x55403020))),
        ),
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minWidth: breite,
            maxWidth: breite,
            minHeight: breite,
            maxHeight: breite,
            child: Transform.translate(
              offset: Offset(0, (Phantombild.augen - auge - Phantombild.schnitte[i]) * breite),
              child: Portrait(look: look, size: breite, background: false),
            ),
          ),
        ),
      ),
    );
  }
}

class PhantombildSeite extends StatefulWidget {
  const PhantombildSeite({super.key, required this.meta, required this.reihe, required this.onZu, this.zufall});
  final MetaStore meta;
  final String reihe;
  final VoidCallback onZu;

  /// Für Proben immer gleich gemischt.
  final math.Random? zufall;

  @override
  State<PhantombildSeite> createState() => _PhantombildSeiteState();
}

/// Ausgang eines Gesichts: was man gelegt hat, wie viel davon stimmte.
typedef _Ausgang = ({Phantomgesicht gesicht, List<LookDef> gelegt, int punkte});

class _PhantombildSeiteState extends State<PhantombildSeite> {
  List<Phantomgesicht>? _runde;

  /// Bleibt für die nächste Runde liegen, das Lesen aller Kapitel dauert sonst jedes Mal.
  List<Karteikarte>? _leute;
  bool _geht = true;
  int _nr = 0;
  final List<_Ausgang> _fertig = [];

  /// Ein Vielfaches der Auswahl als Anfang, damit man in beide Richtungen schieben kann.
  static const _null = 600;
  List<PageController> _griffe = const [];
  List<int> _seite = [0, 0, 0, 0];
  double _anteil = 0;

  /// Welche Streifen schon geprüft sind; `null`, solange man noch schiebt.
  int? _geprueft;
  List<bool> _stimmt = const [];
  bool _geblickt = false, _blick = false;
  Timer? _uhr;

  @override
  void initState() {
    super.initState();
    unawaited(_mische());
  }

  @override
  void dispose() {
    _uhr?.cancel();
    for (final g in _griffe) {
      g.dispose();
    }
    super.dispose();
  }

  Future<void> _mische() async {
    final leute = _leute ??= await Phantombild.bekannte(widget.meta, widget.reihe);
    if (!mounted) return;
    final r = leute == null ? null : Phantombild.rundeAus(leute, widget.zufall ?? math.Random());
    setState(() {
      _runde = r;
      _geht = r != null;
      _nr = 0;
      _fertig.clear();
    });
    if (r != null) _lege();
  }

  Phantomgesicht get _g => _runde![_nr];
  int _bild(int i) => _seite[i] % _g.streifen[i].length;

  /// Legt die Streifen für das nächste Gesicht ein; keiner liegt schon richtig.
  void _lege() {
    final w = widget.zufall ?? math.Random();
    Klang.instanz.spiele('blatt', laut: 0.6);
    setState(() {
      _geprueft = null;
      _stimmt = const [];
      _geblickt = _blick = false;
      _seite = [
        for (var i = 0; i < 4; i++)
          () {
            final n = _g.streifen[i].length;
            return n * _null + (_g.richtig[i] + 1 + w.nextInt(math.max(1, n - 1))) % n;
          }(),
      ];
      _anteil = 0;
    });
  }

  /// Die Griffe hängen an der Breite der Bühne; ändert sie sich, bleiben die Streifen liegen.
  void _greife(double anteil) {
    if (_anteil == anteil) return;
    _anteil = anteil;
    final alt = _griffe;
    _griffe = [for (final s in _seite) PageController(initialPage: s, viewportFraction: anteil)];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final g in alt) {
        g.dispose();
      }
    });
  }

  void _schiebe(int i, int um) {
    if (_geprueft != null || _blick) return;
    if (MBewegung.ruhig(context)) return _griffe[i].jumpToPage(_seite[i] + um);
    unawaited(_griffe[i].animateToPage(_seite[i] + um, duration: const Duration(milliseconds: 220), curve: Curves.easeOutCubic));
  }

  void _siehNach() {
    if (_geblickt || _geprueft != null) return;
    Klang.instanz.spiele('foto', laut: 0.6);
    setState(() => _geblickt = _blick = true);
    _uhr = Timer(const Duration(milliseconds: 1500), () => setState(() => _blick = false));
  }

  Future<void> _pruefe() async {
    if (_geprueft != null || _blick) return;
    final gelegt = [for (var i = 0; i < 4; i++) _g.streifen[i][_bild(i)]];
    final stimmt = [for (var i = 0; i < 4; i++) _bild(i) == _g.richtig[i]];
    final n = stimmt.where((x) => x).length;
    _fertig.add((gesicht: _g, gelegt: gelegt, punkte: math.max(0, n - (_geblickt ? 1 : 0))));
    setState(() {
      _stimmt = stimmt;
      _geprueft = 0;
    });
    final ruhig = MBewegung.ruhig(context);
    for (var i = 0; i < 4; i++) {
      if (!ruhig) await Future<void>.delayed(const Duration(milliseconds: 260));
      if (!mounted || _geprueft == null) return;
      setState(() => _geprueft = i + 1);
      if (stimmt[i]) {
        Haptics.light();
        Klang.instanz.spiele('stempel', laut: 0.5, tonhoehe: 1 + i * 0.06);
        continue;
      }
      Haptics.medium();
      Klang.instanz.spiele('pech', laut: 0.35);
      // Der falsche Streifen rutscht auf dem kürzesten Weg zum richtigen.
      final len = _g.streifen[i].length;
      var um = (_g.richtig[i] - _bild(i)) % len;
      if (um > len / 2) um -= len;
      final ziel = _seite[i] + um;
      if (ruhig) {
        _griffe[i].jumpToPage(ziel);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 260));
        if (!mounted) return;
        await _griffe[i].animateToPage(ziel, duration: const Duration(milliseconds: 420), curve: Curves.easeInOutCubic);
      }
    }
    if (n == 4) Klang.instanz.spiele('erfolg', laut: 0.6);
  }

  void _weiter() {
    if (_nr + 1 < _runde!.length) {
      setState(() => _nr++);
      return _lege();
    }
    final n = _punkte;
    widget.meta.merkePhantom(n);
    if (n == _runde!.length * 4) widget.meta.setzeGeschichte(Abzeichen.phantom.tat);
    Klang.instanz.spiele(n * 4 >= _runde!.length * 12 ? 'erfolg' : 'stempel', laut: 0.7);
    setState(() => _nr++);
  }

  int get _punkte => _fertig.fold(0, (n, x) => n + x.punkte);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final r = _runde;
    return Material(
      color: f.grund,
      child: MFokusFang(
        onZurueck: widget.onZu,
        child: MKulisse(
          akte: '',
          offen: 0.28,
          child: r == null
              ? _geht
                  ? Center(child: Text(l.abend_laedt, style: s.leise))
                  : MRahmen(titel: l.phantom_titel, untertitel: l.phantom_wenig, aktionen: [MKnopf(text: l.phantom_kartei, onPressed: widget.onZu)], child: const SizedBox.shrink())
              : _nr >= r.length
                  ? _ergebnis(context, r)
                  : _werkbank(context, r),
        ),
      ),
    );
  }

  Widget _werkbank(BuildContext context, List<Phantomgesicht> r) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final wer = _g.wer;
    final durch = _geprueft == 4;
    final spruch = wer.protokolle.first.worte.expand((w) => w.zeilen).where((z) => (z.wer == null || z.wer == wer.id) && z.text.length < 130).firstOrNull;
    final kopf = Row(children: [
      Text('${_nr + 1} / ${r.length}', style: s.marke.copyWith(fontSize: 22, color: f.papier)),
      const SizedBox(width: MMass.s16),
      Expanded(child: Text(l.phantom_titel, style: s.marke.copyWith(fontSize: 18, color: f.akzentHell))),
      ZuKnopf(onZu: widget.onZu),
    ]);
    final zettel = MBlatt(
      echt: true,
      art: PapierArt.notiz,
      samen: 31 + _nr,
      neigung: _nr.isEven ? -0.008 : 0.007,
      padding: EdgeInsets.fromLTRB(breit ? 34 : 30, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(l.phantom_frage(wer.wer.name), style: MDruckSchrift.hand.copyWith(fontSize: breit ? 30 : 24, height: 1.1, color: MDruck.tinte))),
          const SizedBox(height: 4),
          Text(wer.wer.rolle, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 17 : 15)),
          if (spruch != null && (breit || MediaQuery.sizeOf(context).height > 700)) ...[
            const SizedBox(height: 8),
            Text(spruch.wer == null ? spruch.text : zitat(l, spruch.text), maxLines: breit ? 5 : 2, overflow: TextOverflow.ellipsis, style: MDruckSchrift.text.copyWith(fontSize: breit ? 17 : 15, height: 1.35)),
          ],
        ],
      ),
    );
    final n = _stimmt.where((x) => x).length;
    final satz = Semantics(
      liveRegion: true,
      child: Text(durch ? l.phantom_treffer(n) : l.phantom_text, textAlign: TextAlign.center, style: s.erzaehler.copyWith(fontSize: breit ? 20 : 17, height: 1.2, color: durch ? f.akzentHell : f.papierLeise)),
    );
    final knoepfe = [
      if (durch)
        MKnopf(key: const ValueKey('phantom-weiter'), text: _nr + 1 < r.length ? l.phantom_weiter : l.phantom_auswerten, icon: Icons.chevron_right_rounded, gross: true, breit: true, onPressed: _weiter)
      else ...[
        MKnopf(key: const ValueKey('phantom-pruefen'), text: l.phantom_pruefen, icon: Icons.check_rounded, gross: true, breit: true, onPressed: _geprueft == null && !_blick ? _pruefe : null),
        const SizedBox(height: MMass.s8),
        MKnopf(text: _geblickt ? l.phantom_geblickt : l.phantom_blick, art: MKnopfArt.leise, breit: true, onPressed: _geblickt || _geprueft != null ? null : _siehNach),
      ],
    ];
    if (breit) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(40, 14, 40, 28),
          child: Column(children: [
            kopf,
            Expanded(
              child: Row(children: [
                SizedBox(
                  width: math.min(400, MediaQuery.sizeOf(context).width * 0.32),
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [zettel, const SizedBox(height: MMass.s24), satz, const SizedBox(height: MMass.s20), ...knoepfe]),
                    ),
                  ),
                ),
                const SizedBox(width: 40),
                Expanded(child: _kasten(context)),
              ]),
            ),
          ]),
        ),
      );
    }
    return SafeArea(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.fromLTRB(14, 8, 14, 6), child: kopf),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: zettel),
        const SizedBox(height: MMass.s12),
        Expanded(child: _kasten(context)),
        Padding(padding: const EdgeInsets.fromLTRB(14, 10, 14, 10), child: satz),
        Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: knoepfe)),
      ]),
    );
  }

  /// Der Kasten mit den vier Schienen. Links und rechts warten im Schatten die nächsten Streifen.
  Widget _kasten(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final breite = math.min(box.maxHeight - 20, math.min(box.maxWidth * 0.76, 620.0)).floorToDouble();
          if (breite < 60) return const SizedBox.shrink();
          _greife(breite / box.maxWidth);
          final l = L.of(context);
          final seite = (box.maxWidth - breite) / 2;
          return Center(
            child: SizedBox(
              height: breite + 16,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(decoration: BoxDecoration(color: Color(0xFF17110D), border: Border.symmetric(horizontal: BorderSide(color: Color(0xFF8A6A3C), width: 2)))),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(children: [
                      for (var i = 0; i < 4; i++)
                        SizedBox(
                          height: _Streifen.hoehe(i, breite),
                          child: _Schiene(
                            key: ValueKey('schiene-$i'),
                            i: i,
                            ansage: l.phantom_streifen(i + 1, _bild(i) + 1, _g.streifen[i].length),
                            onSchiebe: (um) => _schiebe(i, um),
                            child: PageView.builder(
                              key: ValueKey('$_nr-$i-$_anteil'),
                              controller: _griffe[i],
                              physics: _geprueft != null || _blick ? const NeverScrollableScrollPhysics() : null,
                              onPageChanged: (p) {
                                setState(() => _seite[i] = p);
                                if (_geprueft == null) {
                                  Haptics.selection();
                                  Klang.instanz.spiele('rasten', laut: 0.35, tonhoehe: 1 + i * 0.05);
                                }
                              },
                              itemBuilder: (_, p) => RepaintBoundary(child: _Streifen(_g.streifen[i][p % _g.streifen[i].length], i, breite: breite)),
                            ),
                          ),
                        ),
                    ]),
                  ),
                  // Schatten über allem, was nicht im Fenster liegt.
                  IgnorePointer(
                    child: Row(children: [
                      for (final links in const [true, false]) ...[
                        SizedBox(
                          width: seite,
                          height: double.infinity,
                          child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: links ? Alignment.centerRight : Alignment.centerLeft, end: links ? Alignment.centerLeft : Alignment.centerRight, colors: const [Color(0xB3100B08), Color(0xF2100B08)]))),
                        ),
                        if (links)
                          SizedBox(
                            width: breite,
                            height: double.infinity,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.symmetric(vertical: BorderSide(color: _geprueft == 4 && _stimmt.every((x) => x) ? const Color(0xFFFFD98A) : const Color(0xFFB98F52), width: 3)),
                              ),
                            ),
                          ),
                      ],
                    ]),
                  ),
                  if (_geprueft case final bis?)
                    for (var i = 0; i < bis; i++)
                      Positioned(
                        left: seite - 17,
                        top: 8 + Phantombild.schnitte[i] * breite + _Streifen.hoehe(i, breite) / 2 - 17,
                        child: _Haken(gut: _stimmt[i]),
                      ),
                  for (var i = 0; i < 4; i++)
                    for (final um in const [-1, 1])
                      Positioned(
                        left: um < 0 ? math.max(0, seite - 52) : null,
                        right: um > 0 ? math.max(0, seite - 52) : null,
                        top: 8 + Phantombild.schnitte[i] * breite,
                        height: _Streifen.hoehe(i, breite),
                        width: math.min(48, seite),
                        child: ExcludeSemantics(
                          child: ExcludeFocus(
                            child: GestureDetector(
                              key: ValueKey('schieb-$i${um < 0 ? '-links' : '-rechts'}'),
                              behavior: HitTestBehavior.translucent,
                              onTap: () => _schiebe(i, um),
                              child: AnimatedOpacity(
                                opacity: _geprueft == null ? 1 : 0,
                                duration: MBewegung.schnell(context),
                                child: Icon(um < 0 ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: const Color(0xFFFFE3A0), size: 32),
                              ),
                            ),
                          ),
                        ),
                      ),
                  // Der kurze Blick: das ganze Foto über den Streifen.
                  IgnorePointer(
                    child: Center(
                      child: AnimatedOpacity(
                        opacity: _blick ? 1 : 0,
                        duration: const Duration(milliseconds: 160),
                        child: AnimatedScale(
                          scale: _blick ? 1 : 0.94,
                          duration: const Duration(milliseconds: 160),
                          child: !_blick
                              ? const SizedBox.shrink()
                              : DecoratedBox(
                                  decoration: const BoxDecoration(color: Color(0xFFF7F3EA), boxShadow: [BoxShadow(color: Color(0xCC000000), blurRadius: 26)]),
                                  child: Padding(padding: const EdgeInsets.all(8), child: Portrait(look: _g.wer.wer.look, size: breite)),
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );

  Widget _ergebnis(BuildContext context, List<Phantomgesicht> r) {
    final l = L.of(context);
    final n = _punkte, von = r.length * 4;
    return MRahmen(
      weit: true,
      marke: l.phantom_titel,
      titel: l.phantom_ergebnis(n, von),
      untertitel: [n == von ? l.phantom_gut : (n * 5 >= von * 3 ? l.phantom_mittel : l.phantom_schlecht), l.phantom_beste(widget.meta.phantomBeste)].join(' '),
      aktionen: [
        MKnopf(
          text: l.phantom_nochmal,
          icon: Icons.shuffle_rounded,
          gross: true,
          onPressed: () {
            setState(() => _runde = null);
            unawaited(_mische());
          },
        ),
        MKnopf(text: l.phantom_kartei, art: MKnopfArt.zweit, onPressed: widget.onZu),
      ],
      child: LayoutBuilder(
        builder: (context, box) {
          final spalten = math.max(1, (box.maxWidth / 330).floor());
          final breite = math.min(400.0, (box.maxWidth - (spalten - 1) * 18) / spalten - 0.01);
          return Wrap(
            spacing: 18,
            runSpacing: 18,
            children: [for (final (i, x) in _fertig.indexed) SizedBox(width: breite, child: _Vergleich(x, nummer: i))],
          );
        },
      ),
    );
  }
}

/// Eine Schiene: mit Pfeiltasten und Bildschirmleser zu schieben.
class _Schiene extends StatefulWidget {
  const _Schiene({super.key, required this.i, required this.ansage, required this.onSchiebe, required this.child});
  final int i;
  final String ansage;
  final ValueChanged<int> onSchiebe;
  final Widget child;

  @override
  State<_Schiene> createState() => _SchieneState();
}

class _SchieneState extends State<_Schiene> {
  bool _an = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => widget.onSchiebe(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => widget.onSchiebe(1),
      },
      child: Focus(
        autofocus: widget.i == 0,
        onFocusChange: (an) => setState(() => _an = an),
        child: Semantics(
          value: widget.ansage,
          increasedValue: l.phantom_vor,
          decreasedValue: l.phantom_rueck,
          onIncrease: () => widget.onSchiebe(1),
          onDecrease: () => widget.onSchiebe(-1),
          excludeSemantics: true,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(border: _an && FocusManager.instance.highlightMode == FocusHighlightMode.traditional ? Border.all(color: const Color(0xFFFFD98A), width: 2.5) : null),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _Haken extends StatelessWidget {
  const _Haken({required this.gut});
  final bool gut;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
        tween: Tween(begin: MBewegung.ruhig(context) ? 1.0 : 1.7, end: 1.0),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack,
        builder: (_, m, kind) => Transform.scale(scale: m, child: kind),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(shape: BoxShape.circle, color: gut ? const Color(0xFF2E6B45) : const Color(0xFFA3242F), border: Border.all(color: const Color(0xFFF7F3EA), width: 2), boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 6, offset: Offset(0, 2))]),
          child: Icon(gut ? Icons.check_rounded : Icons.close_rounded, color: Colors.white, size: 21),
        ),
      );
}

/// Zwei Bilder nebeneinander: das gelegte und das echte.
class _Vergleich extends StatelessWidget {
  const _Vergleich(this.x, {required this.nummer});
  final _Ausgang x;
  final int nummer;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final wer = x.gesicht.wer.wer;
    return MBlatt(
      echt: true,
      samen: 70 + nummer,
      neigung: const [-0.008, 0.006, 0.01, -0.005, 0.004][nummer % 5],
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: LayoutBuilder(
        builder: (context, box) {
          final b = ((box.maxWidth - 12) / 2).floorToDouble();
          Widget bild(String unter, List<LookDef> streifen) => Column(children: [
                DecoratedBox(
                  decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 5, offset: Offset(1, 3))]),
                  child: Streifenbild(streifen, breite: b),
                ),
                const SizedBox(height: 6),
                Text(unter, style: MDruckSchrift.leise.copyWith(fontSize: 14)),
              ]);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Expanded(child: Text(wer.name, style: MDruckSchrift.hand.copyWith(fontSize: 23, color: MDruck.tinte))),
                Text('${x.punkte} / 4', style: MDruckSchrift.maschine.copyWith(fontSize: 17, color: x.punkte == 4 ? const Color(0xFF2E6B45) : MDruck.rot)),
              ]),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                bild(l.phantom_dein, x.gelegt),
                bild(l.phantom_echt, [for (var i = 0; i < 4; i++) wer.look]),
              ]),
            ],
          );
        },
      ),
    );
  }
}
