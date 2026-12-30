import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alibi/teile.dart' show Tischseite;
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show Blatt, papierschrift;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import 'bande.dart';
import 'jagd.dart';
import 'netz.dart';
import 'teile.dart';
import 'vorrat.dart';
import 'zeichenbild.dart';

/// Der Zug steht noch, und in einem der Abteile sitzt die Elster. Schauen, klopfen, zugreifen.
class Zugriffsseite extends StatefulWidget {
  const Zugriffsseite({super.key, required this.jagd, required this.vorrat, required this.onStand, required this.onGefasst, required this.onVerpasst, required this.onBrief, required this.onZurueck});
  final Jagd jagd;
  final Elsternvorrat vorrat;
  final VoidCallback onStand, onGefasst, onVerpasst, onBrief, onZurueck;

  @override
  State<Zugriffsseite> createState() => _ZugriffsseiteState();
}

class _ZugriffsseiteState extends State<Zugriffsseite> {
  int? _wahl;
  String? _antwort;
  bool _weiblich = false;
  late int _vorher = widget.jagd.zeit;

  Jagd get j => widget.jagd;

  @override
  void initState() {
    super.initState();
    Klang.instanz.spiele('tuer_schieb', varianten: 2, laut: 0.5);
  }

  void _nach() {
    widget.onStand();
    if (j.vorbei || j.zugWeg) widget.onVerpasst();
  }

  void _klopfe(int i, {bool vierkant = false}) {
    Klang.instanz.spiele(vierkant ? 'eigen_schluessel' : 'klopfen', varianten: 2);
    setState(() {
      _vorher = j.zeit;
      _antwort = null;
      j.klopfe(i, vierkant: vierkant);
    });
    _nach();
  }

  void _greifZu(int i) {
    _vorher = j.zeit;
    if (j.greifZu(i)) {
      widget.onStand();
      widget.onGefasst();
      return;
    }
    Klang.instanz.spiele('pech', laut: 0.7);
    setState(() {
      _antwort = widget.vorrat.rede('daneben', j.zug[i].spruch);
      _weiblich = j.zug[i].weiblich;
    });
    _nach();
  }

  @override
  Widget build(BuildContext context) => _wahl == null ? _bahnsteig(context) : _abteil(context, _wahl!);

  Widget _uhrzeile(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), rest = math.max(0, j.abfahrtElster - j.zeit), s = MSchrift.von(context).text.copyWith(fontSize: breit ? 20 : 17, height: 1.25);
    return Row(
      children: [
        Zeitlauf(key: const ValueKey('els-uhr'), zeit: j.zeit, von: _vorher, builder: (context, z) => Bahnhofsuhr(z, groesse: breit ? 92 : 68)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.els_abfahrt_um(Uhr.schreibe(j.abfahrtElster)), style: s.copyWith(fontWeight: FontWeight.w800, fontSize: s.fontSize! + 2)),
              Text(l.els_noch(dauer(l, rest)), style: s.copyWith(color: rest < 90 ? const Color(0xFFFF9C80) : MFarben.von(context).akzentHell)),
            ],
          ),
        ),
        // Wie viele Beschwerden noch gehen.
        Semantics(
          label: l.els_beschwerden(j.falsch.length),
          excludeSemantics: true,
          child: Row(children: [for (var i = 0; i < 3; i++) Padding(padding: const EdgeInsets.only(left: 4), child: Icon(i < j.falsch.length ? Icons.sentiment_very_dissatisfied_rounded : Icons.sentiment_satisfied_rounded, size: 28, color: i < j.falsch.length ? const Color(0xFFFF9C80) : const Color(0x88FFFFFF)))]),
        ),
      ],
    );
  }

  Widget _brief(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final z in Zeichen.values)
        if (j.brief[z] case final w?) Tooltip(message: zeichenname(L.of(context), z, w), child: Zeichenmarke(z, w, groesse: MRahmen.doppelseite(context) ? 46 : 36, strittig: j.strittig(z))),
    ],
  );

  Widget _bahnsteig(BuildContext context) {
    final l = L.of(context), v = widget.vorrat, breit = MRahmen.doppelseite(context), leute = j.zug, je = breit ? 4 : 3, kannPfeifen = j.sachen.contains(Sache.pfeife) && !j.getan.contains('${j.stadt} pfeife');
    return Tischseite(
      key: const ValueKey('els-zugriff-seite'),
      marke: v.staedte[j.stadt]!.name,
      titel: l.els_im_zug,
      text: j.fall.regeln.verkleidet > 0 ? l.els_im_zug_verkleidet(j.fall.regeln.verkleidet) : l.els_im_zug_text,
      onZu: widget.onZurueck,
      knoepfe: [
        MKnopf(key: const ValueKey('els-zug-brief'), text: l.els_steckbrief, art: MKnopfArt.zweit, icon: Icons.person_search_rounded, onPressed: widget.onBrief),
        if (kannPfeifen)
          MKnopf(key: const ValueKey('els-pfeife'), text: l.els_pfeife, art: MKnopfArt.zweit, icon: Icons.sports_rounded, onPressed: () {
            Klang.instanz.spiele('eigen_pfiff', varianten: 2);
            setState(j.pfeife);
            widget.onStand();
          }),
        MKnopf(key: const ValueKey('els-zug-zu'), text: l.els_in_die_stadt, art: MKnopfArt.leise, icon: Icons.arrow_back_rounded, onPressed: widget.onZurueck),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _uhrzeile(context),
          const SizedBox(height: 10),
          if (j.brief.bekannt > 0) _brief(context) else Text(l.els_ohne_brief, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 18 : 16)),
          const SizedBox(height: 14),
          for (var w = 0; w * je < leute.length; w++) Padding(padding: const EdgeInsets.only(bottom: 16), child: _wagen(context, w, je, leute)),
        ],
      ),
    );
  }

  Widget _wagen(BuildContext context, int w, int je, List<Reisende> leute) {
    final l = L.of(context);
    return CustomPaint(
      painter: _Wagen(nacht: Uhr.licht(j.zeit) < 0.5),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 18, 10, 40),
        child: Row(
          children: [
            for (var k = 0; k < je; k++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: () {
                    final i = w * je + k;
                    if (i >= leute.length) return const _Leer();
                    void tu() {
                      Klang.instanz.spiele('schritt_holz', varianten: 4, laut: 0.6);
                      setState(() {
                        _wahl = i;
                        _antwort = null;
                      });
                    }

                    return Semantics(
                      button: true,
                      label: '${l.els_abteil(i + 1)}: ${_beschreibe(l, leute[i])}',
                      excludeSemantics: true,
                      onTap: tu,
                      child: MTipp(key: ValueKey('els-fenster-$i'), onTap: tu, child: Zugfenster(leute[i], nummer: i + 1, geklopft: j.geklopft.contains(i), falsch: j.falsch.contains(i))),
                    );
                  }(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _beschreibe(L l, Reisende r) => [for (final z in Zeichen.values) if (z.sichtbar && !(z == Zeichen.merkmal && r.zeigt[z.index] > 3)) zeichenname(l, z, r.zeigt[z.index])].join(', ');

  Widget _abteil(BuildContext context, int i) {
    final l = L.of(context), v = widget.vorrat, r = j.zug[i], offen = j.geklopft.contains(i), falsch = j.falsch.contains(i), breit = MRahmen.doppelseite(context), s = papierschrift(context);
    final stimmt = [for (final z in Zeichen.values) if (j.brief[z] case final w? when z.sichtbar || offen) (z, w == r.zeigt[z.index])];
    return Tischseite(
      key: ValueKey('els-abteil-$i-seite'),
      marke: l.els_im_zug,
      titel: l.els_abteil(i + 1),
      onZu: () => setState(() => _wahl = null),
      knoepfe: [
        if (!falsch) MKnopf(key: const ValueKey('els-greif-zu'), text: l.els_greif_zu, gross: true, icon: Icons.front_hand_rounded, onPressed: () => _greifZu(i)),
        if (!offen) ...[
          MKnopf(key: const ValueKey('els-klopfen'), text: '${l.els_klopfen} (${l.els_minuten(10)})', art: MKnopfArt.zweit, icon: Icons.door_sliding_rounded, onPressed: () => _klopfe(i)),
          if (j.sachen.contains(Sache.vierkant)) MKnopf(key: const ValueKey('els-vierkant'), text: l.els_vierkant, art: MKnopfArt.zweit, icon: Icons.key_rounded, onPressed: () => _klopfe(i, vierkant: true)),
        ],
        MKnopf(key: const ValueKey('els-naechstes'), text: l.els_naechstes, art: MKnopfArt.leise, icon: Icons.arrow_forward_rounded, onPressed: () => setState(() {
          _wahl = (i + 1) % j.zug.length;
          _antwort = null;
        })),
        MKnopf(key: const ValueKey('els-zum-bahnsteig'), text: l.els_bahnsteig, art: MKnopfArt.leise, icon: Icons.arrow_back_rounded, onPressed: () => setState(() => _wahl = null)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _uhrzeile(context),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: breit ? 330 : 168, child: Zugfenster(r, nummer: i + 1, geklopft: false, falsch: falsch, gross: true)),
              SizedBox(width: breit ? 24 : 14),
              Expanded(child: stimmt.isEmpty ? Text(j.brief.bekannt > 0 ? l.els_klopf_an : l.els_ohne_brief, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 18 : 16)) : _vergleich(context, stimmt)),
            ],
          ),
          const SizedBox(height: 14),
          if (_antwort case final a?) ...[
            Durchsage(zeilen: [(_weiblich ? 'reisende' : 'reisender', a)], nach: const Duration(milliseconds: 500), child: Blatt(rand: Bahn.rot, child: Text(a, style: s.copyWith(fontWeight: FontWeight.w700)))),
            const SizedBox(height: 10),
          ],
          Blatt(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_beschreibe(l, r), style: s),
                if (offen) ...[
                  const SizedBox(height: 8),
                  for (final z in const [Zeichen.marotte, Zeichen.proviant])
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(children: [Zeichenbild(z, r.zeigt[z.index], groesse: 46), const SizedBox(width: 12), Expanded(child: Text(v.rede('anklopfen ${z.werte[r.zeigt[z.index]]}', 0), style: s))]),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Was vom Steckbrief auf diese Person passt.
  Widget _vergleich(BuildContext context, List<(Zeichen, bool)> stimmt) {
    final l = L.of(context), breit = MRahmen.doppelseite(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.els_vergleich, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 24 : 20, height: 1.15)),
        const SizedBox(height: 10),
        Wrap(
          spacing: breit ? 16 : 12,
          runSpacing: breit ? 16 : 12,
          children: [
            for (final (z, ja) in stimmt)
              Semantics(
                label: '${zeichenname(l, z, j.brief[z]!)}: ${ja ? l.els_stimmt : l.els_stimmt_nicht}',
                excludeSemantics: true,
                child: Tooltip(
                  message: zeichenname(l, z, j.brief[z]!),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Zeichenmarke(z, j.brief[z]!, groesse: breit ? 74 : 52),
                      Positioned(right: -6, bottom: -6, child: Container(width: 26, height: 26, decoration: BoxDecoration(color: ja ? Bahn.gruen : Bahn.rot, shape: BoxShape.circle, border: Border.all(color: Bahn.papier, width: 2)), child: Icon(ja ? Icons.check_rounded : Icons.close_rounded, size: 17, color: Bahn.papier))),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Leer extends StatelessWidget {
  const _Leer();
  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 0.74,
    child: DecoratedBox(decoration: BoxDecoration(color: const Color(0xFF15203F), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF0C1430), width: 3)), child: const Center(child: Icon(Icons.blinds_closed_rounded, color: Color(0xFF45537E), size: 40))),
  );
}

/// Ein Abteilfenster von außen: wer darin sitzt, und was im Gepäcknetz liegt.
class Zugfenster extends StatelessWidget {
  const Zugfenster(this.wer, {super.key, required this.nummer, required this.geklopft, required this.falsch, this.gross = false});
  final Reisende wer;
  final int nummer;
  final bool geklopft, falsch, gross;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 0.74,
    child: LayoutBuilder(
      builder: (context, box) {
        final b = box.maxWidth, h = box.maxHeight;
        return Container(
          clipBehavior: Clip.hardEdge,
          foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: falsch ? const Color(0xFF7D7F8C) : Bahn.gold, width: gross ? 5 : 3)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFE2A0), Color(0xFFE9B568)]),
          ),
          child: Opacity(
            opacity: falsch ? 0.45 : 1,
            child: Stack(
              children: [
                // Das Gepäcknetz
                Positioned(left: 0, right: 0, top: h * 0.27, child: Container(height: h * 0.016, color: const Color(0xFF7A4528))),
                Positioned(left: b * 0.28, top: h * 0.02, child: Zeichenbild(Zeichen.gepaeck, wer.zeigt[3], groesse: h * 0.265)),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -b * 0.03,
                  child: Center(child: AlsBild(child: Portrait(look: aussehen(wer.zeigt, weiblich: wer.weiblich, haut: wer.haut, kleidung: wer.kleidung), size: b * 0.96, stimmung: falsch ? PortraitStimmung.aergerlich : PortraitStimmung.ruhig))),
                ),
                // Die Sitzlehne und ein halber Vorhang
                Positioned(left: 0, top: 0, bottom: 0, child: Container(width: b * 0.09, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF8C2F2A), Color(0xFFA9403A), Color(0xFF7A2622)])))),
                Positioned(left: b * 0.12, top: h * 0.02, child: Text('$nummer', style: MRohSchrift.titel.copyWith(fontSize: h * 0.1, height: 1, color: const Color(0xFF7A4528)))),
                if (geklopft)
                  Positioned(
                    right: 5,
                    bottom: 5,
                    child: Row(children: [for (final z in const [Zeichen.marotte, Zeichen.proviant]) Container(margin: const EdgeInsets.only(left: 3), padding: const EdgeInsets.all(2), decoration: BoxDecoration(color: Bahn.papier, borderRadius: BorderRadius.circular(4)), child: Zeichenbild(z, wer.zeigt[z.index], groesse: math.min(30, b * 0.24)))]),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Ein Schlafwagen von der Seite.
class _Wagen extends CustomPainter {
  const _Wagen({required this.nacht});
  final bool nacht;

  @override
  void paint(Canvas c, Size s) {
    final kasten = RRect.fromRectAndCorners(Rect.fromLTWH(0, 6, s.width, s.height - 24), topLeft: const Radius.circular(16), topRight: const Radius.circular(16), bottomLeft: const Radius.circular(4), bottomRight: const Radius.circular(4));
    c
      ..drawRect(Rect.fromLTWH(-6, s.height - 9, s.width + 12, 4), Paint()..color = const Color(0xFF8A8FA3))
      ..drawRRect(kasten.shift(const Offset(0, 3)), Paint()..color = const Color(0x66000000))
      ..drawRRect(kasten, Paint()..color = nacht ? const Color(0xFF1B3268) : const Color(0xFF28508F))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(6, 0, s.width - 12, 13), const Radius.circular(7)), Paint()..color = const Color(0xFF0E1630))
      ..drawRect(Rect.fromLTWH(8, s.height - 32, s.width - 16, 3), Paint()..color = Bahn.gold)
      ..drawRect(Rect.fromLTWH(8, s.height - 27, s.width - 16, 1.4), Paint()..color = Bahn.gold);
    for (final x in [28.0, 60.0, s.width - 60, s.width - 28]) {
      c
        ..drawCircle(Offset(x, s.height - 16), 11, Paint()..color = const Color(0xFF0A0E1C))
        ..drawCircle(Offset(x, s.height - 16), 7.4, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0xFF66708F))
        ..drawCircle(Offset(x, s.height - 16), 2.4, Paint()..color = Bahn.gold);
    }
  }

  @override
  bool shouldRepaint(_Wagen alt) => alt.nacht != nacht;
}
