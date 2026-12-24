import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ermittlung/bausteine.dart';
import '../ermittlung/beweiskarte.dart';
import '../ermittlung/kapitel.dart';
import '../ermittlung/laden.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'abzeichen.dart';
import 'asservate.dart';
import 'geschichte.dart';
import 'kartei.dart';

/// Ein offener Kasten beim Sortieren: eine Akte oder ein Kapitel.
typedef Sortierkasten = ({String id, String titel, String unter, Color farbe});

/// Eine Runde: die Kästen und die Stücke, jedes mit dem Kasten, in den es gehört.
typedef Sortierrunde = ({List<Sortierkasten> kaesten, List<({Stueck stueck, int kasten})> stapel});

/// „Die Ablage“: Fundstücke aus gelösten Kapiteln liegen durcheinander und müssen zurück in ihre
/// Kästen. Jede Runde ist neu gemischt; wer fehlerfrei bleibt, bekommt beim nächsten Mal einen Kasten mehr.
abstract final class Sortierspiel {
  static const laenge = 12, mindestens = 3;

  /// Was sich sortieren lässt: gefundene Stücke je Kapitel, ohne die Gedanken dazu.
  static Map<String, List<String>> _vorrat(MetaStore m, Map<String, List<String>> bestand) => {
        for (final e in bestand.entries)
          if (m.ermittlungFertig(e.key) != null)
            if (e.value.where(m.mitgenommen.contains).toList() case final da when da.length >= mindestens) e.key: da,
      };

  static Map<String, List<String>> _reihen(Iterable<String> kapitel) {
    final aus = <String, List<String>>{};
    for (final k in kapitel) {
      (aus[Kartei.reiheVon(k)] ??= []).add(k);
    }
    return aus;
  }

  static bool moeglich(MetaStore m, Map<String, List<String>> bestand, {required bool nachAkten}) {
    final reihen = _reihen(_vorrat(m, bestand).keys);
    return nachAkten ? reihen.length > 1 : reihen.values.any((k) => k.length > 1);
  }

  /// Mischt eine Runde mit höchstens [kaesten] Kästen; `null`, wenn es noch zu wenig zu sortieren gibt.
  static Future<Sortierrunde?> mische(MetaStore m, {required bool nachAkten, required int kaesten, required String detektei, required String Function(int nr) kapitel, math.Random? zufall}) async {
    final w = zufall ?? math.Random();
    final e = await Ermittlungen.verzeichnis();
    final bestand = Asservate.bestand(e);
    if (!moeglich(m, bestand, nachAkten: nachAkten)) return null;
    final vorrat = _vorrat(m, bestand), reihen = _reihen(vorrat.keys);
    // Kasten → Kapitel, aus denen seine Stücke kommen. Zwei je Akte genügen, dann ist schnell geladen.
    final quellen = <String, List<String>>{};
    if (nachAkten) {
      for (final r in (reihen.keys.toList()..shuffle(w)).take(kaesten)) {
        quellen[r] = (reihen[r]!..shuffle(w)).take(2).toList();
      }
    } else {
      final r = ([for (final x in reihen.entries) if (x.value.length > 1) x.key]..shuffle(w)).first;
      for (final k in (reihen[r]!..shuffle(w)).take(kaesten)) {
        quellen[k] = [k];
      }
    }
    final teile = nachAkten ? (await Geschichte.laden()).teile : const <GeschichteTeil>[];
    // In der Reihenfolge der Geschichte stehen sie auch im Regal.
    final ids = quellen.keys.toList()..sort((a, b) => e.kapitel.indexWhere((k) => k.startsWith(a)).compareTo(e.kapitel.indexWhere((k) => k.startsWith(b))));
    final kasten = <Sortierkasten>[], stapel = <({Stueck stueck, int kasten})>[], rest = <({Stueck stueck, int kasten})>[];
    for (final (i, id) in ids.indexed) {
      final stuecke = [for (final x in await Asservate.laden(quellen[id]!)) if (m.mitgenommen.contains(x.fakt.id)) x]..shuffle(w);
      // Gedanken nur, wenn es sonst zu wenig gibt.
      stuecke.sort((a, b) => (a.fakt.art == FaktArt.gedanke ? 1 : 0) - (b.fakt.art == FaktArt.gedanke ? 1 : 0));
      kasten.add((
        id: id,
        titel: nachAkten ? teile.where((t) => t.akte == id).firstOrNull?.titel ?? detektei : stuecke.first.titel,
        unter: nachAkten ? '' : kapitel(stuecke.first.nr),
        farbe: nachAkten ? kastenfarbe(id) : const [Color(0xFFC2272D), Color(0xFF1F7A74), Color(0xFFB27A22), Color(0xFF4B4FA8)][i % 4],
      ));
      final teil = (laenge / ids.length).ceil();
      stapel.addAll([for (final x in stuecke.take(teil)) (stueck: x, kasten: i)]);
      rest.addAll([for (final x in stuecke.skip(teil)) (stueck: x, kasten: i)]);
    }
    // Gibt ein Kasten zu wenig her, füllen die anderen auf.
    if (stapel.length < laenge) stapel.addAll((rest..shuffle(w)).take(laenge - stapel.length));
    stapel.shuffle(w);
    return (kaesten: kasten, stapel: stapel.take(laenge).toList());
  }
}

/// Öffnet die Ablage über der Seite.
Future<void> zeigeAblage(BuildContext context, MetaStore meta, {required bool nachAkten}) {
  final farben = Theme.of(context);
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      transitionDuration: MBewegung.normal(context),
      pageBuilder: (seite, _, _) => Theme(data: farben, child: AblageSeite(meta: meta, nachAkten: nachAkten, onZu: () => Navigator.of(seite).pop())),
      transitionsBuilder: (_, auf, _, kind) => FadeTransition(opacity: auf, child: kind),
    ),
  );
}

class AblageSeite extends StatefulWidget {
  const AblageSeite({super.key, required this.meta, required this.nachAkten, required this.onZu, this.zufall});
  final MetaStore meta;
  final bool nachAkten;
  final VoidCallback onZu;

  /// Für Proben immer gleich gemischt.
  final math.Random? zufall;

  @override
  State<AblageSeite> createState() => _AblageSeiteState();
}

class _AblageSeiteState extends State<AblageSeite> with TickerProviderStateMixin {
  Sortierrunde? _runde;
  bool _geht = true;
  int _kaesten = 3, _i = 0, _serie = 0;
  final List<({Stueck stueck, int kasten})> _daneben = [];

  /// Wie weit die oberste Karte gezogen ist.
  Offset _zug = Offset.zero;

  /// Der Kasten, über dem sie gerade schwebt.
  int? _ueber;

  /// Wohin sie gerade fliegt; `richtig` ist der Kasten, in den sie gehört.
  ({int gewaehlt, int richtig, Offset ab})? _flug;
  late final _fliegt = AnimationController(vsync: this)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _gelandet();
    });
  final _buehne = GlobalKey();
  var _schluessel = <GlobalKey>[];

  bool get _fertig => _runde != null && _i >= _runde!.stapel.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_runde == null && _geht) unawaited(_mische());
  }

  @override
  void dispose() {
    _fliegt.dispose();
    super.dispose();
  }

  Future<void> _mische() async {
    final l = L.of(context);
    final r = await Sortierspiel.mische(widget.meta, nachAkten: widget.nachAkten, kaesten: _kaesten, detektei: l.kartei_detektei, kapitel: l.geschichte_kapitel_zu, zufall: widget.zufall);
    if (!mounted) return;
    Klang.instanz.spiele('blatt', laut: 0.6);
    setState(() {
      _runde = r;
      _geht = r != null;
      _schluessel = [for (final _ in r?.kaesten ?? const <Sortierkasten>[]) GlobalKey()];
      _i = 0;
      _daneben.clear();
      _zug = Offset.zero;
    });
  }

  void _lege(int kasten) {
    if (_runde == null || _fertig || _flug != null) return;
    final richtig = _runde!.stapel[_i].kasten, gut = kasten == richtig;
    setState(() {
      _flug = (gewaehlt: kasten, richtig: richtig, ab: _zug);
      _ueber = null;
      _serie = gut ? _serie + 1 : 0;
      if (!gut) _daneben.add(_runde!.stapel[_i]);
    });
    widget.meta.merkeAblage(serie: _serie);
    if (gut) {
      Haptics.light();
      Klang.instanz.spiele('karte', laut: 0.7, tonhoehe: 1 + math.min(_serie, 12) * 0.025);
    } else {
      Haptics.medium();
      Klang.instanz.spiele('pech', laut: 0.5);
    }
    if (MBewegung.ruhig(context)) return _gelandet();
    _fliegt
      ..duration = Duration(milliseconds: gut ? 300 : 1300)
      ..forward(from: 0);
  }

  void _gelandet() {
    setState(() {
      _flug = null;
      _zug = Offset.zero;
      _i++;
    });
    if (!_fertig) return;
    final gut = _daneben.isEmpty;
    if (gut) widget.meta.setzeGeschichte(Abzeichen.ablage.tat);
    _kaesten = gut ? 4 : 3;
    Klang.instanz.spiele(gut ? 'erfolg' : 'stempel', laut: 0.7);
  }

  /// Mitte eines Kastens, von der Mitte der Bühne aus gesehen.
  Offset _zu(int kasten) {
    final a = _buehne.currentContext?.findRenderObject() as RenderBox?, b = _schluessel[kasten].currentContext?.findRenderObject() as RenderBox?;
    if (a == null || b == null || !a.hasSize || !b.hasSize) return const Offset(0, 300);
    return b.localToGlobal(b.size.center(Offset(0, -b.size.height * 0.2))) - a.localToGlobal(a.size.center(Offset.zero));
  }

  /// Über welchem Kasten die gezogene Karte steht: sobald sie die Kästen berührt, der nächste.
  int? _kastenBei(Offset zug) {
    int? best;
    var weit = double.infinity;
    for (var i = 0; i < _schluessel.length; i++) {
      final o = _zu(i);
      if (zug.dy < o.dy * 0.42) continue;
      final d = (o.dx - zug.dx).abs();
      if (d < weit) (best, weit) = (i, d);
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final r = _runde;
    final g = MediaQuery.sizeOf(context);
    final einfach = MediaQuery.accessibleNavigationOf(context) || MediaQuery.textScalerOf(context).scale(10) > 15 || g.height < 520;
    return Material(
      color: f.grund,
      child: MFokusFang(
        onZurueck: widget.onZu,
        child: CallbackShortcuts(
          bindings: {
            for (final (i, t) in const [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3, LogicalKeyboardKey.digit4].indexed)
              if (r != null && i < r.kaesten.length && !_fertig) SingleActivator(t): () => _lege(i),
          },
          child: Focus(
            autofocus: true,
            child: MKulisse(
              akte: '',
              offen: 0.3,
              child: r == null
                  ? Center(child: Text(_geht ? l.abend_laedt : l.ablage_leer, style: s.leise))
                  : _fertig
                      ? _ergebnis(context, r)
                      : einfach
                          ? _liste(context, r)
                          : _tisch(context, r),
            ),
          ),
        ),
      ),
    );
  }

  Widget _kopf(BuildContext context, Sortierrunde r) {
    final l = L.of(context);
    final s = MSchrift.von(context), f = MFarben.von(context);
    return Row(
      children: [
        Text('${_i + 1} / ${r.stapel.length}', style: s.marke.copyWith(fontSize: 22, color: f.papier)),
        const SizedBox(width: MMass.s16),
        Expanded(child: AnimatedOpacity(opacity: _serie > 1 ? 1 : 0, duration: MBewegung.schnell(context), child: Text(l.ablage_serie(_serie), style: s.marke.copyWith(fontSize: 20, color: f.akzentHell)))),
        ZuKnopf(onZu: widget.onZu),
      ],
    );
  }

  Widget _tisch(BuildContext context, Sortierrunde r) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final flug = _flug, falsch = flug != null && flug.gewaehlt != flug.richtig;
    return CustomPaint(
      painter: const _Tisch(),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(breit ? 40 : 14, 10, breit ? 40 : 14, breit ? 28 : 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _kopf(context, r),
              SizedBox(
                height: breit ? 40 : 46,
                child: Center(
                  child: Text(
                    falsch ? l.ablage_gehoert(r.kaesten[flug.richtig].titel) : l.ablage_text,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: s.erzaehler.copyWith(fontSize: breit ? 21 : 17, height: 1.2, color: falsch ? f.akzentHell : f.papierLeise),
                  ),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  key: _buehne,
                  builder: (context, box) {
                    final x = r.stapel[_i].stueck;
                    final hoch = Beweiskarte.hoehe(x.fakt, null, MediaQuery.textScalerOf(context));
                    final mass = math.min(breit ? 1.9 : 1.6, math.min((box.maxHeight - 24) / hoch, (box.maxWidth - 32) / Beweiskarte.breite));
                    return Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        // Was noch wartet, liegt verdeckt darunter.
                        for (var k = math.min(3, r.stapel.length - _i - 1); k > 0; k--)
                          Transform.translate(
                            offset: Offset(k * 5.0, k * 5.0),
                            child: Transform.rotate(
                              angle: const [0.0, 0.05, -0.04, 0.08][k],
                              child: SizedBox(width: Beweiskarte.breite * mass, height: 150 * mass, child: DecoratedBox(decoration: BoxDecoration(color: Color.lerp(kartenPapier, Colors.black, 0.12 + k * 0.1), boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(1, 4))]))),
                            ),
                          ),
                        AnimatedBuilder(
                          animation: _fliegt,
                          builder: (context, kind) {
                            final (ort, klein) = _wo();
                            return Transform.translate(offset: ort, child: Transform.rotate(angle: ort.dx * 0.0007 * (1 - klein), child: Transform.scale(scale: 1 - 0.72 * klein, child: Opacity(opacity: 1 - math.max(0, klein - 0.8) * 4, child: kind))));
                          },
                          child: Semantics(
                            label: '${x.fakt.titel}. ${x.fakt.text}',
                            excludeSemantics: true,
                            child: GestureDetector(
                              key: const ValueKey('ablage-karte'),
                              onPanUpdate: _flug != null
                                  ? null
                                  : (d) => setState(() {
                                        _zug += d.delta;
                                        _ueber = _kastenBei(_zug);
                                      }),
                              onPanEnd: _flug != null ? null : (_) => _ueber == null ? setState(() => _zug = Offset.zero) : _lege(_ueber!),
                              onPanCancel: () => setState(() => _zug = Offset.zero),
                              child: MouseRegion(
                                cursor: SystemMouseCursors.grab,
                                child: SizedBox(width: Beweiskarte.breite * mass, height: hoch * mass, child: FittedBox(child: Stueckbild(x, nummer: _i + 1))),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: MMass.s12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final (i, k) in r.kaesten.indexed)
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 270),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: breit ? 14 : 4),
                          child: Semantics(
                            button: true,
                            label: k.titel,
                            excludeSemantics: true,
                            child: InkWell(
                              key: ValueKey('ablage-$i'),
                              onTap: () => _lege(i),
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              child: AnimatedScale(
                                scale: _ueber == i ? 1.07 : 1,
                                duration: MBewegung.schnell(context),
                                child: Archivkasten(
                                  key: _schluessel[i],
                                  titel: k.titel,
                                  unter: k.unter,
                                  farbe: k.farbe,
                                  deckel: null,
                                  hoch: breit ? 0.74 : (r.kaesten.length > 3 ? 1.4 : 1.12),
                                  fuelle: r.stapel.take(_i).where((x) => x.kasten == i).length / (r.stapel.length / r.kaesten.length),
                                  hell: _ueber == i || (falsch && flug.richtig == i),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Wo die oberste Karte gerade ist und wie weit sie schon im Kasten steckt.
  (Offset, double) _wo() {
    final flug = _flug;
    if (flug == null) return (_zug, 0);
    final t = _fliegt.value, ziel = _zu(flug.richtig);
    if (flug.gewaehlt == flug.richtig) return (Offset.lerp(flug.ab, ziel, Curves.easeInCubic.transform(t))!, Curves.easeIn.transform(t));
    // Der falsche Kasten spuckt sie wieder aus, dann wandert sie dorthin, wo sie hingehört.
    final falsch = _zu(flug.gewaehlt), oben = falsch * 0.45;
    if (t < 0.18) return (Offset.lerp(flug.ab, falsch, Curves.easeIn.transform(t / 0.18))!, 0.7 * t / 0.18);
    if (t < 0.4) return (Offset.lerp(falsch, oben, Curves.easeOutBack.transform((t - 0.18) / 0.22))!, 0.7 * (1 - (t - 0.18) / 0.22));
    if (t < 0.72) return (oben + Offset(math.sin((t - 0.4) * 70) * 4 * (0.72 - t), 0), 0);
    final v = (t - 0.72) / 0.28;
    return (Offset.lerp(oben, ziel, Curves.easeInCubic.transform(v))!, Curves.easeIn.transform(v));
  }

  /// Ohne Ziehen: die Karte als Text, darunter ein Knopf je Kasten.
  Widget _liste(BuildContext context, Sortierrunde r) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(MMass.s20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _kopf(context, r),
                Semantics(liveRegion: true, child: Text(_flug != null && _flug!.gewaehlt != _flug!.richtig ? l.ablage_gehoert(r.kaesten[_flug!.richtig].titel) : l.ablage_text, style: s.leise)),
                FaktKarte(r.stapel[_i].stueck.fakt),
                const SizedBox(height: MMass.s20),
                for (final (i, k) in r.kaesten.indexed) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: MKnopf(key: ValueKey('ablage-$i'), text: k.titel, art: MKnopfArt.zweit, breit: true, onPressed: _flug != null ? null : () => _lege(i))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ergebnis(BuildContext context, Sortierrunde r) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    final n = r.stapel.length - _daneben.length;
    return MRahmen(
      marke: l.ablage_titel,
      titel: l.ablage_ergebnis(n, r.stapel.length),
      untertitel: [_daneben.isEmpty ? l.ablage_gut : (n * 3 >= r.stapel.length * 2 ? l.ablage_mittel : l.ablage_schlecht), l.ablage_beste(widget.meta.ablageSerie)].join(' '),
      aktionen: [
        MKnopf(
          text: l.ablage_nochmal,
          icon: Icons.shuffle_rounded,
          gross: true,
          onPressed: () {
            setState(() => _runde = null);
            unawaited(_mische());
          },
        ),
        MKnopf(text: l.ablage_regal, art: MKnopfArt.zweit, onPressed: widget.onZu),
      ],
      child: _daneben.isEmpty
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.ablage_daneben, style: s.ueberschrift),
                const SizedBox(height: MMass.s12),
                Wrap(
                  spacing: 16,
                  runSpacing: 20,
                  children: [
                    for (final (i, x) in _daneben.indexed)
                      SizedBox(
                        width: Beweiskarte.breite,
                        child: Column(
                          children: [
                            MTipp(key: ValueKey('daneben-$i'), onTap: () => zeigeStueck(context, x.stueck), child: Stueckbild(x.stueck, nummer: i + 1)),
                            const SizedBox(height: MMass.s8),
                            Text(r.kaesten[x.kasten].titel, textAlign: TextAlign.center, style: s.leise.copyWith(fontSize: 15, height: 1.2)),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// Ein Arbeitstisch von oben im Schein einer Lampe.
class _Tisch extends CustomPainter {
  const _Tisch();

  @override
  void paint(Canvas canvas, Size size) {
    final alles = Offset.zero & size;
    canvas.drawRect(alles, Paint()..color = const Color(0xFF4A2E1B));
    final brett = math.max(74.0, size.width / 9);
    for (var i = 0; i * brett < size.width; i++) {
      final r = Rect.fromLTWH(i * brett, 0, brett, size.height);
      canvas
        ..drawRect(r, Paint()..color = Color.lerp(const Color(0xFF6B4427), const Color(0xFF553319), ((i * 0.618) % 1))!)
        ..drawRect(Rect.fromLTWH(r.left, 0, 2, size.height), Paint()..color = const Color(0x66160B04));
      // Ein paar Adern im Holz.
      for (var k = 0; k < 4; k++) {
        final x = r.left + brett * (0.18 + 0.21 * k) + math.sin(i * 3.1 + k) * 5;
        final ader = Path()..moveTo(x, 0);
        for (var y = 0.0; y < size.height; y += 60) {
          ader.quadraticBezierTo(x + math.sin(y * 0.013 + i + k) * 7, y + 30, x + math.sin(y * 0.011 + k * 2) * 4, y + 60);
        }
        canvas.drawPath(ader, Paint()..color = const Color(0x24160B04)..style = PaintingStyle.stroke..strokeWidth = 1.4);
      }
    }
    canvas.drawRect(alles, Paint()..shader = const RadialGradient(center: Alignment(0, -0.12), radius: 0.95, colors: [Color(0x33FFD58A), Color(0x22000000), Color(0xD9080302)], stops: [0, 0.42, 1]).createShader(alles));
  }

  @override
  bool shouldRepaint(_Tisch alt) => false;
}
