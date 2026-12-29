import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../app/wartebild.dart';
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'bauer.dart';
import 'haeuser.dart';
import 'haus_bild.dart';
import 'kalenderhaus.dart';
import 'knobel_seite.dart';
import 'nacht.dart';
import 'planer_seite.dart';
import 'tage.dart';
import 'verschicken.dart';

/// Das Puppenhaus (Route `/puppenhaus`): sechs Häuser mit je sechzehn Nächten, gewürfelte Nächte, selbst geplante
/// und solche, die jemand geschickt hat (`?nacht=…`). Dazu jeden Tag eine, für alle dieselbe (`?tag=2026-12-24`).
class PuppenhausSeite extends StatefulWidget {
  const PuppenhausSeite({super.key, this.code, this.tag, this.los = false, required this.zurueck});

  /// Eine geschickte Nacht.
  final String? code;

  /// Die Nacht eines Tages, `heute` oder ein Datum.
  final String? tag;

  /// Gleich in die nächste ungelöste Nacht.
  final bool los;
  final String zurueck;

  @override
  State<PuppenhausSeite> createState() => _PuppenhausSeiteState();
}

class _PuppenhausSeiteState extends State<PuppenhausSeite> with Inhaltholer<PuppenhausSeite> {
  Puppenwelt? _welt;
  bool _kaputt = false;

  /// Was gerade offen ist: eine Nacht, die Planung oder nichts.
  ({Nacht nacht, Puppenhaus? haus, int nr, DateTime? tag})? _offen;
  bool _plant = false, _wuerfelt = false;

  @override
  void initState() {
    super.initState();
    hole(_lade);
  }

  Future<void> _lade() async {
    final w = await Puppenwelt.laden();
    if (!mounted) return;
    setState(() {
      _welt = w;
      if (widget.code case final c?) {
        final n = w.nacht(c);
        if (n == null) {
          _kaputt = true;
        } else {
          _offen = (nacht: n, haus: null, nr: 0, tag: null);
        }
      } else if (widget.tag case final t?) {
        if (Nachtkalender.lies(t) case final tag?) _nimmTag(tag);
      } else if (widget.los) {
        final geloest = context.read<MetaStore>().naechte;
        for (final h in w.haeuser) {
          final i = [for (var i = 0; i < h.naechte.length; i++) i].where((i) => !geloest.containsKey(h.kennung(i))).firstOrNull;
          if (i == null) continue;
          if (w.nacht(h.naechte[i]) case final n?) _offen = (nacht: n, haus: h, nr: i, tag: null);
          break;
        }
      }
    });
  }

  void _oeffne(Puppenhaus h, int i) {
    if (_welt!.nacht(h.naechte[i]) case final n?) setState(() => _offen = (nacht: n, haus: h, nr: i, tag: null));
  }

  void _nimmTag(DateTime tag) {
    if (_welt!.nachtVom(tag) case final n?) _offen = (nacht: n, haus: null, nr: 0, tag: tag);
  }

  /// Die nächste Nacht im selben Haus, danach die erste im nächsten.
  VoidCallback? _danach(Puppenhaus h, int i) {
    if (i + 1 < h.naechte.length) return () => _oeffne(h, i + 1);
    final w = _welt!;
    return h.nr + 1 < w.haeuser.length ? () => _oeffne(w.haeuser[h.nr + 1], 0) : null;
  }

  Future<void> _wuerfle() async {
    if (_wuerfelt) return;
    setState(() => _wuerfelt = true);
    final w = _welt!, zufall = math.Random(), geloest = context.read<MetaStore>().naechte.length;
    final h = w.haeuser[zufall.nextInt(w.haeuser.length)];
    // Wer viele Nächte gelöst hat, bekommt schwerere.
    final stufe = (geloest / 14).floor().clamp(0, 4), saat = zufall.nextInt(1 << 30);
    final n = await compute(_eineNacht, (saat: saat, haus: h.nr, tueren: h.tueren, dinge: h.dinge.length, stufe: stufe));
    if (!mounted) return;
    setState(() {
      _wuerfelt = false;
      _offen = (nacht: n, haus: null, nr: -1, tag: null);
    });
  }

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: () => _offen != null
        ? setState(() => _offen = null)
        : _plant
        ? setState(() => _plant = false)
        : context.go(widget.zurueck),
    child: AkteThema(akte: 'puppenhaus', child: Builder(builder: _inhalt)),
  );

  Widget _inhalt(BuildContext context) {
    final l = L.of(context), w = _welt;
    if (w == null) return wartebild(() => context.go(widget.zurueck));
    if (_plant && _offen == null) return PlanerSeite(welt: w, onProbe: (n) => setState(() => _offen = (nacht: n, haus: null, nr: -2, tag: null)), onZu: () => setState(() => _plant = false));
    if (_offen case final o?) {
      return KnobelSeite(
        key: ObjectKey(o.nacht),
        welt: w,
        nacht: o.nacht,
        titel: switch (o.nr) { _ when o.tag != null => DateFormat.MMMMd(sprache.value).format(o.tag!), _ when o.haus != null => l.phaus_nacht(o.nr + 1), -1 => l.phaus_gewuerfelt, -2 => l.phaus_planen, _ => l.phaus_geschickt },
        kennung: o.tag == null ? o.haus?.kennung(o.nr) : Nachtkalender.kennung(o.tag!),
        lernen: o.haus?.nr == 0 && o.nr == 0,
        onWeiter: o.haus != null ? _danach(o.haus!, o.nr) : (o.nr == -1 ? () => unawaited(_wuerfle()) : null),
        fuss: o.tag == null ? null : _Tagesfuss(tag: o.tag!, onZu: () => setState(() => _offen = null)),
        onZu: () => setState(() => _offen = null),
      );
    }
    return _uebersicht(context, w);
  }

  Widget _uebersicht(BuildContext context, Puppenwelt w) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    final sterne = context.watch<MetaStore>().naechte;
    final kopf = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(l.phaus_titel, style: s.titel.copyWith(fontSize: breit ? 58 : 36, height: 1.05))),
        const SizedBox(height: 4),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: Text(l.phaus_unter, style: s.text.copyWith(fontSize: breit ? 21 : 17, height: 1.3))),
        if (_kaputt) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.phaus_kaputt, style: s.text.copyWith(color: f.akzentHell, fontSize: breit ? 19 : 16))),
      ],
    );
    final knoepfe = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: MMass.s8,
          runSpacing: MMass.s8,
          children: [
            MKnopf(key: const ValueKey('phaus-planen'), text: l.phaus_planen, icon: Icons.theater_comedy_rounded, onPressed: () => setState(() => _plant = true)),
            MKnopf(key: const ValueKey('phaus-runde'), text: l.phaus_zu_mehreren, art: MKnopfArt.zweit, icon: Icons.groups_rounded, onPressed: () => context.go(Routes.puppenrundeTreffen)),
            MKnopf(key: const ValueKey('phaus-endlos'), text: l.phaus_endlos, art: MKnopfArt.zweit, icon: Icons.casino_rounded, onPressed: _wuerfelt ? null : () => unawaited(_wuerfle())),
          ],
        ),
        const SizedBox(height: 5),
        Text(l.phaus_planen_text, style: s.leise.copyWith(fontSize: breit ? 17 : 15)),
      ],
    );
    final tag = _heute(context, w, sterne, breit);
    final kalender = Kalenderhaus(key: const ValueKey('kalender'), sterne: sterne, onTag: (t) => setState(() => _nimmTag(t)));
    final zu = ZuKnopf(onZu: () => context.go(widget.zurueck));
    int geloest(Puppenhaus h) => [for (var i = 0; i < h.naechte.length; i++) if (sterne.containsKey(h.kennung(i))) i].length;
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: RollFlaeche(
          // Nach einer Runde geht es an derselben Stelle weiter.
          key: const PageStorageKey('puppenhaus'),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1560),
              child: Padding(
                padding: EdgeInsets.fromLTRB(breit ? 48 : 14, rand.top + (breit ? 26 : 8), breit ? 48 : 14, rand.bottom + 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (breit)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [kopf, const SizedBox(height: MMass.s16), knoepfe, const SizedBox(height: MMass.s32), tag])),
                          const SizedBox(width: 48),
                          SizedBox(width: math.min(560, MediaQuery.sizeOf(context).width * 0.4), child: kalender),
                          const SizedBox(width: MMass.s8),
                          zu,
                        ],
                      )
                    else ...[
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: kopf), zu]),
                      const SizedBox(height: MMass.s16),
                      if (sterne.isNotEmpty) ...[tag, const SizedBox(height: MMass.s16), kalender, const SizedBox(height: MMass.s24)],
                      knoepfe,
                    ],
                    const SizedBox(height: MMass.s24),
                    LayoutBuilder(
                      builder: (context, box) {
                        final spalten = box.maxWidth >= 1240 ? 3 : (box.maxWidth >= 760 ? 2 : 1);
                        final b = (box.maxWidth - (spalten - 1) * 36) / spalten;
                        return Wrap(
                          spacing: 36,
                          runSpacing: breit ? 36 : 26,
                          children: [
                            for (final h in w.haeuser)
                              () {
                                final davor = h.nr == 0 ? null : w.haeuser[h.nr - 1];
                                // Ein Haus geht auf, wenn man im Haus davor genug gelöst hat oder hier schon war.
                                final fehlen = davor == null || geloest(h) > 0 ? 0 : math.max(0, Puppenwelt.oeffnetNach - geloest(davor));
                                return SizedBox(
                                  width: b,
                                  child: _Hauskarte(haus: h, sterne: sterne, geloest: geloest(h), fehlen: fehlen, davor: davor?.name ?? '', breit: breit, onNacht: (i) => _oeffne(h, i)),
                                );
                              }(),
                          ],
                        );
                      },
                    ),
                    // Wer zum ersten Mal hier ist, fängt in der Villa an; der Kalender wartet am Ende.
                    if (!breit && sterne.isEmpty) ...[const SizedBox(height: MMass.s32), tag, const SizedBox(height: MMass.s16), kalender],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Die Nacht von heute: worum es geht und wie es steht.
  Widget _heute(BuildContext context, Puppenwelt w, Map<String, int> sterne, bool breit) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    final heute = Nachtkalender.heute, geloest = sterne[Nachtkalender.kennung(heute)], serie = Nachtkalender.serie(sterne);
    void oeffne() => setState(() => _nimmTag(heute));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.phaus_tag_titel, style: s.marke.copyWith(fontSize: breit ? 19 : 15.5)),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: MMass.s12,
          children: [
            Text(DateFormat.MMMMEEEEd(sprache.value).format(heute), style: s.ueberschrift.copyWith(fontSize: breit ? 38 : 27, height: 1.1)),
            if (geloest != null) Sterne(geloest, groesse: breit ? 32 : 25),
          ],
        ),
        const SizedBox(height: 3),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: Text(geloest == null ? l.phaus_tag_text : l.phaus_tag_fertig, style: s.text.copyWith(fontSize: breit ? 19 : 16, height: 1.3))),
        if (serie > 1) Padding(padding: const EdgeInsets.only(top: 3), child: Text(l.phaus_tag_serie(serie), style: s.text.copyWith(fontSize: breit ? 19 : 16, color: f.akzentHell))),
        const SizedBox(height: MMass.s12),
        if (geloest == null)
          MKnopf(key: const ValueKey('tag-los'), text: l.phaus_tag_los, icon: Icons.nightlight_round, onPressed: oeffne)
        else
          Builder(builder: (knopf) => MKnopf(key: const ValueKey('tag-teilen'), text: l.phaus_tag_teilen, art: MKnopfArt.zweit, icon: Icons.ios_share_rounded, onPressed: () => unawaited(verschickeTag(knopf, heute, geloest)))),
      ],
    );
  }
}

/// Unter der Auflösung, wenn es die Nacht eines Tages war.
class _Tagesfuss extends StatelessWidget {
  const _Tagesfuss({required this.tag, required this.onZu});
  final DateTime tag;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    final alle = context.watch<MetaStore>().naechte, sterne = alle[Nachtkalender.kennung(tag)] ?? 1, serie = Nachtkalender.serie(alle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (serie > 1) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: Text(l.phaus_tag_serie(serie), style: s.text.copyWith(fontSize: breit ? 20 : 17, color: MFarben.von(context).akzentHell))),
        Wrap(
          spacing: MMass.s8,
          runSpacing: MMass.s8,
          children: [
            Builder(builder: (knopf) => MKnopf(key: const ValueKey('tag-teilen'), text: l.phaus_tag_teilen, icon: Icons.ios_share_rounded, onPressed: () => unawaited(verschickeTag(knopf, tag, sterne)))),
            MKnopf(key: const ValueKey('tag-kalender'), text: l.phaus_tag_kalender, art: MKnopfArt.zweit, onPressed: onZu),
          ],
        ),
      ],
    );
  }
}

/// Läuft auf dem Handy und am PC neben der Oberfläche, damit nichts stockt.
Nacht _eineNacht(({int saat, int haus, int tueren, int dinge, int stufe}) v) => wuerfleNacht(v.saat, haus: v.haus, tueren: v.tueren, stufe: v.stufe, dinge: v.dinge, versuche: 2);

/// Ein Haus mit seinen Nächten als erleuchteten Fenstern.
class _Hauskarte extends StatelessWidget {
  const _Hauskarte({required this.haus, required this.sterne, required this.geloest, required this.fehlen, required this.davor, required this.breit, required this.onNacht});
  final Puppenhaus haus;
  final Map<String, int> sterne;
  final int geloest, fehlen;
  final String davor;
  final bool breit;
  final ValueChanged<int> onNacht;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    final zu = fehlen > 0;
    // Die nächste ungelöste Nacht leuchtet am hellsten.
    final naechste = [for (var i = 0; i < haus.naechte.length; i++) i].where((i) => !sterne.containsKey(haus.kennung(i))).firstOrNull;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: GestureDetector(
            // Ein zweiter Weg zur nächsten Nacht: Vorgelesen werden die Nächte daneben.
            excludeFromSemantics: true,
            onTap: zu || naechste == null ? null : () => onNacht(naechste),
            child: Opacity(
              opacity: zu ? 0.35 : 1,
              child: AspectRatio(aspectRatio: Hausmass.breite / Hausmass.hoehe, child: ExcludeSemantics(child: HausBild(id: haus.id, arten: haus.arten, tueren: haus.tueren))),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: Text(haus.name, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.1))),
              const SizedBox(height: 3),
              Text(zu ? l.phaus_offen_ab(fehlen, davor) : haus.text, style: s.leise.copyWith(fontSize: breit ? 16.5 : 14.5, height: 1.25)),
              const SizedBox(height: 9),
              if (!zu) ...[
                LayoutBuilder(
                  builder: (context, box) {
                    const luecke = 5.0;
                    final g = (box.maxWidth - 3 * luecke) / 4;
                    return Wrap(
                      spacing: luecke,
                      runSpacing: luecke,
                      children: [
                        for (var i = 0; i < haus.naechte.length; i++)
                          _Fenster(nr: i, breite: g, sterne: sterne[haus.kennung(i)], dran: i == naechste, onTap: () => onNacht(i)),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 6),
                Text(l.phaus_geloest(geloest, haus.naechte.length), style: s.marke.copyWith(fontSize: breit ? 15.5 : 13.5, color: f.papierLeise)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Fenster extends StatelessWidget {
  const _Fenster({required this.nr, required this.breite, required this.sterne, required this.dran, required this.onTap});
  final int nr;
  final double breite;
  final int? sterne;
  final bool dran;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), an = sterne != null;
    final schrift = an ? const Color(0xFF3A2417) : (dran ? f.akzentHell : f.papierLeise);
    return Semantics(
      button: true,
      label: [L.of(context).phaus_nacht(nr + 1), if (an) '$sterne/3'].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: MTipp(
        key: ValueKey('nacht-$nr'),
        onTap: onTap,
        child: Container(
          width: breite,
          height: math.max(44, breite * 0.92),
          decoration: BoxDecoration(
            color: an ? const Color(0xFFFFD98A) : const Color(0xFF1B2233),
            borderRadius: BorderRadius.vertical(top: Radius.circular(breite * 0.3), bottom: const Radius.circular(3)),
            border: Border.all(color: dran ? f.akzentHell : const Color(0xFF8A6A3A), width: dran ? 2.4 : 1.4),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(3, 5, 3, 1),
              child: Column(
                children: [
                  Text('${nr + 1}', textScaler: TextScaler.noScaling, style: MRohSchrift.knopf.copyWith(fontSize: 18, height: 1.1, color: schrift)),
                  Row(
                    children: [for (var i = 0; i < 3; i++) Icon(Icons.star_rounded, size: 11, color: an && i < sterne! ? const Color(0xFFA4521D) : schrift.withValues(alpha: 0.22))],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

