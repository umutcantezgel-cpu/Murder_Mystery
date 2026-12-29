import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../ermittlung/bausteine.dart';
import '../ermittlung/kapitel.dart';
import '../ermittlung/laden.dart';
import '../klang/geschichte.dart';
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'geschichte.dart';
import 'phantombild.dart';

/// Eine gestellte Frage oder ein vorgelegter Beweis mit der ganzen Antwort. Die Begrüßung hat keine [frage].
typedef Wortwechsel = ({String? frage, bool beweis, List<Zeile> zeilen});

/// Was eine Person in einem Kapitel gesagt hat.
typedef Protokoll = ({String kapitel, int nr, String titel, bool verhoert, List<Wortwechsel> worte});

/// Die Karte einer Person: wer sie ist und alles, was sie gesagt hat, das Neueste zuerst.
typedef Karteikarte = ({String id, Sprecher wer, List<Protokoll> protokolle, Sprecher? Function(String wer) andere});

/// Die Kartei der langen Geschichte. Personen gehören zu einer Reihe: dem Kürzel, mit dem ihre Kapitel
/// beginnen (`siegel`, `geschichte`). Hinein kommt nur, was schon gespielt ist.
abstract final class Kartei {
  static String reiheVon(String kapitel) => kapitel.substring(0, kapitel.lastIndexOf('_'));

  /// Was von einem Kapitel im Protokoll bleibt: `@person` für jede getroffene Person, dazu die gestellten
  /// Fragen und, mit `+`, die Antworten auf vorgelegte Beweise.
  static Set<String> mitschrift(Kapitel k, bool Function(String merkmal) weiss) {
    // Eine Person führt im Lauf des Abends mehrere Gespräche und antwortet auf dieselbe Karte jedes Mal anders.
    // Der Stand merkt sich, welche Antwort es war.
    final gehoert = {
      for (final g in k.gespraeche)
        for (final (i, r) in g.reaktionen.indexed)
          for (final f in r.fakten)
            if (weiss('reaktion:${g.id}:$i:$f')) '${g.person}:$f',
    };
    return {
      for (final g in k.gespraeche) ...[
        if (weiss('gruss:${g.id}')) '@${g.person}',
        for (final t in g.themen)
          if (weiss('thema:${t.id}')) ...['@${g.person}', t.id],
        for (final (i, r) in g.reaktionen.indexed)
          for (final f in r.fakten)
            if (gehoert.contains('${g.person}:$f') ? weiss('reaktion:${g.id}:$i:$f') : weiss('gezeigt:${g.person}:$f') && _moeglich(g, r, weiss)) '+${g.id}:$i:$f',
      ],
    };
  }

  /// Ältere Stände wissen nur, dass eine Karte gezeigt wurde. Dann zählt eine Antwort, wenn das Gespräch schon
  /// geführt wurde und alles da ist, was sie voraussetzt. Sonst stünde hier, was erst noch kommt.
  static bool _moeglich(Gespraech g, Reaktion r, bool Function(String merkmal) weiss) {
    bool war(List<String> wenn) => wenn.every((w) => w.split('|').any((t) => t.startsWith('!') || weiss(t)));
    return (weiss('gruss:${g.id}') || g.themen.any((t) => weiss('thema:${t.id}'))) && war(g.wenn) && war(r.wenn) && r.gibt.every(weiss);
  }

  /// Kapitel, aus denen es schon etwas zu lesen gibt: gelöste und das angefangene.
  static List<String> gespielt(MetaStore m, Iterable<String> kapitel) => [for (final k in kapitel) if (m.ermittlungFertig(k) != null || m.ermittlungsStand(k) != null) k];

  /// Stand die Person in einem früheren Kapitel der Reihe schon einmal vor uns? Braucht keine Dateien.
  static bool kennt(MetaStore m, List<String> alle, String kapitel, String person) => alle
      .takeWhile((k) => k != kapitel)
      .where((k) => reiheVon(k) == reiheVon(kapitel) && m.ermittlungFertig(k) != null)
      .any((k) => m.protokoll(k)?.contains('@$person') ?? true);

  /// Alle Karten der Reihe [reihe] in der Reihenfolge, in der man die Leute kennenlernt. Mit [vor] zählen nur
  /// die Kapitel davor.
  static Future<List<Karteikarte>> laden(MetaStore m, String reihe, {String? person, String? vor}) async {
    final alle = await Ermittlungen.verzeichnis();
    final orte = <String, Future<PartyDaten>>{};
    final karten = <String, Karteikarte>{};
    for (final id in gespielt(m, alle.kapitel.takeWhile((k) => k != vor).where((k) => reiheVon(k) == reihe))) {
      final k = await alle.lies(id);
      final daten = await (orte[k.akte] ??= Ermittlungen.ort(k.akte));
      final stand = m.ermittlungFertig(id) != null ? null : ((m.ermittlungsStand(id)?['merkmale'] as List?) ?? const []).cast<String>().toSet();
      final mit = stand == null ? m.protokoll(id) : mitschrift(k, stand.contains);
      Sprecher? sprecher(String wer) => sprecherIn(k, daten, wer);

      for (final p in {for (final g in k.gespraeche) g.person}) {
        if ((person != null && p != person) || !(mit?.contains('@$p') ?? true)) continue;
        final wer = sprecher(p);
        if (wer == null) continue;
        final worte = <Wortwechsel>[
          for (final g in k.gespraeche.where((g) => g.person == p)) ...[
            for (final t in g.themen)
              // Ohne Mitschrift (älterer Spielstand) steht alles da, was nicht von einer Entscheidung abhing.
              if (mit?.contains(t.id) ?? !t.wenn.any((w) => w.contains('!') || w.contains('wahl:'))) (frage: t.frage, beweis: false, zeilen: t.zeilen),
            for (final (i, r) in g.reaktionen.indexed)
              for (final f in r.fakten.where((f) => mit?.contains('+${g.id}:$i:$f') ?? false).take(1))
                if (r.zeilen.isNotEmpty) (frage: k.faktVon[f]?.titel, beweis: true, zeilen: r.zeilen),
          ],
        ];
        // Wer nur gegrüßt wurde, hat wenigstens seinen Gruß auf der Karte.
        if (worte.isEmpty) worte.add((frage: null, beweis: false, zeilen: k.gespraeche.firstWhere((g) => g.person == p).gruss));
        if (worte.every((w) => w.zeilen.isEmpty)) continue;
        final Protokoll neu = (kapitel: id, nr: k.nr, titel: k.titel, verhoert: k.verhoere.any((v) => v.person == p && (stand == null || stand.contains('verhoer:${v.id}'))), worte: worte);
        karten[p] = (id: p, wer: wer, protokolle: [neu, ...?karten[p]?.protokolle], andere: sprecher);
      }
    }
    return karten.values.toList();
  }
}

/// Der Karteikasten (Route `/geschichte/kartei`).
class KarteiSeite extends StatefulWidget {
  const KarteiSeite({super.key, this.reihe});

  final String? reihe;

  @override
  State<KarteiSeite> createState() => _KarteiSeiteState();
}

class _KarteiSeiteState extends State<KarteiSeite> {
  late final _meta = context.read<MetaStore>();
  late final Future<List<(String, String)>> _reihen = () async {
    final g = await Geschichte.laden();
    return [
      for (final r in {for (final k in Kartei.gespielt(_meta, g.kapitel.map((k) => k.id))) Kartei.reiheVon(k)})
        (r, g.teile.where((t) => t.akte == r).firstOrNull?.titel ?? ''),
    ];
  }();
  String? _reihe;
  final Map<String, Future<List<Karteikarte>>> _karten = {};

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
            final reihe = _reihe ?? (reihen.any((r) => r.$1 == widget.reihe) ? widget.reihe : reihen.lastOrNull?.$1);
            final karten = reihe == null ? null : _karten[reihe] ??= Kartei.laden(_meta, reihe);
            String name((String, String) r) => r.$2.isEmpty ? l.kartei_detektei : r.$2;
            return FutureBuilder(
              future: karten,
              builder: (context, da) {
                final fertig = snap.hasData && (reihe == null || da.connectionState == ConnectionState.done);
                final liste = fertig ? da.data ?? const <Karteikarte>[] : const <Karteikarte>[];
                return MKulisse(
                  akte: reihe == 'geschichte' ? '' : reihe ?? '',
                  offen: 0.42,
                  child: MRahmen(
                    weit: true,
                    marke: reihen.where((r) => r.$1 == reihe).map(name).firstOrNull,
                    titel: l.kartei_titel,
                    untertitel: !fertig ? null : (liste.isEmpty ? l.kartei_leer : l.kartei_zahl(liste.length)),
                    aktionen: [
                      if (reihe != null && liste.length >= 3)
                        MKnopf(
                          text: l.phantom_titel,
                          icon: Icons.face_retouching_natural_rounded,
                          onPressed: () async {
                            await zeigePhantombild(context, _meta, reihe);
                            if (mounted) setState(() {});
                          },
                        ),
                      MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.geschichte)),
                    ],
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
                            : LayoutBuilder(
                                key: ValueKey(reihe),
                                builder: (context, box) {
                                  final gross = MediaQuery.textScalerOf(context).scale(10) > 15;
                                  final spalten = gross ? 1 : (box.maxWidth / 165).floor().clamp(2, 5);
                                  const luft = 16.0;
                                  final breite = math.min(gross ? 260.0 : 400.0, (box.maxWidth - (spalten - 1) * luft) / spalten - 0.01);
                                  return Wrap(
                                    spacing: luft,
                                    runSpacing: 22,
                                    children: [
                                      for (final (i, k) in liste.indexed)
                                        SizedBox(width: breite, child: Personenkarte(k, key: ValueKey('person-${k.id}'), nummer: i, onTap: () => zeigeKartei(context, k))),
                                    ],
                                  );
                                },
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

/// Ein Reiter im Kasten.
class Kastenreiter extends StatelessWidget {
  const Kastenreiter({super.key, required this.text, required this.an, required this.onTap});

  final String text;
  final bool an;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Semantics(
      button: true,
      selected: an,
      child: Material(
        color: an ? f.signal : f.flaecheHoch.withValues(alpha: 0.86),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(9))),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              child: Text(text, style: MSchrift.von(context).knopf.copyWith(fontSize: 17, color: an ? Colors.white : f.papier)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine Karte im Kasten: Name auf der Kopflinie, darunter das Bild.
class Personenkarte extends StatelessWidget {
  const Personenkarte(this.karte, {super.key, required this.nummer, required this.onTap});

  final Karteikarte karte;
  final int nummer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final farbe = sprecherFarbe(karte.wer.look);
    return Semantics(
      button: true,
      label: '${karte.wer.name}, ${karte.wer.rolle}. ${_kapitel(l)}',
      excludeSemantics: true,
      child: MBlatt(
        echt: true,
        art: PapierArt.karteikarte,
        linien: false,
        kopfLinie: 46,
        samen: 40 + nummer * 13,
        neigung: const [-0.012, 0.009, 0.004, -0.007, 0.013][nummer % 5],
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
        onTap: onTap,
        ruht: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 36, child: Align(alignment: Alignment.centerLeft, child: FittedBox(fit: BoxFit.scaleDown, child: Text(karte.wer.name, style: MDruckSchrift.hand.copyWith(fontSize: 23))))),
            const SizedBox(height: 10),
            AspectRatio(
              aspectRatio: 1.06,
              child: ClipRect(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(farbe, Colors.white, 0.55)!, Color.lerp(farbe, Colors.black, 0.18)!])),
                  child: LayoutBuilder(
                    builder: (context, box) => OverflowBox(
                      maxWidth: box.maxWidth * 1.12,
                      maxHeight: box.maxWidth * 1.12,
                      alignment: const Alignment(0, -0.2),
                      child: Portrait(look: karte.wer.look, size: box.maxWidth * 1.12, background: false),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(karte.wer.rolle, maxLines: 2, overflow: TextOverflow.ellipsis, style: MDruckSchrift.leise.copyWith(fontSize: 14, height: 1.2, color: MDruck.tinte)),
            const SizedBox(height: 3),
            Text(_kapitel(l), style: MDruckSchrift.maschine.copyWith(fontSize: 12.5, color: MDruck.tinteLeise)),
          ],
        ),
      ),
    );
  }

  /// „Kapitel 1–5, 7“
  String _kapitel(L l) {
    final nr = [for (final p in karte.protokolle.reversed) p.nr], teile = <String>[];
    for (var i = 0; i < nr.length; i++) {
      final ab = i;
      while (i + 1 < nr.length && nr[i + 1] == nr[i] + 1) {
        i++;
      }
      teile.add(i - ab < 2 ? nr.sublist(ab, i + 1).join(', ') : '${nr[ab]}–${nr[i]}');
    }
    return l.kartei_kapitel(nr.length, teile.join(', '));
  }
}

/// Zieht die Karte aus dem Kasten: über der ganzen Seite, mit allem, was die Person gesagt hat.
Future<void> zeigeKartei(BuildContext context, Karteikarte karte) {
  Klang.instanz.spiele('karte', laut: 0.6);
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      transitionDuration: MBewegung.normal(context),
      reverseTransitionDuration: MBewegung.schnell(context),
      pageBuilder: (seite, _, _) => KarteiAuszug(karte: karte, onZu: () => Navigator.of(seite).pop()),
      transitionsBuilder: (_, auf, _, kind) => FadeTransition(opacity: auf, child: SlideTransition(position: Tween(begin: const Offset(0, 0.08), end: Offset.zero).animate(CurvedAnimation(parent: auf, curve: Curves.easeOutCubic)), child: kind)),
    ),
  );
}

/// Die gezogene Karte: links (am Handy oben) die Person, daneben je Kapitel ein Blatt mit dem Protokoll.
/// Ein Wortwechsel lässt sich antippen und noch einmal hören.
class KarteiAuszug extends StatefulWidget {
  const KarteiAuszug({super.key, required this.karte, required this.onZu});

  final Karteikarte karte;
  final VoidCallback onZu;

  @override
  State<KarteiAuszug> createState() => _KarteiAuszugState();
}

class _KarteiAuszugState extends State<KarteiAuszug> {
  late String? _offen = widget.karte.protokolle.first.kapitel;
  Kapitelstimme? _stimme;

  /// Welche Zeile gerade gesprochen wird: Wortwechsel und Zeile darin, −1 für die Frage.
  (int, int)? _dran;

  @override
  void initState() {
    super.initState();
    _holeStimme();
  }

  @override
  void dispose() {
    _stimme?.dispose();
    super.dispose();
  }

  Future<void> _holeStimme() async {
    final fuer = _offen;
    final alt = _stimme;
    _stimme = null;
    alt?.dispose();
    if (fuer == null) return;
    final neu = await Kapitelstimme.laden(fuer);
    if (!mounted || _offen != fuer) return neu.dispose();
    setState(() => _stimme = neu);
  }

  void _schlageAuf(String kapitel) {
    Klang.instanz.spiele('karte', laut: 0.5);
    setState(() {
      _dran = null;
      _offen = _offen == kapitel ? null : kapitel;
    });
    _holeStimme();
  }

  Future<void> _hoere(int nr, Wortwechsel w) async {
    final stimme = _stimme;
    if (stimme == null || !stimme.gibtEs) return;
    if (_dran?.$1 == nr) {
      stimme.stopp();
      return setState(() => _dran = null);
    }
    final frage = w.beweis ? null : w.frage;
    final vorab = frage != null && w.zeilen.firstOrNull?.wer != 'ich' ? 1 : 0;
    final fertig = await stimme.sprichAlle([if (vorab == 1) ('ich', frage!), for (final z in w.zeilen) (z.wer, z.text)], vor: (i) {
      if (mounted) setState(() => _dran = (nr, i - vorab));
    });
    if (mounted && fertig) setState(() => _dran = null);
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final wer = widget.karte.wer;
    final farbe = sprecherFarbe(wer.look);
    final kopf = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        MSignalstrich(farbe: farbe),
        const SizedBox(height: 10),
        Semantics(header: true, child: MGanzeWorte(wer.name, minimum: 24, stil: s.titel.copyWith(fontSize: breit ? 68 : 40, height: 1, shadows: const [Shadow(color: Color(0xB3000000), blurRadius: 14)]))),
        if (wer.rolle.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(wer.rolle, style: s.leise.copyWith(fontSize: breit ? 20 : 16, color: f.papier, shadows: const [Shadow(color: Color(0xB3000000), blurRadius: 10)]))),
      ],
    );
    final blaetter = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final (i, p) in widget.karte.protokolle.indexed) _blatt(i, p)]);
    return Material(
      color: f.grund.withValues(alpha: 0.98),
      child: MFokusFang(
      onZurueck: widget.onZu,
      child: LayoutBuilder(
        builder: (context, box) {
          final h = box.maxHeight, w = box.maxWidth;
          final mitFigur = h >= 520 && MediaQuery.textScalerOf(context).scale(10) <= 15;
          final figur = breit ? math.min(h * 0.86, w * 0.46) : math.min(w * 0.78, h * 0.38);
          final zu = Positioned(top: rand.top + (breit ? MMass.s20 : MMass.s8), right: breit ? MMass.s20 : MMass.s8, child: ZuKnopf(onZu: widget.onZu));
          if (!mitFigur) {
            return Stack(children: [
              RollFlaeche(
                padding: EdgeInsets.fromLTRB(MMass.s20, rand.top + MMass.s20, MMass.s20, rand.bottom + MMass.s32),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Padding(padding: const EdgeInsets.only(right: 56, bottom: MMass.s20), child: kopf), blaetter]),
              ),
              zu,
            ]);
          }
          final oben = breit ? 0.0 : rand.top + figur * 0.86;
          return Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: RadialGradient(center: Alignment(breit ? -0.55 : 0.4, breit ? 0.1 : -0.7), radius: breit ? 0.8 : 1, colors: [Color.lerp(f.grund, farbe, 0.42)!.withValues(alpha: 0.7), f.grund.withValues(alpha: 0)])),
                ),
              ),
              Positioned(
                left: breit ? w * 0.23 - figur / 2 : null,
                right: breit ? null : -figur * 0.06,
                bottom: breit ? 0 : null,
                top: breit ? null : rand.top + 6,
                width: figur,
                height: figur,
                child: ExcludeSemantics(
                  child: ListenableBuilder(
                    listenable: _stimme ?? const AlwaysStoppedAnimation(0),
                    builder: (context, _) => LebendesPortrait(look: wer.look, size: figur, stimmung: PortraitStimmung.freundlich, spricht: _redet, kante: farbe, accent: farbe),
                  ),
                ),
              ),
              Positioned(left: breit ? 56 : MMass.s20, top: rand.top + (breit ? 44 : MMass.s24), width: breit ? w * 0.36 : w * 0.56, child: kopf),
              Positioned(
                left: breit ? w * 0.47 : 0,
                right: 0,
                top: oben,
                bottom: 0,
                child: RollFlaeche(
                  padding: EdgeInsets.fromLTRB(breit ? MMass.s20 : 14, breit ? 72 : MMass.s8, breit ? 84 : 14, rand.bottom + MMass.s32),
                  child: blaetter,
                ),
              ),
              zu,
            ],
          );
        },
      ),
      ),
    );
  }

  /// Spricht gerade die Person selbst?
  bool get _redet {
    final d = _dran, st = _stimme;
    if (d == null || st == null || d.$2 < 0) return false;
    final p = widget.karte.protokolle.where((p) => p.kapitel == _offen).firstOrNull;
    final z = p?.worte[d.$1].zeilen[d.$2];
    return z != null && z.wer == widget.karte.id && st.klingt(z.wer, z.text);
  }

  Widget _blatt(int i, Protokoll p) {
    final l = L.of(context);
    final auf = _offen == p.kapitel;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: MBlatt(
        key: ValueKey('protokoll-${p.kapitel}'),
        echt: true,
        art: i.isEven ? PapierArt.karteikarte : PapierArt.akte,
        linien: false,
        kopfLinie: 7,
        samen: 70 + i * 19,
        neigung: auf ? 0 : const [-0.006, 0.005, -0.003][i % 3],
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
        child: AnimatedSize(
          duration: MBewegung.normal(context),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                button: true,
                expanded: auf,
                child: InkWell(
                  onTap: () => _schlageAuf(p.kapitel),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.kartei_kapitel_nr(p.nr), style: MDruckSchrift.maschine.copyWith(fontSize: 13.5, color: MDruck.rot)),
                            Text(p.titel, style: MDruckSchrift.ueberschrift.copyWith(fontSize: 22, height: 1.15)),
                          ],
                        ),
                      ),
                      if (p.verhoert) Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: MStempel(text: l.kartei_verhoert, farbe: MDruck.rot, groesse: 15, winkel: -0.07)),
                      Icon(auf ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: MDruck.tinteLeise),
                    ],
                  ),
                ),
              ),
              if (auf)
                for (final (n, w) in p.worte.indexed) _wechsel(l, n, w),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wechsel(L l, int n, Wortwechsel w) {
    final hoerbar = (_stimme?.gibtEs ?? false) && w.zeilen.any((z) => _stimme!.hat(z.wer, z.text));
    final laeuft = _dran?.$1 == n;
    final frage = w.beweis ? (w.frage == null ? l.kartei_beweis : l.kartei_beweis_titel(w.frage!)) : w.frage;
    final leise = MDruckSchrift.text.copyWith(fontSize: 16, height: 1.4, color: MDruck.tinteLeise, fontStyle: FontStyle.italic);
    Widget zeile(int i, Zeile z) {
      final stil = MDruckSchrift.text.copyWith(fontSize: 16.5, height: 1.42);
      final (text, art) = switch (z.wer) {
        null => (z.text, leise),
        'ich' => (z.text, MDruckSchrift.hand.copyWith(fontSize: 20)),
        final p when p == widget.karte.id => (z.text, stil),
        final p => ('${widget.karte.andere(p)?.name ?? p}: ${z.text}', stil.copyWith(color: MDruck.tinteLeise)),
      };
      return AnimatedContainer(
        duration: MBewegung.schnell(context),
        margin: const EdgeInsets.only(top: 5),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        color: _dran == (n, i) ? const Color(0x66FFD54A) : const Color(0x00FFD54A),
        child: Text(text, style: art),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: MMass.s16),
      child: InkWell(
        key: ValueKey('wechsel-$n'),
        onTap: hoerbar ? () => _hoere(n, w) : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (frage != null)
                    AnimatedContainer(
                      duration: MBewegung.schnell(context),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      color: _dran == (n, -1) ? const Color(0x66FFD54A) : const Color(0x00FFD54A),
                      child: Text(frage, style: w.beweis ? MDruckSchrift.maschine.copyWith(fontSize: 15, color: MDruck.rot) : MDruckSchrift.hand.copyWith(fontSize: 22)),
                    ),
                  for (final (i, z) in w.zeilen.indexed) zeile(i, z),
                ],
              ),
            ),
            if (hoerbar)
              Semantics(
                button: true,
                label: laeuft ? l.kartei_halt : l.kartei_hoeren,
                child: SizedBox.square(dimension: 44, child: Icon(laeuft ? Icons.stop_circle_outlined : Icons.volume_up_outlined, color: laeuft ? MDruck.rot : MDruck.tinteBlau, size: 24)),
              ),
          ],
        ),
      ),
    );
  }
}
