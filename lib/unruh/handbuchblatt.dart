import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../l10n/lookup.dart';
import '../stil/mappe/material.dart' show PapierMaler;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'am_schrank/krone.dart' show Uhrziffern;
import 'am_schrank/teile.dart' show Tat;
import 'am_schrank/werkbild.dart' show werkzeichen;
import 'handbuch.dart';
import 'im_buch/buchbild.dart';
import 'vorrat.dart';
import 'werk.dart';

/// Wilhelmines Handbuch: ein Register mit allen Seiten und die aufgeschlagene. Was jemand anderes in der Hand hat, steht
/// mit Namen im Register und lässt sich nicht lesen.
class Handbuchblatt extends StatefulWidget {
  const Handbuchblatt({
    super.key,
    required this.buch,
    required this.vorrat,
    required this.papagei,
    required this.seiten,
    this.fremde = const {},
    required this.seite,
    required this.onSeite,
    this.fach,
    this.letzte,
    this.onTu,
    this.offen = const {},
    this.uhr,
    this.kopf,
    this.rand = 0,
    this.fuss,
    required this.onZu,
  });
  final Handbuch buch;
  final Unruhvorrat vorrat;
  final List<String> papagei;
  final List<Werk> seiten;

  /// Seiten der anderen, und wer sie hat.
  final Map<Werk, String> fremde;
  final Werk seite;
  final ValueChanged<Werk> onSeite;
  final Fach? fach;
  final Tat? letzte;
  final void Function(List<int> was)? onTu;

  /// Was am Schrank schon offen ist.
  final Set<Werk> offen;
  final ValueNotifier<int>? uhr;

  /// Nur auf breiten Schirmen.
  final Widget? kopf;
  final Widget? fuss;

  /// So viel Platz bleibt am Handy oben neben dem Schließen frei.
  final double rand;
  final VoidCallback onZu;

  @override
  State<Handbuchblatt> createState() => _HandbuchblattState();
}

class _HandbuchblattState extends State<Handbuchblatt> {
  /// Wo man auf jeder Seite war, und was darauf angetippt ist, bleibt beim Blättern erhalten.
  late final Set<Werk> _gelesen = {widget.seite};
  static const _tinte = Color(0xFFF1E6D0);

  @override
  Widget build(BuildContext context) {
    _gelesen.add(widget.seite);
    final breit = MRahmen.doppelseite(context), alle = [for (final w in Werk.values) if (widget.seiten.contains(w) || widget.fremde.containsKey(w)) w];
    final blatt = Stack(
      children: [
        for (final w in Werk.values)
          if (_gelesen.contains(w) && alle.contains(w)) Positioned.fill(child: Offstage(key: ValueKey('blatt-${w.name}'), offstage: w != widget.seite, child: TickerMode(enabled: w == widget.seite, child: ExcludeFocus(excluding: w != widget.seite, child: _blatt(context, w, breit))))),
      ],
    );
    return ColoredBox(
      color: const Color(0xFF241A2C),
      child: Stack(
        children: [
          SafeArea(
            child: breit
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(28, 18, 28, 22),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 340,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  // Neben der Uhr steht der Titel in zwei Zeilen und wird kleiner, statt mitten im Wort umzubrechen.
                                  Expanded(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(widget.uhr == null ? L.of(context).unruh_handbuch : L.of(context).unruh_handbuch.replaceFirst(' ', '\n'), style: MRohSchrift.titel.copyWith(fontSize: 36, height: 1.05, color: _tinte)),
                                    ),
                                  ),
                                  if (widget.uhr case final u?) ...[const SizedBox(width: 12), _uhr(u, 58)],
                                ],
                              ),
                              const SizedBox(height: 12),
                              Expanded(child: _register(context, alle)),
                              if (widget.fuss case final f?) ...[const SizedBox(height: 10), f],
                              if (widget.kopf case final k?) ...[const SizedBox(height: 12), k],
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 860), child: Padding(padding: const EdgeInsets.only(right: 46), child: blatt)))),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(10, 6, 62 + widget.rand, 6),
                        child: SizedBox(
                          height: 46,
                          child: Row(
                            children: [
                              if (widget.uhr case final u?) ...[_uhr(u, 42), const SizedBox(width: 12)],
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(L.of(context).unruh_handbuch, maxLines: 1, style: MRohSchrift.titel.copyWith(fontSize: 24, height: 1.1, color: _tinte)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: _reiter(context, alle)),
                      Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(8, 0, 8, 8), child: blatt)),
                      if (widget.fuss case final f?) Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 10), child: f),
                    ],
                  ),
          ),
          Positioned(top: MediaQuery.paddingOf(context).top + 6, right: 8, child: ZuKnopf(onZu: widget.onZu)),
        ],
      ),
    );
  }

  Widget _uhr(ValueNotifier<int> u, double h) => SizedBox(height: h, child: ValueListenableBuilder(valueListenable: u, builder: (context, s, _) => AlsBild(child: Uhrziffern(s))));

  void _auf(Werk w) => widget.onSeite(w);

  String _name(L l, Werk w) => widget.fremde[w] == null ? widget.vorrat.buchtitel(w) : l.unruh_seite_bei(widget.vorrat.buchtitel(w), widget.fremde[w]!);

  /// Am Handy: ein Bildchen je Seite, alle auf einen Blick, bei mehr als sieben in zwei Reihen.
  Widget _reiter(BuildContext context, List<Werk> alle) {
    final je = alle.length > 7 ? (alle.length / 2).ceil() : math.max(alle.length, 5);
    return Column(
      children: [
        for (var r = 0; r * je < alle.length; r++)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              children: [
                for (var i = r * je; i < (r + 1) * je; i++) ...[
                  if (i > r * je) const SizedBox(width: 5),
                  Expanded(child: i < alle.length ? _knopf(context, alle[i]) : const SizedBox()),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _knopf(BuildContext context, Werk w) {
    final an = w == widget.seite, meine = widget.seiten.contains(w);
    return Semantics(
      button: true,
      selected: an,
      label: _name(L.of(context), w),
      excludeSemantics: true,
      onTap: () => _auf(w),
      child: MTipp(
        key: ValueKey('reiter-${w.name}'),
        onTap: () => _auf(w),
        child: Container(
          height: 44,
          decoration: BoxDecoration(color: an ? MDruck.blatt : (meine ? const Color(0xFF4B3A58) : const Color(0xFF2E2238)), borderRadius: BorderRadius.circular(8)),
          child: Stack(
            children: [
              Center(child: Icon(werkzeichen(w), size: 25, color: an ? MDruck.tinte : (meine ? _tinte : const Color(0xFF85738F)))),
              if (widget.offen.contains(w)) Positioned(right: 3, top: 3, child: Icon(Icons.check_circle_rounded, size: 15, color: an ? const Color(0xFF3F7A2E) : const Color(0xFF9BE07A))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _register(BuildContext context, List<Werk> alle) => LayoutBuilder(
    builder: (context, box) {
      final h = ((box.maxHeight - (alle.length - 1) * 5) / alle.length).clamp(34.0, 56.0);
      return ListView.separated(
        itemCount: alle.length,
        separatorBuilder: (_, _) => const SizedBox(height: 5),
        itemBuilder: (context, i) {
          final w = alle[i], an = w == widget.seite, meine = widget.seiten.contains(w), farbe = an ? MDruck.tinte : (meine ? _tinte : const Color(0xFFA997B4));
          return Semantics(
            button: true,
            selected: an,
            label: _name(L.of(context), w),
            excludeSemantics: true,
            onTap: () => _auf(w),
            child: MTipp(
              key: ValueKey('reiter-${w.name}'),
              onTap: () => _auf(w),
              child: Container(
                height: h,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: an ? MDruck.blatt : const Color(0xFF3A2B45), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    Icon(werkzeichen(w), size: 24, color: farbe),
                    const SizedBox(width: 12),
                    Expanded(child: Text(widget.vorrat.buchtitel(w), maxLines: 1, overflow: TextOverflow.ellipsis, style: MSchrift.von(context).text.copyWith(fontSize: 19, height: 1.1, fontWeight: FontWeight.w700, color: farbe))),
                    if (widget.fremde[w] case final n?) Text(n, maxLines: 1, style: MSchrift.von(context).text.copyWith(fontSize: 16, height: 1.1, color: farbe)),
                    if (widget.offen.contains(w)) ...[const SizedBox(width: 8), Icon(Icons.check_circle_rounded, size: 20, color: an ? const Color(0xFF3F7A2E) : const Color(0xFF9BE07A))],
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );

  Widget _blatt(BuildContext context, Werk w, bool breit) {
    final v = widget.vorrat, l = L.of(context), wer = widget.fremde[w];
    return Stack(
      children: [
        const Positioned.fill(child: AlsBild(child: CustomPaint(painter: PapierMaler(samen: 23), child: SizedBox.expand()))),
        Positioned.fill(
          child: SingleChildScrollView(
            key: PageStorageKey('seite-${w.name}'),
            padding: EdgeInsets.fromLTRB(breit ? 44 : 18, breit ? 30 : 16, breit ? 44 : 18, 90),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(v.buchtitel(w), style: MDruckSchrift.titel.copyWith(fontSize: breit ? 46 : 32, height: 1.05)),
                const SizedBox(height: 8),
                if (wer != null)
                  Text(l.unruh_seite_weg(wer), style: MDruckSchrift.hand.copyWith(fontSize: breit ? 27 : 23))
                else ...[
                  Text(v.buchtext(w), style: MDruckSchrift.hand.copyWith(fontSize: breit ? 25 : 21.5, height: 1.15)),
                  const SizedBox(height: 16),
                  buchbild(w, buch: widget.buch, vorrat: v, papagei: widget.papagei, fach: w == widget.seite ? widget.fach : null, letzte: widget.letzte, onTu: w == widget.seite ? widget.onTu : null),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
