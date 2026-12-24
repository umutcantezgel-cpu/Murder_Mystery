import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'besuch.dart';
import 'leben.dart';
import 'moebel.dart';

/// Das Gästebuch: wer da war und was daraus wurde. Ganz hinten liegt, was sich die Leute wünschen.
/// Es liegt dort aufgeschlagen, auf breiten Schirmen mit zwei Seiten.
class Gaestebuch extends StatefulWidget {
  const Gaestebuch({super.key, required this.leben, required this.onZu});
  final Bueroleben leben;
  final VoidCallback onZu;

  /// Einträge je Seite.
  static const jeSeite = 3;

  @override
  State<Gaestebuch> createState() => _GaestebuchState();
}

class _GaestebuchState extends State<Gaestebuch> {
  /// Von hinten gezählt: Null ist aufgeschlagen, wo es zuletzt weiterging.
  int _zurueck = 0;
  bool _vor = true;

  late final _eintraege = <Besuch>[
    for (final id in widget.leben.buero.besucht.keys) ...widget.leben.buch.besuche.where((b) => b.id == id),
  ];
  late final _wuensche = widget.leben.wuensche;

  void _blaettere(int um) => setState(() {
    _zurueck += um;
    _vor = um < 0;
  });

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), platz = MediaQuery.sizeOf(context);
    final doppelt = platz.width >= 1100 && platz.height >= 600;
    final seiten = <Widget>[
      _Titelseite(leben: widget.leben, zahl: _eintraege.length),
      for (var i = 0; i < _eintraege.length; i += Gaestebuch.jeSeite)
        _Seite(kinder: [for (final (n, b) in _eintraege.skip(i).take(Gaestebuch.jeSeite).indexed) _besuch(b, i + n)]),
      if (_wuensche.isNotEmpty)
        _Seite(titel: l.buero_wuensche, kinder: [
          for (final (i, w) in _wuensche.indexed) _Eintrag(wer: widget.leben.buch.leute[w.wer]!, kopf: widget.leben.buch.leute[w.wer]!.name, text: w.bitte, schief: i.isEven ? 0.03 : -0.02),
        ]),
    ];
    // Das Letzte steht immer rechts, dort wo man weiterschreibt.
    if (doppelt && seiten.length.isOdd) seiten.insert(0, const SizedBox.expand());
    final je = doppelt ? 2 : 1, bogen = (seiten.length / je).ceil(), offen = bogen - 1 - _zurueck.clamp(0, bogen - 1);
    final auf = seiten.skip(offen * je).take(je).toList();
    return ColoredBox(
      color: const Color(0x8C000000),
      child: MFokusFang(
        onZurueck: widget.onZu,
        child: SafeArea(
          minimum: const EdgeInsets.all(MMass.s16),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: doppelt ? 1160 : 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: AnimatedSwitcher(
                      duration: MBewegung.schnell(context),
                      transitionBuilder: (kind, k) => FadeTransition(
                        opacity: k,
                        child: SlideTransition(position: Tween(begin: Offset(_vor ? 0.04 : -0.04, 0), end: Offset.zero).animate(k), child: kind),
                      ),
                      child: KeyedSubtree(
                        key: ValueKey(offen),
                        child: SizedBox(
                          height: math.min(platz.height * 0.8, 660),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final (i, s) in auf.indexed) Expanded(child: _Papier(links: doppelt && i == 0, rechts: doppelt && i == 1, samen: offen * je + i + 3, child: s)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: MMass.s16),
                  Row(
                    children: [
                      _Blaettern(key: const ValueKey('buch-zurueck'), icon: Icons.chevron_left_rounded, text: l.buero_blatt_zurueck, onPressed: offen > 0 ? () => _blaettere(1) : null),
                      const SizedBox(width: MMass.s12),
                      Expanded(child: MKnopf(text: l.common_close, breit: true, onPressed: widget.onZu)),
                      const SizedBox(width: MMass.s12),
                      _Blaettern(key: const ValueKey('buch-vor'), icon: Icons.chevron_right_rounded, text: l.buero_blatt_vor, onPressed: offen < bogen - 1 ? () => _blaettere(-1) : null),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _besuch(Besuch b, int nr) {
    final leute = widget.leben.buch.leute, antwort = widget.leben.buero.besucht[b.id]!;
    return _Eintrag(
      wer: leute[b.wer.first]!,
      kopf: b.titel,
      text: b.eintrag[antwort.clamp(0, b.eintrag.length - 1)],
      schief: const [-0.05, 0.04, -0.02, 0.055][nr % 4],
    );
  }
}

class _Blaettern extends StatelessWidget {
  const _Blaettern({super.key, required this.icon, required this.text, required this.onPressed});
  final IconData icon;
  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return IconButton.filled(
      onPressed: onPressed,
      tooltip: text,
      icon: Icon(icon, size: 34),
      style: IconButton.styleFrom(
        backgroundColor: f.flaeche,
        foregroundColor: f.papier,
        disabledBackgroundColor: f.flaeche.withValues(alpha: 0.4),
        disabledForegroundColor: f.papierLeise.withValues(alpha: 0.5),
        minimumSize: const Size(60, 60),
        side: BorderSide(color: f.linieStark),
      ),
    );
  }
}

/// Eine Buchseite aus richtigem Papier, zum Falz hin dunkler.
class _Papier extends StatelessWidget {
  const _Papier({required this.child, required this.samen, this.links = false, this.rechts = false});
  final Widget child;
  final int samen;
  final bool links, rechts;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      MBlatt(echt: true, linien: false, samen: samen, padding: EdgeInsets.zero, child: child),
      if (links || rechts)
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: links ? Alignment.centerRight : Alignment.centerLeft,
                end: links ? Alignment.centerLeft : Alignment.centerRight,
                stops: const [0, 0.05, 0.16],
                colors: const [Color(0x66402A14), Color(0x26402A14), Color(0x00402A14)],
              ),
            ),
          ),
        ),
    ],
  );
}

class _Titelseite extends StatelessWidget {
  const _Titelseite({required this.leben, required this.zahl});
  final Bueroleben leben;
  final int zahl;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), eigene = leben.buero.steht.where((s) => s.moebel.gruppe != Moebelgruppe.haus).length;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(MMass.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.buero_gaestebuch, textAlign: TextAlign.center, style: MDruckSchrift.titel.copyWith(fontSize: 52)),
            const SizedBox(height: MMass.s8),
            Text(l.buero_stand(zahl, eigene), textAlign: TextAlign.center, style: MDruckSchrift.maschine),
            const SizedBox(height: MMass.s24),
            Text(zahl == 0 ? l.buero_gaestebuch_leer : l.buero_gaestebuch_vorn, textAlign: TextAlign.center, style: MDruckSchrift.hand),
          ],
        ),
      ),
    );
  }
}

class _Seite extends StatelessWidget {
  const _Seite({this.titel, required this.kinder});
  final String? titel;
  final List<Widget> kinder;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(MMass.s24, MMass.s24, MMass.s24, MMass.s8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (titel case final s?) Padding(padding: const EdgeInsets.only(bottom: MMass.s16), child: Text(s, style: MDruckSchrift.ueberschrift)),
        ...kinder,
      ],
    ),
  );
}

/// Ein eingeklebtes Bild und daneben, was jemand dazugeschrieben hat.
class _Eintrag extends StatelessWidget {
  const _Eintrag({required this.wer, required this.kopf, required this.text, required this.schief});
  final Bekannter wer;
  final String kopf, text;
  final double schief;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: MMass.s24),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: wer.name,
          excludeSemantics: true,
          child: Transform.rotate(
            angle: schief,
            child: Container(
              padding: const EdgeInsets.fromLTRB(5, 5, 5, 14),
              decoration: const BoxDecoration(color: Color(0xFFFBF7EC), boxShadow: [BoxShadow(color: Color(0x55000000), blurRadius: 5, offset: Offset(1, 2))]),
              child: Portrait(look: wer.look, size: 84),
            ),
          ),
        ),
        const SizedBox(width: MMass.s16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(kopf, style: MDruckSchrift.maschine.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(text, style: MDruckSchrift.hand),
            ],
          ),
        ),
      ],
    ),
  );
}
