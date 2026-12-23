import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../ermittlung/bausteine.dart';
import '../ermittlung/beweiskarte.dart';
import '../ermittlung/kapitel.dart';
import '../ermittlung/laden.dart';
import '../ermittlung/wand.dart' show herkunftVon;
import '../klang/geschichte.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../stil/stil.dart';
import 'ablage.dart';
import 'geschichte.dart';
import 'kartei.dart';

/// Ein Stück im Regal: was es ist, aus welchem Kapitel, wer es gesagt oder wo es gelegen hat.
typedef Stueck = ({Fakt fakt, String kapitel, int nr, String titel, Sprecher? wer, String? wo});

/// Was aus den gelösten Kapiteln bleibt, geordnet nach Akten.
abstract final class Asservate {
  /// Schattenrisse und halbe Blätter haben ihren eigenen Platz auf der Seite der Geschichte.
  static bool zaehlt(String fakt) => !fakt.startsWith('riss_') && !fakt.startsWith('blatt_');

  /// Kapitel → Kennungen aller Stücke, die es dort zu holen gibt.
  static Map<String, List<String>> bestand(Ermittlungen e) {
    final aus = <String, List<String>>{};
    for (final MapEntry(key: f, value: k) in e.bleibende.entries) {
      if (zaehlt(f)) (aus[k] ??= []).add(f);
    }
    return aus;
  }

  /// Wie viele Stücke schon im Regal liegen.
  static int gefunden(MetaStore m) => m.mitgenommen.where(zaehlt).length;

  /// Die Stücke der Kapitel [kapitel], auch die fehlenden.
  static Future<List<Stueck>> laden(Iterable<String> kapitel) async {
    final alle = await Ermittlungen.verzeichnis();
    final orte = <String, Future<PartyDaten>>{};
    final aus = <Stueck>[];
    for (final id in kapitel) {
      final k = await alle.lies(id);
      final daten = await (orte[k.akte] ??= Ermittlungen.ort(k.akte));
      final herkunft = herkunftVon(k);
      for (final f in k.fakten) {
        if (!f.bleibt || !zaehlt(f.id)) continue;
        final h = herkunft[f.id];
        aus.add((fakt: f, kapitel: id, nr: k.nr, titel: k.titel, wer: h?.person == null ? null : sprecherIn(k, daten, h!.person!), wo: h?.stelle));
      }
    }
    return aus;
  }
}

/// Die Asservatenkammer (Route `/geschichte/asservate`): je Akte ein Kasten im Regal, darin alles,
/// was man aus ihren Kapiteln mitgebracht hat.
class AsservatenSeite extends StatefulWidget {
  const AsservatenSeite({super.key, this.reihe});

  /// Kasten, der schon offen ist.
  final String? reihe;

  @override
  State<AsservatenSeite> createState() => _AsservatenSeiteState();
}

typedef _Regal = ({List<Regalfach> faecher, Map<String, List<String>> bestand});

/// Ein Platz im Regal.
typedef Regalfach = ({String reihe, String titel, String datum, List<String> kapitel});

class _AsservatenSeiteState extends State<AsservatenSeite> {
  late final _meta = context.read<MetaStore>();
  late final Future<_Regal> _regal = () async {
    final g = await Geschichte.laden();
    final e = await Ermittlungen.verzeichnis();
    final l = mounted ? L.of(context) : null;
    final faecher = <Regalfach>[];
    for (final r in {for (final k in e.kapitel) Kartei.reiheVon(k)}) {
      final teil = g.teile.where((t) => t.akte == r).firstOrNull;
      faecher.add((reihe: r, titel: teil?.titel ?? l?.kartei_detektei ?? '', datum: teil?.datum ?? '', kapitel: [for (final k in e.kapitel) if (Kartei.reiheVon(k) == r) k]));
    }
    return (faecher: faecher, bestand: Asservate.bestand(e));
  }();
  late String? _offen = widget.reihe;
  final Map<String, Future<List<Stueck>>> _stuecke = {};

  Future<void> _sortiere({required bool nachAkten}) async {
    await zeigeAblage(context, _meta, nachAkten: nachAkten);
    if (mounted) setState(() {});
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
          future: _regal,
          builder: (context, snap) {
            final regal = snap.data;
            final fach = regal?.faecher.where((x) => x.reihe == _offen).firstOrNull;
            final alle = regal?.bestand.values.fold(0, (n, x) => n + x.length) ?? 0;
            final da = Asservate.gefunden(_meta);
            void zurueck() => fach == null ? context.go(Routes.geschichte) : setState(() => _offen = null);
            return MFokusFang(
              onZurueck: zurueck,
              child: MKulisse(
                akte: fach == null || fach.reihe == 'geschichte' ? '' : fach.reihe,
                offen: 0.4,
                child: MRahmen(
                  weit: true,
                  marke: fach == null ? null : l.asservate_titel,
                  titel: fach?.titel ?? l.asservate_titel,
                  untertitel: regal == null ? null : (fach == null ? (da == 0 ? l.asservate_leer : l.asservate_zahl(da, alle)) : l.asservate_zahl(_zahl(regal, fach).$1, _zahl(regal, fach).$2)),
                  aktionen: [
                    if (fach == null && regal != null && da > 0) ...[
                      if (Sortierspiel.moeglich(_meta, regal.bestand, nachAkten: true)) MKnopf(text: l.ablage_akten, icon: Icons.all_inbox_rounded, onPressed: () => _sortiere(nachAkten: true)),
                      if (Sortierspiel.moeglich(_meta, regal.bestand, nachAkten: false)) MKnopf(text: l.ablage_kapitel, art: MKnopfArt.zweit, icon: Icons.inbox_rounded, onPressed: () => _sortiere(nachAkten: false)),
                    ],
                    MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: zurueck),
                  ],
                  child: regal == null
                      ? Text(snap.hasError ? l.geschichte_fehler : l.abend_laedt, style: s.leise)
                      : fach == null
                          ? _Bretter(faecher: regal.faecher, zahl: (x) => _zahl(regal, x), onAuf: (x) {
                              Klang.instanz.spiele('schublade', laut: 0.6);
                              setState(() => _offen = x.reihe);
                            })
                          : _Kasteninhalt(key: ValueKey(fach.reihe), laden: _stuecke[fach.reihe] ??= Asservate.laden(fach.kapitel.where((k) => _meta.ermittlungFertig(k) != null)), hat: _meta.mitgenommen),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  (int, int) _zahl(_Regal regal, Regalfach x) {
    final stuecke = [for (final k in x.kapitel) ...?regal.bestand[k]];
    return (stuecke.where(_meta.mitgenommen.contains).length, stuecke.length);
  }
}

/// Das Regal: Kästen auf Brettern, so viele nebeneinander, wie hinpassen.
class _Bretter extends StatelessWidget {
  const _Bretter({required this.faecher, required this.zahl, required this.onAuf});
  final List<Regalfach> faecher;
  final (int, int) Function(Regalfach) zahl;
  final ValueChanged<Regalfach> onAuf;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final gross = MediaQuery.textScalerOf(context).scale(10) > 15;
          final spalten = gross ? 1 : (box.maxWidth / 330).round().clamp(2, 3);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < faecher.length; i += spalten) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var j = i; j < i + spalten; j++)
                        Expanded(
                          child: j >= faecher.length
                              ? const SizedBox.shrink()
                              : Padding(padding: EdgeInsets.fromLTRB(6, j.isEven ? 10 : 16, 6, 0), child: _Fach(faecher[j], zahl: zahl(faecher[j]), onAuf: () => onAuf(faecher[j]))),
                        ),
                    ],
                  ),
                ),
                const _Brett(),
                const SizedBox(height: MMass.s20),
              ],
            ],
          );
        },
      );
}

class _Brett extends StatelessWidget {
  const _Brett();

  @override
  Widget build(BuildContext context) => Container(
        height: 17,
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF9A6B3F), Color(0xFF7A5230), Color(0xFF4A2F1A), Color(0xFF3A2414)], stops: [0, 0.32, 0.36, 1]),
          boxShadow: [BoxShadow(color: Color(0x99000000), blurRadius: 14, offset: Offset(0, 9))],
        ),
      );
}

class _Fach extends StatefulWidget {
  const _Fach(this.fach, {required this.zahl, required this.onAuf});
  final Regalfach fach;
  final (int, int) zahl;
  final VoidCallback onAuf;

  @override
  State<_Fach> createState() => _FachState();
}

class _FachState extends State<_Fach> {
  bool _nah = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final (da, alle) = widget.zahl;
    final leer = da == 0;
    final titel = leer ? l.asservate_unbekannt : widget.fach.titel;
    return Semantics(
      button: !leer,
      label: leer ? titel : '$titel. ${l.asservate_zahl(da, alle)}',
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('kasten-${widget.fach.reihe}'),
        onTap: leer ? null : widget.onAuf,
        onHover: (an) => setState(() => _nah = an),
        onFocusChange: (an) => setState(() => _nah = an),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        child: TweenAnimationBuilder(
          tween: Tween(end: _nah && !leer ? 1.0 : 0.0),
          duration: MBewegung.schnell(context),
          builder: (context, auf, _) => Archivkasten(
            titel: titel,
            unter: leer ? '' : widget.fach.datum,
            farbe: leer ? const Color(0xFF6B6258) : kastenfarbe(widget.fach.reihe),
            fuelle: da / math.max(1, alle),
            deckel: 1 - auf,
            stempel: leer ? null : '$da / $alle',
            staubig: leer,
          ),
        ),
      ),
    );
  }
}

/// Die Farbe auf dem Schild eines Kastens.
Color kastenfarbe(String reihe) => AkteStil.fuer(reihe).id == reihe ? AkteStil.fuer(reihe).signal : const Color(0xFFB27A22);

/// Ein Karton aus dem Archiv: vorn das Schild, oben der Deckel. Mit [deckel] unter eins hebt er sich,
/// ohne Deckel sieht man, wie voll er ist.
class Archivkasten extends StatelessWidget {
  const Archivkasten({super.key, required this.titel, this.unter = '', required this.farbe, this.fuelle = 0, this.deckel = 1, this.stempel, this.staubig = false, this.hoch = 0.78, this.hell = false});

  final String titel, unter;
  final Color farbe;
  final double fuelle;

  /// Eins heißt zu, null halb gelüftet; `null`, wenn kein Deckel da ist.
  final double? deckel;
  final String? stempel;
  final bool staubig;

  /// Höhe im Verhältnis zur Breite.
  final double hoch;

  /// Hier soll es hinein.
  final bool hell;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, h = w * hoch;
          final schild = w * (deckel == null ? 0.86 : 0.76), gross = deckel == null ? 1.24 : 1.0;
          return SizedBox(
            width: w,
            height: h,
            child: CustomPaint(
              painter: _Karton(farbe: farbe, fuelle: fuelle, deckel: deckel, staubig: staubig, hell: hell),
              child: Stack(
                children: [
                  Positioned(
                    left: (w - schild) / 2,
                    width: schild,
                    top: h * 0.355,
                    height: h * 0.47,
                    child: staubig
                        ? Center(child: Text(titel, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: MDruckSchrift.maschine.copyWith(fontSize: math.max(11, w * 0.066), color: const Color(0xFF2A211A).withValues(alpha: 0.7))))
                        : DecoratedBox(
                            decoration: const BoxDecoration(color: Color(0xFFF3ECDD), boxShadow: [BoxShadow(color: Color(0x55000000), blurRadius: 3, offset: Offset(0, 1.5))]),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ColoredBox(color: farbe, child: SizedBox(height: h * 0.04)),
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(horizontal: w * 0.03),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: ConstrainedBox(
                                              constraints: BoxConstraints(maxWidth: schild * 0.94),
                                              child: Text(titel, textAlign: TextAlign.center, maxLines: 2, textScaler: TextScaler.noScaling, overflow: TextOverflow.ellipsis, style: MDruckSchrift.hand.copyWith(fontSize: gross * w * (MKlareSchrift.an ? 0.082 : 0.108), height: 0.98, color: MDruck.tinte)),
                                            ),
                                          ),
                                        ),
                                        if (unter.isNotEmpty) FittedBox(fit: BoxFit.scaleDown, child: Text(unter, textScaler: TextScaler.noScaling, style: MDruckSchrift.maschine.copyWith(fontSize: math.max(10, gross * w * 0.058), height: 1.35, color: MDruck.tinteLeise))),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  if (stempel case final t?)
                    Positioned(
                      right: w * 0.07,
                      bottom: h * 0.045,
                      child: Text(t, textScaler: TextScaler.noScaling, style: MDruckSchrift.maschine.copyWith(fontSize: math.max(11, w * 0.066), fontWeight: FontWeight.w700, color: const Color(0xFF3A2A18))),
                    ),
                ],
              ),
            ),
          );
        },
      );
}

class _Karton extends CustomPainter {
  const _Karton({required this.farbe, required this.fuelle, required this.deckel, required this.staubig, required this.hell});
  final Color farbe;
  final double fuelle;
  final double? deckel;
  final bool staubig, hell;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final pappe = staubig ? const Color(0xFF6E6257) : const Color(0xFFC79F6B), dunkel = staubig ? const Color(0xFF4B423A) : const Color(0xFF94703F);
    final vorn = Rect.fromLTRB(w * 0.035, h * 0.24, w * 0.965, h);
    canvas.drawRect(vorn.shift(const Offset(0, 3)), Paint()..color = const Color(0x88000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    if (deckel == null) {
      // Offen: hinten die dunkle Innenwand, davor, was schon drin liegt.
      canvas.drawPath(Path()..addPolygon([Offset(w * 0.1, h * 0.09), Offset(w * 0.9, h * 0.09), Offset(w * 0.965, h * 0.25), Offset(w * 0.035, h * 0.25)], true), Paint()..color = Color.lerp(dunkel, Colors.black, 0.52)!);
      final zahl = (fuelle * 7).round();
      for (var i = 0; i < zahl; i++) {
        canvas
          ..save()
          ..translate(w * (0.2 + 0.6 * ((i * 0.37) % 1)), h * 0.27)
          ..rotate(0.16 * math.sin(i * 2.3))
          ..drawRect(Rect.fromLTWH(-w * 0.11, -h * (0.2 + 0.05 * math.cos(i * 1.7)), w * 0.22, h * 0.3), Paint()..color = [const Color(0xFFF3ECDD), Colors.white, Color.lerp(farbe, Colors.white, 0.25)!][i % 3])
          ..drawRect(Rect.fromLTWH(-w * 0.11, -h * (0.2 + 0.05 * math.cos(i * 1.7)), w * 0.22, h * 0.3), Paint()..color = const Color(0x33000000)..style = PaintingStyle.stroke)
          ..restore();
      }
    }
    canvas
      ..drawRect(vorn, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(pappe, Colors.white, 0.14)!, pappe, dunkel], stops: const [0, 0.5, 1]).createShader(vorn))
      ..drawRect(Rect.fromLTRB(vorn.left, vorn.top, vorn.right, vorn.top + 2), Paint()..color = Colors.white.withValues(alpha: staubig ? 0.1 : 0.35));
    // Griffloch.
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.5, h * 0.912), width: w * 0.2, height: h * 0.07), Radius.circular(h * 0.04)), Paint()..color = const Color(0xCC1A110A));
    if (deckel case final zu?) {
      canvas
        ..save()
        ..translate(0, -h * 0.07 * (1 - zu))
        ..rotate(-0.02 * (1 - zu));
      final oben = Rect.fromLTRB(0, h * 0.07, w, h * 0.29);
      canvas
        ..drawRect(oben.shift(const Offset(0, 4)), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4))
        ..drawRect(oben, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(pappe, Colors.white, 0.24)!, Color.lerp(pappe, dunkel, 0.45)!]).createShader(oben))
        ..drawRect(Rect.fromLTRB(0, oben.top, w, oben.top + 2), Paint()..color = Colors.white.withValues(alpha: staubig ? 0.12 : 0.5))
        ..restore();
    }
    if (hell) canvas.drawRect(vorn.inflate(3), Paint()..color = const Color(0xFFFFE3A0)..style = PaintingStyle.stroke..strokeWidth = 3.5);
  }

  @override
  bool shouldRepaint(_Karton alt) => alt.farbe != farbe || alt.fuelle != fuelle || alt.deckel != deckel || alt.staubig != staubig || alt.hell != hell;
}

/// Ein Kasten, ausgeräumt: je Kapitel seine Stücke, wo etwas fehlt, ein leerer Platz.
class _Kasteninhalt extends StatelessWidget {
  const _Kasteninhalt({super.key, required this.laden, required this.hat});
  final Future<List<Stueck>> laden;
  final Set<String> hat;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    return FutureBuilder(
      future: laden,
      builder: (context, snap) {
        final alle = snap.data;
        if (alle == null) return Text(snap.hasError ? l.geschichte_fehler : l.abend_laedt, style: s.leise);
        final kapitel = <String, List<Stueck>>{};
        for (final x in alle) {
          (kapitel[x.kapitel] ??= []).add(x);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final teil in kapitel.values) ...[
              Padding(
                padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(child: Semantics(header: true, child: Text(l.asservate_kapitel(teil.first.nr, teil.first.titel), style: s.ueberschrift.copyWith(fontSize: 24)))),
                    const SizedBox(width: MMass.s12),
                    Text('${teil.where((x) => hat.contains(x.fakt.id)).length} / ${teil.length}', style: s.marke.copyWith(color: f.akzentHell)),
                  ],
                ),
              ),
              Wrap(
                spacing: 14,
                runSpacing: 16,
                alignment: MRahmen.doppelseite(context) ? WrapAlignment.start : WrapAlignment.center,
                children: [
                  for (final (i, x) in teil.indexed)
                    hat.contains(x.fakt.id) ? _Stueckkarte(x, nummer: i, onTap: () => zeigeStueck(context, x)) : Semantics(label: l.asservate_fehlt, child: const _Luecke()),
                ],
              ),
              const SizedBox(height: MMass.s24),
            ],
          ],
        );
      },
    );
  }
}

class _Stueckkarte extends StatefulWidget {
  const _Stueckkarte(this.stueck, {required this.nummer, required this.onTap});
  final Stueck stueck;
  final int nummer;
  final VoidCallback onTap;

  @override
  State<_Stueckkarte> createState() => _StueckkarteState();
}

class _StueckkarteState extends State<_Stueckkarte> {
  bool _nah = false;

  @override
  Widget build(BuildContext context) {
    final x = widget.stueck;
    return Semantics(
      button: true,
      label: x.fakt.titel,
      excludeSemantics: true,
      child: AnimatedScale(
        scale: _nah ? 1.05 : 1,
        duration: MBewegung.schnell(context),
        child: Transform.rotate(
          angle: const [-0.022, 0.014, 0.006, -0.012, 0.02][widget.nummer % 5],
          child: InkWell(
            key: ValueKey('stueck-${x.fakt.id}'),
            onTap: widget.onTap,
            onHover: (an) => setState(() => _nah = an),
            onFocusChange: (an) => setState(() => _nah = an),
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            child: Stueckbild(x, nummer: widget.nummer + 1, hell: _nah),
          ),
        ),
      ),
    );
  }
}

/// Die Karte eines Stücks in ihrer eigenen Größe.
class Stueckbild extends StatelessWidget {
  const Stueckbild(this.stueck, {super.key, required this.nummer, this.hell = false});
  final Stueck stueck;
  final int nummer;
  final bool hell;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: Beweiskarte.breite,
        height: Beweiskarte.hoehe(stueck.fakt, null, MediaQuery.textScalerOf(context)),
        child: Beweispapier(art: stueck.fakt.art, hell: hell, child: Beweiskarte(stueck.fakt, wer: stueck.wer, nummer: nummer)),
      );
}

/// Hier könnte noch etwas liegen.
class _Luecke extends StatelessWidget {
  const _Luecke();

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: const _Strichrand(),
        child: SizedBox(width: Beweiskarte.breite, height: 96, child: Center(child: Text('?', textScaler: TextScaler.noScaling, style: MPapierSchrift.titel.copyWith(fontSize: 44, color: MFarben.von(context).papier.withValues(alpha: 0.28))))),
      );
}

class _Strichrand extends CustomPainter {
  const _Strichrand();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black.withValues(alpha: 0.26));
    final stift = Paint()..color = Colors.white.withValues(alpha: 0.3)..strokeWidth = 1.5..style = PaintingStyle.stroke;
    for (final m in (Path()..addRect((Offset.zero & size).deflate(1))).computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 13) {
        canvas.drawPath(m.extractPath(d, d + 7), stift);
      }
    }
  }

  @override
  bool shouldRepaint(_Strichrand alt) => false;
}

/// Nimmt ein Stück in die Hand: der ganze Text und woher es kommt.
Future<void> zeigeStueck(BuildContext context, Stueck x) {
  Klang.instanz.spiele(x.fakt.art == FaktArt.schrift ? 'blatt' : 'karte', laut: 0.6);
  final farben = Theme.of(context);
  final l = L.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.72),
    transitionDuration: MBewegung.normal(context),
    transitionBuilder: (_, an, _, kind) => FadeTransition(opacity: an, child: SlideTransition(position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(CurvedAnimation(parent: an, curve: Curves.easeOutCubic)), child: kind)),
    pageBuilder: (seite, _, _) => Theme(
      data: farben,
      child: Material(
        type: MaterialType.transparency,
        child: ErmittlungsFenster(
          titel: x.fakt.titel,
          unter: l.asservate_kapitel(x.nr, x.titel),
          look: x.wer?.look,
          breite: 680,
          onZu: () => Navigator.of(seite).pop(),
          kinder: [
            FaktKarte(x.fakt),
            if (x.fakt.zeilen.length > 4) for (final z in x.fakt.zeilen) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(z, style: MSchrift.von(context).text)),
            if (x.wer?.name ?? x.wo case final wo?) Padding(padding: const EdgeInsets.only(top: MMass.s16), child: Text(x.wer == null ? l.asservate_ort(wo) : l.asservate_person(wo), style: MSchrift.von(context).leise)),
          ],
        ),
      ),
    ),
  );
}

