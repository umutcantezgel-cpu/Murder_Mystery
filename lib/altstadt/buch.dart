import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/mappe/material.dart';
import '../stil/fokus_rahmen.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';

/// Ein Register, das aus dem Buch herausschaut.
typedef Register = ({IconData icon, String name});

/// Das Notizbuch als Buch: Ledereinband, Papier, bunte Register. Auf breiten Bildschirmen liegen zwei Seiten auf,
/// sonst steht der Inhalt der rechten Seite unter dem der linken.
class Buch extends StatelessWidget {
  const Buch({super.key, required this.register, required this.offen, required this.onRegister, required this.titel, required this.kopf, required this.links, required this.rechts, required this.onZu, this.seite});

  final List<Register> register;
  final int offen;
  final ValueChanged<int> onRegister;

  /// Name des Buchs für Bildschirmleser und was klein daneben steht.
  final String titel, kopf;

  /// Was auf den beiden Seiten steht.
  final Widget links, rechts;
  final VoidCallback onZu;

  /// Ändert sich, wenn umgeblättert wird: Dann beginnt die Seite wieder oben.
  final Object? seite;

  static const _farben = [Color(0xFFB8842F), Color(0xFF3E7F7B), Color(0xFFA84B3A), Color(0xFF6C7F43), Color(0xFF6F5079)];
  static const _papier = Color(0xFFF2EBDD);

  /// Liegen hier zwei Seiten nebeneinander?
  static bool doppelt(Size platz) => platz.width >= 1000 && platz.height >= 540;

  @override
  Widget build(BuildContext context) => MFlaeche.dunkel(child: Builder(builder: _aufgeschlagen));

  Widget _aufgeschlagen(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    return ColoredBox(
      color: f.grund,
      child: LayoutBuilder(
        builder: (context, platz) {
          final zwei = doppelt(platz.biggest), rand = MediaQuery.paddingOf(context);
          final breite = zwei ? math.min(platz.maxWidth - 72, 1360.0) : platz.maxWidth - rand.horizontal - 12;
          final zungen = [
            for (final (i, r) in register.indexed)
              Expanded(
                child: _Zunge(key: ValueKey('blatt-$i'), register: r, farbe: _farben[i % _farben.length], nr: zwei ? i + 1 : null, an: i == offen, onTap: () => onRegister(i)),
              ),
          ];
          final zu = IconButton(key: const ValueKey('notizbuch-zu'), icon: const Icon(Icons.close_rounded, size: 28), color: f.papier, tooltip: l.common_close, onPressed: onZu);
          Widget blatt(Widget inhalt, {required bool links}) => _Seite(key: ValueKey((links, seite)), innen: zwei ? (links ? 1 : -1) : 0, child: inhalt);
          return Stack(
            fit: StackFit.expand,
            children: [
              if (zwei) ...[
                const Kulissenbild(akte: 'altstadt', bild: 1),
                ColoredBox(color: f.grund.withValues(alpha: 0.72)),
              ],
              Padding(
                padding: EdgeInsets.fromLTRB(rand.left, rand.top + (zwei ? 14 : 4), rand.right, rand.bottom + (zwei ? 22 : 6)),
                child: Center(
                  child: SizedBox(
                    width: breite,
                    child: Column(
                      children: [
                        SizedBox(
                          height: zwei ? 52 : 54,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (zwei) const SizedBox(width: 26),
                              Expanded(flex: 5, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: zungen)),
                              if (zwei) ...[
                                const SizedBox(width: MMass.s24),
                                Expanded(
                                  flex: 2,
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(kopf, style: t.zwischentitel.copyWith(color: f.akzentHell), maxLines: 1),
                                  ),
                                ),
                              ],
                              Align(alignment: Alignment.center, child: zu),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Semantics(
                            container: true,
                            label: titel,
                            child: CustomPaint(
                              painter: _Einband(dick: zwei ? 14 : 7),
                              child: Padding(
                                padding: EdgeInsets.all(zwei ? 14 : 7),
                                child: MFlaeche.papier(
                                  child: zwei
                                      ? Row(children: [Expanded(child: blatt(links, links: true)), Expanded(child: blatt(rechts, links: false))])
                                      : blatt(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [links, const SizedBox(height: MMass.s24), rechts]), links: false),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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

/// Eine Seite Papier. [innen] sagt, auf welcher Seite der Falz liegt: 1 rechts, -1 links, 0 nirgends.
class _Seite extends StatelessWidget {
  const _Seite({super.key, required this.child, required this.innen});
  final Widget child;
  final int innen;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: CustomPaint(
          painter: PapierMaler(art: PapierArt.akte, flecken: false, samen: 11 + innen),
          foregroundPainter: _Falz(innen),
        ),
      ),
      SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(innen == 0 ? MMass.s16 : (innen < 0 ? 46 : 30), innen == 0 ? MMass.s16 : 26, innen == 0 ? MMass.s16 : (innen > 0 ? 46 : 30), MMass.s32),
        // Wer umblättert, sieht das neue Blatt kurz heller werden.
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: MBewegung.schnell(context),
          builder: (context, k, kind) => Opacity(opacity: 0.2 + 0.8 * k, child: Transform.translate(offset: Offset(0, 8 * (1 - k)), child: kind)),
          child: child,
        ),
      ),
    ],
  );
}

/// Schatten im Falz und am Rand.
class _Falz extends CustomPainter {
  const _Falz(this.innen);
  final int innen;

  @override
  void paint(Canvas canvas, Size s) {
    if (innen == 0) return;
    final x = innen > 0 ? s.width : 0.0, weg = innen > 0 ? -1.0 : 1.0;
    canvas.drawRect(
      Offset.zero & s,
      Paint()..shader = ui.Gradient.linear(Offset(x, 0), Offset(x + weg * 74, 0), const [Color(0x70513A22), Color(0x24513A22), Color(0x00513A22)], const [0, 0.32, 1]),
    );
    // Der Buchblock darunter schaut am Außenrand ein wenig hervor.
    final aussen = innen > 0 ? 0.0 : s.width;
    for (var i = 1; i <= 3; i++) {
      canvas.drawLine(Offset(aussen - weg * -2.2 * i, 0), Offset(aussen - weg * -2.2 * i, s.height), Paint()..color = Color.fromRGBO(90, 66, 40, 0.24 - i * 0.05));
    }
  }

  @override
  bool shouldRepaint(_Falz alt) => alt.innen != innen;
}

/// Leder mit einer Naht rundherum.
class _Einband extends CustomPainter {
  const _Einband({required this.dick});
  final double dick;

  @override
  void paint(Canvas canvas, Size s) {
    final r = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(dick));
    canvas
      ..drawRRect(
        r.shift(const Offset(0, 10)),
        Paint()
          ..color = const Color(0x99000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
      )
      ..drawRRect(r, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(s.width, s.height), const [Color(0xFF7A4A2C), Color(0xFF4A2A18), Color(0xFF603820)], const [0, 0.6, 1]))
      ..drawRRect(r.deflate(0.7), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = const Color(0x55FFE0B8));
    if (dick < 10) return;
    final naht = Paint()
      ..color = const Color(0xAAE2B77E)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final m = dick * 0.5;
    for (var x = dick * 1.4; x < s.width - dick * 1.4; x += 11) {
      canvas
        ..drawLine(Offset(x, m), Offset(x + 5.5, m), naht)
        ..drawLine(Offset(x, s.height - m), Offset(x + 5.5, s.height - m), naht);
    }
    for (var y = dick * 1.4; y < s.height - dick * 1.4; y += 11) {
      canvas
        ..drawLine(Offset(m, y), Offset(m, y + 5.5), naht)
        ..drawLine(Offset(s.width - m, y), Offset(s.width - m, y + 5.5), naht);
    }
  }

  @override
  bool shouldRepaint(_Einband alt) => alt.dick != dick;
}

/// Ein Register. Das offene ist aus demselben Papier wie die Seite.
class _Zunge extends StatefulWidget {
  const _Zunge({super.key, required this.register, required this.farbe, required this.an, required this.onTap, this.nr});
  final Register register;
  final Color farbe;
  final bool an;
  final int? nr;
  final VoidCallback onTap;

  @override
  State<_Zunge> createState() => _ZungeState();
}

class _ZungeState extends State<_Zunge> {
  final _knoten = FocusNode(debugLabel: 'Register');

  /// Wer mit einer Ziffer blättert, hat dieses Register gewählt: Der Rahmen kommt mit.
  @override
  void didUpdateWidget(_Zunge alt) {
    super.didUpdateWidget(alt);
    if (!widget.an || alt.an || !FokusRahmen.sichtbar || _knoten.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FokusRahmen.waehle(_knoten);
    });
  }

  @override
  void dispose() {
    _knoten.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _Zunge(:an, :register, :farbe, :nr, :onTap) = widget;
    final schrift = an ? MDruck.tinte : Colors.white, form = const BorderRadius.vertical(top: Radius.circular(10)), quer = nr != null;
    final name = Text(register.name, maxLines: 1, overflow: TextOverflow.fade, softWrap: false, style: MRohSchrift.zwischentitel.copyWith(color: schrift, fontSize: quer ? 18 : 13, height: 1.15));
    return Padding(
      padding: EdgeInsets.fromLTRB(2, an ? 0 : 7, 2, 0),
      child: Semantics(
        selected: an,
        child: Material(
          color: an ? Buch._papier : farbe,
          shape: RoundedRectangleBorder(borderRadius: form),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            focusNode: _knoten,
            onTap: onTap,
            child: SizedBox(
              height: double.infinity,
              child: quer
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(register.icon, size: 22, color: an ? farbe : Colors.white),
                        const SizedBox(width: MMass.s8),
                        Flexible(child: name),
                      if (Eingabe.tastatur && !Eingabe.pad.value) Padding(padding: const EdgeInsets.only(left: 6), child: Text('$nr', style: MRohSchrift.leise.copyWith(fontSize: 13, color: schrift.withValues(alpha: 0.6)))),
                      ],
                    )
                  : Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(register.icon, size: 22, color: an ? farbe : Colors.white), name]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine Überschrift mit Füller und einem Strich darunter.
class Buchtitel extends StatelessWidget {
  const Buchtitel(this.text, {super.key, this.dazu});
  final String text;
  final String? dazu;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: MMass.s12),
    child: CustomPaint(
      painter: const _Unterstrich(),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Semantics(header: true, child: Text(text, style: MDruckSchrift.hand.copyWith(fontSize: MKlareSchrift.an ? 24 : 34, height: 1.1)))),
            if (dazu case final d?) Padding(padding: const EdgeInsets.only(left: MMass.s12, bottom: 3), child: Text(d, style: MDruckSchrift.leise)),
          ],
        ),
      ),
    ),
  );
}

class _Unterstrich extends CustomPainter {
  const _Unterstrich();

  @override
  void paint(Canvas canvas, Size s) {
    final p = Path()..moveTo(0, s.height - 4);
    final z = MaterialZufall(s.width.round());
    for (var x = 0.0; x < s.width; x += 46) {
      p.quadraticBezierTo(x + 23, s.height - 4 + z.zwischen(-1.6, 1.6), math.min(x + 46, s.width), s.height - 4 + z.zwischen(-0.8, 0.8));
    }
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..color = MDruck.tinteBlau.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(_Unterstrich alt) => false;
}

/// Blass aufs Papier gezeichnet, wo noch nichts steht.
class Leerbild extends StatelessWidget {
  const Leerbild(this.icon, {super.key});
  final IconData icon;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: const EdgeInsets.only(top: MMass.s32),
      child: Icon(icon, size: 132, color: MDruck.tinteBlau.withValues(alpha: 0.13)),
    ),
  );
}

/// Ein eingeklebter Zettel. [betont]: mit dem Rotstift umrandet.
class Zettel extends StatelessWidget {
  const Zettel({super.key, required this.child, this.onTap, this.betont = false, this.blass = false, this.rand = const EdgeInsets.all(MMass.s12)});
  final Widget child;
  final VoidCallback? onTap;
  final bool betont, blass;
  final EdgeInsets rand;

  @override
  Widget build(BuildContext context) => Material(
    color: blass ? const Color(0x33FFFFFF) : const Color(0xFFFCF8EE),
    elevation: blass ? 0 : 2,
    shadowColor: const Color(0x99513A22),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(4),
      side: betont ? const BorderSide(color: MDruck.rot, width: 2.4) : BorderSide(color: MDruck.tinte.withValues(alpha: blass ? 0.22 : 0.12)),
    ),
    clipBehavior: Clip.antiAlias,
    child: onTap == null ? Padding(padding: rand, child: child) : InkWell(onTap: onTap, child: Padding(padding: rand, child: child)),
  );
}

/// Ein kleines Foto mit weißem Rand, etwas schief eingeklebt. Wen man noch nicht kennt, sieht man nur im Umriss.
class Passfoto extends StatelessWidget {
  const Passfoto(this.look, {super.key, required this.groesse, this.kennt = true, this.schief = 0});
  final LookDef look;
  final double groesse;
  final bool kennt;

  /// Grad, im Uhrzeigersinn.
  final double schief;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.rotate(
      angle: schief * math.pi / 180,
      child: Container(
        padding: EdgeInsets.all(math.max(3, groesse * 0.05)),
        decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Color(0x66513A22), blurRadius: 5, offset: Offset(0, 2))]),
        child: ColoredBox(
          color: kennt ? const Color(0xFFC9D6D6) : const Color(0xFFE2DCCF),
          child: kennt
              ? Portrait(look: look, size: groesse, background: false)
              : ColorFiltered(colorFilter: const ColorFilter.mode(Color(0xFFB5AB98), BlendMode.srcIn), child: Portrait(look: look, size: groesse, background: false)),
        ),
      ),
    ),
  );
}

/// Beim Umblättern raschelt es.
void blaettern() => Klang.instanz.spiele('blatt', laut: 0.5);
