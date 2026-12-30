import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../kino.dart';
import '../tokens.dart';
import 'm_ganze_worte.dart';
import 'm_haupttaste.dart';
import 'm_hintergrund.dart';
import 'roll_flaeche.dart';

/// Ein Knopf im Fuß eines [MRahmen], der sagt, ob er die Hauptaktion ist. Auf
/// der Doppelseite stehen Hauptaktionen unter den übrigen Knöpfen, so auf jeder Seite gleich.
abstract interface class RahmenKnopf {
  bool get hauptaktion;

  /// Gerade ohne Wirkung.
  bool get gesperrt;
}

/// Bedienelement, zu dem die Eingabetaste nie von selbst springt (Schalter, Schrittanzeige).
abstract interface class RahmenNebensache {}

/// Macht [child] zur Nebensache, z. B. die Knöpfe der Leiste über dem Abend.
class MNebensache extends StatelessWidget implements RahmenNebensache {
  const MNebensache({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Beilage für die linke Spalte aller Doppelseiten darunter, solange ein
/// Bildschirm dort nichts Eigenes zeigt (am Abend: Akte und Verlauf der Nacht).
class MRahmenBeilage extends InheritedWidget {
  const MRahmenBeilage({super.key, required this.beilage, this.streifen, required super.child});

  final Widget beilage;

  /// Dasselbe als schmaler Streifen, für Seiten ohne linke Spalte ([MFilmszene]).
  final Widget? streifen;

  /// So viel Höhe bekommt die Beilage immer; reicht der Platz nicht, rollt die Spalte.
  static const mindestens = 200.0;

  static Widget? von(BuildContext context) => context.dependOnInheritedWidgetOfExactType<MRahmenBeilage>()?.beilage;

  static Widget? streifenVon(BuildContext context) => context.dependOnInheritedWidgetOfExactType<MRahmenBeilage>()?.streifen;

  @override
  bool updateShouldNotify(MRahmenBeilage alt) => alt.beilage != beilage || alt.streifen != streifen;
}

/// Seitenrahmen des Spiels: Hintergrund ([MHintergrund]), Kopf (Marke, Titel,
/// Untertitel), Inhalt und ein Fuß mit Aktionen. Der Inhalt ist auf
/// [MMass.breite] begrenzt und rollt, solange [scroll] gilt.
///
/// Auf breiten Bildschirmen wird daraus eine Doppelseite: links Titel und
/// Knöpfe, rechts der Inhalt.
class MRahmen extends StatelessWidget {
  const MRahmen({
    super.key,
    required this.child,
    this.marke,
    this.titel,
    this.untertitel,
    this.aktionen = const [],
    this.scroll = true,
    this.kopf,
    this.linkeSpalte,
    this.einspaltig = false,
    this.buehne = false,
    this.weit = false,
    this.neben = 0,
  });

  /// Schlüssel eines Satzes unter den [aktionen], der die Knöpfe erklärt.
  static const hinweisSchluessel = ValueKey('fuss-hinweis');

  final Widget child;
  final String? marke;
  final String? titel;
  final String? untertitel;
  final List<Widget> aktionen;

  /// `true`: der Inhalt rollt; `false`: er füllt den Platz (der Inhalt rollt selbst).
  final bool scroll;

  /// Eigener Kopf über dem Inhalt (z. B. Schrittanzeige), unter Marke und Titel.
  final Widget? kopf;

  /// Steht auf breiten Bildschirmen fest in der linken Spalte unter dem Titel,
  /// sonst vor dem Inhalt.
  final Widget? linkeSpalte;

  /// Auch auf breiten Bildschirmen eine einzelne Spalte.
  final bool einspaltig;

  /// Auf der Doppelseite füllt der Inhalt die ganze rechte Seite bis an den Rand:
  /// für Szenen, die Platz brauchen.
  final bool buehne;

  /// Auf großen Monitoren darf der Inhalt der Doppelseite breiter werden: für Übersichten aus
  /// Karten, die dann mehr Spalten bekommen. Fließtext bleibt schmal, sonst werden die Zeilen zu lang.
  final bool weit;

  /// So viel Platz bleibt auf der einzelnen Spalte rechts neben Marke und Titel frei, für einen Knopf in der Ecke.
  final double neben;

  /// Ab dieser Breite wird aus der Seite eine Doppelseite (PC, Steam Deck, großes Tablet quer).
  static const doppelseiteAb = 1100.0;

  /// Breite der linken Spalte der Doppelseite.
  static const _spalte = 400.0;

  /// Größte Breite des Inhalts auf der Doppelseite.
  static const _inhaltBreit = 860.0;
  static const _inhaltWeit = 1260.0;

  /// Ab dieser Breite des Inhalts lohnt sich auf [weit]en Seiten eine Spalte mehr.
  static const mehrSpaltenAb = 1050.0;

  /// Liegt die Seite als Doppelseite? Bildschirme mit eigenem breitem Aufbau fragen hier nach.
  static bool doppelseite(BuildContext context) => MediaQuery.sizeOf(context).width >= doppelseiteAb;

  @override
  Widget build(BuildContext context) {
    final breit = !einspaltig && doppelseite(context) && (titel != null || linkeSpalte != null);
    return MHintergrund(child: SafeArea(child: breit ? _doppelseite(context) : _einspaltig(context)));
  }

  /// Marke, Titel und Untertitel.
  List<Widget> _kopfzeilen(MSchrift s, {double titelGroesse = 44, double neben = 0}) => [
        if (titel != null || marke != null) ...[const Align(alignment: Alignment.centerLeft, child: MSignalstrich()), const SizedBox(height: 12)],
        if (marke != null) Padding(padding: EdgeInsets.only(right: neben), child: Text(marke!, style: s.marke)),
        if (marke != null) const SizedBox(height: 4),
        if (titel != null) Padding(padding: EdgeInsets.only(right: neben), child: MGanzeWorte(titel!, stil: s.titel.copyWith(fontSize: titelGroesse), minimum: 24)),
        if (untertitel != null) ...[const SizedBox(height: 10), Text(untertitel!, style: s.leise.copyWith(fontSize: titelGroesse > 50 ? 18 : null))],
      ];

  Widget _einspaltig(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final inhalt = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: scroll ? MainAxisSize.min : MainAxisSize.max,
      children: [
        ..._kopfzeilen(s, neben: neben),
        if (titel != null || untertitel != null) const SizedBox(height: MMass.s20),
        if (kopf != null) ...[kopf!, const SizedBox(height: MMass.s16)],
        if (linkeSpalte != null) ...[linkeSpalte!, const SizedBox(height: MMass.s24)],
        if (scroll) child else Expanded(child: child),
      ],
    );
    return Column(
      children: [
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: MMass.breite),
              child: scroll
                  ? RollFlaeche(padding: const EdgeInsets.fromLTRB(MMass.s20, MMass.s24, MMass.s20, MMass.s24), child: inhalt)
                  : Padding(padding: const EdgeInsets.fromLTRB(MMass.s20, MMass.s24, MMass.s20, MMass.s12), child: inhalt),
            ),
          ),
        ),
        if (aktionen.isNotEmpty)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [f.grund.withValues(alpha: 0.7), f.grund],
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: MMass.breite),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(MMass.s20, MMass.s12, MMass.s20, MMass.s12),
                  child: MFussleiste(children: aktionen),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Links stehen Titel, eigene Spalte und Knöpfe fest, rechts rollt der Inhalt.
  Widget _doppelseite(BuildContext context) {
    final s = MSchrift.von(context);
    // Die Hauptaktion steht zuunterst, auf jeder Seite an derselben Stelle. Ein Satz, der die
    // Knöpfe erklärt, bleibt über ihnen.
    final saetze = [for (final a in aktionen) if (a.key != null && a.key == hinweisSchluessel) a];
    bool haupt(Widget a) => a is RahmenKnopf && (a as RahmenKnopf).hauptaktion;
    final uebrige = [for (final a in aktionen) if (!saetze.contains(a)) a];
    final knoepfe = [...uebrige.where((a) => !haupt(a)), ...uebrige.where(haupt)];
    final beilage = linkeSpalte ?? MRahmenBeilage.von(context);
    final links = LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _SpaltenRolle(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: MMass.s32)),
                SliverList.list(
                  children: [
                    ..._kopfzeilen(s, titelGroesse: 66),
                    if (beilage != null && titel != null) const SizedBox(height: MMass.s24),
                    ?linkeSpalte,
                  ],
                ),
                if (linkeSpalte == null && beilage != null)
                  // Die Beilage nimmt, was unter dem Titel übrig ist, und macht sich dafür kleiner.
                  SliverLayoutBuilder(
                    builder: (_, c) => SliverToBoxAdapter(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: (c.viewportMainAxisExtent - c.precedingScrollExtent - MMass.s16).clamp(MRahmenBeilage.mindestens, double.infinity),
                        ),
                        child: beilage,
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: MMass.s16)),
              ],
            ),
          ),
          // Die Knöpfe stehen immer ganz im Bild, auch bei wenig Höhe (Steam Deck).
          if (aktionen.isEmpty)
            const SizedBox(height: MMass.s16)
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * 0.6),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: MMass.s12, bottom: MMass.s32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...saetze,
                    for (final (i, k) in MHaupttaste.fuer(knoepfe).indexed) ...[if (i > 0) const SizedBox(height: MMass.s12), k],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
    final inhalt = kopf == null
        ? child
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: scroll ? MainAxisSize.min : MainAxisSize.max,
            children: [kopf!, const SizedBox(height: MMass.s16), if (scroll) child else Expanded(child: child)],
          );
    // Links verankert: Auf breiten Monitoren bleibt rechts die Welt der Akte zu sehen.
    return LayoutBuilder(
      builder: (context, box) {
        final rand = (box.maxWidth * 0.035).clamp(MMass.s32, 72.0);
        final spalte = SizedBox(width: _spalte, child: FocusTraversalGroup(child: links));
        if (buehne) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [SizedBox(width: rand), spalte, const SizedBox(width: MMass.s32), Expanded(child: inhalt)],
          );
        }
        final polster = EdgeInsets.fromLTRB(rand, MMass.s32, rand, MMass.s32);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: rand),
            spalte,
            Expanded(
              child: Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: (weit ? _inhaltWeit : _inhaltBreit) + 2 * rand - MMass.s24),
                  child: scroll ? RollFlaeche(padding: polster, child: inhalt) : Padding(padding: polster, child: inhalt),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Der obere Teil der linken Spalte. Passt er nicht ganz, läuft er unten weich aus,
/// solange noch etwas folgt.
class _SpaltenRolle extends StatefulWidget {
  const _SpaltenRolle({required this.slivers});

  final List<Widget> slivers;

  @override
  State<_SpaltenRolle> createState() => _SpaltenRolleState();
}

class _SpaltenRolleState extends State<_SpaltenRolle> {
  bool _mehr = false;

  bool _pruefe(ScrollMetrics m) {
    final mehr = m.extentAfter > 8;
    if (mehr != _mehr) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _mehr = mehr);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => n.depth == 0 && _pruefe(n.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (n) => n.depth == 0 && _pruefe(n.metrics),
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, (1 - 28 / r.height).clamp(0, 1), 1],
              colors: [Colors.white, Colors.white, Colors.white.withValues(alpha: _mehr ? 0 : 1)],
            ).createShader(r),
            child: CustomScrollView(slivers: widget.slivers),
          ),
        ),
      );
}

/// Die Knöpfe am unteren Rand einer schmalen Seite; welcher die Hauptaktion ist, sagt [RahmenKnopf].
class MFussleiste extends StatelessWidget {
  const MFussleiste({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => _Fussleiste(haupt: children.lastIndexWhere((a) => a is RahmenKnopf && (a as RahmenKnopf).hauptaktion), children: children);
}

/// Die Knöpfe unter einer einspaltigen Seite: Die Hauptaktion nimmt, was die anderen in ihrer
/// Zeile übrig lassen. Passt das nicht, steht sie unten über die ganze Breite.
class _Fussleiste extends MultiChildRenderObjectWidget {
  const _Fussleiste({required this.haupt, required super.children});

  /// Platz der Hauptaktion unter den Kindern, -1 ohne.
  final int haupt;

  @override
  RenderObject createRenderObject(BuildContext context) => _FussleisteRender(haupt);

  @override
  void updateRenderObject(BuildContext context, _FussleisteRender renderObject) => renderObject.haupt = haupt;
}

class _FussPlatz extends ContainerBoxParentData<RenderBox> {}

class _FussleisteRender extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _FussPlatz>, RenderBoxContainerDefaultsMixin<RenderBox, _FussPlatz> {
  _FussleisteRender(this._haupt);

  static const _luecke = MMass.s12;
  static const _zeile = MMass.s8;

  int _haupt;
  set haupt(int wert) {
    if (wert == _haupt) return;
    _haupt = wert;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FussPlatz) child.parentData = _FussPlatz();
  }

  @override
  void performLayout() {
    final breite = constraints.maxWidth;
    final lose = BoxConstraints(maxWidth: breite);
    final kinder = getChildrenAsList();
    for (final k in kinder) {
      k.layout(lose, parentUsesSize: true);
    }
    final haupt = _haupt >= 0 && _haupt < kinder.length ? kinder[_haupt] : null;
    // Zeilen aus den übrigen Knöpfen, die Hauptaktion zuletzt.
    final zeilen = <List<RenderBox>>[[]];
    var belegt = 0.0;
    for (final k in [...kinder.where((k) => k != haupt), ?haupt]) {
      final dazu = k.size.width + (zeilen.last.isEmpty ? 0 : _luecke);
      if (belegt + dazu > breite + 0.5 && zeilen.last.isNotEmpty) {
        zeilen.add([]);
        belegt = k.size.width;
      } else {
        belegt += dazu;
      }
      zeilen.last.add(k);
    }
    var y = 0.0;
    for (final z in zeilen) {
      if (z.isEmpty) continue;
      if (z.last == haupt) {
        final rest = breite - [for (final k in z.take(z.length - 1)) k.size.width + _luecke].fold(0.0, (a, b) => a + b);
        haupt!.layout(BoxConstraints.tightFor(width: rest), parentUsesSize: true);
      }
      final hoehe = [for (final k in z) k.size.height].reduce(math.max);
      var x = 0.0;
      for (final k in z) {
        (k.parentData! as _FussPlatz).offset = Offset(x, y + (hoehe - k.size.height) / 2);
        x += k.size.width + _luecke;
      }
      y += hoehe + _zeile;
    }
    size = constraints.constrain(Size(breite, math.max(0, y - _zeile)));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);
}
