import 'dart:math' as math;
import 'dart:ui';

import '../iso_math.dart';
import 'figure_painter.dart';
import 'regie_zeichen.dart';
import 'ruhestatt.dart';
import 'sitzgelegenheit.dart';

/// Was die Leute anhaben: im Wüstenlager, an Silvester, im Freibad, bei der Feier auf der Burg, in der Schulklasse, dieselbe
/// Klasse im Schnee, nachts im Heim, am Nikolausmorgen vor der Fabrik.
enum Tracht { wueste, silvester, bad, fest, klasse, winter, morgenmantel, laternenkind }

enum Lage { sitzt, stuhl, steht, schlaeft, wunderkerze, lampe, liegt }

/// Einer von vielen: Er steht zwischen den anderen und hat keinen Namen. [nr] sagt, wie er aussieht, [blick] ist die
/// Richtung in der Welt. Steht dort ein Stuhl, sitzt er darauf und sieht, wohin der Stuhl sieht.
class Mensch {
  const Mensch(this.x, this.y, this.nr, this.tracht, {this.lage = Lage.sitzt, this.blick = 0, this.sonne = false, this.zweige = false});
  final double x, y, blick;
  final int nr;
  final Tracht tracht;
  final Lage lage;

  /// Draußen in der Morgensonne wirft er einen langen Schatten.
  final bool sonne;

  /// Ein Junge mit trockenen Zweigen in der Hand.
  final bool zweige;

  /// Wer gleich aussieht, braucht nur ein Bild.
  String get schluessel => 'mensch:${tracht.name}:${nr % Menge.leute}:${lage.name}:${(blick * 100).round()}:$sonne:$zweige';
}

/// Viele Leute auf einmal: Sechzig sitzen vor dem Lagertor, hundert im Foyer. Als Figuren kostete jeder in jedem Bild etwas.
/// Darum gehören sie zu dem, was am Ort steht, wie ein Möbel: einmal gezeichnet, dann liegen sie im fertigen Bild.
abstract final class Menge {
  /// So viele verschiedene Leute gibt es je [Tracht].
  static const leute = 20;

  /// Hier hinein passt einer (Bildpunkte bei Zoom 1, um die Füße).
  static Rect feld(Mensch m) => m.lage == Lage.liegt ? const Rect.fromLTRB(-46, -42, 46, 28) : Rect.fromLTRB(-30, -74, m.sonne ? 46 : 30, m.sonne ? 26 : 14);

  static const _haut = [Color(0xFFE8C2A4), Color(0xFFD8A882), Color(0xFFF0CDB4), Color(0xFFB98563), Color(0xFFE3B796), Color(0xFF8E5E40), Color(0xFFEAC8AE)];
  static const _hautSued = [Color(0xFF8E5E40), Color(0xFFA9714C), Color(0xFF7A4E34), Color(0xFFB98563)];
  static const _haar = [Color(0xFF3B2A20), Color(0xFF5A3B1E), Color(0xFF1B1614), Color(0xFF8A5A2E), Color(0xFFB8A27A), Color(0xFF4A2E22), Color(0xFF7A3E22)];
  static const _grau = [Color(0xFFD9D6D0), Color(0xFFB7B4AF), Color(0xFFEDEBE6), Color(0xFF9A9793)];

  static FigureLook _look(Mensch m) {
    final i = m.nr % leute;
    T aus<T>(List<T> l, int schritt) => l[(i * schritt + i ~/ l.length) % l.length];
    final bau = m.zweige ? 'child' : aus(const ['normal', 'slim', 'normal', 'broad', 'normal', 'small', 'tall'], 3), frau = i.isOdd;
    String hut(List<String> l) => switch (aus(l, 1)) { 'bun' || 'cloche' when !frau => 'none', final h => h };
    switch (m.tracht) {
      case Tracht.wueste:
        const stoffe = ['weiß', 'beige', 'hellgrau', 'taubenblau', 'elfenbein', 'khaki', 'stahlblau', 'aschgrau'];
        const westen = ['', ', dunkle Weste', '', ', graue Weste', ', braune Weste', '', '', ', dunkelblaue Weste'];
        return FigureLook(
          coat: const Color(0xFF6B5A48),
          skin: aus(_hautSued, 3),
          hair: i % 5 == 3 && !m.zweige ? _grau[i % 4] : const [Color(0xFF17130F), Color(0xFF241A14)][i % 2],
          hatColor: const Color(0xFFEDE6D6),
          hat: 'none',
          build: bau,
          kleidung: 'Langes Gewand, ${stoffe[i % 8]}${westen[(i * 5 + i ~/ 8) % 8]}',
        );
      case Tracht.silvester:
        // Viele sind alt, manche sehr. Alle haben sich warm angezogen und doch etwas Gutes darunter.
        const herren = ['Dunkler Anzug', 'Strickjacke, Hemd', 'Wollpullover, Schal', 'Weste, Hemd, Fliege', 'Rollkragenpullover', 'Wollmantel, Schal'];
        const damen = ['Abendkleid', 'Strickjacke, Bluse', 'Wollkleid, Perlenkette', 'Wollmantel, Schal', 'Bluse, Rock', 'Strickpullover'];
        return FigureLook(
          coat: aus(const [Color(0xFF5B2333), Color(0xFF2F4858), Color(0xFF6A5638), Color(0xFF394B3A), Color(0xFF7C6A8A), Color(0xFFA3823E), Color(0xFF3C3F52), Color(0xFF8B4A3A), Color(0xFF50707A)], 4),
          skin: aus(_haut, 2),
          hair: i % 5 < 3 ? _grau[(i * 3) % 4] : aus(_haar, 3),
          hatColor: aus(const [Color(0xFFB23A3A), Color(0xFF3E5C76), Color(0xFFC9A24A), Color(0xFF5D7052)], 1),
          hat: hut(const ['none', 'bun', 'none', 'cloche', 'none', 'none', 'cap', 'none', 'none', 'beret']),
          build: bau,
          weiblich: frau,
          dress: frau && i % 3 != 0,
          kleidung: (frau ? damen : herren)[(i ~/ 2) % 6],
        );
      case Tracht.bad:
        const herren = ['T-Shirt, kurze Hose', 'Gestreiftes Hemd, kurze Hose', 'Offenes Hemd, kurze Hose'];
        const damen = ['Sommerkleid mit Punkten', 'Gestreiftes T-Shirt, kurze Hose', 'Sommerkleid'];
        return FigureLook(
          coat: aus(const [Color(0xFFE4574C), Color(0xFF3B9AC4), Color(0xFFF1C344), Color(0xFFF6F1E4), Color(0xFF58A66C), Color(0xFFEE8F5A), Color(0xFF6B7FD0), Color(0xFFE48FAE)], 3),
          skin: aus(_haut, 2),
          hair: i % 6 == 5 ? _grau[i % 4] : aus(_haar, 3),
          hatColor: aus(const [Color(0xFFF6E7B8), Color(0xFFE4574C), Color(0xFF3B9AC4)], 1),
          hat: aus(const ['none', 'none', 'strohhut', 'none', 'cap', 'none', 'none'], 1),
          build: i % 4 == 2 ? 'child' : bau,
          weiblich: frau,
          dress: frau && i % 3 != 1,
          kleidung: (frau ? damen : herren)[(i ~/ 2) % 3],
        );
      case Tracht.fest:
        const herren = ['Hemd, Weste', 'Leichter Anzug', 'Kariertes Hemd', 'Hemd, Hosenträger', 'Leinenjacke, Hemd'];
        const damen = ['Sommerkleid', 'Bluse, Rock', 'Kleid mit Strickjacke', 'Leinenkleid', 'Bluse, Tuch'];
        return FigureLook(
          coat: aus(const [Color(0xFF7FA3B8), Color(0xFFB9584C), Color(0xFFD9C08A), Color(0xFF6F8F62), Color(0xFFEDE6D6), Color(0xFF8A6FA0), Color(0xFFD98F4E), Color(0xFF4F6E8C), Color(0xFFC77F92)], 4),
          skin: aus(_haut, 2),
          hair: i % 5 < 2 ? _grau[(i * 3) % 4] : aus(_haar, 3),
          hatColor: aus(const [Color(0xFFE6D3A0), Color(0xFF5D4A36), Color(0xFF394B3A)], 1),
          hat: hut(const ['none', 'none', 'strohhut', 'none', 'none', 'none', 'fedora', 'bun', 'none', 'none']),
          build: i % 9 == 4 ? 'child' : bau,
          weiblich: frau,
          dress: frau && i % 3 != 1,
          kleidung: (frau ? damen : herren)[(i ~/ 2) % 5],
        );
      case Tracht.winter:
        return FigureLook(
          coat: aus(const [Color(0xFF3B78A8), Color(0xFFC8503F), Color(0xFFE0B23C), Color(0xFF5B9460), Color(0xFF7A62A8), Color(0xFFE08A4A), Color(0xFF46566B), Color(0xFFD87F9D)], 3),
          skin: aus(_haut, 2),
          hair: aus(_haar, 3),
          hatColor: aus(const [Color(0xFFC8503F), Color(0xFF2F5D7C), Color(0xFFE0B23C), Color(0xFFF1EBDD), Color(0xFF5B9460)], 1),
          hat: aus(const ['beret', 'cap', 'none', 'cloche', 'beret', 'none', 'cap'], 1),
          build: 'child',
          weiblich: frau,
          kleidung: const ['Winterjacke, Schal', 'Dicke Jacke, Jeans, Schal', 'Kapuzenjacke', 'Wollmantel, Schal'][i % 4],
        );
      case Tracht.morgenmantel:
        // Niemand ist unter siebzig, und alle sind aus dem Bett gekommen.
        return FigureLook(
          coat: aus(const [Color(0xFF7D8FB3), Color(0xFFB37D8C), Color(0xFF7FA08A), Color(0xFFC9A66B), Color(0xFF8C7BA8), Color(0xFFA85F57), Color(0xFF5E7F92), Color(0xFFCFC3AE)], 3),
          skin: aus(_haut, 2),
          hair: _grau[(i * 3 + i ~/ 4) % 4],
          hatColor: const Color(0xFFD9D6D0),
          hat: hut(const ['none', 'bun', 'none', 'none', 'none', 'bun', 'none']),
          build: aus(const ['slim', 'normal', 'small', 'normal', 'broad', 'small'], 1),
          weiblich: frau,
          kleidung: const ['Hausrock', 'Strickjacke, langes Kleid', 'Hausrock, Schal', 'Hausrock', 'Strickjacke, Hemd'][i % 5],
        );
      case Tracht.laternenkind:
        const jungen = ['Kurze Jacke, Kniehose, Schal', 'Wollmantel, Schal', 'Jacke, Weste, Schal'];
        const maedchen = ['Wollmantel, Schal', 'Kleid mit Schürze, Schal', 'Langer Mantel'];
        return FigureLook(
          coat: aus(const [Color(0xFF5F6B52), Color(0xFF7B4B3A), Color(0xFF465468), Color(0xFF8A7048), Color(0xFF6B4A5E), Color(0xFF4E5E5A), Color(0xFF93583E)], 3),
          skin: aus(_haut.sublist(0, 3), 2),
          hair: aus(_haar, 3),
          hatColor: aus(const [Color(0xFF5B4632), Color(0xFF3C4552), Color(0xFF8E3F3A), Color(0xFF6E6A58)], 1),
          hat: frau ? const ['kopftuch', 'beret', 'kopftuch'][i ~/ 2 % 3] : const ['cap', 'beret', 'cap'][i ~/ 2 % 3],
          build: 'child',
          weiblich: frau,
          dress: frau && i % 3 == 0,
          kleidung: (frau ? maedchen : jungen)[(i ~/ 2) % 3],
        );
      case Tracht.klasse:
        return FigureLook(
          coat: aus(const [Color(0xFF3B78A8), Color(0xFFC8503F), Color(0xFFE0B23C), Color(0xFF5B9460), Color(0xFF7A62A8), Color(0xFFE08A4A), Color(0xFF46566B), Color(0xFFD87F9D)], 3),
          skin: aus(_haut, 2),
          hair: aus(_haar, 3),
          hatColor: const Color(0xFF3B78A8),
          hat: 'none',
          build: 'child',
          weiblich: frau,
          kleidung: const ['Kapuzenpulli', 'T-Shirt, Jeans', 'Gestreifter Pullover', 'Kapuzenpulli, Turnschuhe', 'Jacke, Jeans'][i % 5],
        );
    }
  }

  /// Zeichnet [m] mit den Füßen im Ursprung. [aufStuhl] legt Beine, Stuhl und Rumpf in der richtigen Folge übereinander.
  static void male(Canvas c, FigurePainter maler, Mensch m, {double? sitz, double? blick, bool stuhlDavor = false, void Function(Canvas c)? stuhl, void Function(Canvas c)? lehne}) {
    if (m.lage == Lage.liegt) return _schlaefer(c, maler, m);
    if (m.sonne) {
      // Die Morgensonne steht hinter dem Felsen: Der Schatten fällt lang nach vorn.
      final schatten = Path()
        ..moveTo(-9, 1)
        ..lineTo(9, -4)
        ..lineTo(38, 13)
        ..quadraticBezierTo(41, 19, 32, 21)
        ..close();
      c.drawPath(
        schatten,
        Paint()
          ..color = const Color(0x4D3A2413)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
      );
    }
    final hin = blick ?? m.blick, schlaeft = m.lage == Lage.schlaeft;
    if (m.tracht == Tracht.bad && stuhl == null && m.lage == Lage.sitzt) _handtuch(c, m);
    // Manche sehen zum Nachbarn. Wer schläft, lehnt den Kopf zur Seite.
    final kopf = hin + (schlaeft ? const [-0.8, 0.8, 0.5, -0.5] : const [0.0, -0.5, 0.0, 0.6, 0.0, 0.25, 0.0])[m.nr % (schlaeft ? 4 : 7)];
    void figur(SitzTeil teil) => maler.standing(
          c, Offset.zero, _look(m), //
          facing: hin, kopf: kopf, sitz: sitz ?? (m.lage == Lage.sitzt || schlaeft ? Sitzgelegenheit.boden.hoehe : null), teil: teil, ruhe: m.nr * 1.7, schlaeft: schlaeft,
          shadow: teil != SitzTeil.rumpf && stuhl == null,
          taetigkeit: m.lage == Lage.wunderkerze || m.lage == Lage.lampe ? Taetigkeit.geben : Taetigkeit.keine, taetigkeitsGrad: 1, taetigkeitsZeit: 0.9,
        );
    if (stuhl == null) {
      figur(SitzTeil.ganz);
    } else if (stuhlDavor) {
      figur(SitzTeil.beine);
      stuhl(c);
      figur(SitzTeil.rumpf);
      lehne?.call(c);
    } else {
      stuhl(c);
      figur(SitzTeil.ganz);
    }
    if (m.zweige) _zweige(c, _look(m).skin);
    if (m.lage == Lage.wunderkerze) _wunderkerze(c, m);
    if (m.lage == Lage.lampe) _lampe(c, m);
  }

  /// Ein gestreiftes Handtuch, längs der Blickrichtung.
  static void _handtuch(Canvas c, Mensch m) {
    final farbe = const [Color(0xFFE4574C), Color(0xFF3B9AC4), Color(0xFFF1B934), Color(0xFF58A66C), Color(0xFFEE8F5A), Color(0xFF7C6FC0)][m.nr * 5 % 6];
    c.save();
    Iso.applyGround(c);
    c.rotate(m.blick);
    final tuch = RRect.fromRectAndRadius(const Rect.fromLTRB(-0.34, -0.33, 0.86, 0.33), const Radius.circular(0.03));
    c
      ..drawRRect(tuch.shift(const Offset(0.02, 0.03)), Paint()..color = const Color(0x40203018))
      ..clipRRect(tuch)
      ..drawRRect(tuch, Paint()..color = const Color(0xFFF7F1E3));
    for (var i = 0; i < 4; i++) {
      c.drawRect(Rect.fromLTWH(-0.34 + i * 0.32, -0.4, 0.16, 0.8), Paint()..color = farbe);
    }
    c.restore();
  }

  /// Eine brennende Wunderkerze in der vorgestreckten Hand.
  static void _wunderkerze(Canvas c, Mensch m) {
    final hin = Iso.facingToScreen(m.blick), hand = Offset(hin.dx * 13, -31 + hin.dy * 5), spitze = hand + Offset(hin.dx * 3, -11);
    c
      ..drawCircle(spitze, 17, Paint()..shader = Gradient.radial(spitze, 17, const [Color(0xB3FFD98A), Color(0x38FFB24D), Color(0x00FFB24D)], const [0, 0.4, 1]))
      ..drawLine(hand, spitze, Paint()..color = const Color(0xFF6B6460)..strokeWidth = 0.8);
    final funke = Paint()
      ..color = const Color(0xFFFFF3C9)
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 11; i++) {
      final w = i * 0.571 + m.nr, r = 3.5 + (i * 7 + m.nr * 3) % 5 * 1.1, d = Offset(math.cos(w), math.sin(w));
      c.drawLine(spitze + d * 1.4, spitze + d * r, funke);
    }
    c.drawCircle(spitze, 1.5, Paint()..color = const Color(0xFFFFFFFF));
  }

  /// Ein Licht im Einmachglas, vor der Brust gehalten.
  static void _lampe(Canvas c, Mensch m) {
    final hin = Iso.facingToScreen(m.blick), o = Offset(hin.dx * 8, -20 + hin.dy * 3);
    c
      ..drawCircle(o, 21, Paint()..shader = Gradient.radial(o, 21, const [Color(0x99FFCF7A), Color(0x33FFAE45), Color(0x00FFAE45)], const [0, 0.42, 1]))
      ..drawArc(Rect.fromCenter(center: o.translate(0, -4), width: 6, height: 7), math.pi, math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..color = const Color(0xFF5A5148));
    final glas = RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 7, height: 8.4), const Radius.circular(1.8));
    c
      ..drawRRect(glas, Paint()..shader = Gradient.linear(o.translate(0, -4), o.translate(0, 4), const [Color(0xFFFFE9B0), Color(0xFFF6B650)]))
      ..drawRRect(glas, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..color = const Color(0xFF8C6A34))
      ..drawRect(Rect.fromCenter(center: o.translate(0, -4), width: 6.4, height: 1.6), Paint()..color = const Color(0xFF7A7F84))
      ..drawOval(Rect.fromCenter(center: o.translate(0, 0.6), width: 2.2, height: 4), Paint()..color = const Color(0xFFFFFFF2));
  }

  /// Wer auf dem Boden schläft, liegt unter einer karierten Wolldecke, der eine so herum, der andere so.
  static void _schlaefer(Canvas c, FigurePainter maler, Mensch m) {
    final look = _look(m), klein = look.build == 'child';
    c.save();
    if (m.nr % 3 == 1) c.scale(-1, 1);
    RuhestattMaler.schatten(c, Offset.zero);
    RegieZeichen.inHaltung(c, Offset.zero, 1, () {
      maler.standing(c, Offset.zero, look, facing: math.pi / 4, shadow: false, schlaeft: true);
      RuhestattMaler.zudecken(c, Offset.zero, m.nr * 3, m.nr * 0.9, klein: klein);
    });
    c.restore();
  }

  /// Trockene Zweige für den Professor.
  static void _zweige(Canvas c, Color hand) {
    const spitzen = [(-24.0, -22.0), (-20.0, -26.0), (-15.0, -27.5), (-26.0, -17.0), (-11.0, -26.0)];
    for (final (n, (x, y)) in spitzen.indexed) {
      final holz = Paint()
        ..color = n.isEven ? const Color(0xFF7A5A34) : const Color(0xFF94713F)
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round;
      final spitze = Offset(x * 0.72, y * 0.92), mitte = Offset.lerp(const Offset(-8, -9), spitze, 0.6)!;
      c
        ..drawLine(const Offset(-7, -6), spitze, holz)
        ..drawLine(mitte, mitte + Offset(n.isEven ? -2.6 : 2.4, -3.2), holz..strokeWidth = 0.7);
    }
    c.drawCircle(const Offset(-7.6, -8), 1.5, Paint()..color = hand);
  }

  /// Gerade Reihen hintereinander: [reihen] mal [je] Leute ab ([x], [y]), jede Reihe entlang der y-Achse.
  static Iterable<(double, double)> reihen(double x, double y, {required int reihen, required int je, double abstand = 1.15, double luecke = 0.86}) sync* {
    for (var r = 0; r < reihen; r++) {
      for (var i = 0; i < je; i++) {
        // Niemand sitzt ganz genau auf dem Strich.
        yield (x + r * abstand + ((r * 7 + i * 5) % 5 - 2) * 0.03, y + i * luecke + ((r * 3 + i * 11) % 7 - 3) * 0.025);
      }
    }
  }

  static const nord = -math.pi / 2, sued = math.pi / 2, west = math.pi, ost = 0.0;
}
