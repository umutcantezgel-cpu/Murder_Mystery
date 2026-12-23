import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase;
import 'package:mordakte_core/party_druck.dart' show KammerErzaehlerheft;
import 'package:mordakte_core/runden.dart' show RundenUhr;

import '../abend/online/gast_uhr.dart' show gastUhrTexte;
import '../l10n/lookup.dart';
import '../party/runden_uhr.dart';
import '../party/stimme.dart';
import '../stil/stil.dart';
import 'aufnahmen.dart';
import 'klang.dart';
import 'regie.dart';

/// Blatt auf der Druckmappe: öffnet das [KlangpultSeite] zum Abend auf Papier.
class KlangpultBlatt extends StatelessWidget {
  const KlangpultBlatt({super.key, required this.akte, required this.heft, required this.detektiv});

  final String akte;
  final KammerErzaehlerheft heft;

  /// `m` oder `w`: Der Auftrag spricht den Detektiv oder die Detektivin an.
  final String detektiv;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 44, child: PegelBalken(laeuft: true)),
        const SizedBox(height: MMass.s12),
        MGanzeWorte(l.pult_titel, stil: MSchrift.von(context).ueberschrift, minimum: 18),
        const SizedBox(height: MMass.s4),
        Text(l.pult_werbung, style: MSchrift.von(context).text),
        const SizedBox(height: MMass.s12),
        Align(
          alignment: Alignment.centerLeft,
          child: MKnopf(
            key: const ValueKey('klangpult-oeffnen'),
            text: l.pult_oeffnen,
            art: MKnopfArt.zweit,
            icon: Icons.graphic_eq_rounded,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AkteThema(akte: akte, child: KlangpultSeite(akte: akte, heft: heft, detektiv: detektiv)))),
          ),
        ),
      ],
    );
  }
}

/// Ein Text, den die App vorlesen kann: Knopf, Kennung der Aufnahme, Wortlaut.
typedef Vortrag = ({String knopf, String kennung, String text});

/// Ein Schritt des Abends auf Papier: was dazu läuft und was sich vorlesen lässt.
class PultSchritt {
  const PultSchritt(this.titel, this.bild, {this.stich, this.hinweis, this.vortraege = const [], this.runde});

  final String titel;
  final Klangbild bild;
  final String? stich, hinweis;
  final List<Vortrag> vortraege;

  /// Nummer der Spielrunde, zu der die Rundenuhr gehört.
  final int? runde;
}

/// Die Schritte des Kammerspiels, wie sie das Erzählerheft vorgibt. Die Musik
/// folgt denselben Regeln wie im Abend am Bildschirm ([klangbildFuer]).
List<PultSchritt> pultSchritte(L l, String akte, KammerErzaehlerheft h, String detektiv) {
  Klangbild bild(PartyPhase p, [int runde = 0]) => klangbildFuer(AbendLage(akte: akte, phase: p, runde: runde));
  Vortrag v(String knopf, String kennung, String text) => (knopf: knopf, kennung: 'kammer.$kennung', text: text);
  final gespraech = bild(PartyPhase.gespraeche);
  final ruhig = Klangbild(musik: gespraech.musik, pegel: 0.75, atmosphaere: gespraech.atmosphaere, pausen: true);
  // Die letzte Runde drängt, aber eine halbe Stunde lang reden alle dabei: leiser und mit Pausen.
  final akteMusik = bild(PartyPhase.gruppenwahl, 3);
  final letzte = Klangbild(musik: akteMusik.musik, zweispurig: akteMusik.zweispurig, pegel: 0.55, spannung: 0.6, atmosphaere: akteMusik.atmosphaere, pausen: true);
  final karte = [for (final (i, x) in h.lageplanFuehrung.indexed) if (x.vorlesen) (i, x)];
  return [
    PultSchritt(l.pult_ankommen, ruhig),
    PultSchritt(l.pult_ablauf, bild(PartyPhase.rollen), vortraege: [v(l.vorleser_titel, 'ablauf', h.soLaeuftDerAbend)]),
    PultSchritt(l.pult_vorgeschichte, bild(PartyPhase.intro), stich: 'stich_auftakt', vortraege: [v(l.vorleser_titel, 'vorgeschichte', h.vorgeschichte)]),
    PultSchritt(l.pult_vorstellung, bild(PartyPhase.rollen), vortraege: [
      v(l.pult_lesen_beginn, 'vorstellung.start', h.vorstellung.start),
      v(l.pult_lesen_schluss, 'vorstellung.schluss', h.vorstellung.abschluss),
    ]),
    // Nur der Keller: Den Knall hört man in die Stille hinein.
    PultSchritt(l.pult_tat, Klangbild(musik: null, atmosphaere: ruhig.atmosphaere), hinweis: l.pult_tat_hinweis, vortraege: [v(l.pult_lesen_hoerspiel, 'tatmoment', h.tatMoment)]),
    PultSchritt(l.pult_auftrag, bild(PartyPhase.intro), vortraege: [
      v(l.vorleser_titel, 'auftrag.$detektiv', auftragFuer(h.auftrag, detektiv)),
      for (final (n, (i, x)) in karte.indexed) v([l.pult_lesen_lageplan, l.pult_lesen_marker, l.pult_lesen_streifen][n.clamp(0, 2)], 'lageplan.$i', x.text),
    ]),
    for (final r in h.runden) ...[
      if (r.nr == h.runden.length) PultSchritt(l.pult_pause, ruhig),
      PultSchritt(l.pult_runde('${r.nr}'), r.nr == h.runden.length ? letzte : bild(PartyPhase.gespraeche, r.nr), stich: 'stich_runde', runde: r.nr, vortraege: [
        v(l.pult_lesen_beginn, 'runde.${r.nr}.start', r.start),
        if (r.schluss case final s?) v(l.pult_lesen_schluss, 'runde.${r.nr}.schluss', s),
      ]),
    ],
    PultSchritt(l.pult_tipp, bild(PartyPhase.gruppenwahl, 3), vortraege: [v(l.vorleser_titel, 'tipp', h.tippRunde.vorlesen)]),
    PultSchritt(l.pult_anklage, bild(PartyPhase.anklage), stich: 'stich_anklage', vortraege: [v(l.vorleser_titel, 'anklage', h.anklage.vorlesen)]),
    PultSchritt(l.pult_aufloesung, bild(PartyPhase.finale), stich: 'stich_enthuellung'),
    PultSchritt(l.pult_ausklang, bild(PartyPhase.aufloesung)),
  ];
}

/// Der Auftrag mit der Anrede für [detektiv]: „{detektiv:der Detektiv|die Detektivin}“.
String auftragFuer(String text, String detektiv) => text.replaceAllMapped(RegExp(r'\{detektiv:([^|}]*)\|([^}]*)\}'), (m) => detektiv == 'm' ? m[1]! : m[2]!);

/// Klangpult: begleitet das Kammerspiel auf Papier. Ein Tipp auf einen Schritt
/// stellt Musik und Atmosphäre um, der Erzähler liest auf Wunsch vor, und
/// Geräusche liegen als Knöpfe bereit.
class KlangpultSeite extends StatefulWidget {
  const KlangpultSeite({super.key, required this.akte, required this.heft, required this.detektiv});

  final String akte;
  final KammerErzaehlerheft heft;
  final String detektiv;

  @override
  State<KlangpultSeite> createState() => _KlangpultSeiteState();
}

class _KlangpultSeiteState extends State<KlangpultSeite> {
  late final Stimme _stimme = Stimme.erzeugen();
  int? _schritt;
  final _zeilen = <int, GlobalKey>{};

  /// Kennung, die gerade gelesen wird.
  String? _liest;

  /// Die Rundenuhr: eine halbe Stunde je Runde, wie im Erzählerheft.
  RundenUhr _uhr = RundenUhr.minuten(30);
  int? _uhrRunde;

  /// Der Erzähler sagt die letzten fünf Minuten, die letzte und das Ende an.
  bool _zeitansage = true;

  static int _jetzt() => DateTime.now().millisecondsSinceEpoch;

  @override
  void initState() {
    super.initState();
    // Am Tisch hört die ganze Runde zu.
    Klang.instanz.trotzStumm(this, true);
    Musikregie.instanz.zeitansage = _zeitansage;
  }

  @override
  void dispose() {
    if (_liest != null) _stimme.stopp();
    Klang.instanz.trotzStumm(this, false);
    Musikregie.instanz
      ..zeitansage = false
      ..verlassen(this);
    super.dispose();
  }

  void _waehle(int i, PultSchritt s) {
    if (_liest != null) _stimme.stopp();
    final neu = _schritt != i;
    setState(() {
      _schritt = i;
      if (s.runde != null && s.runde != _uhrRunde) {
        _uhrRunde = s.runde;
        _uhr = RundenUhr.minuten(30);
      }
    });
    Musikregie.instanz.pult(this, s.bild, stich: neu ? s.stich : null);
    // Der gewählte Schritt mit seinen Knöpfen rückt ins Bild, auch wenn „Nächster Schritt“ ihn gewählt hat.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final zeile = _zeilen[i]?.currentContext;
      if (mounted && zeile != null && zeile.mounted) {
        unawaited(Scrollable.ensureVisible(zeile, alignment: 0.25, duration: MBewegung.normal(context), curve: Curves.easeOutCubic));
      }
    });
  }

  Future<void> _lies(Vortrag v) async {
    if (_liest == v.kennung) return _stimme.stopp();
    if (_liest != null) _stimme.stopp();
    setState(() => _liest = v.kennung);
    await _stimme.sprichAussage(widget.akte, v.kennung, v.text);
    if (mounted && _liest == v.kennung) setState(() => _liest = null);
  }

  /// Reiter am Handy: Ablauf oder Geräusche. Am PC steht beides nebeneinander.
  int _reiter = 0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final schritte = pultSchritte(l, widget.akte, widget.heft, widget.detektiv);
    final jetzt = _schritt;
    final breit = MRahmen.doppelseite(context);
    final buehne = _Buehne(
      schritt: jetzt == null ? null : schritte[jetzt],
      nr: jetzt == null ? 0 : jetzt + 1,
      von: schritte.length,
      liest: _liest != null,
      gross: breit,
      weiter: jetzt == schritte.length - 1 ? null : () => _waehle((jetzt ?? -1) + 1, schritte[(jetzt ?? -1) + 1]),
    );
    // Eine laufende Uhr bleibt stehen, auch wenn schon der nächste Schritt gewählt ist.
    final uhr = _uhr.laeuft || jetzt != null && schritte[jetzt].runde != null ? _uhrTafel(l) : null;
    final ablauf = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, s) in schritte.indexed)
          KeyedSubtree(
            key: _zeilen.putIfAbsent(i, GlobalKey.new),
            child: _Zeile(
              key: ValueKey('pult-schritt-$i'),
              nr: i + 1,
              schritt: s,
              an: i == jetzt,
              vorbei: jetzt != null && i < jetzt,
              letzte: i == schritte.length - 1,
              liest: _liest,
              aufnahme: (v) => Aufnahmen.instanz.datei(widget.akte, v.kennung, v.text) != null,
              onTap: () => _waehle(i, s),
              onLesen: (v) {
                if (jetzt != i) _waehle(i, s);
                unawaited(_lies(v));
              },
            ),
          ),
      ],
    );
    final zurueck = MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => Navigator.of(context).maybePop());
    final Widget seite;
    if (breit) {
      seite = MRahmen(
        weit: true,
        aktionen: [zurueck],
        linkeSpalte: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            buehne,
            const SizedBox(height: MMass.s24),
            const _Musikregler(),
            if (uhr != null) ...[const SizedBox(height: MMass.s24), uhr],
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [Text(l.pult_hinweis, style: MSchrift.von(context).text), const SizedBox(height: MMass.s20), ablauf],
              ),
            ),
            const SizedBox(width: MMass.s32),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(header: true, child: Text(l.pult_geraeusche, style: MSchrift.von(context).ueberschrift)),
                  const SizedBox(height: MMass.s16),
                  const _Geraeusche(),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      seite = MRahmen(
        aktionen: [zurueck],
        scroll: false,
        child: LayoutBuilder(
          builder: (context, box) {
            // Auf kleinen Bildschirmen und mit großer Schrift rollt der Kopf mit.
            final fest = box.maxHeight > 560 && MediaQuery.textScalerOf(context).scale(10) < 15;
            final kopf = [
              buehne,
              if (uhr != null) ...[const SizedBox(height: MMass.s16), uhr],
              const SizedBox(height: MMass.s16),
              MReiterleiste(reiter: [l.pult_reiter_ablauf, l.pult_geraeusche], gewaehlt: _reiter, onWahl: (i) => setState(() => _reiter = i)),
            ];
            final inhalt = [
              const SizedBox(height: MMass.s16),
              if (_reiter == 0) ...[
                if (jetzt == null) ...[Text(l.pult_hinweis, style: MSchrift.von(context).text), const SizedBox(height: MMass.s12)],
                const _Musikregler(),
                const SizedBox(height: MMass.s16),
                ablauf,
              ] else
                const _Geraeusche(),
              const SizedBox(height: MMass.s16),
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (fest) ...kopf,
                Expanded(
                  child: RollFlaeche(
                    key: ValueKey(_reiter),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [if (!fest) ...kopf, ...inhalt]),
                  ),
                ),
              ],
            );
          },
        ),
      );
    }
    return MKulisse(
      bild: 2,
      offen: 0.4,
      child: Scaffold(backgroundColor: MFarben.von(context).grund, body: seite),
    );
  }

  Widget _uhrTafel(L l) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          RundenUhrAnzeige(
            uhr: _uhr,
            jetzt: _jetzt,
            texte: gastUhrTexte(l),
            groesse: 170,
            steuern: (aktion, {minuten}) => setState(() => _uhr = _uhr.aktion(aktion, zeit: _jetzt(), minuten: minuten)),
          ),
          if (Aufnahmen.instanz.ansage('um1') != null)
            MSchalterZeile(
              text: l.pult_zeitansage,
              wert: _zeitansage,
              onChanged: (w) => setState(() => Musikregie.instanz.zeitansage = _zeitansage = w),
              semantik: l.pult_zeitansage,
              symbolAn: Icons.record_voice_over_rounded,
              symbolAus: Icons.voice_over_off_rounded,
            ),
        ],
      );
}

/// Was gerade läuft: der Schritt in großer Schrift vor den Pegelbalken der Musik, daneben der
/// Schalter für den Ton und der Weg zum nächsten Schritt.
class _Buehne extends StatelessWidget {
  const _Buehne({required this.schritt, required this.nr, required this.von, required this.liest, required this.gross, required this.weiter});

  final PultSchritt? schritt;
  final int nr, von;
  final bool liest, gross;
  final VoidCallback? weiter;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final k = Klang.instanz;
    return ValueListenableBuilder(
      valueListenable: k.an,
      builder: (context, an, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: Text(schritt == null ? '' : '$nr / $von', style: s.marke)),
              MSchalter(
                wert: an,
                onChanged: (w) => unawaited(k.schalten(w)),
                semantik: an ? l.ton_an : l.ton_aus,
                symbolAn: Icons.volume_up_rounded,
                symbolAus: Icons.volume_off_rounded,
              ),
            ],
          ),
          SizedBox(height: gross ? 120 : 64, child: PegelBalken(laeuft: an && (schritt?.bild.musik != null || liest))),
          const SizedBox(height: MMass.s8),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: MGanzeWorte(schritt?.titel ?? l.pult_titel, stil: s.titel.copyWith(fontSize: gross ? 58 : 42, height: 1), minimum: 22),
                ),
              ),
              const SizedBox(width: MMass.s12),
              IconButton(
                key: const ValueKey('pult-weiter'),
                tooltip: l.pult_naechster,
                onPressed: weiter,
                icon: Icon(schritt == null ? Icons.play_arrow_rounded : Icons.skip_next_rounded, size: 32),
                style: IconButton.styleFrom(
                  fixedSize: const Size(72, 56),
                  foregroundColor: f.signalAuf,
                  backgroundColor: f.signal,
                  disabledForegroundColor: f.papierLeise.withValues(alpha: 0.5),
                  disabledBackgroundColor: f.flaeche.withValues(alpha: 0.6),
                  shape: const MSchraege(schraege: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Schräge Pegelbalken über die ganze Breite. Sie tanzen, solange Musik läuft; in der Stille
/// liegen sie flach.
class PegelBalken extends StatefulWidget {
  const PegelBalken({super.key, required this.laeuft});

  final bool laeuft;

  @override
  State<PegelBalken> createState() => _PegelBalkenState();
}

class _PegelBalkenState extends State<PegelBalken> with SingleTickerProviderStateMixin {
  late final _takt = AnimationController(vsync: this, duration: const Duration(seconds: 6));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stelle();
  }

  @override
  void didUpdateWidget(PegelBalken alt) {
    super.didUpdateWidget(alt);
    _stelle();
  }

  void _stelle() {
    final soll = widget.laeuft && !MBewegung.ruhig(context);
    if (soll && !_takt.isAnimating) _takt.repeat();
    if (!soll && _takt.isAnimating) _takt.stop();
  }

  @override
  void dispose() {
    _takt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: widget.laeuft ? 1 : 0),
        duration: MBewegung.langsam(context),
        builder: (context, kraft, _) => RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _PegelMaler(_takt, kraft, f.akzent, f.papier))),
      ),
    );
  }
}

class _PegelMaler extends CustomPainter {
  _PegelMaler(this.takt, this.kraft, this.farbe, this.ruhe) : super(repaint: takt);

  final Animation<double> takt;
  final double kraft;
  final Color farbe, ruhe;

  @override
  void paint(Canvas canvas, Size size) {
    const schritt = 11.0, breite = 6.5;
    final anzahl = (size.width / schritt).floor();
    if (anzahl < 1) return;
    final t = takt.value * 2 * math.pi;
    for (var i = 0; i < anzahl; i++) {
      // Drei Wellen, die in ganzen Umläufen laufen, damit der Takt ohne Sprung von vorn beginnt.
      final w = 0.5 + 0.22 * math.sin(i * 0.9 + 5 * t) + 0.18 * math.sin(i * 0.37 - 3 * t) + 0.1 * math.sin(i * 2.1 + 9 * t);
      final rand = 1 - math.pow((2 * i / anzahl - 1).abs(), 3) * 0.55;
      final h = 3 + (size.height - 3) * w * rand * kraft;
      final x = size.width * i / anzahl;
      final s = h * 0.16;
      canvas.drawPath(
        Path()
          ..moveTo(x + s, size.height - h)
          ..lineTo(x + s + breite, size.height - h)
          ..lineTo(x + breite, size.height)
          ..lineTo(x, size.height)
          ..close(),
        Paint()..color = Color.lerp(ruhe.withValues(alpha: 0.28), farbe.withValues(alpha: 0.55 + 0.45 * w), kraft)!,
      );
    }
  }

  @override
  bool shouldRepaint(_PegelMaler alt) => alt.kraft != kraft || alt.farbe != farbe;
}

/// Die Musik lauter oder leiser, ohne den Weg über das Profil.
class _Musikregler extends StatelessWidget {
  const _Musikregler();

  @override
  Widget build(BuildContext context) {
    final k = Klang.instanz;
    return ListenableBuilder(
      listenable: Listenable.merge([k.an, k.musikLautstaerke]),
      builder: (context, _) => MReglerZeile(
        text: L.of(context).ton_musik,
        wert: k.musikLautstaerke.value,
        onChanged: k.an.value ? (v) => k.setzeLautstaerke(musik: v) : null,
        onChangeEnd: k.an.value ? (_) => k.setzeLautstaerke(speichern: true) : null,
      ),
    );
  }
}

/// Ein Schritt auf der Zeitleiste: Nummer und Titel; angewählt mit Hinweis und Knöpfen zum Vorlesen.
class _Zeile extends StatelessWidget {
  const _Zeile({
    super.key,
    required this.nr,
    required this.schritt,
    required this.an,
    required this.vorbei,
    required this.letzte,
    required this.liest,
    required this.aufnahme,
    required this.onTap,
    required this.onLesen,
  });

  final int nr;
  final PultSchritt schritt;
  final bool an, vorbei, letzte;
  final String? liest;
  final bool Function(Vortrag v) aufnahme;
  final VoidCallback onTap;
  final ValueChanged<Vortrag> onLesen;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final vortraege = [for (final v in schritt.vortraege) if (aufnahme(v)) v];
    final marke = AnimatedContainer(
      duration: MBewegung.schnell(context),
      width: 46,
      height: 34,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: an ? f.akzent : f.grund.withValues(alpha: 0.7),
        shape: MSchraege(links: true, schraege: 8, side: BorderSide(color: an || vorbei ? f.akzent : f.linieStark, width: 1.4)),
      ),
      child: MediaQuery.withNoTextScaling(child: Text('$nr', style: s.zwischentitel.copyWith(fontSize: 18, height: 1, color: an ? f.akzentAuf : (vorbei ? f.akzent : f.papierLeise)))),
    );
    return Stack(
      children: [
        // Die Leiste hinter den Nummern: bis zum jetzigen Schritt leuchtet sie.
        if (!letzte) Positioned(left: 22, top: 30, bottom: -14, width: 2, child: ColoredBox(color: vorbei ? f.akzent : f.linieStark)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              selected: an,
              child: InkWell(
                onTap: onTap,
                splashFactory: NoSplash.splashFactory,
                highlightColor: f.akzentSchwach,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        ExcludeSemantics(child: marke),
                        const SizedBox(width: MMass.s16),
                        Expanded(child: Text(schritt.titel, style: s.zwischentitel.copyWith(fontSize: an ? 24 : 19, color: an ? f.papier : (vorbei ? f.papierLeise : f.papier)))),
                        if (!an && vortraege.isNotEmpty) Icon(Icons.record_voice_over_outlined, size: 18, color: f.papierLeise),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (an && (schritt.hinweis != null || vortraege.isNotEmpty))
              Padding(
                padding: const EdgeInsets.fromLTRB(62, 0, 0, MMass.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (schritt.hinweis case final h?) Padding(padding: const EdgeInsets.only(bottom: MMass.s8), child: Text(h, style: s.text)),
                    for (final (i, v) in vortraege.indexed) ...[
                      if (i > 0) const SizedBox(height: MMass.s8),
                      MKnopf(
                        key: ValueKey('pult-${v.kennung}'),
                        text: liest == v.kennung ? l.aussage_halt : v.knopf,
                        art: MKnopfArt.zweit,
                        icon: liest == v.kennung ? Icons.stop_rounded : Icons.play_arrow_rounded,
                        onPressed: () => onLesen(v),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Geräusche zum Dazwischenwerfen: ein Feld aus Tasten, die beim Druck aufleuchten.
class _Geraeusche extends StatelessWidget {
  const _Geraeusche();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final k = Klang.instanz;
    void uhr() {
      for (var i = 0; i < 12; i++) {
        k.spiele('turmglocke', laut: 0.8, streuung: 0, nach: Duration(milliseconds: 2100 * i));
      }
    }

    final tasten = <(IconData, String, VoidCallback, int)>[
      (Icons.bolt_rounded, l.pult_g_donner, () => k.spiele('donner'), 2600),
      (Icons.sensor_door_outlined, l.pult_g_tuer, () => k.spiele('tuer'), 1500),
      (Icons.back_hand_outlined, l.pult_g_klopfen, () => k.spiele('klopfen'), 900),
      (Icons.directions_walk_rounded, l.pult_g_schritte, () => k.spieleFern('schritte'), 2400),
      (Icons.link_rounded, l.pult_g_kette, () => k.spieleFern('kette'), 1600),
      (Icons.nightlight_outlined, l.pult_g_kauz, () => k.spieleFern('kauz'), 2000),
      (Icons.flash_off_rounded, l.pult_g_knall, () => k.spiele('knall', streuung: 0), 900),
      (Icons.campaign_outlined, l.pult_g_scheppern, () => k.spiele('scheppern', streuung: 0), 1200),
      (Icons.schedule_rounded, l.pult_g_uhr, uhr, 25000),
      (Icons.call_outlined, l.pult_g_telefon, () => k.spiele('telefon', streuung: 0), 2600),
      (Icons.local_fire_department_outlined, l.pult_g_streichholz, () => k.spiele('streichholz'), 1200),
      (Icons.search_rounded, l.pult_g_fund, () => k.stich('stich_fund'), 1800),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        const luecke = 10.0;
        final spalten = (box.maxWidth / (112 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6))).floor().clamp(2, 6);
        final breite = (box.maxWidth - luecke * (spalten - 1)) / spalten;
        return Wrap(
          spacing: luecke,
          runSpacing: luecke,
          children: [
            for (final (bild, text, tun, dauer) in tasten) SizedBox(width: breite, child: _Taste(bild: bild, text: text, dauer: Duration(milliseconds: dauer), onTap: tun)),
          ],
        );
      },
    );
  }
}

/// Eine Taste: leuchtet beim Druck auf und verglimmt, solange das Geräusch klingt.
class _Taste extends StatefulWidget {
  const _Taste({required this.bild, required this.text, required this.dauer, required this.onTap});

  final IconData bild;
  final String text;
  final Duration dauer;
  final VoidCallback onTap;

  @override
  State<_Taste> createState() => _TasteState();
}

class _TasteState extends State<_Taste> with SingleTickerProviderStateMixin {
  late final _glut = AnimationController(vsync: this, duration: widget.dauer, value: 1);

  @override
  void dispose() {
    _glut.dispose();
    super.dispose();
  }

  void _druck() {
    unawaited(HapticFeedback.lightImpact());
    widget.onTap();
    _glut.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    return Semantics(
      button: true,
      child: AnimatedBuilder(
        animation: _glut,
        builder: (context, _) {
          final an = 1 - Curves.easeIn.transform(_glut.value);
          final schrift = Color.lerp(f.papier, f.akzentAuf, an > 0.45 ? 1 : 0)!;
          return DecoratedBox(
            decoration: ShapeDecoration(
              color: Color.lerp(f.flaeche.withValues(alpha: 0.88), f.akzent, an),
              shape: MSchraege(schraege: 12, side: BorderSide(color: Color.lerp(f.linieStark, f.akzentHell, an)!, width: 1.4)),
              shadows: an > 0.02 ? [BoxShadow(color: f.akzent.withValues(alpha: 0.45 * an), blurRadius: 26)] : null,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                customBorder: const MSchraege(schraege: 12),
                onTap: _druck,
                splashFactory: NoSplash.splashFactory,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 104),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 14, 14, 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(widget.bild, size: 34, color: Color.lerp(f.akzent, f.akzentAuf, an > 0.45 ? 1 : 0)),
                        const SizedBox(height: MMass.s8),
                        MGanzeWorte(widget.text, stil: s.zwischentitel.copyWith(fontSize: 17, height: 1.1, color: schrift), textAlign: TextAlign.center, minimum: 11),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
