import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../meta/meta_store.dart';
import '../../stil/stil.dart';

/// Zeigt beim allerersten Mal, wie man läuft und wie man etwas tut. Jeder Hinweis geht von selbst,
/// sobald es einmal geklappt hat, und kommt nie wieder ([MetaStore.hinweisGelesen]). Er fängt
/// keine Klicks ab und hält nichts auf.
class ErsteSchritte extends StatefulWidget {
  const ErsteSchritte({super.key, required this.bereit, required this.gelaufen, required this.gehandelt, required this.gefolgt, required this.ziel, this.wem});

  /// Der Ort steht; vorher gibt es nichts, worauf man klicken könnte.
  final ValueListenable<bool> bereit;

  /// Die Figur ist ein Stück selbst gelaufen, und sie hat zum ersten Mal etwas getan.
  final ValueListenable<bool> gelaufen, gehandelt;

  /// Wem man hier hinterhergeht, und ob es schon einmal von selbst ging. Dann gibt es
  /// sonst wenig zu tun: Der Hinweis dazu wartet, bis ein Ziel ([ziel]) in Reichweite ist.
  final String? wem;
  final ValueListenable<bool> gefolgt;
  final ValueListenable<Object?> ziel;

  static const laufen = 'welt_laufen', tun = 'welt_tun', folgen = 'welt_folgen';

  @override
  State<ErsteSchritte> createState() => _ErsteSchritteState();
}

class _ErsteSchritteState extends State<ErsteSchritte> {
  /// Fehlt ohne Spielstand (Entwicklerwege, Vorschauen): dann bleibt alles leer.
  late final MetaStore? _stand = _suche();

  MetaStore? _suche() {
    try {
      return context.read<MetaStore>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _hoere(widget);
  }

  void _hoere(ErsteSchritte w) {
    for (final x in [w.gelaufen, w.gehandelt, w.gefolgt]) {
      x.addListener(_gelernt);
    }
  }

  void _hoereWeg(ErsteSchritte w) {
    for (final x in [w.gelaufen, w.gehandelt, w.gefolgt]) {
      x.removeListener(_gelernt);
    }
  }

  @override
  void didUpdateWidget(ErsteSchritte alt) {
    super.didUpdateWidget(alt);
    if (alt.gelaufen == widget.gelaufen) return;
    _hoereWeg(alt);
    _hoere(widget);
  }

  @override
  void dispose() {
    _hoereWeg(widget);
    super.dispose();
  }

  void _gelernt() {
    if (widget.gelaufen.value) _stand?.hinweisGelesen(ErsteSchritte.laufen);
    // Wer etwas getan hat, ist auch hingekommen.
    if (widget.gehandelt.value) {
      _stand
        ?..hinweisGelesen(ErsteSchritte.laufen)
        ..hinweisGelesen(ErsteSchritte.tun);
    }
    if (widget.gefolgt.value) _stand?.hinweisGelesen(ErsteSchritte.folgen);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final stand = _stand;
    if (stand == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: Listenable.merge([widget.bereit, Eingabe.pad, widget.ziel]),
      builder: (context, _) {
        final l = L.of(context), tasten = Eingabe.tastatur, pad = Eingabe.pad.value;
        final (text, zeichen) = !widget.bereit.value
            ? (null, const <Widget>[])
            : widget.wem != null && !pad && stand.hinweisOffen(ErsteSchritte.folgen)
            ? (tasten ? l.welt_hilfe_folgen_pc(widget.wem!) : l.welt_hilfe_folgen_handy(widget.wem!), const <Widget>[])
            : stand.hinweisOffen(ErsteSchritte.laufen)
            ? pad
                  ? (Eingabe.fernbedienung.value ? l.welt_hilfe_laufen_fern : l.welt_hilfe_laufen_pad, const <Widget>[])
                  : tasten
                  ? (l.welt_hilfe_laufen_pc, const [MTaste('W', hell: true), MTaste('A', hell: true), MTaste('S', hell: true), MTaste('D', hell: true)])
                  : (l.welt_hilfe_laufen_handy, const <Widget>[])
            : stand.hinweisOffen(ErsteSchritte.tun) && (widget.wem == null || widget.ziel.value != null)
            ? (tasten || pad ? l.welt_hilfe_tun_pc : l.welt_hilfe_tun_handy, tasten || pad ? const [MTaste('E', pad: 'A', hell: true)] : const <Widget>[])
            : (null, const <Widget>[]);
        return IgnorePointer(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            layoutBuilder: mBlendstapel,
            child: text == null ? const SizedBox.shrink() : _Tafel(key: ValueKey(text), text: text, zeichen: zeichen, handy: !tasten),
          ),
        );
      },
    );
  }
}

class _Tafel extends StatelessWidget {
  const _Tafel({super.key, required this.text, required this.zeichen, required this.handy});
  final String text;
  final List<Widget> zeichen;
  final bool handy;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: handy ? 480 : 760),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: f.grund.withValues(alpha: 0.9),
            shape: MSchraege(schraege: 12, side: BorderSide(color: f.akzent.withValues(alpha: 0.7))),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 28, 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(handy ? Icons.touch_app_rounded : Icons.ads_click_rounded, color: f.akzent, size: 28),
                const SizedBox(width: MMass.s12),
                Flexible(
                  // Die Tasten stehen im Satz, auch wenn er über zwei Zeilen geht.
                  child: Text.rich(
                    TextSpan(
                      text: text,
                      children: [
                        for (final z in zeichen)
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(padding: const EdgeInsets.only(left: 6), child: z),
                          ),
                      ],
                    ),
                    textWidthBasis: TextWidthBasis.longestLine,
                    style: s.text.copyWith(color: f.papier, fontSize: handy ? 16 : 18, height: 1.3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
