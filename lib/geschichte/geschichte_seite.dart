import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../app/vollbild_knopf.dart';
import '../detektei/filmplakat.dart' show MAktentitel;
import '../ermittlung/bausteine.dart' show WahlZeile;
import '../geraet/bewertung.dart';
import '../klang/geschichte.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'abzeichen.dart' show siegelTat;
import 'gericht_bilder.dart';
import 'geschichte.dart';
import 'kapitelwand.dart';
import 'nachtradio.dart';
import 'postwand.dart';
import 'schattenriss.dart';
import 'verhandlung.dart';
import 'zustellung.dart';

typedef _Alles = ({Geschichte g, List<Radiofolge> radio, List<Zustellung> post, List<Vorladung> gericht});

/// Alles, was die Übersicht braucht, aus denselben Dateien wie die einzelnen Seiten.
Future<_Alles> _laden() async {
  final (g, radio, post, gericht) = await (Geschichte.laden(), Radiofolge.laden(), Zustellung.laden(), Verhandlung.vorladungen()).wait;
  return (g: g, radio: radio, post: post, gericht: gericht);
}

/// Die große Geschichte (Route `/geschichte`), aufgebaut wie der Start des Spiels: Der gewählte
/// Teil füllt die Seite mit seinem Raum und Schriftzug, daneben seine Kapitel mit Nachtradio und
/// Zustellungen, unten alle zehn Teile als Schattenrisse an einem roten Faden.
class GeschichteSeite extends StatefulWidget {
  const GeschichteSeite({super.key, this.teil});

  /// Welcher Teil aufgeschlagen ist; ohne Angabe der, in dem es weitergeht.
  final String? teil;

  @override
  State<GeschichteSeite> createState() => _GeschichteSeiteState();
}

class _GeschichteSeiteState extends State<GeschichteSeite> {
  late Future<_Alles> _alles = _laden();
  late String? _teil = widget.teil;

  @override
  void initState() {
    super.initState();
    Bewertung.vielleicht(context.read<MetaStore>());
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    return KapitelMusik(
      akte: null,
      szene: Kapitelszene.titel,
      child: FutureBuilder(
        future: _alles,
        builder: (context, snap) {
          final alles = snap.data;
          if (alles == null) {
            return Scaffold(
              backgroundColor: MFarben.von(context).grund,
              body: MRahmen(
                aktionen: [
                  if (snap.hasError) MKnopf(text: l.abend_nochmal, icon: Icons.replay_rounded, onPressed: () => setState(() { _alles = _laden(); })),
                  MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.detektei)),
                ],
                child: Text(snap.hasError ? l.geschichte_fehler : l.abend_laedt, style: MSchrift.von(context).leise),
              ),
            );
          }
          final g = alles.g;
          final dran = g.naechstes(meta);
          // Aufgeschlagen: die eigene Wahl, sonst der Teil mit dem nächsten Kapitel, sonst der letzte offene.
          final teil = g.teile.where((t) => t.id == _teil).firstOrNull ??
              g.teile.where((t) => t.kapitel.any((k) => k.id == dran?.id)).firstOrNull ??
              g.teile.lastWhere((t) => g.teilOffen(meta, t), orElse: () => g.teile.first);
          // Was für sich steht, geht bei sich weiter.
          final weiter = teil.frei ? teil.naechstes(meta) ?? dran : dran;
          final sicht = _Sicht(alles: alles, meta: meta, teil: teil, weiter: weiter, onWahl: (t) => setState(() => _teil = t.id));
          return AkteThema(
            akte: teil.akte ?? '',
            child: Builder(
              builder: (context) => Scaffold(
                backgroundColor: MFarben.von(context).grund,
                body: MKulisse(akte: teil.akte ?? '', offen: 0.86, child: MRahmen.doppelseite(context) ? _Leinwand(sicht) : _Handzettel(sicht)),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Was beide Fassungen der Seite zeigen.
class _Sicht {
  const _Sicht({required this.alles, required this.meta, required this.teil, required this.weiter, required this.onWahl});

  final _Alles alles;
  final MetaStore meta;
  final GeschichteTeil teil;

  /// Das nächste ungelöste Kapitel der ganzen Geschichte, in einem freien Teil dessen eigenes.
  final GeschichteKapitel? weiter;
  final ValueChanged<GeschichteTeil> onWahl;

  Geschichte get g => alles.g;

  /// Was die Marke über dem Titel zählt: die Reihe der großen Geschichte, in einem freien Teil nur dessen Kapitel.
  List<GeschichteTeil> get reihe => teil.frei ? [teil] : g.reihe;
  int get fertig => reihe.fold(0, (n, t) => n + t.geschafft(meta));
  int get zahl => reihe.fold(0, (n, t) => n + t.kapitel.length);
  bool get gespielt => g.kapitel.any((k) => meta.ermittlungFertig(k.id) != null);
}

Widget _zurueck(BuildContext context) =>
    MKnopf(text: L.of(context).common_back, art: MKnopfArt.leise, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.detektei));

/// PC, Steam Deck und Tablet quer.
class _Leinwand extends StatelessWidget {
  const _Leinwand(this.s);

  final _Sicht s;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final g = MediaQuery.sizeOf(context);
    final f = MFarben.von(context);
    final rand = (g.width * 0.035).clamp(28.0, 72.0), platz = g.width / MediaQuery.textScalerOf(context).scale(1);
    final karte = math.min((g.width - 2 * rand) / s.g.teile.length - 16, g.height * 0.145).clamp(76.0, 150.0);
    final streifen = _Teilreihe.hoehe(karte);
    return MHintergrund(
      child: Stack(
        children: [
          // Rechts liegen die Kapitel auf dunklem Grund, unten die Schattenrisse.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.82), f.grund.withValues(alpha: 0.9)], stops: const [0, 0.42, 0.62, 1]),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: streifen * 1.5,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.92), f.grund], stops: const [0, 0.4, 1]),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(rand - 16, 14, rand - 12, 0),
                  child: Row(children: [
                    _zurueck(context),
                    const Spacer(),
                    for (final (text, zeichen, wohin) in [
                      ..._Faecher.alle(l),
                      (l.gemeinsam_titel, Icons.group_outlined, Routes.gemeinsam),
                    ])
                      // Im schmalen Fenster und bei großer Schrift genügt das Zeichen, dazwischen nur bei den letzten beiden.
                      platz >= 1460 || platz >= 1260 && wohin != Routes.geschichteAbzeichen && wohin != Routes.gemeinsam
                          ? MKnopf(text: text, art: MKnopfArt.leise, icon: zeichen, onPressed: () => context.go(wohin))
                          : IconButton(tooltip: text, icon: Icon(zeichen, color: f.papier), onPressed: () => context.go(wohin)),
                    const VollbildKnopf(),
                    MTonSchalter(an: l.ton_an, aus: l.ton_aus),
                  ]),
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 11,
                        child: LayoutBuilder(
                          builder: (context, box) => SingleChildScrollView(
                            padding: EdgeInsets.only(left: rand, right: MMass.s32),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minHeight: box.maxHeight),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _Titelblock(s, groesse: math.min(g.width * 0.062, g.height * 0.12).clamp(48.0, 128.0)),
                                  const SizedBox(height: MMass.s24),
                                  _Weiter(s),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 10,
                        child: Padding(
                          padding: EdgeInsets.only(right: rand),
                          child: RollFlaeche(
                            key: ValueKey('kapitel-von-${s.teil.id}'),
                            padding: const EdgeInsets.only(top: MMass.s16, bottom: MMass.s24, right: MMass.s8),
                            child: _Kapitelliste(s),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(padding: const EdgeInsets.only(bottom: 18), child: _Teilreihe(s, breite: karte, rand: rand)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Handy und Tablet hochkant: der Raum oben, darunter Teile, Kapitel, Radio und Post.
class _Handzettel extends StatelessWidget {
  const _Handzettel(this.s);

  final _Sicht s;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final g = MediaQuery.sizeOf(context);
    final f = MFarben.von(context);
    final oben = MediaQuery.paddingOf(context).top;
    final rand = g.width >= 600 ? 36.0 : 20.0;
    final buehne = math.min(g.height * 0.5, g.width * 1.05).roundToDouble();
    return ColoredBox(
      color: f.grund,
      child: RollFlaeche(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: buehne,
              child: Stack(
                children: [
                  Positioned.fill(child: Kulissenbild(akte: s.teil.akte ?? '')),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [f.grund.withValues(alpha: 0.7), f.nachtOben.withValues(alpha: 0.16), f.grund.withValues(alpha: 0.2), f.grund],
                          stops: const [0, 0.26, 0.5, 1],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: rand - 16,
                    right: rand - 10,
                    top: oben + 4,
                    child: Row(children: [
                      _zurueck(context),
                      const Spacer(),
                      MTonSchalter(an: l.ton_an, aus: l.ton_aus)]),
                  ),
                  Positioned(left: rand, right: rand, bottom: 0, child: _Titelblock(s, groesse: math.min(g.width * 0.135, 92), text: false)),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(rand, MMass.s12, rand, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(s.teil.text, style: MPapierSchrift.erzaehler),
                const SizedBox(height: MMass.s16),
                _Weiter(s, breit: true),
                const SizedBox(height: MMass.s12),
                MKnopf(text: l.gemeinsam_titel, art: MKnopfArt.zweit, breit: true, icon: Icons.group_outlined, onPressed: () => context.go(Routes.gemeinsam)),
                if (s.gespielt) ...[const SizedBox(height: MMass.s12), const _Faecher()],
              ]),
            ),
            const SizedBox(height: MMass.s24),
            _Teilreihe(s, breite: g.width >= 600 ? 118 : 92, rand: rand),
            Padding(padding: EdgeInsets.fromLTRB(rand, MMass.s16, rand, MMass.s32), child: _Kapitelliste(s)),
          ],
        ),
      ),
    );
  }
}

/// Marke, Schriftzug des Teils, Datum und worum es geht.
class _Titelblock extends StatelessWidget {
  const _Titelblock(this.s, {required this.groesse, this.text = true});

  final _Sicht s;
  final double groesse;
  final bool text;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final t = s.teil;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${t.frei ? t.datum : s.g.titel}  ·  ${l.geschichte_fortschritt(s.fertig, s.zahl)}', style: MPapierSchrift.marke.copyWith(color: f.akzentHell)),
        SizedBox(height: groesse * 0.1),
        MAktentitel(akte: t.akte ?? '', titel: t.titel, groesse: groesse),
        SizedBox(height: groesse * 0.08),
        Text(t.frei ? '${t.untertitel}.' : '${t.datum}. ${t.untertitel}.', style: MPapierSchrift.leise.copyWith(fontSize: text ? 19 : 16, color: f.papier)),
        if (text) ...[
          const SizedBox(height: MMass.s12),
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 580), child: Text(t.text, style: MPapierSchrift.erzaehler.copyWith(fontSize: 22))),
        ],
      ],
    );
  }
}

/// Der eine große Knopf: dort weiter, wo die Geschichte steht.
class _Weiter extends StatelessWidget {
  const _Weiter(this.s, {this.breit = false});

  final _Sicht s;
  final bool breit;

  @override
  Widget build(BuildContext context) {
    final k = s.weiter;
    if (k == null) return const SizedBox.shrink();
    final l = L.of(context);
    final anfang = s.teil.frei ? s.teil.kapitel.first : s.g.kapitel.first;
    final neu = s.meta.ermittlungFertig(anfang.id) == null && s.meta.ermittlungsStand(k.id) == null;
    return Column(
      crossAxisAlignment: breit ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        MKnopf(text: neu ? l.geschichte_beginnen : l.geschichte_weiter, icon: Icons.play_arrow_rounded, gross: true, breit: breit, onPressed: () => context.go(Routes.ermittlungVon(k.id))),
        const SizedBox(height: MMass.s8),
        Text('${l.geschichte_als_naechstes}: ${k.titel}', style: MPapierSchrift.leise.copyWith(fontSize: 17)),
      ],
    );
  }
}

/// Alle Teile nebeneinander an einem roten Faden; was für sich steht, hängt nicht daran. Was noch nicht dran war, ist eine leere
/// Karte, was gerade läuft, ein halber Schattenriss.
class _Teilreihe extends StatefulWidget {
  const _Teilreihe(this.s, {required this.breite, required this.rand});

  final _Sicht s;
  final double breite, rand;

  static double hoehe(double breite) => breite * 1.32 * 1.1 + 34;

  @override
  State<_Teilreihe> createState() => _TeilreiheState();
}

class _TeilreiheState extends State<_Teilreihe> {
  static const _luecke = 16.0;
  final _rolle = ScrollController();

  int get _stelle => widget.s.g.teile.indexOf(widget.s.teil);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _zeigen(sofort: true));
  }

  @override
  void didUpdateWidget(_Teilreihe alt) {
    super.didUpdateWidget(alt);
    if (alt.s.teil.id != widget.s.teil.id) WidgetsBinding.instance.addPostFrameCallback((_) => _zeigen());
  }

  @override
  void dispose() {
    _rolle.dispose();
    super.dispose();
  }

  void _zeigen({bool sofort = false}) {
    if (!mounted || !_rolle.hasClients) return;
    final p = _rolle.position;
    final ziel = (_stelle * (widget.breite + _luecke) + widget.breite / 2 + widget.rand - p.viewportDimension / 2).clamp(0.0, p.maxScrollExtent);
    sofort || MBewegung.ruhig(context) ? _rolle.jumpTo(ziel) : _rolle.animateTo(ziel, duration: MBewegung.normal(context), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final teile = widget.s.g.teile;
    final gespannt = teile.lastIndexWhere((t) => !t.frei && widget.s.g.teilOffen(widget.s.meta, t));
    final breite = widget.breite;
    final reihe = 2 * widget.rand + teile.length * breite + (teile.length - 1) * _luecke;
    return LayoutBuilder(
      builder: (context, box) {
        // Passt alles nebeneinander, steht die Reihe in der Mitte.
        final rand = widget.rand + math.max(0, (box.maxWidth - reihe) / 2);
        return SizedBox(
          height: _Teilreihe.hoehe(breite),
          child: SingleChildScrollView(
            controller: _rolle,
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: EdgeInsets.symmetric(horizontal: rand),
            child: CustomPaint(
              painter: _Faden(anzahl: gespannt + 1, schritt: breite + _luecke, mitte: breite / 2, y: _Teilreihe.hoehe(breite) - 34 - breite * 1.32 + 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (i, t) in teile.indexed) ...[if (i > 0) const SizedBox(width: _luecke), _karte(t, i)],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _karte(GeschichteTeil t, int i) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = widget.s;
    final offen = s.g.teilOffen(s.meta, t), fertig = t.fertig(s.meta), an = t.id == s.teil.id;
    void nimm() => s.onWahl(t);
    return Semantics(
      button: true,
      selected: an,
      label: '${t.titel}, ${t.datum}. ${fertig ? l.geschichte_geloest : (offen ? l.geschichte_offen : l.geschichte_versiegelt)}',
      excludeSemantics: true,
      onTap: nimm,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('teil-${t.id}'),
          onTap: nimm,
          onFocusChange: (hat) => hat && !an ? nimm() : null,
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          child: SizedBox(
            width: widget.breite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: an ? 1.1 : 1,
                  alignment: Alignment.bottomCenter,
                  duration: MBewegung.schnell(context),
                  curve: Curves.easeOutCubic,
                  child: Transform.rotate(
                    angle: an ? 0 : const [-0.025, 0.02, -0.012, 0.028, -0.018][i % 5],
                    child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(border: Border.all(color: an ? Colors.white : Colors.transparent, width: 3)),
                      child: Opacity(opacity: offen || an ? 1 : 0.55, child: Schattenriss(wer: t.bild, breite: widget.breite, offen: !offen, halb: offen && !fertig)),
                    ),
                  ),
                ),
                SizedBox(
                  height: 34,
                  child: Center(
                    child: fertig
                        ? Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.check_rounded, size: 18, color: f.akzentHell), const SizedBox(width: 4), Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(l.geschichte_geloest, style: MPapierSchrift.leise.copyWith(fontSize: 14, color: f.akzentHell))))])
                        : Text(offen ? '${t.geschafft(s.meta)} / ${t.kapitel.length}' : '', style: MPapierSchrift.leise.copyWith(fontSize: 14, color: an ? f.papier : null)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Der rote Faden hängt von Karte zu Karte, so weit die Geschichte schon reicht.
class _Faden extends CustomPainter {
  const _Faden({required this.anzahl, required this.schritt, required this.mitte, required this.y});

  final int anzahl;
  final double schritt, mitte, y;

  @override
  void paint(Canvas canvas, Size size) {
    if (anzahl < 2) return;
    final weg = Path()..moveTo(mitte, y);
    for (var i = 1; i < anzahl; i++) {
      final x = mitte + i * schritt;
      weg.quadraticBezierTo(x - schritt / 2, y - 26, x, y);
    }
    canvas
      ..drawPath(weg.shift(const Offset(0, 3)), Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0x66000000))
      ..drawPath(weg, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = const Color(0xFFD23344));
  }

  @override
  bool shouldRepaint(_Faden alt) => alt.anzahl != anzahl || alt.schritt != schritt || alt.y != y;
}

/// Die Kapitel des gewählten Teils mit der Folge des Nachtradios, darunter die Zustellungen.
class _Kapitelliste extends StatelessWidget {
  const _Kapitelliste(this.s);

  final _Sicht s;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final t = s.teil;
    final meta = s.meta;
    final folge = s.alles.radio.where((r) => r.nach == t.id && meta.ermittlungFertig(r.ab) != null).firstOrNull;
    final post = t.fertig(meta) ? s.alles.post.where((z) => z.nach == t.id).toList() : const <Zustellung>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (t.kapitel.isEmpty) Text(l.geschichte_kommt_noch, style: MPapierSchrift.erzaehler),
        // Mit sehr großer Schrift passt nichts mehr unter ein Foto, dann bleibt es bei der Liste.
        if (MediaQuery.textScalerOf(context).scale(10) <= 15)
          Kapitelwand([
            for (final (i, k) in t.kapitel.indexed) ...[
              _bild(context, l, i, k),
              if (folge != null && k.id == folge.ab)
                Radiobild(
                  schluessel: ValueKey('radio-${folge.nr}'),
                  titel: folge.titel,
                  text: '${l.geschichte_nachtradio}: ${folge.titel}. ${meta.geschichteGetan(folge.luecke) ? l.geschichte_luecke_bemerkt : l.geschichte_radio_neu}',
                  neu: !meta.geschichteGetan(folge.gehoert),
                  onTap: () => context.go(Routes.geschichteRadio(folge.nr)),
                ),
            ],
          ])
        else
          for (final (i, k) in t.kapitel.indexed) ...[
            _kapitel(context, l, i, k),
            if (folge != null && k.id == folge.ab)
              WahlZeile(
                '${l.geschichte_nachtradio}: ${folge.titel}',
                key: ValueKey('radio-${folge.nr}'),
                vorn: const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: EulenZeichen(groesse: 52)),
                unter: meta.geschichteGetan(folge.luecke) ? l.geschichte_luecke_bemerkt : l.geschichte_radio_neu,
                neu: !meta.geschichteGetan(folge.gehoert),
                onTap: () => context.go(Routes.geschichteRadio(folge.nr)),
              ),
          ],
        for (final g in s.alles.gericht)
          if (g.akte == t.id && meta.ermittlungFertig(g.nach) != null)
            Padding(
              padding: const EdgeInsets.only(top: MMass.s32),
              child: Vorladungsblatt(g, beste: meta.stuehle(g.akte), laeuft: meta.prozess(g.akte) != null, onTap: () => context.go(Routes.gerichtVon(g.akte))),
            ),
        if (post.isNotEmpty) ...[
          const SizedBox(height: MMass.s24),
          Text(l.geschichte_zustellungen, style: MPapierSchrift.ueberschrift),
          Text(l.geschichte_zustellungen_text, style: MPapierSchrift.leise.copyWith(fontSize: 16)),
          if (MediaQuery.textScalerOf(context).scale(10) <= 15) ...[
            const SizedBox(height: MMass.s16),
            Postwand([
              for (final z in post) (schluessel: ValueKey('post-${z.id}'), titel: z.titel, fundort: z.fundort, zugestellt: meta.geschichteGetan(z.zugestellt), onTap: () => context.go(Routes.geschichtePost(z.id))),
            ]),
          ] else
            for (final z in post)
              WahlZeile(
                z.titel,
                key: ValueKey('post-${z.id}'),
                icon: meta.geschichteGetan(z.zugestellt) ? Icons.mark_email_read_rounded : Icons.content_cut_rounded,
                unter: meta.geschichteGetan(z.zugestellt) ? l.geschichte_zugestellt : z.fundort,
                hinten: meta.geschichteGetan(z.zugestellt) ? Icon(Icons.check_rounded, color: f.akzentHell) : null,
                onTap: () => context.go(Routes.geschichtePost(z.id)),
              ),
        ],
      ],
    );
  }

  Kapitelbild _bild(BuildContext context, L l, int i, GeschichteKapitel k) {
    final sterne = s.meta.ermittlungFertig(k.id)?.sterne;
    final offen = s.g.offen(s.meta, k.id), angefangen = s.meta.ermittlungsStand(k.id) != null;
    late final Kapitelbild bild;
    return bild = Kapitelbild(
      schluessel: ValueKey('kapitel-${k.id}'),
      id: k.id,
      nr: i + 1,
      titel: k.titel,
      text: offen ? '${l.geschichte_kapitel(i + 1, k.titel)}. ${k.untertitel} ${sterne == null ? l.geschichte_minuten(k.minuten) : l.ermittlung_sterne(sterne)}' : '${l.geschichte_kapitel_zu(i + 1)}. ${l.geschichte_versiegelt}',
      offen: offen,
      naechstes: k.id == s.weiter?.id,
      frisch: sterne == null && !angefangen,
      sterne: sterne,
      siegel: s.meta.geschichteGetan(siegelTat(k.id)),
      onTap: !offen
          ? null
          : () => zeigeKapitelbild(
                context,
                bild: bild,
                untertitel: k.untertitel,
                dauer: l.geschichte_minuten(k.minuten).replaceAll('.', ''),
                angefangen: angefangen,
                onLos: () => context.go(Routes.ermittlungVon(k.id)),
              ),
    );
  }

  Widget _kapitel(BuildContext context, L l, int i, GeschichteKapitel k) {
    final f = MFarben.von(context);
    final breit = MRahmen.doppelseite(context);
    final stand = s.meta.ermittlungFertig(k.id);
    final offen = s.g.offen(s.meta, k.id);
    final bild = _Standbild(akte: k.id.startsWith('geschichte_') ? '' : s.teil.akte ?? '', bild: 1 + i % 4, zu: !offen, breite: breit ? 92 : 76);
    // Am Handy stehen die Sterne unter dem Bild, damit der Text Platz hat.
    final sterne = stand == null
        ? null
        : Semantics(
            label: l.ermittlung_sterne(stand.sterne),
            child: Row(mainAxisSize: MainAxisSize.min, children: [for (var n = 1; n <= 3; n++) Icon(n <= stand.sterne ? Icons.star_rounded : Icons.star_outline_rounded, size: 20, color: n <= stand.sterne ? f.akzentHell : f.papierLeise)]),
          );
    return WahlZeile(
      offen ? l.geschichte_kapitel(i + 1, k.titel) : l.geschichte_kapitel_zu(i + 1),
      key: ValueKey('kapitel-${k.id}'),
      vorn: breit || sterne == null ? bild : Column(mainAxisSize: MainAxisSize.min, children: [bild, const SizedBox(height: 2), sterne]),
      unter: offen ? '${k.untertitel} ${l.geschichte_minuten(k.minuten)}' : l.geschichte_versiegelt,
      gewaehlt: k.id == s.weiter?.id,
      hinten: breit ? sterne : null,
      onTap: offen ? () => context.go(Routes.ermittlungVon(k.id)) : null,
    );
  }
}

/// Ein kleines Bild aus dem Film: der Raum des Kapitels, versiegelt im Dunkeln.
class _Standbild extends StatelessWidget {
  const _Standbild({required this.akte, required this.bild, required this.zu, required this.breite});

  final String akte;
  final int bild;
  final bool zu;
  final double breite;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipPath(
          clipper: const ShapeBorderClipper(shape: MSchraege(schraege: 10)),
          child: SizedBox(
            width: breite,
            height: breite * 0.6,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(Kulissenbild.pfad(akte, bild), fit: BoxFit.cover, cacheWidth: 276, errorBuilder: (_, _, _) => const SizedBox.expand()),
                if (zu) ...[ColoredBox(color: MFarben.von(context).grund.withValues(alpha: 0.78)), Icon(Icons.lock_outline_rounded, color: MFarben.von(context).papierLeise)],
              ],
            ),
          ),
        ),
      );
}

/// Was sich beim Ermitteln ansammelt, am Handy zwei Fächer nebeneinander. Vor dem ersten gelösten
/// Kapitel sind alle leer, dann fehlen sie.
class _Faecher extends StatelessWidget {
  const _Faecher();

  static List<(String, IconData, String)> alle(L l) => [
        (l.kartei_titel, Icons.contact_page_outlined, Routes.geschichteKartei),
        (l.wege_titel, Icons.alt_route_rounded, Routes.geschichteWege),
        (l.asservate_titel, Icons.inventory_2_outlined, Routes.geschichteAsservate),
        (l.haende_sammlung, Icons.edit_note_rounded, Routes.geschichteRand),
        (l.abzeichen_seite, Icons.military_tech_outlined, Routes.geschichteAbzeichen),
      ];

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final faecher = alle(L.of(context));
    final spalten = MediaQuery.textScalerOf(context).scale(10) > 13 ? 1 : 2;
    Widget fach((String, IconData, String) x) => Semantics(
          button: true,
          child: Material(
            color: f.flaecheHoch.withValues(alpha: 0.72),
            child: InkWell(
              onTap: () => context.go(x.$3),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(children: [
                    Icon(x.$2, color: f.akzentHell, size: 22),
                    const SizedBox(width: 10),
                    Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(x.$1, style: MSchrift.von(context).text.copyWith(fontSize: 16, color: f.papier)))),
                  ]),
                ),
              ),
            ),
          ),
        );
    return Column(
      children: [
        for (var i = 0; i < faecher.length; i += spalten)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : MMass.s8),
            child: Row(children: [
              for (var j = i; j < i + spalten; j++) ...[if (j > i) const SizedBox(width: MMass.s8), if (j < faecher.length) Expanded(child: fach(faecher[j]))],
            ]),
          ),
      ],
    );
  }
}
