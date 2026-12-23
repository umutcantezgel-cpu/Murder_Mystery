import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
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

class _NachtradioSeiteState extends State<NachtradioSeite> {
  Radiofolge? _folge;
  Nachtradio? _sendung;

  /// Das Kapitel nach der Akte.
  String? _danach;
  bool _fertigGeladen = false;
  final _aktuell = GlobalKey();
  int _zuletzt = -1;

  @override
  void initState() {
    super.initState();
    // Der Folge zu Akte n fehlt der n-te Ton der Erkennungsmelodie.
    Kapitelton.nachtradio(widget.nr >= 1 && widget.nr <= 8 ? widget.nr : null);
    _laden();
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
    if (s.zeile != _zuletzt) {
      _zuletzt = s.zeile;
      WidgetsBinding.instance.addPostFrameCallback((_) => _zeigen());
    }
    setState(() {});
  }

  /// Hält die gesprochene Zeile im Bild.
  void _zeigen() {
    final hier = _aktuell.currentContext;
    if (hier == null || !hier.mounted) return;
    Scrollable.ensureVisible(
      hier,
      alignment: 0.6,
      duration: MediaQuery.disableAnimationsOf(hier) ? Duration.zero : const Duration(milliseconds: 400),
      curve: Curves.easeOut,
    );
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
                aktionen: [_zurueck(l)],
                child: Text(_fertigGeladen ? l.geschichte_fehler : l.abend_laedt, style: MSchrift.von(context).leise),
              )
            : _seite(l, meta, f, s),
      ),
    );
  }

  Widget _seite(L l, MetaStore meta, Radiofolge f, Nachtradio s) {
    final gehoert = meta.geschichteGetan(f.gehoert);
    final bis = gehoert ? f.zeilen.length : s.zeile + 1;
    final frage = f.frage, danach = _danach;
    return MRahmen(
      aktionen: [
        MKnopf(
          text: s.laeuft ? l.stimmen_anhalten : (s.stelle > Duration.zero && !s.zuEnde ? l.geschichte_weiterhoeren : l.geschichte_einschalten),
          icon: s.laeuft ? Icons.pause_rounded : Icons.play_arrow_rounded,
          onPressed: s.laeuft ? s.anhalten : s.abspielen,
        ),
        if (gehoert && danach != null && meta.ermittlungFertig(f.ab) != null && meta.ermittlungFertig(danach) == null)
          MKnopf(text: l.ermittlung_naechstes, icon: Icons.chevron_right_rounded, onPressed: () => context.go(Routes.ermittlungVon(danach))),
        if (!gehoert) MKnopf(text: l.geschichte_lieber_lesen, art: MKnopfArt.zweit, icon: Icons.notes_rounded, onPressed: _lesen),
        _zurueck(l),
      ],
      linkeSpalte: _geraet(l, f, laeuft: s.laeuft),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MBlatt(
            kopfLinie: 7,
            samen: 90 + f.nr,
            padding: const EdgeInsets.fromLTRB(20, 30, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.geschichte_mitschrift, style: MPapierSchrift.zwischentitel.copyWith(color: MRoh.stempelRot, fontSize: 14)),
                if (bis == 0) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Text(l.geschichte_radio_bereit, style: MPapierSchrift.text)),
                for (final (i, z) in f.zeilen.take(bis).indexed) _zeile(s, i, z),
              ],
            ),
          ),
          if (gehoert && frage != null) ...[
            const SizedBox(height: MMass.s24),
            FragenBlatt(
              frage: frage,
              marke: l.geschichte_marlies_fragt,
              geloest: meta.geschichteGetan(f.luecke),
              samen: 100 + f.nr,
              onRichtig: (_) => meta.setzeGeschichte(f.luecke),
            ),
          ],
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  Widget _zeile(Nachtradio s, int i, String z) {
    final dran = s.laeuft && i == s.zeile;
    return InkWell(
      key: dran ? _aktuell : null,
      onTap: () => s.abZeile(i),
      child: Container(
        margin: const EdgeInsets.only(top: MMass.s8),
        padding: const EdgeInsets.fromLTRB(10, 3, 4, 3),
        decoration: BoxDecoration(border: Border(left: BorderSide(width: 3, color: dran ? MRoh.stempelRot : Colors.transparent))),
        child: Text(z, style: MPapierSchrift.text),
      ),
    );
  }

  Widget _zurueck(L l) => MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.geschichte));

  Widget _geraet(L l, Radiofolge f, {required bool laeuft}) {
    final t = MSchrift.von(context);
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s24),
      child: Column(
        children: [
          const EulenZeichen(groesse: 132),
          const SizedBox(height: MMass.s12),
          Text(l.geschichte_nachtradio, style: t.titel, textAlign: TextAlign.center),
          const SizedBox(height: MMass.s8),
          _Laempchen(ohne: f.nr),
          const SizedBox(height: MMass.s4),
          Text(l.geschichte_folge(f.nr), style: t.leise, textAlign: TextAlign.center),
          const SizedBox(height: MMass.s12),
          _Pegel(laeuft: laeuft),
          const SizedBox(height: MMass.s12),
          Semantics(header: true, child: Text(f.titel, style: t.ueberschrift, textAlign: TextAlign.center)),
          const SizedBox(height: MMass.s4),
          Text(f.untertitel, style: t.leise, textAlign: TextAlign.center),
        ],
      ),
    );
  }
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

class _PegelState extends State<_Pegel> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3));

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
      final w = t.value * 2 * pi;
      final h = laeuft ? (0.2 + 0.8 * ((sin(w * 2 + i * 0.9) + sin(w * 5 + i * 2.1) + sin(w * 3 - i * 1.3)) / 3).abs()) : 0.08;
      canvas.drawLine(Offset(x, size.height / 2 * (1 - h)), Offset(x, size.height / 2 * (1 + h)), p);
    }
  }

  @override
  bool shouldRepaint(covariant _PegelMaler alt) => alt.laeuft != laeuft || alt.farbe != farbe;
}
