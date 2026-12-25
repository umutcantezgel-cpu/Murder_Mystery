import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../app/wartebild.dart';
import '../ermittlung/laden.dart';
import '../klang/geschichte.dart';
import '../klang/nachtradio.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'frage.dart';
import 'schattenriss.dart';

/// Eine Folge des „Nachtradios“: Marcy Ellison erzählt, was bisher geschah, und lässt eine Sache weg.
class Radiofolge {
  const Radiofolge({required this.nr, required this.nach, required this.ab, required this.titel, required this.untertitel, required this.zeilen, this.frage});

  final int nr;

  /// Der Teil der Geschichte, zu dem die Folge gehört.
  final String nach;

  /// Das letzte Kapitel der Akte. Danach läuft die Folge, noch vor dem Archivkapitel, das von ihr spricht.
  final String ab;
  final String titel;
  final String untertitel;
  final List<String> zeilen;
  final GeschichteFrage? frage;

  String get gehoert => 'folge_$nr';
  String get luecke => 'luecke_$nr';

  static const datei = 'content/geschichte/nachtradio.json';

  static Future<List<Radiofolge>> laden([AssetBundle? bundle]) async {
    final j = jsonDecode(await inhalte(bundle ?? rootBundle).loadString(datei)) as Map<String, Object?>;
    return [
      for (final f in (j['folgen'] as List).cast<Map<String, Object?>>())
        Radiofolge(
          nr: f['nr'] as int,
          nach: f['nach'] as String,
          ab: f['ab'] as String,
          titel: f['titel'] as String,
          untertitel: f['untertitel'] as String,
          zeilen: (f['zeilen'] as List).cast<String>(),
          frage: f['frage'] == null ? null : frageAusJson(f),
        ),
    ];
  }
}

/// Eine Folge anhören (Route `/geschichte/radio/<nr>`): Die Sendung läuft, die Mitschrift wächst mit.
/// Wer eine Zeile antippt, hört sie noch einmal. Danach fragt Marlies, was gefehlt hat.
class NachtradioSeite extends StatefulWidget {
  const NachtradioSeite({super.key, required this.nr});

  final int nr;

  @override
  State<NachtradioSeite> createState() => _NachtradioSeiteState();
}

class _NachtradioSeiteState extends State<NachtradioSeite> with Inhaltholer<NachtradioSeite> {
  Radiofolge? _folge;
  Nachtradio? _sendung;

  /// Das Kapitel nach der Akte.
  String? _danach;
  bool _fertigGeladen = false;

  @override
  void initState() {
    super.initState();
    // Der Folge zu Akte n fehlt der n-te Ton der Erkennungsmelodie.
    Kapitelton.nachtradio(widget.nr >= 1 && widget.nr <= 8 ? widget.nr : null);
    hole(_laden);
  }

  Future<void> _laden() async {
    final folge = (await Radiofolge.laden()).where((f) => f.nr == widget.nr).firstOrNull;
    final sendung = folge == null ? null : await Nachtradio.laden(folge.nr, zeilen: folge.zeilen);
    final danach = folge == null ? null : (await Ermittlungen.verzeichnis()).danach(folge.ab);
    if (!mounted) return sendung?.dispose();
    sendung?.addListener(_weiter);
    setState(() {
      _folge = folge;
      _sendung = sendung;
      _danach = danach;
      _fertigGeladen = true;
    });
  }

  @override
  void dispose() {
    _sendung?.dispose();
    super.dispose();
  }

  void _weiter() {
    final s = _sendung!;
    if (s.zuEnde) context.read<MetaStore>().setzeGeschichte(_folge!.gehoert);
    setState(() {});
  }

  /// Lieber lesen: die ganze Mitschrift auf einmal.
  void _lesen() {
    _sendung!.anhalten();
    context.read<MetaStore>().setzeGeschichte(_folge!.gehoert);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    final f = _folge, s = _sendung;
    return KapitelMusik(
      akte: null,
      szene: Kapitelszene.nachtradio,
      child: Scaffold(
        backgroundColor: MFarben.von(context).grund,
        body: f == null || s == null
            ? MRahmen(
                aktionen: [if (gescheitert) MKnopf(text: l.abend_nochmal, icon: Icons.replay_rounded, onPressed: nochmalHolen), _zurueck(l)],
                child: Text(_fertigGeladen || gescheitert ? l.geschichte_fehler : l.abend_laedt, style: MSchrift.von(context).leise),
              )
            : _seite(l, meta, f, s),
      ),
    );
  }

  /// Während der Sendung ist die Seite eine Filmszene in den Räumen, von denen Marcy erzählt; danach
  /// liegt die Mitschrift da, und Marlies stellt ihre Frage.
  Widget _seite(L l, MetaStore meta, Radiofolge f, Nachtradio s) {
    final gehoert = meta.geschichteGetan(f.gehoert);
    final bild = 1 + (math.max(0, s.zeile) * 4 ~/ f.zeilen.length).clamp(0, 3);
    return AkteThema(
      akte: f.nach,
      child: Builder(
        builder: (context) => ColoredBox(
          color: MFarben.von(context).grund,
          child: MKulisse(akte: f.nach, bild: bild, offen: 0.55, child: gehoert && !s.laeuft ? _nachher(context, l, meta, f, s) : _sendungLaeuft(context, l, meta, f, s)),
        ),
      ),
    );
  }

  List<Widget> _knoepfe(L l, MetaStore meta, Radiofolge f, Nachtradio s, {required bool gehoert}) {
    final danach = _danach;
    final weiter = gehoert && danach != null && meta.ermittlungFertig(f.ab) != null && meta.ermittlungFertig(danach) == null;
    return [
      if (!gehoert) MKnopf(text: l.geschichte_lieber_lesen, art: MKnopfArt.leise, icon: Icons.notes_rounded, onPressed: _lesen),
      _zurueck(l),
      MKnopf(
        text: s.laeuft ? l.stimmen_anhalten : (s.stelle > Duration.zero && !s.zuEnde ? l.geschichte_weiterhoeren : l.geschichte_einschalten),
        icon: s.laeuft ? Icons.pause_rounded : Icons.play_arrow_rounded,
        art: weiter ? MKnopfArt.zweit : MKnopfArt.haupt,
        onPressed: s.laeuft ? s.anhalten : s.abspielen,
      ),
      if (weiter) MKnopf(text: l.ermittlung_naechstes, icon: Icons.chevron_right_rounded, onPressed: () => context.go(Routes.ermittlungVon(danach))),
    ];
  }

  Widget _sendungLaeuft(BuildContext context, L l, MetaStore meta, Radiofolge f, Nachtradio s) {
    final t = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final jetzt = s.zeile;
    final gross = t.erzaehler.copyWith(fontSize: breit ? 29 : 21, height: 1.36, shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 10)]);
    return MFilmszene(
      marke: '${l.geschichte_nachtradio}  ·  ${l.geschichte_folge(f.nr)}',
      titel: f.titel,
      oben: Padding(padding: const EdgeInsets.only(top: MMass.s8), child: _Laempchen(ohne: f.nr)),
      figuren: _Sender(laeuft: s.laeuft),
      aktionen: _knoepfe(l, meta, f, s, gehoert: meta.geschichteGetan(f.gehoert)),
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (jetzt < 0) ...[
            Text(f.untertitel, style: gross),
            const SizedBox(height: MMass.s8),
            Text(l.geschichte_radio_bereit, style: t.leise.copyWith(fontSize: 17)),
          ] else ...[
            if (jetzt > 0) _zeile(context, s, jetzt - 1, f.zeilen[jetzt - 1], t.leise.copyWith(fontSize: breit ? 18 : 16), knapp: true),
            AnimatedSwitcher(
              duration: MBewegung.normal(context),
              layoutBuilder: (kind, frueher) => Stack(alignment: Alignment.topLeft, children: [?kind]),
              child: KeyedSubtree(key: ValueKey(jetzt), child: _zeile(context, s, jetzt, f.zeilen[jetzt], gross)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _nachher(BuildContext context, L l, MetaStore meta, Radiofolge f, Nachtradio s) {
    final t = MSchrift.von(context);
    return MRahmen(
      aktionen: _knoepfe(l, meta, f, s, gehoert: true),
      marke: '${l.geschichte_nachtradio}  ·  ${l.geschichte_folge(f.nr)}',
      titel: f.titel,
      untertitel: f.untertitel,
      linkeSpalte: Padding(
        padding: const EdgeInsets.symmetric(vertical: MMass.s16),
        child: Column(children: [const EulenZeichen(groesse: 150), const SizedBox(height: MMass.s12), _Laempchen(ohne: f.nr)]),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (f.frage case final frage?) ...[
            FragenBlatt(frage: frage, marke: l.geschichte_marlies_fragt, geloest: meta.geschichteGetan(f.luecke), onRichtig: (_) => meta.setzeGeschichte(f.luecke)),
            const SizedBox(height: MMass.s32),
          ],
          Text(l.geschichte_mitschrift, style: t.marke),
          for (final (i, z) in f.zeilen.indexed) _zeile(context, s, i, z, t.text.copyWith(fontSize: 18)),
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  /// Eine Zeile der Sendung; angetippt läuft sie noch einmal ab hier.
  Widget _zeile(BuildContext context, Nachtradio s, int i, String z, TextStyle stil, {bool knapp = false}) => Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => s.abZeile(i),
          splashFactory: NoSplash.splashFactory,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Text(z, style: stil, maxLines: knapp ? 1 : null, overflow: knapp ? TextOverflow.ellipsis : null),
          ),
        ),
      );

  Widget _zurueck(L l) => MKnopf(text: l.common_back, art: MKnopfArt.leise, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.geschichte));
}

/// Das Zeichen der Sendung auf Sendung: Von der Eule laufen Wellen in den Raum, darunter schlägt
/// die Stimme aus.
class _Sender extends StatefulWidget {
  const _Sender({required this.laeuft});

  final bool laeuft;

  @override
  State<_Sender> createState() => _SenderState();
}

class _SenderState extends State<_Sender> with RuhigerTakt {
  late final AnimationController _c = AnimationController(vsync: ruhig, duration: const Duration(seconds: 5));

  void _stelle() {
    final an = widget.laeuft && !MBewegung.ruhig(context);
    if (an && !_c.isAnimating) _c.repeat();
    if (!an) _c.stop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stelle();
  }

  @override
  void didUpdateWidget(_Sender alt) {
    super.didUpdateWidget(alt);
    _stelle();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, box) {
            final g = math.min(box.maxHeight * 0.52, box.maxWidth * 0.5).clamp(70.0, 320.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: MFilmszene.ueberlappung * 0.7),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomPaint(painter: _Wellen(_c, widget.laeuft, MFarben.von(context).akzentHell), child: EulenZeichen(groesse: g)),
                  const SizedBox(height: MMass.s16),
                  _Pegel(laeuft: widget.laeuft),
                ],
              ),
            );
          },
        ),
      );
}

class _Wellen extends CustomPainter {
  _Wellen(this.t, this.laeuft, this.farbe) : super(repaint: t);

  final Animation<double> t;
  final bool laeuft;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.center(Offset.zero), r = size.width / 2;
    canvas.drawCircle(m, r * 1.5, Paint()..shader = RadialGradient(colors: [farbe.withValues(alpha: 0.28), farbe.withValues(alpha: 0)], stops: const [0.5, 1]).createShader(Rect.fromCircle(center: m, radius: r * 1.5)));
    if (!laeuft) return;
    for (var i = 0; i < 4; i++) {
      final w = (t.value + i / 4) % 1;
      canvas.drawCircle(
        m,
        r * (1 + w * 1.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = farbe.withValues(alpha: 0.42 * (1 - w)),
      );
    }
  }

  @override
  bool shouldRepaint(_Wellen alt) => alt.laeuft != laeuft || alt.farbe != farbe;
}

/// Acht Lämpchen zur Erkennungsmelodie, eines je Akte. Der Ton, der fehlt, bleibt auch dunkel:
/// So sieht man die Lücke, wenn man sie nicht hört.
class _Laempchen extends StatefulWidget {
  const _Laempchen({required this.ohne});

  final int ohne;

  @override
  State<_Laempchen> createState() => _LaempchenState();
}

class _LaempchenState extends State<_Laempchen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: nachtradioToene.last + 600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isDismissed) MediaQuery.disableAnimationsOf(context) ? _c.value = 1 : _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, ms) in nachtradioToene.indexed)
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: f.akzent.withValues(alpha: 0.6)),
                  color: i + 1 != widget.ohne && _c.value * _c.duration!.inMilliseconds >= ms ? f.akzentHell : Colors.transparent,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Der Ausschlag der Stimme. Steht still, wenn die Folge zu Ende ist oder Bewegung stört.
class _Pegel extends StatefulWidget {
  const _Pegel({required this.laeuft});

  final bool laeuft;

  @override
  State<_Pegel> createState() => _PegelState();
}

class _PegelState extends State<_Pegel> with RuhigerTakt {
  late final AnimationController _c = AnimationController(vsync: ruhig, duration: const Duration(seconds: 3));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stelle();
  }

  @override
  void didUpdateWidget(_Pegel alt) {
    super.didUpdateWidget(alt);
    _stelle();
  }

  void _stelle() {
    final an = widget.laeuft && !MediaQuery.disableAnimationsOf(context);
    if (an && !_c.isAnimating) _c.repeat();
    if (!an) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox(
          height: 34,
          width: 200,
          child: CustomPaint(painter: _PegelMaler(_c, widget.laeuft, MFarben.von(context).akzent)),
        ),
      );
}

class _PegelMaler extends CustomPainter {
  _PegelMaler(this.t, this.laeuft, this.farbe) : super(repaint: t);

  final Animation<double> t;
  final bool laeuft;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    const n = 25;
    final p = Paint()
      ..color = farbe
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < n; i++) {
      final x = size.width * (i + 0.5) / n;
      // Drei Wellen ganzer Zahl je Durchlauf, damit die Schleife nicht springt.
      final w = t.value * 2 * math.pi;
      final h = laeuft ? (0.2 + 0.8 * ((math.sin(w * 2 + i * 0.9) + math.sin(w * 5 + i * 2.1) + math.sin(w * 3 - i * 1.3)) / 3).abs()) : 0.08;
      canvas.drawLine(Offset(x, size.height / 2 * (1 - h)), Offset(x, size.height / 2 * (1 + h)), p);
    }
  }

  @override
  bool shouldRepaint(covariant _PegelMaler alt) => alt.laeuft != laeuft || alt.farbe != farbe;
}
