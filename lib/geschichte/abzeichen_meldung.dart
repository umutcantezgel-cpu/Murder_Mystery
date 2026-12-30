import 'dart:async';

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'abzeichen.dart';

/// Meldet ein neues Abzeichen mit einem kleinen Schild am oberen Rand, egal auf welcher Seite man gerade ist.
///
/// Sie schaut kurz nach jeder Änderung im Spielstand nach, was dazugekommen ist. Seiten, die ihre Abzeichen selbst
/// zeigen (`AbzeichenZeilen`), tragen sie vorher mit [MetaStore.merkeGemeldet] ein. Das Schild nimmt keine Klicks an und
/// hält nichts auf.
class AbzeichenMeldung extends StatefulWidget {
  const AbzeichenMeldung({super.key, required this.meta, required this.child});

  final MetaStore meta;
  final Widget child;

  static const zumStart = Duration(seconds: 4), danach = Duration(milliseconds: 1500), dauer = Duration(milliseconds: 4600);

  /// So viele zeigt sie höchstens hintereinander. Alle stehen ohnehin auf ihrer Seite.
  static const hoechstens = 3;

  /// So viele Folgen hat das Nachtradio (`content/geschichte/nachtradio.json`).
  static const radiofolgen = 8;

  /// Diese hängen am Verzeichnis der Kapitel und werden am Ende eines Kapitels verliehen und gezeigt.
  static const _amKapitel = {Abzeichen.schrank, Abzeichen.akte, Abzeichen.haelfte, Abzeichen.ganz, Abzeichen.sterne, Abzeichen.himmel, Abzeichen.siegel, Abzeichen.siegelkranz};

  /// Alles, was schon verliehen ist, ohne die Abzeichen am Ende der Kapitel.
  static Set<Abzeichen> verliehen(MetaStore m) => {
        for (final MapEntry(:key, :value) in abzeichenStand(
          m,
          kapitel: const [],
          folgen: [for (var i = 1; i <= radiofolgen; i++) 'folge_$i'],
          post: [for (final w in m.geschichte) if (w.startsWith('post_')) w],
        ).entries)
          if (value.da >= value.von && !_amKapitel.contains(key)) key,
      };

  @override
  State<AbzeichenMeldung> createState() => _AbzeichenMeldungState();
}

class _AbzeichenMeldungState extends State<AbzeichenMeldung> {
  Timer? _nachsehen, _wechsel;
  final _reihe = <Abzeichen>[];
  Abzeichen? _jetzt;

  @override
  void initState() {
    super.initState();
    widget.meta.addListener(_geaendert);
    _nachsehen = Timer(AbzeichenMeldung.zumStart, _sieh);
  }

  @override
  void didUpdateWidget(AbzeichenMeldung alt) {
    super.didUpdateWidget(alt);
    if (alt.meta == widget.meta) return;
    alt.meta.removeListener(_geaendert);
    widget.meta.addListener(_geaendert);
  }

  @override
  void dispose() {
    widget.meta.removeListener(_geaendert);
    _nachsehen?.cancel();
    _wechsel?.cancel();
    super.dispose();
  }

  void _geaendert() {
    if (_nachsehen?.isActive ?? false) return;
    _nachsehen = Timer(AbzeichenMeldung.danach, _sieh);
  }

  void _sieh() {
    final meta = widget.meta, da = AbzeichenMeldung.verliehen(meta), bekannt = meta.gemeldet;
    if (bekannt == null) return meta.merkeAlleGemeldet(da.map((a) => a.name));
    final neu = [for (final a in da) if (!bekannt.contains(a.name)) a];
    if (neu.isEmpty) return;
    meta.merkeGemeldet(neu.map((a) => a.name));
    _reihe.addAll(neu.take(AbzeichenMeldung.hoechstens));
    if (_jetzt == null) _zeig();
  }

  void _zeig() {
    setState(() => _jetzt = _reihe.isEmpty ? null : _reihe.removeAt(0));
    if (_jetzt == null) return;
    Klang.instanz.spiele('stempel', laut: 0.7);
    _wechsel = Timer(AbzeichenMeldung.dauer, _zeig);
  }

  @override
  Widget build(BuildContext context) {
    final jetzt = _jetzt, ruhig = MBewegung.ruhig(context), breit = MRahmen.doppelseite(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Positioned(
          top: MediaQuery.paddingOf(context).top + (breit ? MMass.s24 : MMass.s8),
          left: MMass.s16,
          right: breit ? MMass.s24 : MMass.s16,
          child: IgnorePointer(
            child: AnimatedSwitcher(
              duration: ruhig ? Duration.zero : const Duration(milliseconds: 420),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeInCubic,
              layoutBuilder: (vorn, hinten) => Stack(alignment: breit ? Alignment.topRight : Alignment.topCenter, children: [...hinten, ?vorn]),
              transitionBuilder: (kind, a) => SlideTransition(position: Tween(begin: const Offset(0, -1.4), end: Offset.zero).animate(a), child: kind),
              child: jetzt == null ? const SizedBox.shrink() : AbzeichenSchild(jetzt, key: ValueKey(jetzt), breit: breit),
            ),
          ),
        ),
      ],
    );
  }
}

/// Das Schild selbst: die Marke, der Name und wofür es sie gab.
class AbzeichenSchild extends StatelessWidget {
  const AbzeichenSchild(this.abzeichen, {super.key, this.breit = false});

  final Abzeichen abzeichen;
  final bool breit;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context);
    return Semantics(
      container: true,
      liveRegion: true,
      label: '${l.abzeichen_neu}: ${abzeichen.titel(l)}. ${abzeichen.text(l)}',
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          constraints: BoxConstraints(maxWidth: breit ? 430 : 360),
          padding: const EdgeInsets.fromLTRB(12, 10, 18, 10),
          decoration: BoxDecoration(
            color: f.grund,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: f.akzentHell.withValues(alpha: 0.7), width: 1.4),
            boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 18, offset: Offset(0, 6))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Dienstmarke(abzeichen, da: true, groesse: breit ? 78 : 62),
              const SizedBox(width: MMass.s12),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.abzeichen_neu, style: s.marke.copyWith(fontSize: breit ? 15 : 13)),
                    Text(abzeichen.titel(l), style: s.ueberschrift.copyWith(fontSize: breit ? 25 : 20, height: 1.1, color: f.papier)),
                    const SizedBox(height: 2),
                    Text(abzeichen.text(l), style: s.leise.copyWith(fontSize: breit ? 15.5 : 14, height: 1.25)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
