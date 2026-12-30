import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/wartebild.dart';
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../kabinett/verschicken.dart' show gibWeiter, spielAdresse;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../puppenhaus/tage.dart' show Nachtkalender;
import '../stil/stil.dart';
import 'band.dart';
import 'band_seite.dart';
import 'kisten.dart';
import 'poldi.dart';
import 'schuh_bild.dart';
import 'wuerfel.dart';

/// Der Ohrenzeuge (Route `/ohrenzeuge`): acht Kisten mit je sechs Bändern.
class OhrenzeugeSeite extends StatefulWidget {
  const OhrenzeugeSeite({super.key, this.los = false, this.heute = false, this.fund, this.von, required this.zurueck});

  /// Gleich ins nächste Band ohne Zettel.
  final bool los;

  /// Gleich ins Band des Tages.
  final bool heute;

  /// Ein loses Band, das jemand geschickt hat (`4711.4`), und wer es war.
  final String? fund, von;
  final String zurueck;

  /// So viele Bänder einer Kiste öffnen die nächste.
  static const oeffnetNach = 4;

  @override
  State<OhrenzeugeSeite> createState() => _OhrenzeugeSeiteState();
}

class _OhrenzeugeSeiteState extends State<OhrenzeugeSeite> with Inhaltholer<OhrenzeugeSeite> {
  final Poldi _poldi = Poldi();
  List<Kiste>? _kisten;
  (int kiste, int band)? _offen;

  /// Ein gewürfeltes Band: das des Tages oder ein loses mit seiner Schwere.
  ({Kiste kiste, Band band, int? schwer, int saat, String? von})? _los;

  @override
  void initState() {
    super.initState();
    hole(_lade);
  }

  @override
  void dispose() {
    _poldi.dispose();
    super.dispose();
  }

  Future<void> _lade() async {
    final k = await Kisten.laden();
    if (!mounted) return;
    setState(() {
      _kisten = k;
      if (widget.los) _offen = _naechstes(k, context.read<MetaStore>().baender);
    });
    if (widget.heute) _oeffneTag();
    if (LoseBaender.ausFund(widget.fund) case (final saat, final schwer)) _oeffneFund(saat, schwer, von: _name(widget.von));
  }

  static (int, int)? _naechstes(List<Kiste> k, Map<String, int> da) {
    for (final (i, x) in k.indexed) {
      for (var b = 0; b < x.baender.length; b++) {
        if (!da.containsKey(x.kennung(b))) return (i, b);
      }
    }
    return null;
  }

  int _fertig(Kiste k, Map<String, int> da) => [for (var i = 0; i < k.baender.length; i++) if (da.containsKey(k.kennung(i))) i].length;

  void _legeEin() {
    _poldi.still();
    Klang.instanz.spiele('bandtaste');
  }

  void _zurKiste() {
    _poldi.still();
    setState(() => _offen = _los = null);
  }

  void _oeffne(int kiste, int band) {
    _legeEin();
    setState(() {
      _offen = (kiste, band);
      _los = null;
    });
  }

  void _oeffneTag() {
    _legeEin();
    final (k, b) = LoseBaender.desTages(_kisten!, Nachtkalender.heute);
    setState(() => _los = (kiste: k, band: b, schwer: null, saat: 0, von: null));
  }

  void _oeffneLos(int schwer) => _oeffneFund(1 + math.Random().nextInt(LoseBaender.funde), schwer);

  void _oeffneFund(int saat, int schwer, {String? von}) {
    _legeEin();
    final (k, b) = LoseBaender.lose(_kisten!, saat, schwer);
    setState(() => _los = (kiste: k, band: b, schwer: schwer, saat: saat, von: von));
  }

  static String? _name(String? roh) {
    final n = roh?.trim() ?? '';
    return n.isEmpty ? null : n.characters.take(24).toString();
  }

  /// Was der andere bekommt: dasselbe Band und wie gut man selbst gehört hat.
  void _schicke(BuildContext knopf, int sterne) {
    final x = _los!, l = L.of(knopf), name = (context.read<MetaStore>().name ?? '').trim(), punkte = '★' * sterne + '☆' * (3 - sterne);
    final text = x.schwer == null ? l.ohr_schicken_tag(punkte) : l.ohr_schicken_text(x.kiste.name.text, punkte);
    final ort = x.schwer == null ? '/ohrenzeuge?tag=heute' : '/ohrenzeuge?fund=${LoseBaender.fund(x.saat, x.schwer!)}${name.isEmpty ? '' : '&von=${Uri.encodeQueryComponent(name)}'}';
    unawaited(gibWeiter(knopf, '$text\n${spielAdresse(ort)}'));
  }

  VoidCallback? _danach(int kiste, int band) {
    if (band + 1 < _kisten![kiste].baender.length) return () => _oeffne(kiste, band + 1);
    return kiste + 1 < _kisten!.length ? () => _oeffne(kiste + 1, 0) : null;
  }

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: () => _offen == null && _los == null ? context.go(widget.zurueck) : _zurKiste(),
    child: AkteThema(akte: 'ohrenzeuge', child: Builder(builder: _inhalt)),
  );

  Widget _inhalt(BuildContext context) {
    final k = _kisten, l = L.of(context);
    if (k == null) return wartebild(() => context.go(widget.zurueck));
    if (_offen case (final i, final b)) {
      final da = context.read<MetaStore>().baender, kiste = k[i];
      return BandSeite(
        key: ValueKey(kiste.kennung(b)),
        kiste: kiste,
        band: kiste.baender[b],
        titel: '${kiste.name.text}, ${l.ohr_band(b + 1)}',
        kennung: kiste.kennung(b),
        // Der Schluss der Kiste kommt, wenn damit alle Zettel geschrieben sind.
        schluss: [for (var n = 0; n < kiste.baender.length; n++) n == b || da.containsKey(kiste.kennung(n))].every((x) => x) ? kiste.nach : null,
        poldi: _poldi,
        brief: b == 0 && kiste.brief.de.isNotEmpty ? kiste.brief : null,
        vorweg: b == 0 ? kiste.vor : null,
        onWeiter: _danach(i, b),
        onZu: _zurKiste,
      );
    }
    if (_los case final x?) {
      return BandSeite(
        key: ValueKey(x.band.id),
        kiste: x.kiste,
        band: x.band,
        titel: x.schwer == null ? l.ohr_tag : '${x.kiste.name.text}, ${x.von == null ? l.ohr_fund(x.saat) : l.ohr_fund_von(x.von!)}',
        kennung: x.schwer == null ? x.band.id : null,
        onGeloest: x.schwer == null ? null : context.read<MetaStore>().zaehleLosesBand,
        poldi: _poldi,
        onSchicken: _schicke,
        onWeiter: x.schwer == null ? null : () => _oeffneLos(x.schwer!),
        onZu: _zurKiste,
      );
    }
    return _uebersicht(context, k);
  }

  /// Das Band des Tages und der Karton mit den losen Bändern.
  Widget _zusatz(BuildContext context, bool breit, Map<String, int> da) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    final heute = da[Nachtkalender.kennung(Nachtkalender.heute)], serie = Nachtkalender.serie(da), lose = context.watch<MetaStore>().loseBaender;
    Widget karte(String titel, String text, List<Widget> unten, {Widget? neben}) => MTafelGrund(
          child: Padding(
            padding: EdgeInsets.all(breit ? 18 : 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [Expanded(child: Semantics(header: true, child: Text(titel, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.1)))), ?neben]),
                const SizedBox(height: 3),
                Text(text, style: s.text.copyWith(fontSize: breit ? 18 : 16, height: 1.28)),
                const SizedBox(height: 11),
                Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: unten),
              ],
            ),
          ),
        );
    Widget stand(String wort) => Text(wort, style: s.marke.copyWith(fontSize: breit ? 17 : 15, color: f.akzentHell));
    final tag = karte(
      l.ohr_tag,
      heute == null ? l.ohr_tag_text : l.ohr_tag_fertig,
      [
        MKnopf(key: const ValueKey('ohr-tag'), text: l.ohr_beginnen, icon: Icons.today_rounded, art: heute == null ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: _oeffneTag),
        if (serie > 0) stand(l.ohr_serie(serie)),
      ],
      neben: heute == null ? null : Sterne(math.min(3, heute), groesse: 24),
    );
    final los = karte(l.ohr_lose, l.ohr_lose_text, [
      for (final (i, (wort, schwer)) in [(l.ohr_leicht, 2), (l.ohr_mittel, 4), (l.ohr_schwer, 7)].indexed) MKnopf(key: ValueKey('ohr-lose-$i'), text: wort, art: MKnopfArt.zweit, onPressed: () => _oeffneLos(schwer)),
      if (lose > 0) stand(l.ohr_lose_stand(lose)),
    ]);
    return breit ? IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: tag), const SizedBox(width: 28), Expanded(child: los)])) : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [tag, const SizedBox(height: 12), los]);
  }

  Widget _abschnitt(BuildContext context, String titel, bool breit) => Padding(
        padding: EdgeInsets.only(bottom: breit ? 16 : 10),
        child: Semantics(header: true, child: Text(titel, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 36 : 26, height: 1.1))),
      );

  /// Die zweite Staffel: worum es geht, und der Koffer, auf dem die Stationen kleben.
  Widget _koffer(BuildContext context, List<Kiste> kisten, Map<String, int> da, bool breit) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    final fertig = [for (final k in kisten) _fertig(k, da) == k.baender.length], n = fertig.where((x) => x).length;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _abschnitt(context, l.ohr_koffer, breit),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: Text(l.ohr_koffer_text, style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.35))),
        const SizedBox(height: 10),
        Text(n == kisten.length ? l.ohr_koffer_fertig : l.ohr_koffer_stand(n), style: s.marke.copyWith(fontSize: breit ? 19 : 16, color: f.akzentHell)),
      ],
    );
    final bild = ExcludeSemantics(child: SizedBox(width: breit ? 340 : 230, child: KofferBild(stationen: fertig)));
    return breit
        ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [Expanded(child: text), const SizedBox(width: 40), bild, const SizedBox(width: 20)])
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [text, const SizedBox(height: 10), Center(child: bild)]);
  }

  /// Die Kisten [von] bis [bis] als Karten, breit nebeneinander zu zweit.
  Widget _karten(List<Kiste> kisten, int von, int bis, Map<String, int> da, (int, int)? naechstes, bool breit) => LayoutBuilder(
        builder: (context, box) {
          final spalten = box.maxWidth >= 860 ? 2 : 1, b = (box.maxWidth - (spalten - 1) * 28) / spalten;
          return Wrap(
            spacing: 28,
            runSpacing: breit ? 28 : 16,
            children: [
              for (var i = von; i < bis; i++)
                SizedBox(
                  width: b,
                  child: _Kistenkarte(
                    kiste: kisten[i],
                    da: da,
                    breit: breit,
                    fehlen: i == 0 || _fertig(kisten[i], da) > 0 ? 0 : math.max(0, OhrenzeugeSeite.oeffnetNach - _fertig(kisten[i - 1], da)),
                    davor: i == 0 ? '' : kisten[i - 1].name.text,
                    naechstes: naechstes?.$1 == i ? naechstes!.$2 : null,
                    onBand: (b) => _oeffne(i, b),
                  ),
                ),
            ],
          );
        },
      );

  Widget _uebersicht(BuildContext context, List<Kiste> kisten) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    final da = context.watch<MetaStore>().baender, naechstes = _naechstes(kisten, da);
    final kopf = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(l.ohr_titel, style: s.titel.copyWith(fontSize: breit ? 58 : 36, height: 1.05))),
        const SizedBox(height: 4),
        Text(l.ohr_unter, style: s.text.copyWith(fontSize: breit ? 24 : 19, height: 1.2, color: f.akzentHell)),
        const SizedBox(height: 10),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800), child: Text(l.ohr_vorwort, style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.35))),
        const SizedBox(height: 14),
        if (naechstes case (final i, final b)) MKnopf(key: const ValueKey('ohr-beginnen'), text: l.ohr_beginnen, icon: Icons.play_arrow_rounded, onPressed: () => _oeffne(i, b)),
        const SizedBox(height: 6),
        Text(l.ohr_kopfhoerer, style: s.leise.copyWith(fontSize: breit ? 17 : 15)),
      ],
    );
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: RollFlaeche(
          // Nach einer Runde geht es an derselben Stelle weiter.
          key: const PageStorageKey('ohrenzeuge'),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1480),
              child: Padding(
                padding: EdgeInsets.fromLTRB(breit ? 48 : 14, rand.top + (breit ? 26 : 8), breit ? 48 : 14, rand.bottom + 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: kopf),
                        if (breit) ExcludeSemantics(child: Image.asset('assets/plakate/ohrenzeuge.webp', height: 270, errorBuilder: (_, _, _) => const SizedBox.shrink())),
                        ZuKnopf(onZu: () => context.go(widget.zurueck)),
                      ],
                    ),
                    SizedBox(height: breit ? 26 : 18),
                    _zusatz(context, breit, da),
                    SizedBox(height: breit ? 28 : 16),
                    _abschnitt(context, l.ohr_staffel_eins, breit),
                    _karten(kisten, 0, Kisten.ersteStaffel, da, naechstes, breit),
                    if (kisten.length > Kisten.ersteStaffel) ...[
                      SizedBox(height: breit ? 44 : 28),
                      _koffer(context, kisten.sublist(Kisten.ersteStaffel), da, breit),
                      SizedBox(height: breit ? 24 : 14),
                      _karten(kisten, Kisten.ersteStaffel, kisten.length, da, naechstes, breit),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ein Reisekoffer mit Riemen. Für jede fertige Station klebt ein Zettel darauf.
class KofferBild extends StatelessWidget {
  const KofferBild({super.key, required this.stationen});

  /// Welche der acht Stationen fertig sind.
  final List<bool> stationen;

  static const _zettel = [
    (Icons.train_rounded, 0xFF8E2630, 0.2, 0.36, -0.12),
    (Icons.tram_rounded, 0xFFC9402F, 0.41, 0.3, 0.07),
    (Icons.umbrella_rounded, 0xFF3E6B8A, 0.8, 0.34, 0.14),
    (Icons.storefront_rounded, 0xFF5E7F3C, 0.24, 0.68, 0.09),
    (Icons.back_hand_rounded, 0xFF5B4A86, 0.83, 0.64, -0.1),
    (Icons.attractions_rounded, 0xFFD08A2C, 0.43, 0.62, -0.08),
    (Icons.approval_rounded, 0xFF4A5560, 0.62, 0.8, 0.05),
    (Icons.home_rounded, 0xFF2F6E5C, 0.62, 0.45, -0.04),
  ];

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1.5,
        child: LayoutBuilder(builder: (context, box) {
          final b = box.maxWidth, h = box.maxHeight, d = b * 0.155;
          return Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _KofferMaler())),
              for (final (i, (zeichen, farbe, x, y, dreh)) in _zettel.indexed)
                if (i < stationen.length && stationen[i])
                  Positioned(
                    left: b * x - d / 2,
                    top: h * y - d * 0.42,
                    child: Transform.rotate(
                      angle: dreh,
                      child: Container(
                        width: d,
                        height: d * 0.84,
                        decoration: BoxDecoration(
                          color: Color(farbe),
                          border: Border.all(color: const Color(0xFFF1E8D3), width: d * 0.055),
                          borderRadius: BorderRadius.circular(i.isEven ? d * 0.08 : d * 0.4),
                          boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 3, offset: Offset(0, 1.5))],
                        ),
                        child: Icon(zeichen, size: d * 0.52, color: const Color(0xFFF1E8D3)),
                      ),
                    ),
                  ),
            ],
          );
        }),
      );
}

class _KofferMaler extends CustomPainter {
  @override
  void paint(Canvas canvas, Size g) {
    final b = g.width, h = g.height, k = Rect.fromLTRB(b * 0.06, h * 0.15, b * 0.94, h * 0.94), ecke = Radius.circular(b * 0.035);
    Paint f(int c) => Paint()..color = Color(c);
    canvas
      ..drawOval(Rect.fromCenter(center: Offset(b / 2, h * 0.95), width: b * 0.92, height: h * 0.08), f(0x55000000))
      // Der Griff.
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(b / 2, h * 0.12), width: b * 0.2, height: h * 0.13), Radius.circular(b * 0.03)), Paint()
        ..color = const Color(0xFF4A2A18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = b * 0.022)
      ..drawRRect(RRect.fromRectAndRadius(k, ecke), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFA8683A), Color(0xFF7C4726)]).createShader(k))
      ..drawRRect(RRect.fromRectAndRadius(k.deflate(b * 0.014), ecke), Paint()
        ..color = const Color(0x66F0D4A0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2)
      ..drawLine(Offset(k.left, h * 0.24), Offset(k.right, h * 0.24), Paint()
        ..color = const Color(0x88301B0C)
        ..strokeWidth = 2);
    // Zwei Riemen mit Schnallen.
    for (final x in const [0.31, 0.715]) {
      canvas
        ..drawRect(Rect.fromLTRB(b * (x - 0.018), k.top, b * (x + 0.018), k.bottom), f(0xFF55301A))
        ..drawRect(Rect.fromCenter(center: Offset(b * x, h * 0.24), width: b * 0.056, height: h * 0.07), Paint()
          ..color = const Color(0xFFE0B45A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = b * 0.008);
    }
    // Beschlagene Ecken.
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(k, ecke));
    for (final p in [k.topLeft, k.topRight, k.bottomLeft, k.bottomRight]) {
      canvas.drawCircle(p, b * 0.065, f(0xFFC99A55));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_KofferMaler alt) => false;
}

/// Eine Kiste aus Pappe: vorn der Name, darin die Spulen.
class _Kistenkarte extends StatelessWidget {
  const _Kistenkarte({required this.kiste, required this.da, required this.breit, required this.fehlen, required this.davor, required this.naechstes, required this.onBand});
  final Kiste kiste;
  final Map<String, int> da;
  final bool breit;
  final int fehlen;
  final String davor;
  final int? naechstes;
  final ValueChanged<int> onBand;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), zu = fehlen > 0;
    final fertig = [for (var i = 0; i < kiste.baender.length; i++) da.containsKey(kiste.kennung(i))].every((b) => b);
    return MTafelGrund(
      rand: naechstes != null ? f.akzent.withValues(alpha: 0.6) : null,
      child: Padding(
        padding: EdgeInsets.all(breit ? 20 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kiste.jahr, style: s.marke.copyWith(fontSize: breit ? 18 : 15)),
                      Semantics(header: true, child: Text(kiste.name.text, style: s.ueberschrift.copyWith(fontSize: breit ? 31 : 24, height: 1.08))),
                      const SizedBox(height: 3),
                      Text(zu ? l.ohr_zu(fehlen, davor) : kiste.unter.text, style: s.text.copyWith(fontSize: breit ? 18.5 : 16, height: 1.28, color: zu ? f.papierLeise : null)),
                    ],
                  ),
                ),
                if (breit && !zu)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, top: 6),
                    child: SizedBox(width: 150, child: Wrap(alignment: WrapAlignment.end, spacing: 4, runSpacing: 4, children: [for (final p in kiste.leute.values.take(6)) SchuhBild(p.schuh, breite: 46)])),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Opacity(
              opacity: zu ? 0.35 : 1,
              child: Wrap(
                spacing: breit ? 12 : 8,
                runSpacing: 8,
                children: [
                  for (final (i, b) in kiste.baender.indexed)
                    _Spule(nr: i + 1, titel: b.titel.text, sterne: da[kiste.kennung(i)], dran: naechstes == i, groesse: breit ? 78 : 62, onTap: zu ? null : () => onBand(i)),
                ],
              ),
            ),
            if (fertig) ...[const SizedBox(height: 10), Text(kiste.nach.text, style: s.kursiv.copyWith(fontSize: breit ? 18 : 16, height: 1.32, color: f.akzentHell))],
          ],
        ),
      ),
    );
  }
}

/// Eine Tonbandspule. Beschriftet zeigt sie ihre Sterne, mit goldenem Ohr leuchtet sie.
class _Spule extends StatelessWidget {
  const _Spule({required this.nr, required this.titel, required this.sterne, required this.dran, required this.groesse, required this.onTap});
  final int nr;
  final String titel;
  final int? sterne;
  final bool dran;
  final double groesse;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: '$nr. $titel${sterne == null ? '' : ', ${math.min(3, sterne!)}'}',
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: titel,
        child: MTipp(
          key: ValueKey('spule-$nr-$titel'),
          onTap: onTap,
          child: SizedBox(
            width: groesse,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: groesse,
                  child: CustomPaint(
                    painter: _SpulenMaler(fertig: sterne != null, gold: sterne == 4, dran: dran, f: f),
                    child: Center(child: Text('$nr', textScaler: TextScaler.noScaling, style: s.marke.copyWith(fontSize: groesse * 0.24, height: 1, color: sterne != null ? const Color(0xFF241A12) : f.papier))),
                  ),
                ),
                const SizedBox(height: 2),
                Sterne(math.min(3, sterne ?? 0), groesse: groesse * 0.24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpulenMaler extends CustomPainter {
  _SpulenMaler({required this.fertig, required this.gold, required this.dran, required this.f});
  final bool fertig, gold, dran;
  final MFarben f;

  @override
  void paint(Canvas canvas, Size g) {
    final m = g.center(Offset.zero), r = g.width / 2 - 2;
    final band = Paint()..color = fertig ? const Color(0xFF7A4326) : const Color(0xFF33222A);
    final metall = Paint()..color = gold ? const Color(0xFFF0C24B) : (fertig ? const Color(0xFFD9CDB6) : const Color(0xFF5B5262));
    canvas
      ..drawCircle(m, r, band)
      ..drawCircle(m, r, Paint()
        ..color = dran ? f.signal : metall.color.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = dran ? 3 : 1.5);
    // Drei Speichen und die Nabe.
    for (var i = 0; i < 3; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 3;
      canvas.drawPath(
        Path()
          ..moveTo(m.dx + r * 0.3 * math.cos(a - 0.5), m.dy + r * 0.3 * math.sin(a - 0.5))
          ..lineTo(m.dx + r * 0.96 * math.cos(a - 0.2), m.dy + r * 0.96 * math.sin(a - 0.2))
          ..lineTo(m.dx + r * 0.96 * math.cos(a + 0.2), m.dy + r * 0.96 * math.sin(a + 0.2))
          ..lineTo(m.dx + r * 0.3 * math.cos(a + 0.5), m.dy + r * 0.3 * math.sin(a + 0.5))
          ..close(),
        metall,
      );
    }
    canvas.drawCircle(m, r * 0.42, metall);
  }

  @override
  bool shouldRepaint(_SpulenMaler alt) => alt.fertig != fertig || alt.gold != gold || alt.dran != dran || alt.f != f;
}
