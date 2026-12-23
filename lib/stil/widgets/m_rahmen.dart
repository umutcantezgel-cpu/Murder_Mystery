import 'package:flutter/material.dart';

import '../tokens.dart';
import 'm_ganze_worte.dart';
import 'm_hintergrund.dart';
import 'roll_flaeche.dart';

/// Ein Knopf im Fuß eines [MRahmen], der sagt, ob er die Hauptaktion ist. Auf
/// der Doppelseite stehen Hauptaktionen über den übrigen Knöpfen.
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
  const MRahmenBeilage({super.key, required this.beilage, required super.child});

  final Widget beilage;

  /// So viel Höhe bekommt die Beilage immer; reicht der Platz nicht, rollt die Spalte.
  static const mindestens = 200.0;

  static Widget? von(BuildContext context) => context.dependOnInheritedWidgetOfExactType<MRahmenBeilage>()?.beilage;

  @override
  bool updateShouldNotify(MRahmenBeilage alt) => alt.beilage != beilage;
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

  /// Ab dieser Breite wird aus der Seite eine Doppelseite (PC, Steam Deck, großes Tablet quer).
  static const doppelseiteAb = 1100.0;

  /// Breite der linken Spalte der Doppelseite.
  static const _spalte = 340.0;

  /// Größte Breite des Inhalts auf der Doppelseite.
  static const _inhaltBreit = 820.0;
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
  List<Widget> _kopfzeilen(MSchrift s, {double titelGroesse = 30}) => [
        if (marke != null) Text(marke!.toUpperCase(), style: s.marke),
        if (marke != null) const SizedBox(height: 6),
        if (titel != null) MGanzeWorte(titel!, stil: s.titel.copyWith(fontSize: titelGroesse), minimum: 20),
        if (untertitel != null) ...[const SizedBox(height: 6), Text(untertitel!, style: s.leise)],
      ];

  Widget _einspaltig(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final inhalt = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: scroll ? MainAxisSize.min : MainAxisSize.max,
      children: [
        ..._kopfzeilen(s),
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
              color: f.grund.withValues(alpha: 0.94),
              border: Border(top: BorderSide(color: f.linie)),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: MMass.breite),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(MMass.s20, MMass.s12, MMass.s20, MMass.s12),
                  child: Wrap(alignment: WrapAlignment.end, spacing: MMass.s12, runSpacing: MMass.s8, children: aktionen),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Links stehen Titel, eigene Spalte und Knöpfe fest, rechts rollt der Inhalt.
  Widget _doppelseite(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    // Die Hauptaktion steht zuoberst; ein Satz, der die Knöpfe erklärt, bleibt über ihnen.
    final saetze = [for (final a in aktionen) if (a.key != null && a.key == hinweisSchluessel) a];
    bool haupt(Widget a) => a is RahmenKnopf && (a as RahmenKnopf).hauptaktion;
    final uebrige = [for (final a in aktionen) if (!saetze.contains(a)) a];
    final knoepfe = [...uebrige.where(haupt), ...uebrige.where((a) => !haupt(a))];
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
                    ..._kopfzeilen(s, titelGroesse: 38),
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
                    for (final (i, k) in knoepfe.indexed) ...[if (i > 0) const SizedBox(height: MMass.s12), k],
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
    if (buehne) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(width: MMass.s32),
          SizedBox(width: _spalte, child: FocusTraversalGroup(child: links)),
          const SizedBox(width: MMass.s32),
          Expanded(child: inhalt),
        ],
      );
    }
    const polster = EdgeInsets.fromLTRB(MMass.s32, MMass.s32, MMass.s24, MMass.s32);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _spalte + (weit ? _inhaltWeit : _inhaltBreit) + 3 * MMass.s32),
        child: Padding(
          padding: const EdgeInsets.only(left: MMass.s32),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: _spalte, child: FocusTraversalGroup(child: links)),
              const SizedBox(width: MMass.s32),
              // Falz zwischen den Seiten.
              Padding(
                padding: const EdgeInsets.symmetric(vertical: MMass.s32),
                child: Container(
                  width: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [f.akzent.withValues(alpha: 0), f.akzent.withValues(alpha: 0.4), f.akzent.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
              Expanded(child: scroll ? RollFlaeche(padding: polster, child: inhalt) : Padding(padding: polster, child: inhalt)),
            ],
          ),
        ),
      ),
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
