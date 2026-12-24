import 'package:flutter/material.dart';

import '../tokens.dart';

/// Griff auf eine [RollFlaeche] für Tastatur und Controller.
abstract interface class RollGriff {
  /// Was in dieser Richtung noch folgt, in Pixeln.
  double rest({required bool unten});

  /// Sichtbarer Ausschnitt in Bildschirmkoordinaten.
  Rect get sichtbar;

  /// Liegt [ort] in dieser Fläche?
  bool enthaelt(BuildContext ort);

  /// Rollt um [anteil] der sichtbaren Höhe (negativ nach oben).
  void rolle(double anteil);
}

/// Rollbarer Inhalt mit sichtbarer Leiste und einem Hinweis am unteren Rand,
/// solange unten noch etwas folgt: Nichts wirkt abgeschnitten (B7).
class RollFlaeche extends StatefulWidget {
  const RollFlaeche({super.key, required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsets padding;

  static final List<_RollFlaecheState> _offene = [];

  /// Die Fläche, die gerade gelesen wird: die zuletzt geöffnete auf der obersten
  /// Seite; auf einer breiten Doppelseite die, in der [ort] liegt.
  static RollGriff? aktive(BuildContext ort) {
    final offen = _offene.where((r) => r._bereit).toList();
    if (offen.where((r) => r.enthaelt(ort)).lastOrNull case final um?) return um;
    // Auch eine gewöhnliche Liste rollt: Sonst bliebe Text über, zwischen und unter den Knöpfen ungelesen.
    final liste = Scrollable.maybeOf(ort, axis: Axis.vertical);
    if (liste != null && liste.position.hasContentDimensions && liste.position.maxScrollExtent > 0) return _Liste(liste);
    return offen.lastOrNull;
  }

  /// Die Fläche für einen Knopf, in dessen Richtung nichts mehr kommt: seine eigene, sonst die größte der Seite
  /// [seite], auf der noch etwas folgt. So lässt sich auch Text lesen, in dem kein einziger Knopf steht.
  static RollGriff? naechste(BuildContext ort, BuildContext? seite, {required bool unten}) {
    final eigene = aktive(ort);
    if (seite == null || eigene != null && (eigene.enthaelt(ort) || eigene is! _Liste)) return eigene;
    _Liste? beste;
    void suche(Element e) {
      if (e.widget case Offstage(offstage: true)) return;
      if (e case StatefulElement(state: final ScrollableState s) when s.position.axis == Axis.vertical && s.position.hasContentDimensions) {
        final liste = _Liste(s);
        if (liste.rest(unten: unten) > 8 && liste.sichtbar.height > (beste?.sichtbar.height ?? 0)) beste = liste;
      }
      e.visitChildren(suche);
    }

    seite.visitChildElements(suche);
    return beste;
  }

  @override
  State<RollFlaeche> createState() => _RollFlaecheState();
}

/// Griff auf die Liste, in der ein Knopf steht.
class _Liste implements RollGriff {
  const _Liste(this.liste);

  final ScrollableState liste;

  @override
  double rest({required bool unten}) => unten ? liste.position.extentAfter : liste.position.extentBefore;

  @override
  Rect get sichtbar => _feld(liste.context);

  @override
  bool enthaelt(BuildContext ort) => Scrollable.maybeOf(ort, axis: Axis.vertical) == liste;

  @override
  void rolle(double anteil) => _rollen(liste.position, anteil, liste.context);
}

Rect _feld(BuildContext ort) {
  final feld = ort.findRenderObject()! as RenderBox;
  return MatrixUtils.transformRect(feld.getTransformTo(null), Offset.zero & feld.size);
}

void _rollen(ScrollPosition p, double anteil, BuildContext ort) {
  final ziel = (p.pixels + p.viewportDimension * anteil).clamp(p.minScrollExtent, p.maxScrollExtent);
  if (MediaQuery.disableAnimationsOf(ort)) {
    p.jumpTo(ziel);
  } else {
    p.animateTo(ziel, duration: const Duration(milliseconds: 240), curve: Curves.easeOutCubic);
  }
}

class _RollFlaecheState extends State<RollFlaeche> implements RollGriff {
  final _rolle = ScrollController();
  bool _mehr = false;

  /// Steht die Fläche gerade hinter einer anderen? Dann gehören ihr die Tasten nicht.
  bool _ruht = false;

  bool get _bereit => mounted && !_ruht && _rolle.hasClients && (ModalRoute.of(context)?.isCurrent ?? true);

  @override
  double rest({required bool unten}) => unten ? _rolle.position.extentAfter : _rolle.position.extentBefore;

  @override
  Rect get sichtbar => _feld(context);

  @override
  bool enthaelt(BuildContext ort) => Scrollable.maybeOf(ort)?.position == _rolle.position;

  @override
  void rolle(double anteil) => _rollen(_rolle.position, anteil, context);

  void _pruefe() {
    if (!mounted || !_rolle.hasClients) return;
    final mehr = _rolle.position.extentAfter > 8;
    if (mehr != _mehr) setState(() => _mehr = mehr);
  }

  @override
  void initState() {
    super.initState();
    _rolle.addListener(_pruefe);
    RollFlaeche._offene.add(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ruht = !TickerMode.valuesOf(context).enabled;
  }

  @override
  void dispose() {
    RollFlaeche._offene.remove(this);
    _rolle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _pruefe());
    return Stack(
      children: [
        Scrollbar(
          controller: _rolle,
          thumbVisibility: true,
          child: ClipRect(
            clipper: const _MitUmlaut(),
            child: SingleChildScrollView(controller: _rolle, padding: widget.padding, clipBehavior: Clip.none, child: widget.child),
          ),
        ),
        // Ein flacher Verlauf am Rand und ein kleiner Pfeil rechts außen: Er zeigt,
        // dass unten mehr folgt, ohne Buchstaben zu verdecken (E-038).
        if (_mehr) ...[
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: SizedBox(
                height: 18,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x000B0A0E), Color(0xCC0B0A0E)],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 2,
            child: IgnorePointer(
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(color: f.grund, shape: BoxShape.circle, border: Border.all(color: f.akzent)),
                child: Icon(Icons.keyboard_arrow_down_rounded, color: f.akzent, size: 16),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Titel sind so eng gesetzt, dass die Punkte von Ä, Ö und Ü über ihre Zeile ragen. Oben bleibt darum ein Streifen frei,
/// sonst steht in der ersten Zeile „SCHLUSSEL“.
class _MitUmlaut extends CustomClipper<Rect> {
  const _MitUmlaut();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, -10, size.width, size.height);

  @override
  bool shouldReclip(_MitUmlaut alt) => false;
}
