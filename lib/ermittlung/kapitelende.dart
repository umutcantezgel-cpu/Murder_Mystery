import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../geschichte/abzeichen.dart';
import '../geschichte/kapitelwand.dart' show Fotoabzug;
import '../geschichte/postkarte.dart';
import '../klang/geschichte.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../party/gespraechsbuehne.dart' show Personenreihe;
import '../stil/stil.dart';
import 'bausteine.dart';
import 'siegel.dart';
import 'stand.dart';

/// Das Kapitel ist geschafft: ein Filmplakat mit den Leuten, um die es ging. Erst gehen sie im
/// Licht an, dann schlagen die Sterne auf, unten stehen Spielzeit und Entscheidungen im Abspann.
class EndeFenster extends StatefulWidget {
  const EndeFenster({super.key, required this.stand, required this.onWeiter, required this.onZurueck, this.folgt, this.abzeichen = const [], this.onRadio, this.hinweis, this.leute = const [], this.kulisse, this.bild = 1});
  final ErmittlungsStand stand;

  /// Wer auf dem Plakat steht.
  final List<Sprecher> leute;

  /// Bild der Akte hinter den Leuten; ohne Angabe bleibt die Karte im Dunkeln stehen.
  final String? kulisse;
  final int bild;

  /// Nächstes Kapitel; `null`, wenn es keines gibt.
  final VoidCallback? onWeiter;

  /// Kennung und Titel des nächsten Kapitels: Sein Foto entwickelt sich, während der Abspann läuft.
  final ({String id, String titel})? folgt;

  /// Was dieses Kapitel an Abzeichen gebracht hat.
  final List<Abzeichen> abzeichen;

  /// Nach einer Akte läuft erst das Nachtradio, dann geht es weiter.
  final VoidCallback? onRadio;
  final VoidCallback onZurueck;

  /// Was die Runde gerade abwartet.
  final String? hinweis;

  @override
  State<EndeFenster> createState() => _EndeFensterState();
}

class _EndeFensterState extends State<EndeFenster> with SingleTickerProviderStateMixin {
  /// Ein Ablauf für alles: erst die Leute, dann der Titel, die Sterne auf ihre Töne, zuletzt der Abspann.
  static const _dauer = 2900;
  late final _lauf = AnimationController(vsync: this, duration: const Duration(milliseconds: _dauer));

  /// Der Einsatz der Musik und wann darin die drei Sterne klingen (Partitur `stichSterne`).
  static const _einsatz = 1300;
  static const _toene = [300, 625, 950];

  /// Danach kommt das Siegel, wenn es gehalten hat.
  static const _siegel = 1420;
  bool _klingt = false, _gesiegelt = false;
  var _hell = 0;

  /// Höhe des Textes unten, sobald sie feststeht.
  final _unten = GlobalKey();
  double _text = 0;
  void _miss(_) {
    final h = _unten.currentContext?.size?.height ?? 0;
    if (mounted && (h - _text).abs() > 1) setState(() => _text = h);
  }

  late final _reihe = widget.leute.take(7).toList();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lauf.isAnimating || _lauf.isCompleted) return;
    if (MBewegung.ruhig(context)) {
      _hell = _reihe.length;
      _lauf.value = 1;
      Kapitelton.sterne(widget.stand.sterne);
      return;
    }
    _lauf
      ..addListener(_takt)
      ..forward();
  }

  void _takt() {
    final n = (_lauf.value / 0.42 * _reihe.length).ceil().clamp(0, _reihe.length);
    if (n != _hell) setState(() => _hell = n);
    if (!_gesiegelt && widget.stand.siegelHeil && _lauf.value * _dauer >= _einsatz + _siegel - 60) {
      _gesiegelt = true;
      Klang.instanz.spiele('siegel', laut: 0.8);
    }
    if (!_klingt && _lauf.value * _dauer >= _einsatz) {
      _klingt = true;
      Kapitelton.sterne(widget.stand.sterne);
    }
  }

  @override
  void dispose() {
    _lauf.dispose();
    super.dispose();
  }

  Widget _spaeter(double ab, Widget kind, {double weg = 26}) => AnimatedBuilder(
        animation: _lauf,
        child: kind,
        builder: (context, k) {
          final t = Curves.easeOutCubic.transform(((_lauf.value - ab) / 0.2).clamp(0.0, 1.0));
          return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, weg * (1 - t)), child: k));
        },
      );

  Widget _stern(int i, double groesse, MFarben f) {
    final da = i < widget.stand.sterne;
    return _stempel(
      _einsatz + _toene[i],
      Icon(da ? Icons.star_rounded : Icons.star_outline_rounded, size: groesse, color: da ? f.akzent : f.papierLeise.withValues(alpha: 0.55), shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 18)]),
    );
  }

  /// Schlägt auf wie ein Stempel: groß von oben, nach [ms] sitzt es.
  Widget _stempel(num ms, Widget kind) => AnimatedBuilder(
        animation: _lauf,
        child: kind,
        builder: (context, kind) {
          final t = 1 + ((_lauf.value * _dauer - ms) / 180).clamp(-1.0, 0.0);
          return Opacity(opacity: t, child: Transform.rotate(angle: (1 - t) * 0.5, child: Transform.scale(scale: 1 + 1.6 * (1 - Curves.easeInQuad.transform(t)), child: kind)));
        },
      );

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(_miss);
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final k = widget.stand.kapitel;
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final (da, alle) = widget.stand.amRand;
    const schatten = [Shadow(color: Color(0xCC000000), blurRadius: 18)];
    final leise = s.text.copyWith(fontSize: breit ? 18 : 16, color: f.papierLeise, height: 1.35);
    final wahlen = [
      for (final e in k.ereignisse)
        for (final o in e.wahl?.optionen ?? const [])
          if (widget.stand.weiss('wahl:${e.id}=${o.id}')) o.text as String,
    ];
    // Viel zu erzählen: Dann treten Titel und Marken zurück, damit die Leute zu sehen bleiben.
    final eng = breit && widget.abzeichen.length + wahlen.length > 2 && MediaQuery.sizeOf(context).height < 900;
    final dicht = !breit && widget.abzeichen.take(2).length + wahlen.length > 1;
    final titelgroesse = breit ? (k.titel.length > 22 ? 84.0 : 112.0) * (eng ? 0.7 : 1) : (k.titel.length > 22 ? 46.0 : 58.0) * (dicht ? 0.78 : 1);
    final ausrichtung = breit ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final textlage = breit ? TextAlign.left : TextAlign.center;

    final titel = _spaeter(
      0.3,
      Column(
        crossAxisAlignment: ausrichtung,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.geschichte_kapitel_zu(k.nr), style: s.marke.copyWith(fontSize: breit ? 22 : 18, shadows: schatten)),
          const SizedBox(height: MMass.s4),
          Semantics(
            header: true,
            label: l.ermittlung_geschafft(k.titel),
            excludeSemantics: true,
            child: MGanzeWorte(k.titel, textAlign: textlage, minimum: 30, stil: s.titel.copyWith(fontSize: titelgroesse, height: 0.96, shadows: schatten)),
          ),
        ],
      ),
    );
    final sterne = Semantics(label: l.ermittlung_sterne(widget.stand.sterne), child: Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < 3; i++) _stern(i, breit ? 74 : (dicht ? 46 : 58), f),
      if (widget.stand.siegelHeil) Padding(padding: const EdgeInsets.only(left: MMass.s16), child: _stempel(_einsatz + _siegel, Goldsiegel(groesse: breit ? 92 : (dicht ? 56 : 70)))),
    ]));
    final abspann = _spaeter(
      0.78,
      Column(
        crossAxisAlignment: ausrichtung,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.stand.siegelHeil) Text(l.siegel_geschafft, textAlign: textlage, style: s.marke.copyWith(color: const Color(0xFFFFE3A0))),
          Text([l.ermittlung_dauer((widget.stand.sekunden / 60).round()), if (alle > 0) l.ermittlung_am_rand(da, alle)].join('  ·  '), textAlign: textlage, style: leise),
          if (wahlen.isNotEmpty) ...[
            const SizedBox(height: MMass.s12),
            Text(l.ermittlung_so_entschieden, style: s.marke),
            for (final w in wahlen) Text(w, textAlign: textlage, style: s.erzaehler.copyWith(fontSize: eng ? 18 : breit ? 21 : 17.5, height: 1.3)),
          ],
          if (widget.abzeichen.isNotEmpty) ...[
            const SizedBox(height: MMass.s16),
            Wrap(
              spacing: MMass.s20,
              runSpacing: MMass.s8,
              alignment: breit ? WrapAlignment.start : WrapAlignment.center,
              children: [
                for (final (i, a) in widget.abzeichen.take(breit ? 4 : 2).indexed)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _stempel(math.min(_dauer, _einsatz + _toene.last + 450 + i * 260), Dienstmarke(a, da: true, groesse: eng || dicht ? 48 : breit ? 76 : 58)),
                      const SizedBox(width: MMass.s12),
                      Flexible(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                          Text(l.abzeichen_neu, style: s.marke.copyWith(fontSize: eng ? 14 : breit ? 17 : 14)),
                          Text(a.titel(l), style: s.ueberschrift.copyWith(fontSize: eng ? 20 : breit ? 24 : 20, height: 1.1)),
                        ]),
                      ),
                    ],
                  ),
              ],
            ),
          ],
          if (widget.hinweis case final h?) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Text(h, textAlign: textlage, style: s.erzaehler)),
        ],
      ),
    );
    final knoepfe = _spaeter(
      0.8,
      Wrap(
        spacing: MMass.s16,
        runSpacing: MMass.s12,
        alignment: breit ? WrapAlignment.end : WrapAlignment.center,
        children: [
          MKnopf(text: l.ermittlung_zur_uebersicht, art: widget.onWeiter == null && widget.onRadio == null ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: widget.onZurueck),
          if (widget.onRadio != null)
            MKnopf(text: l.geschichte_einschalten, icon: Icons.radio_rounded, onPressed: widget.onRadio)
          else if (widget.onWeiter != null)
            MKnopf(text: l.ermittlung_naechstes, taste: 'E', icon: Icons.chevron_right_rounded, onPressed: widget.onWeiter),
        ],
      ),
    );

    /// Das Foto des nächsten Kapitels; in die Hand genommen wird gleich weitergespielt.
    Widget? foto(double groesse) => switch (widget.folgt) {
          final k? when widget.onRadio == null && MediaQuery.textScalerOf(context).scale(10) <= 15 => _spaeter(
              0.74,
              GestureDetector(
                // Vorgelesen wird nur der Knopf daneben.
                excludeFromSemantics: true,
                onTap: widget.onWeiter,
                child: ExcludeSemantics(
                  child: AnimatedBuilder(
                    animation: _lauf,
                    // Erst wenn es zu sehen ist, fängt es an, sich zu entwickeln.
                    builder: (context, _) => _lauf.value < 0.74 ? SizedBox(width: groesse) : Fotoabzug(k.id, titel: k.titel, breite: groesse, frisch: true, winkel: breit ? 0.026 : -0.03),
                  ),
                ),
              ),
            ),
          _ => null,
        };

    return MFokusFang(
      child: LayoutBuilder(
        builder: (context, box) {
          final h = box.maxHeight, w = box.maxWidth;
          final mitLeuten = _reihe.isNotEmpty && h >= 520 && MediaQuery.textScalerOf(context).scale(10) <= 15;
          // Am Handy stehen die Leute über dem Text, so hoch er auch wird. Am PC reichen Titel und
          // Foto ihnen nur bis an die Brust.
          // Dort zählt der Platz bis zur Kapitelzeile: Wird er knapp, fallen zuerst die Namen weg.
          final platz = _text == 0 ? h * 0.6 : h - _text - rand.top - rand.bottom - MMass.s20;
          final namen = breit || platz >= 230;
          final oben = breit ? h * 0.05 : rand.top + (namen ? 30 : 4);
          final buehne = breit ? (_text == 0 ? h * 0.68 : (h * 1.06 - _text - 48).clamp(h * 0.4, h * 0.68)) : (platz + rand.top + 14 - oben).clamp(h * 0.18, h * 0.56);
          // Neben dem Foto des nächsten Kapitels rücken sie zusammen, sonst steht jemand dahinter.
          final fotobreite = w < 1440 ? 230.0 : 300.0;
          final daneben = breit && h >= 700 ? foto(fotobreite) : null;
          return Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(child: ColoredBox(color: f.grund.withValues(alpha: 0.72))),
              if (widget.kulisse case final akte?)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: h * (breit ? 0.86 : 0.64),
                  child: AnimatedBuilder(
                    animation: _lauf,
                    child: Kulissenbild(akte: akte, bild: widget.bild),
                    builder: (context, kind) => ClipRect(child: Transform.scale(scale: 1.12 - 0.12 * Curves.easeOutCubic.transform(_lauf.value), child: kind)),
                  ),
                ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [f.grund.withValues(alpha: 0.5), f.grund.withValues(alpha: 0.34), f.grund.withValues(alpha: 0.5), f.grund],
                        stops: [0, 0.2, breit ? 0.5 : 0.4, breit ? 0.84 : 0.63],
                      ),
                    ),
                  ),
                ),
              ),
              if (mitLeuten)
                Positioned(
                  left: breit ? w * 0.08 : 0,
                  right: daneben != null ? 52 + fotobreite : (breit ? w * 0.08 : 0),
                  top: oben,
                  height: buehne,
                  child: Personenreihe(leute: [for (final (i, p) in _reihe.indexed) (look: p.look, farbe: sprecherFarbe(p.look), hell: i < _hell)]),
                ),
              if (mitLeuten && namen)
                Positioned(
                  left: MMass.s24,
                  right: MMass.s24,
                  top: rand.top + (breit ? MMass.s32 : MMass.s20),
                  child: _spaeter(0.1, Text([for (final p in _reihe) p.name.replaceAll(' ', '\u00A0')].join('   '), textAlign: TextAlign.center, style: s.marke.copyWith(fontSize: breit ? 21 : 15, letterSpacing: breit ? 3 : 1.6, height: 1.5, color: f.papier, shadows: schatten)), weg: -14),
                ),
              // Unter den Köpfen geht das Bild in den Titel über.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: h * (breit ? 0.62 : 0.68),
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment(0, breit ? 0.2 : -0.1), colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.96)])),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: h),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(breit ? 72 : MMass.s20, rand.top + MMass.s24, breit ? 72 : MMass.s20, rand.bottom + (breit ? 48 : MMass.s20)),
                    child: breit
                        ? Row(
                            key: _unten,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [titel, const SizedBox(height: MMass.s16), abspann])),
                              const SizedBox(width: MMass.s32),
                              Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [if (daneben case final b?) ...[b, const SizedBox(height: MMass.s32)], sterne, const SizedBox(height: MMass.s20), ConstrainedBox(constraints: BoxConstraints(maxWidth: math.min(w * 0.36, 520)), child: knoepfe)]),
                            ],
                          )
                        : Column(key: _unten, mainAxisSize: MainAxisSize.min, children: [titel, const SizedBox(height: MMass.s8), sterne, const SizedBox(height: MMass.s8), abspann, const SizedBox(height: MMass.s20),
                            if (h >= 700 && widget.folgt != null && widget.onRadio == null) Row(children: [foto(w * 0.4) ?? const SizedBox.shrink(), const SizedBox(width: MMass.s16), Expanded(child: knoepfe)]) else knoepfe]),
                  ),
                ),
              ),
              Positioned(
                right: rand.right + (breit ? MMass.s20 : MMass.s8),
                top: rand.top + (breit ? MMass.s20 : 62),
                child: _spaeter(
                  0.8,
                  IconButton(
                    key: const ValueKey('ende-teilen'),
                    tooltip: l.postkarte_teilen,
                    icon: Icon(Icons.ios_share_rounded, color: f.papier, shadows: schatten),
                    onPressed: () => zeigePostkarte(context, id: k.id, nr: k.nr, titel: k.titel, sterne: widget.stand.sterne, siegel: widget.stand.siegelHeil),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
