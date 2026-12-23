import 'package:flutter/material.dart';
import 'package:mordakte_core/runden.dart';

import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../katalog_laden.dart';
import 'karten_ansicht.dart';
import 'karten_neigung.dart';

/// Eine Karte mit allem, was die große Ansicht über sie sagt.
class KartenEintrag {
  const KartenEintrag({required this.def, this.figur, this.figurName, this.anzahl = 0});

  final KartenDef def;
  final KartenFigur? figur;

  /// Name der Figur oder Klasse.
  final String? figurName;

  /// Wie oft die Karte im Besitz ist (0 = unbekannt).
  final int anzahl;
}

/// Öffnet die große Kartenansicht: die Karte im Scheinwerfer, dazu Titel, Text, Seltenheit, Art und
/// Besitz. Eine unbekannte Karte ([anzahl] gleich 0) zeigt nur, wie man sie bekommt.
///
/// Mit [folge] wischt man von Karte zu Karte; [onAngesehen] meldet jede, die groß zu sehen war.
Future<void> zeigeKartenBlatt(
  BuildContext context, {
  required KartenDef def,
  KartenFigur? figur,
  String? figurName,
  int anzahl = 0,
  List<KartenEintrag> folge = const [],
  ValueChanged<KartenDef>? onAngesehen,
}) =>
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.94),
      builder: (c) => KartenBlatt(
        folge: folge.any((e) => e.def.id == def.id) ? folge : [KartenEintrag(def: def, figur: figur, figurName: figurName, anzahl: anzahl)],
        start: def.id,
        onAngesehen: onAngesehen,
      ),
    );

/// Die große Kartenansicht über der ganzen Seite. Die Karte kippt mit dem Gerät und dreht sich beim Antippen um.
class KartenBlatt extends StatefulWidget {
  const KartenBlatt({super.key, required this.folge, required this.start, this.onAngesehen});

  final List<KartenEintrag> folge;

  /// Kennung der Karte, mit der die Ansicht beginnt.
  final String start;
  final ValueChanged<KartenDef>? onAngesehen;

  @override
  State<KartenBlatt> createState() => _KartenBlattState();
}

class _KartenBlattState extends State<KartenBlatt> {
  late int _nr = widget.folge.indexWhere((e) => e.def.id == widget.start).clamp(0, widget.folge.length - 1);
  late final PageController _seiten = PageController(initialPage: _nr);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _melde());
  }

  @override
  void dispose() {
    _seiten.dispose();
    super.dispose();
  }

  void _melde() {
    if (widget.folge[_nr].anzahl > 0) widget.onAngesehen?.call(widget.folge[_nr].def);
  }

  void _zu(int nr) {
    if (nr < 0 || nr >= widget.folge.length) return;
    if (MBewegung.ruhig(context)) {
      _seiten.jumpToPage(nr);
    } else {
      _seiten.animateToPage(nr, duration: MBewegung.normal(context), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final e = widget.folge[_nr];
    final titel = e.anzahl > 0 ? e.def.titel : l.karten_noch_nicht;
    final mehrere = widget.folge.length > 1;
    Widget pfeil(IconData icon, String text, int nr) => IconButton(
          onPressed: nr < 0 || nr >= widget.folge.length ? null : () => _zu(nr),
          tooltip: text,
          iconSize: 34,
          color: f.papier,
          disabledColor: f.papier.withValues(alpha: 0.2),
          icon: Icon(icon),
        );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: titel,
      child: Dialog.fullscreen(
        backgroundColor: Colors.transparent,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _seiten,
                  itemCount: widget.folge.length,
                  onPageChanged: (nr) {
                    setState(() => _nr = nr);
                    _melde();
                  },
                  itemBuilder: (context, i) => _Schaufenster(eintrag: widget.folge[i]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(MMass.s12, MMass.s8, MMass.s12, MMass.s16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (mehrere) pfeil(Icons.chevron_left_rounded, l.karten_blatt_vorige, _nr - 1),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: MMass.s12),
                        child: MKnopf(text: l.common_close, art: MKnopfArt.zweit, onPressed: () => Navigator.of(context).pop()),
                      ),
                    ),
                    if (mehrere) pfeil(Icons.chevron_right_rounded, l.karten_blatt_naechste, _nr + 1),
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

/// Eine Karte im Scheinwerfer: hochkant über ihrem Text, breit daneben.
class _Schaufenster extends StatelessWidget {
  const _Schaufenster({required this.eintrag});

  final KartenEintrag eintrag;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final e = eintrag;
          final breit = box.maxWidth >= 760;
          final hoch = breit ? box.maxHeight * 0.82 : box.maxHeight * 0.56;
          final breite = (hoch * MMass.kartenSeiten).clamp(150.0, breit ? 380.0 : box.maxWidth * 0.72);
          final licht = kartenGrundfarbe(e.def, e.figur);
          final karte = DecoratedBox(
            decoration: BoxDecoration(boxShadow: [BoxShadow(color: licht.withValues(alpha: 0.5), blurRadius: 70, spreadRadius: 4)]),
            child: KartenNeigung(
              glanz: e.def.seltenheit == Seltenheit.gewoehnlich ? Colors.white : MFarben.von(context).seltenheit(seltenheitStufe(e.def.seltenheit).index),
              child: e.anzahl > 0
                  ? KartenKarte(def: e.def, figur: e.figur, breite: breite, umdrehbar: true)
                  : UnbekannteKarte(breite: breite, def: e.def, figur: e.figur, semantik: L.of(context).karten_unbekannt_semantik(e.figurName ?? e.def.figur)),
            ),
          );
          final text = _Beschreibung(eintrag: e);
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: MMass.s24, vertical: MMass.s24),
              child: breit
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [karte, const SizedBox(width: 56), ConstrainedBox(constraints: const BoxConstraints(maxWidth: 400), child: SizedBox(width: box.maxWidth - breite - 56 - 2 * MMass.s24, child: text))],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [karte, const SizedBox(height: MMass.s24), ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: text)],
                    ),
            ),
          );
        },
      );
}

class _Beschreibung extends StatelessWidget {
  const _Beschreibung({required this.eintrag});

  final KartenEintrag eintrag;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final t = MSchrift.von(context);
    final e = eintrag;
    final def = e.def;
    final bekannt = e.anzahl > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(alignment: Alignment.centerLeft, child: MSignalstrich()),
        const SizedBox(height: 10),
        if (e.figurName case final n?) Text(n, style: t.marke),
        MGanzeWorte(bekannt ? def.titel : l.karten_noch_nicht, stil: t.titel.copyWith(fontSize: 44), minimum: 24),
        const SizedBox(height: MMass.s8),
        Wrap(
          spacing: MMass.s8,
          runSpacing: MMass.s8,
          children: [
            MChip(KartenTexte.seltenheit(def.seltenheit), farbe: f.seltenheit(seltenheitStufe(def.seltenheit).index)),
            if (bekannt) MChip(KartenTexte.art(def.art), icon: artSymbol(def.art), farbe: f.papier),
            if (bekannt && def.art.spielbar) MChip(l.karten_ladungen(def.ladungen), farbe: f.papierLeise),
          ],
        ),
        const SizedBox(height: MMass.s12),
        if (bekannt) ...[
          // Die Wirkung steht schon groß auf der Karte; hier nur, wo sie dort nicht mitwächst oder gekürzt wäre.
          if (def.text.length > 100 || MediaQuery.textScalerOf(context).scale(1) > 1.1) ...[Text(def.text, style: t.text), const SizedBox(height: MMass.s8)],
          Text(l.karten_besitz(e.anzahl), style: t.leise),
        ] else ...[
          Text(l.karten_quelle_titel, style: t.marke),
          const SizedBox(height: MMass.s4),
          for (final q in def.quellen)
            if (KartenTexte.quelle(q).isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: MMass.s4), child: Text(KartenTexte.quelle(q), style: t.text)),
        ],
      ],
    );
  }
}
