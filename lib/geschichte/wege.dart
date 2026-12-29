import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../ermittlung/bausteine.dart';
import '../ermittlung/kapitel.dart';
import '../ermittlung/laden.dart';
import '../ermittlung/stand.dart';
import '../klang/geschichte.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../stil/stil.dart';
import 'abzeichen.dart' show siegelTat;
import 'geschichte.dart';
import 'kapitelwand.dart';
import 'kartei.dart';

/// Was an einer Weggabelung geschehen ist: welcher Weg zuletzt galt, welche man je gegangen ist und ob
/// man hier noch einmal abbiegen kann.
typedef Gabel = ({Ereignis ereignis, String? jetzt, Set<String> gegangen, bool offen, bool gesehen});

/// Ein gelöstes Kapitel mit seinen Weggabelungen.
typedef Strecke = ({Kapitel kapitel, PartyDaten daten, List<Gabel> gabeln, Map<String, List<String>> folgen});

/// Die Entscheidungen der langen Geschichte.
abstract final class Wege {
  /// Die Antwort, die für [e] gilt. Ohne Mitschrift verraten sie die Merker, soweit sie eindeutig sind.
  static String? _jetzt(Kapitel k, Ereignis e, MetaStore m, List<String>? verlauf) {
    if (verlauf != null) return verlauf.where((x) => x.startsWith('wahl:${e.id}=')).firstOrNull?.split('=').last;
    Iterable<String> merker(WahlOption o) => o.gibt.where((g) => g.startsWith('g_'));
    final o = e.wahl!.optionen;
    final sicher = [for (final x in o) if (merker(x).isNotEmpty && merker(x).every(m.merker.contains)) x.id];
    if (sicher.isNotEmpty) return sicher.length == 1 ? sicher.single : null;
    final stumm = [for (final x in o) if (merker(x).isEmpty) x.id];
    return stumm.length == 1 ? stumm.single : null;
  }

  static List<Gabel> gabeln(Kapitel k, MetaStore m) {
    final verlauf = m.verlauf(k.id), weg = (verlauf?['merkmale'] as List?)?.cast<String>();
    final wege = m.wege(k.id);
    return [
      for (final e in k.wahlen)
        () {
          final jetzt = _jetzt(k, e, m, weg);
          final gegangen = {for (final o in e.wahl!.optionen) if (o.id == jetzt || wege.contains('${e.id}=${o.id}')) o.id};
          return (ereignis: e, jetzt: jetzt, gegangen: gegangen, offen: ErmittlungsStand.abzweig(verlauf, e.id) != null, gesehen: gegangen.isNotEmpty || weg == null);
        }(),
    ];
  }

  /// Alle Abzweigungen, die man in [k] schon genommen hat, für [MetaStore.wege].
  static Set<String> gegangen(Kapitel k, MetaStore m) =>
      m.ermittlungFertig(k.id) == null ? const {} : {for (final g in gabeln(k, m)) for (final o in g.gegangen) '${g.ereignis.id}=$o'};

  /// Wirkt [o] in einem späteren Kapitel nach?
  static List<String> spaeter(WahlOption o, Map<String, List<String>> folgen) => {for (final g in o.gibt) ...?folgen[g]}.toList();

  static Future<List<Strecke>> laden(MetaStore m, Iterable<String> kapitel) async {
    final alle = await Ermittlungen.verzeichnis();
    final orte = <String, Future<PartyDaten>>{};
    return [
      for (final id in kapitel)
        if (await alle.lies(id) case final k when k.wahlen.isNotEmpty)
          (kapitel: k, daten: await (orte[k.akte] ??= Ermittlungen.ort(k.akte)), gabeln: gabeln(k, m), folgen: alle.folgen),
    ];
  }
}

const _rot = Color(0xFFD2452B);

/// Die Entscheidungen aus allen gelösten Kapiteln an einem roten Faden (Route `/geschichte/wege`). An
/// jeder Weggabelung lässt sich noch einmal anders abbiegen.
class WegeSeite extends StatefulWidget {
  const WegeSeite({super.key, this.reihe, this.kapitel});

  /// Akte, deren Weg zuerst zu sehen ist, und das Kapitel, zu dem die Seite rollt.
  final String? reihe, kapitel;

  @override
  State<WegeSeite> createState() => _WegeSeiteState();
}

class _WegeSeiteState extends State<WegeSeite> {
  late final _meta = context.read<MetaStore>();
  late final Future<List<(String, String, List<String>)>> _reihen = () async {
    final g = await Geschichte.laden();
    final fertig = [for (final k in g.kapitel) if (_meta.ermittlungFertig(k.id) != null) k.id];
    return [
      for (final r in {for (final k in fertig) Kartei.reiheVon(k)})
        (r, g.teile.where((t) => t.akte == r).firstOrNull?.titel ?? '', [for (final k in fertig) if (Kartei.reiheVon(k) == r) k]),
    ];
  }();
  late String? _reihe = widget.reihe ?? (widget.kapitel == null ? null : Kartei.reiheVon(widget.kapitel!));
  final Map<String, Future<List<Strecke>>> _strecken = {};
  final _ziel = GlobalKey();
  bool _gerollt = false;

  Future<void> _biegeAb(Strecke s, Gabel g) async {
    final l = L.of(context);
    final id = s.kapitel.id;
    final angefangen = _meta.ermittlungsStand(id) != null;
    final ja = await frageKarteikarte(
      context,
      titel: l.wege_frage,
      text: [l.wege_frage_text, if (angefangen) l.wege_frage_angefangen].join('\n\n'),
      ja: l.wege_ja,
      nein: l.common_cancel,
    );
    final stand = ErmittlungsStand.abzweig(_meta.verlauf(id), g.ereignis.id);
    if (!ja || !mounted || stand == null) return;
    Klang.instanz.spiele('blatt', laut: 0.8);
    _meta.merkeErmittlung(id, stand);
    context.go(Routes.ermittlungVon(id));
  }

  void _rolle() {
    if (_gerollt || widget.kapitel == null) return;
    _gerollt = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_ziel.currentContext case final c?) Scrollable.ensureVisible(c);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    return KapitelMusik(
      akte: null,
      szene: Kapitelszene.titel,
      child: Scaffold(
        backgroundColor: f.grund,
        body: FutureBuilder(
          future: _reihen,
          builder: (context, snap) {
            final reihen = snap.data ?? const [];
            final reihe = reihen.any((r) => r.$1 == _reihe) ? _reihe : reihen.lastOrNull?.$1;
            String name((String, String, List<String>) r) => r.$2.isEmpty ? l.kartei_detektei : r.$2;
            return FutureBuilder(
              future: reihe == null ? null : _strecken[reihe] ??= Wege.laden(_meta, reihen.firstWhere((r) => r.$1 == reihe).$3),
              builder: (context, da) {
                final fertig = snap.hasData && (reihe == null || da.connectionState == ConnectionState.done);
                final strecken = fertig ? da.data ?? const <Strecke>[] : const <Strecke>[];
                final gabeln = [for (final x in strecken) ...x.gabeln];
                if (strecken.isNotEmpty) _rolle();
                return MKulisse(
                  akte: reihe == 'geschichte' ? '' : reihe ?? '',
                  offen: 0.4,
                  child: MRahmen(
                    weit: true,
                    marke: reihen.where((r) => r.$1 == reihe).map(name).firstOrNull,
                    titel: l.wege_titel,
                    untertitel: !fertig
                        ? null
                        : strecken.isEmpty
                            ? l.wege_leer
                            : l.wege_zahl(gabeln.fold(0, (n, g) => n + g.gegangen.length), gabeln.fold(0, (n, g) => n + g.ereignis.wahl!.optionen.length)),
                    aktionen: [MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.geschichte))],
                    linkeSpalte: reihen.length < 2
                        ? null
                        : Padding(
                            padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s20),
                            child: Wrap(
                              spacing: MMass.s8,
                              runSpacing: MMass.s8,
                              children: [for (final r in reihen) Kastenreiter(key: ValueKey('reihe-${r.$1}'), text: name(r), an: r.$1 == reihe, onTap: () => setState(() => _reihe = r.$1))],
                            ),
                          ),
                    child: snap.hasError || (fertig && da.hasError)
                        ? Text(l.geschichte_fehler, style: s.leise)
                        : !fertig
                            ? Text(l.abend_laedt, style: s.leise)
                            : Column(
                                key: ValueKey(reihe),
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final x in strecken)
                                    KeyedSubtree(
                                      key: x.kapitel.id == widget.kapitel ? _ziel : null,
                                      child: _Kapitelstrecke(x, meta: _meta, erste: x == strecken.first, letzte: x == strecken.last, onAb: (g) => _biegeAb(x, g)),
                                    ),
                                ],
                              ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Ein Kapitel am Faden: das Foto, darunter eine Weggabelung nach der anderen.
class _Kapitelstrecke extends StatelessWidget {
  const _Kapitelstrecke(this.s, {required this.meta, required this.erste, required this.letzte, required this.onAb});
  final Strecke s;
  final MetaStore meta;
  final bool erste, letzte;
  final ValueChanged<Gabel> onAb;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final k = s.kapitel;
    return LayoutBuilder(
      builder: (context, box) {
        final breit = box.maxWidth >= 620 && MediaQuery.textScalerOf(context).scale(10) <= 13;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Fadenstueck(hoehe: erste ? 12 : 44, unsichtbar: erste),
            Stack(
              alignment: Alignment.topCenter,
              children: [
                Positioned.fill(child: CustomPaint(painter: const _Senkrechte())),
                Column(children: [
                  Fotoabzug(k.id, titel: k.titel, breite: breit ? 250 : 210, sterne: meta.ermittlungFertig(k.id)?.sterne, siegel: meta.geschichteGetan(siegelTat(k.id)), winkel: k.nr.isEven ? 0.022 : -0.022),
                  const SizedBox(height: 14),
                  DecoratedBox(
                    decoration: BoxDecoration(color: f.grund, borderRadius: BorderRadius.circular(4)),
                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3), child: Text(l.geschichte_kapitel_zu(k.nr), style: MPapierSchrift.marke.copyWith(color: f.akzentHell))),
                  ),
                ]),
              ],
            ),
            for (final (i, g) in s.gabeln.indexed)
              if (g.gesehen)
                _Kreuzung(s, g, meta: meta, breit: breit, nummer: k.nr * 5 + i, ende: letzte && i == s.gabeln.length - 1, onAb: () => onAb(g))
              else ...[
                const _Fadenstueck(hoehe: 26),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: _Gestrichelt(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.question_mark_rounded, color: f.papier.withValues(alpha: 0.6)),
                          const SizedBox(width: 12),
                          Flexible(child: Text(l.wege_dunkel, style: MSchrift.von(context).text.copyWith(color: f.papier.withValues(alpha: 0.78)))),
                        ]),
                      ),
                    ),
                  ),
                ),
              ],
          ],
        );
      },
    );
  }
}

/// Eine Weggabelung: die Frage, darunter die Antworten. Der rote Faden läuft durch die eigene.
class _Kreuzung extends StatelessWidget {
  const _Kreuzung(this.s, this.g, {required this.meta, required this.breit, required this.nummer, required this.ende, required this.onAb});
  final Strecke s;
  final Gabel g;
  final MetaStore meta;
  final bool breit, ende;
  final int nummer;
  final VoidCallback onAb;

  @override
  Widget build(BuildContext context) {
    final e = g.ereignis, optionen = e.wahl!.optionen;
    final jetzt = optionen.indexWhere((o) => o.id == g.jetzt);
    final frage = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 470),
        child: MBlatt(
          echt: true,
          art: PapierArt.notiz,
          samen: 90 + nummer,
          reissnagel: true,
          neigung: nummer.isEven ? -0.008 : 0.01,
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (e.titel case final t?) Text(t, textAlign: TextAlign.center, style: MDruckSchrift.maschine.copyWith(fontSize: 14, color: MDruck.tinteLeise)),
              Semantics(header: true, child: Text(e.wahl!.frage, textAlign: TextAlign.center, style: MDruckSchrift.hand.copyWith(fontSize: 22, height: 1.15, color: MDruck.tinte))),
            ],
          ),
        ),
      ),
    );
    Widget karte(WahlOption o) => _Antwort(
          o,
          strecke: s,
          meta: meta,
          jetzt: o.id == g.jetzt,
          gegangen: g.gegangen.contains(o.id),
          nummer: nummer * 4 + optionen.indexOf(o),
          onAb: g.offen && o.id != g.jetzt ? onAb : null,
        );
    if (breit) {
      final wege = [for (final o in optionen) o.id == g.jetzt ? _Weg.jetzt : (g.gegangen.contains(o.id) ? _Weg.frueher : _Weg.nie)];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Fadenstueck(hoehe: 26),
          frage,
          SizedBox(height: 46, child: CustomPaint(painter: _Faecher(wege, auf: true))),
          // Hinter dem kürzeren Zettel läuft der Faden weiter bis zur nächsten Kurve.
          CustomPaint(
            painter: ende ? null : _Senkrechte((math.max(0, jetzt) + 0.5) / optionen.length),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final o in optionen) Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: karte(o)))],
            ),
          ),
          if (!ende) SizedBox(height: 40, child: CustomPaint(painter: _Faecher([for (final (i, w) in wege.indexed) i == jetzt || jetzt < 0 && i == 0 ? _Weg.jetzt : (w == _Weg.jetzt ? w : null)], auf: false))),
        ],
      );
    }
    // Am Handy steht eine Antwort unter der anderen, der Faden läuft links daneben.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Fadenstueck(hoehe: 22),
        frage,
        SizedBox(height: 26, child: CustomPaint(painter: _ZumRand())),
        for (final (i, o) in optionen.indexed)
          CustomPaint(
            painter: _Randfaden(o.id == g.jetzt ? _Weg.jetzt : (g.gegangen.contains(o.id) ? _Weg.frueher : _Weg.nie), schluss: ende && i == optionen.length - 1),
            child: Padding(padding: EdgeInsets.only(left: 34, bottom: i == optionen.length - 1 ? 4 : 12), child: karte(o)),
          ),
        if (!ende) SizedBox(height: 30, child: CustomPaint(painter: _ZumRand(zurueck: true))),
      ],
    );
  }
}

enum _Weg { jetzt, frueher, nie }

/// Eine Antwort: als Zettel, wenn man sie gegeben hat, sonst nur als Umriss.
class _Antwort extends StatefulWidget {
  const _Antwort(this.o, {required this.strecke, required this.meta, required this.jetzt, required this.gegangen, required this.nummer, required this.onAb});
  final WahlOption o;
  final Strecke strecke;
  final MetaStore meta;
  final bool jetzt, gegangen;
  final int nummer;

  /// Hier noch einmal abbiegen; `null`, wenn das nicht geht.
  final VoidCallback? onAb;

  @override
  State<_Antwort> createState() => _AntwortState();
}

class _AntwortState extends State<_Antwort> {
  bool _auf = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final o = widget.o, k = widget.strecke.kapitel;
    final ab = widget.onAb == null
        ? null
        : TextButton.icon(
            key: ValueKey('abbiegen-${o.id}'),
            onPressed: widget.onAb,
            style: TextButton.styleFrom(foregroundColor: widget.gegangen ? MDruck.rot : f.akzentHell, padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: const Size(48, 44), alignment: Alignment.centerLeft),
            icon: const Icon(Icons.alt_route_rounded, size: 20),
            label: Text(l.wege_abbiegen, style: MSchrift.von(context).knopf.copyWith(fontSize: 16)),
          );
    if (!widget.gegangen) {
      return _Gestrichelt(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(o.text, style: MSchrift.von(context).text.copyWith(color: f.papier.withValues(alpha: 0.86), height: 1.3)),
              const SizedBox(height: 4),
              ab ?? Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(l.wege_nie, style: MSchrift.von(context).leise)),
            ],
          ),
        ),
      );
    }
    final spaeter = Wege.spaeter(o, widget.strecke.folgen);
    final gewirkt = [for (final id in spaeter) if (widget.meta.ermittlungFertig(id) != null) int.parse(id.split('_').last)];
    return MBlatt(
      echt: true,
      samen: 200 + widget.nummer,
      neigung: const [-0.007, 0.006, 0.009, -0.004][widget.nummer % 4],
      hervorgehoben: widget.jetzt,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      onTap: o.zeilen.isEmpty
          ? null
          : () {
              Klang.instanz.spiele('blatt', laut: 0.4);
              setState(() => _auf = !_auf);
            },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(o.text, style: MDruckSchrift.hand.copyWith(fontSize: 21, height: 1.15, color: widget.jetzt ? MDruck.tinteBlau : MDruck.tinteLeise))),
            if (o.zeilen.isNotEmpty) Icon(_auf ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: MDruck.tinteLeise, semanticLabel: l.wege_nachlesen),
          ]),
          const SizedBox(height: 4),
          Text(widget.jetzt ? l.wege_deiner : l.wege_frueher, style: MDruckSchrift.leise.copyWith(color: widget.jetzt ? MDruck.rot : MDruck.tinteLeise, fontWeight: FontWeight.w600)),
          AnimatedSize(
            duration: MBewegung.normal(context),
            alignment: Alignment.topCenter,
            curve: Curves.easeOutCubic,
            child: !_auf
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      for (final z in o.zeilen)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text.rich(
                            TextSpan(children: [
                              if (z.wer case final w?) TextSpan(text: '${sprecherIn(k, widget.strecke.daten, w)?.name ?? l.wege_du}: ', style: const TextStyle(fontWeight: FontWeight.w700)),
                              TextSpan(text: z.text),
                            ]),
                            style: MDruckSchrift.text.copyWith(fontSize: 16, height: 1.4),
                          ),
                        ),
                    ]),
                  ),
          ),
          if (spaeter.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.gesture_rounded, size: 18, color: _rot),
                const SizedBox(width: 6),
                Expanded(child: Text(gewirkt.isEmpty ? l.wege_wirkt : l.wege_kam_wieder(gewirkt.join(', ')), style: MDruckSchrift.leise.copyWith(fontSize: 14.5))),
              ]),
            ),
          if (ab != null) Align(alignment: Alignment.centerLeft, child: ab),
        ],
      ),
    );
  }
}

class _Gestrichelt extends StatelessWidget {
  const _Gestrichelt({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return CustomPaint(foregroundPainter: _Umriss(f.papier.withValues(alpha: 0.42)), child: ColoredBox(color: f.grund.withValues(alpha: 0.78), child: child));
  }
}

class _Umriss extends CustomPainter {
  const _Umriss(this.farbe);
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) => _strichle(canvas, Path()..addRect((Offset.zero & size).deflate(1)), Paint()..color = farbe..style = PaintingStyle.stroke..strokeWidth = 1.6);

  @override
  bool shouldRepaint(_Umriss alt) => alt.farbe != farbe;
}

void _strichle(Canvas canvas, Path weg, Paint stift) {
  for (final m in weg.computeMetrics()) {
    for (var d = 0.0; d < m.length; d += 12) {
      canvas.drawPath(m.extractPath(d, math.min(d + 7, m.length)), stift);
    }
  }
}

void _faden(Canvas canvas, Path weg, _Weg art) {
  final stift = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
  switch (art) {
    case _Weg.jetzt:
      canvas
        ..drawPath(weg.shift(const Offset(1.5, 3)), Paint()..color = const Color(0x77000000)..style = PaintingStyle.stroke..strokeWidth = 3)
        ..drawPath(weg, stift..color = _rot..strokeWidth = 3);
    case _Weg.frueher:
      canvas.drawPath(weg, stift..color = _rot.withValues(alpha: 0.55)..strokeWidth = 1.8);
    case _Weg.nie:
      _strichle(canvas, weg, stift..color = const Color(0x99B9AFA0)..strokeWidth = 1.6);
  }
}

class _Fadenstueck extends StatelessWidget {
  const _Fadenstueck({required this.hoehe, this.unsichtbar = false});
  final double hoehe;
  final bool unsichtbar;

  @override
  Widget build(BuildContext context) => SizedBox(height: hoehe, child: unsichtbar ? null : CustomPaint(painter: const _Senkrechte()));
}

/// Der Faden läuft gerade durch.
class _Senkrechte extends CustomPainter {
  const _Senkrechte([this.wo = 0.5]);

  /// Anteil an der Breite.
  final double wo;

  @override
  void paint(Canvas canvas, Size size) => _faden(canvas, Path()..moveTo(size.width * wo, 0)..lineTo(size.width * wo, size.height), _Weg.jetzt);

  @override
  bool shouldRepaint(_Senkrechte alt) => alt.wo != wo;
}

/// Von der Frage zu den Antworten ([auf]) oder von der eigenen zurück in die Mitte.
class _Faecher extends CustomPainter {
  const _Faecher(this.wege, {required this.auf});
  final List<_Weg?> wege;
  final bool auf;

  @override
  void paint(Canvas canvas, Size size) {
    final mitte = size.width / 2;
    // Der rote Faden liegt oben.
    for (final (i, w) in wege.indexed.toList()..sort((a, b) => (b.$2?.index ?? 9).compareTo(a.$2?.index ?? 9))) {
      if (w == null) continue;
      final x = size.width * (i + 0.5) / wege.length;
      final (von, nach) = auf ? (mitte, x) : (x, mitte);
      _faden(canvas, Path()..moveTo(von, -4)..cubicTo(von, size.height * 0.7, nach, size.height * 0.3, nach, size.height + 6), w);
    }
  }

  @override
  bool shouldRepaint(_Faecher alt) => true;
}

const _rand = 13.0;

/// Aus der Mitte an den linken Rand und wieder zurück.
class _ZumRand extends CustomPainter {
  const _ZumRand({this.zurueck = false});
  final bool zurueck;

  @override
  void paint(Canvas canvas, Size size) {
    final (von, nach) = zurueck ? (_rand, size.width / 2) : (size.width / 2, _rand);
    _faden(canvas, Path()..moveTo(von, -2)..cubicTo(von, size.height * 0.9, nach, size.height * 0.1, nach, size.height + 1), _Weg.jetzt);
  }

  @override
  bool shouldRepaint(_ZumRand alt) => alt.zurueck != zurueck;
}

/// Der Faden am Rand mit dem Abzweig zur Antwort daneben.
class _Randfaden extends CustomPainter {
  const _Randfaden(this.weg, {required this.schluss});
  final _Weg weg;
  final bool schluss;

  @override
  void paint(Canvas canvas, Size size) {
    const y = 30.0;
    _faden(canvas, Path()..moveTo(_rand, 0)..lineTo(_rand, schluss ? y - 14 : size.height), _Weg.jetzt);
    _faden(canvas, Path()..moveTo(_rand, y - 16)..quadraticBezierTo(_rand, y, 38, y), weg);
    if (weg == _Weg.jetzt) canvas.drawCircle(const Offset(_rand, y - 15), 4.5, Paint()..color = _rot);
  }

  @override
  bool shouldRepaint(_Randfaden alt) => alt.weg != weg || alt.schluss != schluss;
}
