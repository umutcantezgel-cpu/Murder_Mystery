import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../iso_math.dart';
import 'iso_pen.dart';
import 'laub.dart';
import 'palette.dart';
import 'palme.dart';

part 'ding_bahnhof.dart';
part 'ding_buero.dart';
part 'ding_freibad.dart';
part 'ding_museum.dart';
part 'ding_palazzo.dart';
part 'ding_hafen.dart';
part 'ding_strasse.dart';
part 'ding_schokolade.dart';
part 'ding_schule.dart';
part 'ding_rohrpost.dart';
part 'ding_haus.dart';
part 'ding_schrank.dart';
part 'ding_theater.dart';
part 'ding_detektei.dart';
part 'ding_garten.dart';
part 'ding_grabung.dart';
part 'ding_grube.dart';

/// Dinge, die so aussehen, wie sie heißen: Telefonzelle, Jukebox,
/// Schrankkoffer, Studiokamera. Welche Gestalt ein Möbel hat, liest
/// `gestaltNach` aus seinem Namen; hier wird sie gezeichnet.
///
/// Wie überall in der Spielwelt: keine Schrift im Bild, keine Flaschen, und
/// nichts, was wie eine Spur aussieht.
class DingPainter {
  DingPainter(this.pal);

  /// Woran sich von selbst etwas regt (siehe [bewegt]).
  static const bewegte = {'schoko_laufband', 'schoko_brunnen'};

  /// Was an [p] läuft oder fließt, gezeichnet über dem ruhenden Ding. [t] in Sekunden; [anfang] und [ende] sagen, ob in einer
  /// Reihe keines mehr davor oder dahinter steht.
  void bewegt(IsoPen pen, PropDef p, double t, {required bool anfang, required bool ende}) => switch (p.gestalt) {
    'schoko_laufband' => laufbandLaeuft(pen, p, t, anfang: anfang, ende: ende),
    'schoko_brunnen' => brunnenFliesst(pen, t),
    _ => null,
  };

  final ScenePalette pal;

  static const _white = Color(0xFFFFFFFF);
  static const _black = Color(0xFF000000);
  static const _brass = Color(0xFFC8A24A);
  static const _chrom = Color(0xFFB9C0C6);
  static const _stahl = Color(0xFF7D868D);
  static const _dunkel = Color(0xFF1C1D21);
  static const _papier = Color(0xFFE9E2CF);
  static const _weissBlech = Color(0xFFDADCD8);

  /// Zeichnet [p], wenn seine Gestalt hier bekannt ist; sonst `false`.
  /// [rueck]: Sitzmöbel von hinten. [offen]: Unterlage für das geöffnete Möbel.
  bool paint(IsoPen pen, PropDef p, Color? farbe, {bool rueck = false, bool offen = false}) {
    final rng = Rng((p.x * 7919 + p.y * 104729 + p.gestalt.hashCode) & 0x7fffffff);
    switch (p.gestalt) {
      case 'bahnlaterne':
        _bahnlaterne(pen);
      case 'telefonzelle':
        _telefonzelle(pen, farbe ?? const Color(0xFFD9A92C));
      case 'jukebox':
        _jukebox(pen);
      case 'sonnenliege':
        _sonnenliege(pen, rng);
      case 'muellcontainer':
        _muellcontainer(pen, farbe ?? const Color(0xFF2E6B4F));
      case 'aktenschrank':
        _aktenschrank(pen);
      case 'tresor':
        _tresor(pen, farbe ?? const Color(0xFF5C6370));
      case 'waescheregal':
        _waescheregal(pen, rng);
      case 'kassettenregal':
        _kassettenregal(pen, rng);
      case 'waschmaschine':
        _waschmaschine(pen, trockner: false);
      case 'trockner':
        _waschmaschine(pen, trockner: true);
      case 'buegeltisch':
        _buegeltisch(pen);
      case 'nachttisch':
        _nachttisch(pen, rng);
      case 'faxtheke':
        _empfangskorpus(pen);
        _faxgeraet(pen);
      case 'vermittlung':
        _empfangskorpus(pen);
        _vermittlung(pen);
      case 'empfang':
        _empfangskorpus(pen);
        _empfangOben(pen);
      case 'dinertheke':
        _dinertheke(pen, rng);
      case 'anrufbeantworter':
        _schreibtisch(pen);
        _anrufbeantworter(pen);
      case 'schemel':
        _schemel(pen);
      case 'palme':
        pen.oval(0.5, 0.5, 0, 0.3, pen.fill(const Color(0x44000000)));
        pen.cylinder(0.5, 0.5, 0.26, 0, 0.1, const Color(0xFF8E8676), top: const Color(0xFF4A3A28));
        malePalme(pen, pal, rng, hoehe: 1.95);
      case 'blechtonne':
        blechtonne(pen, farbe ?? const [Color(0xFF3F6B7C), Color(0xFF8A4A3A), Color(0xFF6B7274)][rng.nextInt(3)]);
      case 'brunnen_geleucht':
        _ziehbrunnen(pen);
      case 'ziehbrunnen':
        _ziehbrunnen(pen, laterne: false);
      case 'sortierpult':
        _sortierpult(pen, rng);
      case 'schrankkoffer':
        _schrankkoffer(pen, rng);
      case 'ueberseekoffer':
        _ueberseekoffer(pen);
      case 'schreibmaschine':
        _tischchen(pen);
        _schreibmaschine(pen);
      case 'klapptisch':
        _tischchen(pen);
        _teeglas(pen);
      case 'ofen':
        _ofen(pen);
      case 'sekretaer':
        _sekretaer(pen, rng);
      case 'chemiekasten':
        _tischchen(pen);
        _chemiekasten(pen);
      case 'kartentisch':
        _kartentisch(pen);
      case 'lesetisch':
        _tischchen(pen);
        _buecherUndLampe(pen);
      case 'sideboard':
        _sideboard(pen, rng);
      case 'vorratsregal':
        _vorratsregal(pen, rng);
      case 'tortenregal':
        _vorratsregal(pen, rng, torte: true);
      case 'geraetekiste':
        _geraetekiste(pen, offen: offen);
      case 'eisschrank':
        _eisschrank(pen);
      case 'punschkessel':
        _punschkessel(pen);
      case 'kartoffelkiste':
        _kartoffelkiste(pen, rng);
      case 'tiefkuehltruhe':
        _tiefkuehltruhe(pen);
      case 'sicherungskasten':
        _sicherungskasten(pen);
      case 'vitrine':
        _vitrine(pen);
      case 'waeschekorb':
        _waeschekorb(pen);
      case 'getraenkekisten':
        _getraenkekisten(pen);
      case 'kamera':
        _kamera(pen);
      case 'pult':
        _pult(pen, rng);
      case 'schneidetisch':
        _schneidetisch(pen);
      case 'schminktisch':
        _schminktisch(pen);
      case 'tonband':
        _tonband(pen);
      case 'kleiderstange':
        _kleiderstange(pen, rng);
      case 'kleiderschrank_offen':
        _kleiderschrank(pen, rng);
      case 'filmregal':
        _filmregal(pen, rng);
      case 'perueckenregal':
        _perueckenregal(pen);
      case 'pinnwand':
        _pinnwand(pen, rng);
      case 'scheinwerfer':
        _scheinwerfer(pen);
      case 'uebertragungswagen':
        _uebertragungswagen(pen, farbe ?? const Color(0xFFD5D2C6));
      case 'kabeltrommel':
        _kabeltrommel(pen);
      case 'puppe':
        _puppe(pen);
      case 'gemaelde':
        _gemaelde(pen, offen: offen);
      case 'imbiss':
        _tischchen(pen);
        _schnittchen(pen);
      case 'funkgeraet':
        _tischchen(pen);
        _funkgeraet(pen);
      case 'feldbett':
        _feldbett(pen);
      case 'krug':
        _kruege(pen);
      case 'generator':
        _generator(pen);
      case 'wasserkanister':
        _kanister(pen);
      default:
        return garten(pen, p, farbe, rng, rueck: rueck) || grabung(pen, p, farbe, rng) || detektei(pen, p, farbe, rng, offen: offen) || bahnhof(pen, p) || theater(pen, p) || haus(pen, p, rng) || schrank(pen, p, farbe, rng) || hafen(pen, p, farbe, rng) || strasse(pen, p, farbe, rng) || grube(pen, p, rng) || freibad(pen, p, rng) || schule(pen, p, rng) || museum(pen, p, rng) || rohrpost(pen, p) || schokolade(pen, p, rng) || palazzo(pen, p, rng) || bueromoebel(pen, p, farbe);
    }
    return true;
  }

  /// Das Paar auf der Bühne der großen Spieluhr, zur Zeit [t].
  void tanzpaar(IsoPen pen, double t) => spieluhrPaar(pen, t);

  // --- Bausteine -------------------------------------------------------------

  void _beine(IsoPen pen, double u0, double v0, double u1, double v1, double z, Color col, [double s = 0.05]) {
    for (final (u, v) in [(u0, v0), (u1, v0), (u0, v1), (u1, v1)]) {
      pen.part(u, v, () => pen.box(u, v, u + s, v + s, 0, z, col));
    }
    pen.flush();
  }

  Paint _strich(Color col, double w) => Paint()
    ..color = col
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  RRect _rund(double l, double t, double r, double b, double rad) => RRect.fromRectAndRadius(Rect.fromLTRB(l, t, r, b), Radius.circular(rad));

  /// Kleiner Holztisch ohne Läufer; trägt, was der Name sagt.
  void _tischchen(IsoPen pen) {
    final holz = pal.wood;
    _beine(pen, 0.14, 0.18, 0.81, 0.77, 0.4, pal.darkWood);
    pen.box(0.15, 0.19, 0.85, 0.81, 0.33, 0.4, shade(pal.darkWood, 0.12), drawTop: false);
    pen.box(0.08, 0.12, 0.92, 0.88, 0.4, 0.45, holz, edge: withAlpha(shade(holz, 0.35), 0.6));
  }

  void _schreibtisch(IsoPen pen) {
    final holz = pal.wood;
    pen.part(0.89, 0.23, () => pen.box(0.86, 0.2, 0.92, 0.26, 0, 0.44, pal.darkWood));
    pen.part(0.24, 0.5, () {
      pen.box(0.06, 0.18, 0.42, 0.82, 0, 0.44, shade(holz, -0.06));
      for (final z in [0.15, 0.29]) {
        pen.c.drawLine(pen.p(0.06, 0.82, z), pen.p(0.42, 0.82, z), pen.stroke(shade(holz, -0.45), 0.8));
      }
      for (final z in [0.08, 0.22, 0.36]) {
        pen.c.drawCircle(pen.p(0.24, 0.821, z), 1.2, pen.fill(_brass));
      }
    });
    pen.part(0.89, 0.79, () => pen.box(0.86, 0.76, 0.92, 0.82, 0, 0.44, pal.darkWood));
    pen.flush();
    pen.box(0.03, 0.13, 0.97, 0.87, 0.44, 0.5, holz, edge: withAlpha(shade(holz, 0.35), 0.6));
  }

  /// Regal mit offenen Fächern; [fach] füllt jedes Brett (Unterkante z).
  void _regal(IsoPen pen, double hoehe, int faecher, Color holz, void Function(Canvas c, double z, double h, int i) fach) {
    pen.box(0.03, 0.06, 0.97, 0.5, 0, hoehe - 0.02, holz);
    pen.onFront(0.5, () {
      final c = pen.c;
      c.drawRect(Rect.fromLTRB(0.08, 0.06, 0.92, hoehe - 0.08), Paint()..color = shade(holz, -0.58));
      final h = (hoehe - 0.14) / faecher;
      for (var i = 0; i < faecher; i++) {
        final z = 0.08 + i * h;
        // Schatten unter dem oberen Brett
        c.drawRect(Rect.fromLTRB(0.08, z + h - 0.09, 0.92, z + h - 0.02), Paint()..color = withAlpha(_black, 0.28));
        c.save();
        c.clipRect(Rect.fromLTRB(0.08, z - 0.02, 0.92, z + h - 0.02));
        fach(c, z, h, i);
        c.restore();
        c.drawRect(Rect.fromLTRB(0.06, z - 0.035, 0.94, z), Paint()..color = shade(holz, 0.14));
      }
    });
    pen.box(0.01, 0.04, 0.99, 0.54, hoehe - 0.04, hoehe, shade(holz, 0.1), edge: withAlpha(shade(holz, 0.4), 0.5));
  }

  // --- Motel und Haushalt ----------------------------------------------------

  /// Glaszelle mit Apparat; oben ein beleuchtetes Band ohne Schrift.
  void _telefonzelle(IsoPen pen, Color f) {
    const h = 1.6;
    pen.box(0.1, 0.1, 0.9, 0.9, 0, 0.05, shade(f, -0.45));
    // Rückwand mit Apparat, Hörer und Buch
    pen.box(0.14, 0.12, 0.86, 0.17, 0.05, h, shade(f, -0.12));
    pen.onFront(0.17, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.18, 0.08, 0.82, 1.55), Paint()..shader = Gradient.linear(const Offset(0, 1.55), const Offset(0, 0.08), [mix(const Color(0xFFEFF6DC), f, 0.25), shade(f, -0.45)]));
      c.drawRRect(_rund(0.36, 0.78, 0.64, 1.22, 0.03), Paint()..color = _dunkel);
      c.drawRRect(_rund(0.39, 0.95, 0.61, 1.18, 0.02), Paint()..color = _chrom);
      for (var i = 0; i < 9; i++) {
        c.drawCircle(Offset(0.45 + (i % 3) * 0.05, 1.12 - (i ~/ 3) * 0.05), 0.014, Paint()..color = _dunkel);
      }
      c.drawLine(const Offset(0.33, 0.86), const Offset(0.33, 1.14), _strich(_dunkel, 0.045));
      final kabel = Path()
        ..moveTo(0.33, 0.86)
        ..cubicTo(0.3, 0.6, 0.45, 0.58, 0.46, 0.78);
      c.drawPath(kabel, _strich(_chrom, 0.018));
      c.drawRect(const Rect.fromLTRB(0.3, 0.52, 0.7, 0.56), Paint()..color = _chrom);
      c.drawRect(const Rect.fromLTRB(0.5, 0.56, 0.66, 0.62), Paint()..color = const Color(0xFFE2C447));
    });
    // Holme und Scheiben
    pen.box(0.1, 0.1, 0.17, 0.17, 0.05, h, f);
    final seite = pen.sideU(0.1, 0.9);
    pen.onSide(seite, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.12, 0.05, 0.88, h), Paint()..color = withAlpha(const Color(0xFFBFE6EC), 0.2));
      c.drawRect(const Rect.fromLTRB(0.12, 0.05, 0.88, 0.42), Paint()..color = shade(f, -0.28));
      for (final z in const [0.82, 1.2]) {
        c.drawLine(Offset(0.12, z), Offset(0.88, z), _strich(shade(f, -0.25), 0.03));
      }
      c.drawPath(Path()..addPolygon(const [Offset(0.2, 1.5), Offset(0.42, 1.5), Offset(0.3, 0.5), Offset(0.2, 0.5)], true), Paint()..color = withAlpha(_white, 0.16));
    });
    pen.onFront(0.9, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.12, 0.05, 0.88, h), Paint()..color = withAlpha(const Color(0xFFBFE6EC), 0.14));
      // Falttür: links geschlossen, rechts ein Griff
      c.drawRect(const Rect.fromLTRB(0.12, 0.05, 0.88, 0.36), Paint()..color = f);
      c.drawRect(const Rect.fromLTRB(0.17, 0.1, 0.46, 0.31), Paint()..color = shade(f, -0.2));
      c.drawRect(const Rect.fromLTRB(0.54, 0.1, 0.83, 0.31), Paint()..color = shade(f, -0.2));
      c.drawLine(const Offset(0.5, 0.05), const Offset(0.5, h), _strich(shade(f, 0.1), 0.045));
      for (final z in const [0.82, 1.2]) {
        c.drawLine(Offset(0.12, z), Offset(0.88, z), _strich(shade(f, 0.05), 0.028));
      }
      c.drawLine(const Offset(0.55, 0.62), const Offset(0.55, 0.78), _strich(_chrom, 0.03));
      c.drawPath(Path()..addPolygon(const [Offset(0.18, 1.52), Offset(0.36, 1.52), Offset(0.28, 0.9), Offset(0.18, 0.9)], true), Paint()..color = withAlpha(_white, 0.18));
    });
    pen.box(pen.east ? 0.1 : 0.83, 0.1, pen.east ? 0.17 : 0.9, 0.17, 0.05, h, f);
    pen.box(0.1, 0.83, 0.17, 0.9, 0.05, h, f);
    pen.box(0.83, 0.83, 0.9, 0.9, 0.05, h, f);
    pen.box(0.07, 0.07, 0.93, 0.93, h - 0.02, h + 0.1, f, edge: withAlpha(_white, 0.35));
    pen.onFront(0.93, () => pen.c.drawRRect(_rund(0.16, h + 0.005, 0.84, h + 0.075, 0.02), Paint()..color = const Color(0xFFF6F0CF)));
    pen.box(0.12, 0.12, 0.88, 0.88, h + 0.1, h + 0.12, shade(f, -0.2));
  }

  /// Musikbox mit rundem Kopf, Plattenteller hinter Glas und Lautsprecher.
  void _jukebox(IsoPen pen) {
    const holz = Color(0xFF5B2A1C), rosa = Color(0xFFFF6FB2), gelb = Color(0xFFFFC65A);
    pen.box(0.1, 0.2, 0.9, 0.68, 0, 0.86, holz);
    // Rundes Haupt: viele schmale Scheiben ergeben den Bogen nach hinten.
    Path bogen(double d) => Path()
      ..moveTo(0.1 + d, 0.0 + d)
      ..lineTo(0.1 + d, 0.86)
      ..cubicTo(0.1 + d, 1.14 - d * 0.4, 0.28, 1.27 - d, 0.5, 1.27 - d)
      ..cubicTo(0.72, 1.27 - d, 0.9 - d, 1.14 - d * 0.4, 0.9 - d, 0.86)
      ..lineTo(0.9 - d, 0.0 + d)
      ..close();
    for (var i = 0; i <= 14; i++) {
      final v = 0.2 + i * 0.48 / 14;
      pen.onFront(v, () => pen.c.drawPath(bogen(0), Paint()..color = shade(holz, i == 14 ? 0 : -0.05 + 0.18 * (i / 14))));
    }
    pen.onFront(0.68, () {
      final c = pen.c;
      c.drawPath(bogen(0), Paint()..shader = Gradient.linear(const Offset(0.1, 0), const Offset(0.9, 0), [shade(holz, 0.12), shade(holz, -0.15)]));
      // Leuchtröhren in zwei Farben
      c.drawPath(bogen(0.055), _strich(rosa, 0.07));
      c.drawPath(bogen(0.055), _strich(mix(rosa, _white, 0.6), 0.025));
      c.drawPath(bogen(0.125), _strich(gelb, 0.045));
      c.drawPath(bogen(0.125), _strich(mix(gelb, _white, 0.6), 0.016));
      // Fenster mit Plattenteller und Reihe von Platten
      final glas = Path()
        ..moveTo(0.25, 0.68)
        ..lineTo(0.25, 0.86)
        ..cubicTo(0.26, 1.02, 0.38, 1.1, 0.5, 1.1)
        ..cubicTo(0.62, 1.1, 0.74, 1.02, 0.75, 0.86)
        ..lineTo(0.75, 0.68)
        ..close();
      c.drawPath(glas, Paint()..shader = Gradient.linear(const Offset(0, 1.1), const Offset(0, 0.68), const [Color(0xFF2D2140), Color(0xFF7A3C5A)]));
      c.drawOval(const Rect.fromLTRB(0.33, 0.72, 0.67, 0.86), Paint()..color = const Color(0xFF0F0F12));
      c.drawOval(const Rect.fromLTRB(0.45, 0.765, 0.55, 0.815), Paint()..color = const Color(0xFFD9473A));
      c.drawLine(const Offset(0.69, 0.92), const Offset(0.57, 0.8), _strich(_chrom, 0.018));
      // Tasten
      c.drawRect(const Rect.fromLTRB(0.23, 0.58, 0.77, 0.655), Paint()..color = _chrom);
      for (var i = 0; i < 9; i++) {
        c.drawRect(Rect.fromLTRB(0.25 + i * 0.057, 0.595, 0.29 + i * 0.057, 0.64), Paint()..color = i.isEven ? const Color(0xFFF2EBDD) : const Color(0xFFC94A3E));
      }
      // Lautsprecher mit Strahlen
      c.drawRRect(_rund(0.25, 0.14, 0.75, 0.53, 0.06), Paint()..color = const Color(0xFF2A1410));
      for (var i = 0; i < 9; i++) {
        final a = math.pi * (i + 0.5) / 9;
        c.drawLine(const Offset(0.5, 0.16), Offset(0.5 + math.cos(a) * 0.23, 0.16 + math.sin(a) * 0.34), _strich(i.isEven ? _brass : _chrom, 0.016));
      }
      c.drawRRect(_rund(0.25, 0.14, 0.75, 0.53, 0.06), _strich(_chrom, 0.022));
      c.drawRect(const Rect.fromLTRB(0.12, 0.02, 0.88, 0.08), Paint()..color = _chrom);
    });
  }

  /// Liege am Beckenrand: Aluminiumrahmen, gestreifte Auflage, Handtuch.
  void _sonnenliege(IsoPen pen, Rng rng) {
    const alu = Color(0xFFD5DADD);
    final stoff = rng.chance(0.5) ? const Color(0xFF3FA7B8) : const Color(0xFFE37B52);
    _beine(pen, 0.24, 0.1, 0.72, 0.9, 0.18, alu, 0.035);
    pen.box(0.22, 0.08, 0.27, 0.36, 0.17, 0.2, alu);
    pen.box(0.73, 0.08, 0.78, 0.36, 0.17, 0.2, alu);
    pen.box(0.22, 0.36, 0.78, 0.98, 0.17, 0.2, alu);
    pen.box(0.24, 0.36, 0.76, 0.97, 0.2, 0.25, stoff);
    for (final u in const [0.34, 0.5, 0.66]) {
      pen.topRect(u - 0.035, 0.36, u + 0.035, 0.97, 0.251, pen.fill(const Color(0xFFF4EFE2)));
    }
    // Hochgestelltes Kopfteil
    final kopf = [pen.p(0.24, 0.38, 0.22), pen.p(0.76, 0.38, 0.22), pen.p(0.76, 0.08, 0.44), pen.p(0.24, 0.08, 0.44)];
    pen.poly(kopf, pen.fill(shade(stoff, 0.06)));
    for (final u in const [0.34, 0.5, 0.66]) {
      pen.poly([pen.p(u - 0.035, 0.38, 0.222), pen.p(u + 0.035, 0.38, 0.222), pen.p(u + 0.035, 0.08, 0.442), pen.p(u - 0.035, 0.08, 0.442)], pen.fill(const Color(0xFFF4EFE2)));
    }
    final s = pen.sideU(0.24, 0.76);
    pen.poly([pen.p(s, 0.38, 0.17), pen.p(s, 0.38, 0.22), pen.p(s, 0.08, 0.44), pen.p(s, 0.08, 0.39)], pen.fill(shade(stoff, -0.3)));
    if (rng.chance(0.6)) {
      pen.cylinder(0.5, 0.86, 0.055, 0.25, 0.27, const Color(0xFFF2D06A));
      pen.box(0.3, 0.7, 0.7, 0.82, 0.25, 0.31, const Color(0xFFF7F3EA));
    }
  }

  /// Rollcontainer mit zwei Deckeln und Rippen im Blech.
  void _muellcontainer(IsoPen pen, Color f) {
    for (final (u, v) in const [(0.12, 0.24), (0.84, 0.24), (0.12, 0.82), (0.84, 0.82)]) {
      pen.cylinder(u + 0.02, v, 0.035, 0, 0.07, _dunkel);
    }
    pen.box(0.03, 0.16, 0.97, 0.88, 0.06, 0.6, f, edge: withAlpha(_white, 0.2));
    pen.onFront(0.88, () {
      final c = pen.c;
      for (final u in const [0.2, 0.4, 0.6, 0.8]) {
        c.drawRect(Rect.fromLTRB(u - 0.025, 0.12, u + 0.025, 0.52), Paint()..color = shade(f, 0.12));
        c.drawRect(Rect.fromLTRB(u + 0.025, 0.12, u + 0.04, 0.52), Paint()..color = shade(f, -0.35));
      }
      c.drawRect(const Rect.fromLTRB(0.03, 0.53, 0.97, 0.6), Paint()..color = shade(f, -0.18));
      // Rostfahnen
      for (final (u, l) in const [(0.12, 0.13), (0.5, 0.2), (0.88, 0.1)]) {
        c.drawRect(Rect.fromLTRB(u, 0.53 - l, u + 0.02, 0.53), Paint()..color = const Color(0x668A4A22));
      }
    });
    for (final (a, b, z) in const [(0.02, 0.49, 0.64), (0.51, 0.98, 0.66)]) {
      pen.part(a, 0.5, () {
        pen.box(a, 0.14, b, 0.9, 0.6, z, const Color(0xFF26302C), edge: withAlpha(_white, 0.22));
        pen.box(a + 0.16, 0.8, b - 0.16, 0.84, z, z + 0.025, const Color(0xFF3B4742));
      });
    }
    pen.flush();
  }

  void _aktenschrank(IsoPen pen) {
    const blech = Color(0xFF75807A);
    pen.box(0.16, 0.08, 0.84, 0.66, 0, 1.2, blech, edge: withAlpha(_white, 0.25));
    pen.onFront(0.66, () {
      final c = pen.c;
      for (var i = 0; i < 4; i++) {
        final z = 0.05 + i * 0.285;
        c.drawRect(Rect.fromLTRB(0.2, z, 0.8, z + 0.26), Paint()..shader = Gradient.linear(Offset(0, z + 0.26), Offset(0, z), [shade(blech, 0.16), shade(blech, -0.12)]));
        c.drawRect(Rect.fromLTRB(0.2, z, 0.8, z + 0.26), _strich(shade(blech, -0.5), 0.012));
        c.drawRect(Rect.fromLTRB(0.41, z + 0.16, 0.59, z + 0.22), Paint()..color = _papier);
        c.drawRect(Rect.fromLTRB(0.41, z + 0.16, 0.59, z + 0.22), _strich(_chrom, 0.012));
        c.drawRRect(_rund(0.42, z + 0.07, 0.58, z + 0.1, 0.01), Paint()..color = _chrom);
      }
      c.drawCircle(const Offset(0.76, 1.13), 0.016, Paint()..color = _brass);
    });
    // Ein Stapel Hefter obenauf
    pen.box(0.3, 0.2, 0.66, 0.48, 1.2, 1.225, const Color(0xFFC9B27A));
    pen.box(0.33, 0.22, 0.68, 0.5, 1.225, 1.245, const Color(0xFF9FB0A2));
  }

  /// Tresor mit Drehrad, Zahlenschloss und schweren Angeln.
  void _tresor(IsoPen pen, Color f) {
    pen.box(0.12, 0.08, 0.88, 0.7, 0, 0.05, _dunkel);
    pen.box(0.14, 0.1, 0.86, 0.68, 0.05, 0.96, f, edge: withAlpha(_white, 0.35));
    pen.onFront(0.68, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.2, 0.12, 0.8, 0.9), Paint()..shader = Gradient.linear(const Offset(0.2, 0.9), const Offset(0.8, 0.12), [shade(f, 0.22), shade(f, -0.22)]));
      c.drawRect(const Rect.fromLTRB(0.2, 0.12, 0.8, 0.9), _strich(shade(f, -0.55), 0.018));
      c.drawRect(const Rect.fromLTRB(0.235, 0.155, 0.765, 0.865), _strich(withAlpha(_brass, 0.8), 0.01));
      for (final z in const [0.24, 0.72]) {
        c.drawRRect(_rund(0.155, z, 0.215, z + 0.1, 0.015), Paint()..color = _chrom);
      }
      // Zahlenschloss
      c.drawCircle(const Offset(0.5, 0.7), 0.075, Paint()..color = _dunkel);
      c.drawCircle(const Offset(0.5, 0.7), 0.052, Paint()..color = _chrom);
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        c.drawLine(Offset(0.5 + math.cos(a) * 0.057, 0.7 + math.sin(a) * 0.057), Offset(0.5 + math.cos(a) * 0.07, 0.7 + math.sin(a) * 0.07), _strich(_white, 0.006));
      }
      c.drawCircle(const Offset(0.5, 0.7), 0.02, Paint()..color = _dunkel);
      // Speichenrad
      const m = Offset(0.5, 0.42);
      for (var i = 0; i < 5; i++) {
        final a = 0.3 + i * math.pi * 2 / 5;
        c.drawLine(m, m + Offset(math.cos(a), math.sin(a)) * 0.135, _strich(_chrom, 0.024));
      }
      c.drawCircle(m, 0.115, _strich(shade(_chrom, -0.1), 0.026));
      c.drawCircle(m, 0.035, Paint()..color = _brass);
    });
  }

  /// Offener Schrank mit gefalteten Laken und Handtüchern.
  void _waescheregal(IsoPen pen, Rng rng) {
    const farben = [Color(0xFFF3F0E8), Color(0xFFE6DCC8), Color(0xFFB9D5D3), Color(0xFFF0C9B8), Color(0xFFDDE3EA)];
    _regal(pen, 1.3, 4, mix(pal.wood, _white, 0.22), (c, z, h, i) {
      for (final u in const [0.12, 0.4, 0.67]) {
        final n = 3 + rng.nextInt(3);
        final f = farben[rng.nextInt(farben.length)];
        for (var k = 0; k < n; k++) {
          final r = _rund(u, z + k * 0.04, u + 0.23, z + 0.038 + k * 0.04, 0.018);
          c.drawRRect(r, Paint()..color = shade(f, k.isEven ? -0.03 : -0.12));
          c.drawLine(Offset(u + 0.03, z + 0.02 + k * 0.04), Offset(u + 0.2, z + 0.02 + k * 0.04), _strich(withAlpha(shade(f, -0.4), 0.45), 0.006));
        }
      }
    });
  }

  /// Regal voller Kassetten: schmale, bunte Rücken in vielen Reihen.
  void _kassettenregal(IsoPen pen, Rng rng) {
    const farben = [Color(0xFFE86AA6), Color(0xFF3BB6C4), Color(0xFFF2C14E), Color(0xFFEDE6D6), Color(0xFF5A4FA3), Color(0xFFDF6B45), Color(0xFF2A2B33)];
    _regal(pen, 1.3, 6, pal.darkWood, (c, z, h, i) {
      var u = 0.1;
      while (u < 0.88) {
        if (rng.chance(0.07)) {
          // eine liegende Kassette mit zwei Spulen
          c.drawRRect(_rund(u, z, u + 0.14, z + 0.085, 0.01), Paint()..color = const Color(0xFF2A2B33));
          c.drawRect(Rect.fromLTRB(u + 0.02, z + 0.03, u + 0.12, z + 0.07), Paint()..color = farben[rng.nextInt(4)]);
          for (final d in const [0.045, 0.095]) {
            c.drawCircle(Offset(u + d, z + 0.045), 0.013, Paint()..color = _white);
          }
          u += 0.16;
          continue;
        }
        final f = farben[rng.nextInt(farben.length)];
        c.drawRect(Rect.fromLTRB(u, z, u + 0.027, z + 0.14), Paint()..color = f);
        c.drawRect(Rect.fromLTRB(u, z + 0.05, u + 0.027, z + 0.1), Paint()..color = withAlpha(_white, 0.35));
        u += 0.031;
      }
    });
  }

  /// Waschmaschine oder Trockner: weißes Blech, Bullauge, Drehknopf.
  void _waschmaschine(IsoPen pen, {required bool trockner}) {
    pen.box(0.1, 0.1, 0.9, 0.78, 0, 0.03, _dunkel);
    pen.box(0.08, 0.08, 0.92, 0.8, 0.03, 0.74, _weissBlech, edge: withAlpha(_white, 0.6));
    pen.onFront(0.8, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.08, 0.6, 0.92, 0.74), Paint()..color = trockner ? const Color(0xFFC9B48C) : const Color(0xFF9FB7C2));
      for (final u in trockner ? const [0.72, 0.82] : const [0.8]) {
        c.drawCircle(Offset(u, 0.67), 0.038, Paint()..color = _chrom);
        c.drawLine(Offset(u, 0.67), Offset(u + 0.018, 0.692), _strich(_dunkel, 0.01));
      }
      if (!trockner) c.drawRRect(_rund(0.13, 0.63, 0.34, 0.71, 0.01), Paint()..color = shade(_weissBlech, -0.06));
      for (var i = 0; i < 3; i++) {
        c.drawCircle(Offset(0.46 + i * 0.06, 0.67), 0.012, Paint()..color = [const Color(0xFF6CC27A), const Color(0xFFE4B23C), const Color(0xFFD9473A)][i]);
      }
      const m = Offset(0.5, 0.32);
      final r = trockner ? 0.21 : 0.225;
      c.drawCircle(m, r, Paint()..color = trockner ? shade(_weissBlech, -0.12) : _chrom);
      c.drawCircle(m, r - 0.04, Paint()..color = const Color(0xFF20262E));
      c.drawCircle(m.translate(0, -0.03), r - 0.08, Paint()..color = trockner ? const Color(0xFF463A34) : const Color(0xFF3F6C86));
      if (!trockner) {
        c.drawPath(
          Path()
            ..moveTo(0.36, 0.3)
            ..quadraticBezierTo(0.43, 0.36, 0.5, 0.31)
            ..quadraticBezierTo(0.57, 0.26, 0.64, 0.31)
            ..lineTo(0.6, 0.2)
            ..lineTo(0.4, 0.2)
            ..close(),
          Paint()..color = const Color(0xFFE9EEF0),
        );
      } else {
        c.drawCircle(const Offset(0.46, 0.25), 0.05, Paint()..color = const Color(0xFFE6D9C0));
        c.drawCircle(const Offset(0.55, 0.24), 0.045, Paint()..color = const Color(0xFFB9D5D3));
      }
      c.drawArc(Rect.fromCircle(center: m, radius: r - 0.075), 1.9, 1.0, false, _strich(withAlpha(_white, 0.55), 0.02));
      c.drawRRect(_rund(0.5 + r - 0.03, 0.28, 0.5 + r + 0.02, 0.37, 0.01), Paint()..color = _stahl);
    });
    if (trockner) {
      pen.box(0.26, 0.26, 0.7, 0.58, 0.74, 0.79, const Color(0xFFF3F0E8));
      pen.box(0.28, 0.28, 0.68, 0.56, 0.79, 0.83, const Color(0xFFB9D5D3));
    }
  }

  /// Bügelbrett auf Scherenbeinen, darauf das Eisen auf der Ferse.
  void _buegeltisch(IsoPen pen) {
    final bein = pen.stroke(_chrom, 1.8);
    for (final v in const [0.36, 0.64]) {
      pen.c.drawLine(pen.p(0.2, v, 0), pen.p(0.76, v, 0.42), bein);
      pen.c.drawLine(pen.p(0.8, v, 0), pen.p(0.24, v, 0.42), bein);
    }
    Path brett(double z) {
      final a = [pen.p(0.98, 0.3, z), pen.p(0.98, 0.7, z), pen.p(0.26, 0.74, z), pen.p(-0.02, 0.5, z), pen.p(0.26, 0.26, z)];
      return Path()
        ..moveTo(a[0].dx, a[0].dy)
        ..lineTo(a[1].dx, a[1].dy)
        ..lineTo(a[2].dx, a[2].dy)
        ..quadraticBezierTo(pen.p(0.04, 0.7, z).dx, pen.p(0.04, 0.7, z).dy, a[3].dx, a[3].dy)
        ..quadraticBezierTo(pen.p(0.04, 0.3, z).dx, pen.p(0.04, 0.3, z).dy, a[4].dx, a[4].dy)
        ..close();
    }

    pen.c.drawPath(brett(0.42), pen.fill(const Color(0xFF7E8C93)));
    pen.c.drawPath(brett(0.44), pen.fill(const Color(0xFF9DB2BA)));
    pen.c.drawPath(brett(0.46), pen.fill(const Color(0xFFD9E2E0)));
    for (var i = 0; i < 6; i++) {
      final u = 0.22 + i * 0.12;
      pen.c.drawLine(pen.p(u, 0.29, 0.461), pen.p(u, 0.71, 0.461), pen.stroke(const Color(0x559C6B7B), 0.8));
    }
    // Bügeleisen
    pen.box(0.66, 0.4, 0.86, 0.58, 0.46, 0.49, _chrom);
    pen.box(0.68, 0.42, 0.86, 0.56, 0.49, 0.55, const Color(0xFFB4473B));
    pen.c.drawLine(pen.p(0.7, 0.49, 0.6), pen.p(0.84, 0.49, 0.6), pen.stroke(_dunkel, 2.2));
    pen.c.drawLine(pen.p(0.83, 0.49, 0.55), pen.p(0.83, 0.49, 0.6), pen.stroke(_dunkel, 1.6));
    // gefaltetes Hemd
    pen.box(0.3, 0.38, 0.52, 0.62, 0.46, 0.5, const Color(0xFFF0EBDD));
    pen.c.drawLine(pen.p(0.41, 0.38, 0.501), pen.p(0.41, 0.62, 0.501), pen.stroke(const Color(0x88907F6A), 0.7));
  }

  void _nachttisch(IsoPen pen, Rng rng) {
    final holz = pal.wood;
    _beine(pen, 0.24, 0.22, 0.71, 0.72, 0.1, pal.darkWood);
    pen.box(0.22, 0.2, 0.78, 0.78, 0.1, 0.42, holz);
    pen.onFront(0.78, () {
      final c = pen.c;
      for (final z in const [0.13, 0.28]) {
        c.drawRect(Rect.fromLTRB(0.26, z, 0.74, z + 0.12), Paint()..color = shade(holz, 0.08));
        c.drawRect(Rect.fromLTRB(0.26, z, 0.74, z + 0.12), _strich(shade(holz, -0.5), 0.012));
        c.drawCircle(Offset(0.5, z + 0.06), 0.02, Paint()..color = _brass);
      }
    });
    pen.box(0.19, 0.17, 0.81, 0.81, 0.42, 0.46, shade(holz, 0.1), edge: withAlpha(shade(holz, 0.4), 0.6));
    if (rng.chance(0.6)) {
      // Telefon mit Hörer
      pen.box(0.3, 0.42, 0.52, 0.64, 0.46, 0.53, const Color(0xFFB9473D));
      pen.oval(0.41, 0.54, 0.531, 0.06, pen.fill(const Color(0xFFF2EBDD)));
      pen.oval(0.41, 0.54, 0.532, 0.03, pen.fill(const Color(0xFFB9473D)));
      pen.c.drawLine(pen.p(0.28, 0.42, 0.57), pen.p(0.54, 0.42, 0.57), pen.stroke(shade(const Color(0xFFB9473D), -0.25), 3));
    } else {
      pen.box(0.3, 0.36, 0.52, 0.56, 0.46, 0.5, const Color(0xFF3B5C70), south: _papier);
    }
    pen.cylinder(0.64, 0.34, 0.045, 0.46, 0.55, const Color(0xAACFE6F2), top: const Color(0xCCE8F4FA));
  }

  /// Theke der Rezeption: gestepptes Polster in Türkis, Messingleiste.
  void _empfangskorpus(IsoPen pen) {
    final f = mix(pal.accent, const Color(0xFF2F7D86), 0.65);
    pen.box(0.0, 0.16, 1.0, 0.78, 0, 0.06, _dunkel);
    pen.box(0.0, 0.12, 1.0, 0.82, 0.06, 0.55, f);
    pen.onFront(0.82, () {
      final c = pen.c;
      final naht = _strich(withAlpha(shade(f, -0.5), 0.8), 0.012);
      c.save();
      c.clipRect(const Rect.fromLTRB(0, 0.08, 1, 0.5));
      for (var i = -3; i < 6; i++) {
        c.drawLine(Offset(i * 0.25, 0.08), Offset(i * 0.25 + 0.42, 0.5), naht);
        c.drawLine(Offset(i * 0.25 + 0.42, 0.08), Offset(i * 0.25, 0.5), naht);
      }
      c.restore();
      for (final (u, z) in const [(0.21, 0.29), (0.46, 0.29), (0.71, 0.29), (0.96, 0.29), (0.085, 0.415), (0.335, 0.415), (0.585, 0.415), (0.835, 0.415), (0.085, 0.165), (0.335, 0.165), (0.585, 0.165), (0.835, 0.165)]) {
        c.drawCircle(Offset(u, z), 0.013, Paint()..color = _brass);
      }
      c.drawRect(const Rect.fromLTRB(0, 0.5, 1, 0.55), Paint()..color = _brass);
      c.drawRect(const Rect.fromLTRB(0, 0.06, 1, 0.085), Paint()..color = _brass);
    });
    final holz = pal.wood;
    pen.box(-0.01, 0.09, 1.01, 0.86, 0.55, 0.61, holz, edge: withAlpha(shade(holz, 0.5), 0.6));
  }

  void _empfangOben(IsoPen pen) {
    const z = 0.61;
    // Gästebuch, Tischglocke, Schlüssel mit Anhänger
    pen.poly(pen.topQuad(0.14, 0.34, 0.52, 0.66, z + 0.02), pen.fill(const Color(0xFF7A2430)));
    pen.poly(pen.topQuad(0.16, 0.36, 0.5, 0.64, z + 0.03), pen.fill(_papier));
    pen.c.drawLine(pen.p(0.33, 0.36, z + 0.031), pen.p(0.33, 0.64, z + 0.031), pen.stroke(const Color(0x886B5A44), 0.8));
    for (var i = 0; i < 4; i++) {
      pen.c.drawLine(pen.p(0.36, 0.42 + i * 0.055, z + 0.032), pen.p(0.47, 0.42 + i * 0.055, z + 0.032), pen.stroke(const Color(0x774A4A58), 0.6));
    }
    pen.cylinder(0.72, 0.62, 0.065, z, z + 0.015, _dunkel);
    pen.sphere(0.72, 0.62, z + 0.03, 0.055, _brass, squash: 0.75);
    pen.sphere(0.72, 0.62, z + 0.075, 0.012, _brass);
    pen.box(0.62, 0.26, 0.86, 0.4, z, z + 0.05, pal.darkWood);
    for (final u in const [0.67, 0.75, 0.82]) {
      pen.c.drawLine(pen.p(u, 0.38, z + 0.05), pen.p(u, 0.38, z + 0.12), pen.stroke(_brass, 1.2));
      pen.c.drawCircle(pen.p(u, 0.38, z + 0.14), 1.6, pen.fill(const Color(0xFFE86AA6)));
    }
  }

  void _faxgeraet(IsoPen pen) {
    const z = 0.61, beige = Color(0xFFCFC7B2);
    pen.box(0.2, 0.26, 0.74, 0.68, z, z + 0.1, beige, edge: withAlpha(_white, 0.4));
    pen.poly([pen.p(0.26, 0.4, z + 0.1), pen.p(0.62, 0.4, z + 0.1), pen.p(0.62, 0.28, z + 0.27), pen.p(0.26, 0.28, z + 0.27)], pen.fill(const Color(0xFFF6F2E6)));
    for (var i = 0; i < 4; i++) {
      pen.c.drawLine(pen.p(0.3, 0.385 - i * 0.024, z + 0.12 + i * 0.034), pen.p(0.5 + (i.isEven ? 0.07 : 0), 0.385 - i * 0.024, z + 0.12 + i * 0.034), pen.stroke(const Color(0x774A4A58), 0.7));
    }
    pen.topRect(0.24, 0.42, 0.7, 0.47, z + 0.101, pen.fill(_dunkel));
    for (var i = 0; i < 9; i++) {
      pen.oval(0.55 + (i % 3) * 0.055, 0.52 + (i ~/ 3) * 0.05, z + 0.102, 0.016, pen.fill(const Color(0xFF55584F)));
    }
    pen.c.drawLine(pen.p(0.25, 0.5, z + 0.14), pen.p(0.25, 0.66, z + 0.14), pen.stroke(const Color(0xFF3B3A35), 3.4));
    pen.topRect(0.34, 0.53, 0.5, 0.58, z + 0.102, pen.fill(const Color(0xFF9FD08C)));
    // Papierbahn, die vorn herauskommt
    pen.poly([pen.p(0.3, 0.68, z + 0.05), pen.p(0.58, 0.68, z + 0.05), pen.p(0.58, 0.84, z + 0.01), pen.p(0.3, 0.84, z + 0.01)], pen.fill(const Color(0xFFF6F2E6)));
  }

  /// Klinkenschrank: Reihen von Buchsen, ein paar Schnüre gesteckt.
  void _vermittlung(IsoPen pen) {
    const z = 0.61;
    final holz = pal.darkWood;
    pen.box(0.16, 0.2, 0.84, 0.4, z, z + 0.34, shade(holz, 0.1), edge: withAlpha(_brass, 0.4));
    pen.box(0.16, 0.4, 0.84, 0.62, z, z + 0.05, shade(holz, 0.18));
    pen.onFront(0.4, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.2, z + 0.06, 0.8, z + 0.3), Paint()..color = const Color(0xFF16171B));
      for (var r = 0; r < 4; r++) {
        for (var i = 0; i < 9; i++) {
          final o = Offset(0.24 + i * 0.065, z + 0.27 - r * 0.05);
          c.drawCircle(o, 0.014, Paint()..color = _brass);
          c.drawCircle(o, 0.007, Paint()..color = _black);
        }
      }
      for (final (a, b, za, f) in const [(0.305, 0.3, 0.22, Color(0xFFD9473A)), (0.5, 0.56, 0.17, Color(0xFF3BB6C4)), (0.695, 0.66, 0.27, Color(0xFFF2C14E))]) {
        c.drawPath(
          Path()
            ..moveTo(a, z + za)
            ..quadraticBezierTo((a + b) / 2 + 0.05, z + 0.02, b, z + 0.05),
          _strich(f, 0.014),
        );
      }
    });
    for (var i = 0; i < 6; i++) {
      pen.cylinder(0.24 + i * 0.1, 0.52, 0.014, z + 0.05, z + 0.09, i.isEven ? const Color(0xFFD9473A) : const Color(0xFFEDE6D6));
    }
  }

  /// Diner: Chrom, Rippen, rote Platte; darauf Milchshake, Kuchen, Serviette.
  void _dinertheke(IsoPen pen, Rng rng) {
    const rot = Color(0xFFB9363B);
    pen.box(0.0, 0.18, 1.0, 0.76, 0, 0.07, _dunkel);
    pen.box(0.0, 0.12, 1.0, 0.8, 0.07, 0.55, const Color(0xFF8FC9C6));
    pen.onFront(0.8, () {
      final c = pen.c;
      for (var i = 0; i < 10; i++) {
        final u = 0.05 + i * 0.1;
        c.drawRect(Rect.fromLTRB(u - 0.03, 0.12, u + 0.03, 0.44), Paint()..shader = Gradient.linear(Offset(u - 0.03, 0), Offset(u + 0.03, 0), [shade(_chrom, 0.35), shade(_chrom, -0.35)]));
      }
      c.drawRect(const Rect.fromLTRB(0, 0.46, 1, 0.55), Paint()..color = _chrom);
      c.drawRect(const Rect.fromLTRB(0, 0.49, 1, 0.52), Paint()..color = rot);
      c.drawRect(const Rect.fromLTRB(0, 0.07, 1, 0.1), Paint()..color = _chrom);
    });
    pen.box(-0.01, 0.08, 1.01, 0.86, 0.55, 0.61, rot, edge: withAlpha(_white, 0.55), south: _chrom);
    const z = 0.611;
    switch (rng.nextInt(3)) {
      case 0:
        // Tortenglocke mit Kirschkuchen
        pen.cylinder(0.56, 0.44, 0.04, z, z + 0.05, _chrom);
        pen.cylinder(0.56, 0.44, 0.17, z + 0.05, z + 0.065, _chrom);
        pen.cylinder(0.56, 0.44, 0.13, z + 0.065, z + 0.12, const Color(0xFFD9A35E), top: const Color(0xFF9E2A34));
        pen.sphere(0.56, 0.44, z + 0.14, 0.155, const Color(0x44D7EEF4), squash: 0.95);
        pen.sphere(0.56, 0.44, z + 0.29, 0.018, _chrom);
      case 1:
        // Milchshake mit Strohhalm, Serviettenspender
        pen.cylinder(0.36, 0.46, 0.045, z, z + 0.17, const Color(0xFFF0B9C6), rTop: 0.065, top: const Color(0xFFFFF6EE));
        pen.sphere(0.36, 0.46, z + 0.2, 0.05, const Color(0xFFFFF6EE), squash: 0.7);
        pen.c.drawCircle(pen.p(0.36, 0.46, z + 0.25), 1.3, pen.fill(const Color(0xFFC4282F)));
        pen.c.drawLine(pen.p(0.38, 0.46, z + 0.18), pen.p(0.43, 0.42, z + 0.34), pen.stroke(const Color(0xFFD9473A), 1.2));
        pen.box(0.58, 0.32, 0.76, 0.5, z, z + 0.15, _chrom, edge: withAlpha(_white, 0.6));
        pen.frontRect(0.62, 0.72, z + 0.03, z + 0.12, 0.501, pen.fill(const Color(0xFFF6F2E6)));
      default:
        // Teller mit Burger, Ketchup in der roten Spritztube
        pen.oval(0.42, 0.48, z + 0.004, 0.15, pen.fill(shade(pal.porcelain, -0.1)));
        pen.oval(0.42, 0.48, z + 0.01, 0.12, pen.fill(pal.porcelain));
        pen.cylinder(0.4, 0.47, 0.07, z + 0.01, z + 0.04, const Color(0xFFC98A45));
        pen.cylinder(0.4, 0.47, 0.075, z + 0.04, z + 0.055, const Color(0xFF6FA04A));
        pen.sphere(0.4, 0.47, z + 0.075, 0.072, const Color(0xFFD69A52), squash: 0.6);
        pen.cylinder(0.72, 0.36, 0.04, z, z + 0.11, const Color(0xFFC4282F), rTop: 0.032);
        pen.cylinder(0.72, 0.36, 0.012, z + 0.11, z + 0.16, const Color(0xFFF2EBDD), rTop: 0.004);
    }
  }

  void _anrufbeantworter(IsoPen pen) {
    const z = 0.5;
    pen.topRect(0.1, 0.48, 0.42, 0.78, z + 0.001, pen.fill(_papier));
    pen.box(0.5, 0.34, 0.84, 0.6, z, z + 0.07, const Color(0xFF3A3530), edge: withAlpha(_white, 0.25));
    pen.topRect(0.54, 0.38, 0.72, 0.5, z + 0.071, pen.fill(const Color(0xFF17161A)));
    for (final u in const [0.59, 0.67]) {
      pen.oval(u, 0.44, z + 0.072, 0.022, pen.fill(const Color(0xFFD8CDB4)));
    }
    for (var i = 0; i < 4; i++) {
      pen.topRect(0.54 + i * 0.07, 0.53, 0.59 + i * 0.07, 0.57, z + 0.071, pen.fill(i == 0 ? const Color(0xFFD9473A) : _chrom));
    }
    pen.c.drawCircle(pen.p(0.78, 0.42, z + 0.072), 1.4, pen.fill(const Color(0xFFFF5A48)));
    pen.box(0.18, 0.24, 0.42, 0.42, z, z + 0.06, const Color(0xFFE6DDC8));
    pen.c.drawLine(pen.p(0.17, 0.27, z + 0.1), pen.p(0.43, 0.27, z + 0.1), pen.stroke(const Color(0xFFD2C6AC), 3));
  }

  /// Stahlfass mit Sicken und losem Deckel, unten etwas Rost.
  void blechtonne(IsoPen pen, Color f) {
    const r = 0.27, h = 0.64;
    pen.cylinder(0.5, 0.5, r, 0, h, f, top: shade(f, -0.35));
    for (final z in const [0.03, 0.22, 0.42, 0.61]) {
      final feld = pen.groundOval(0.5, 0.5, z, r + 0.006);
      pen.c.drawArc(feld, 0, math.pi, false, pen.stroke(shade(f, -0.35), 1.8));
      pen.c.drawArc(feld.translate(0, -1), 0.1, math.pi - 0.2, false, pen.stroke(shade(f, 0.3), 0.8));
    }
    final o = pen.p(0.5, 0.5, 0.05);
    for (final (d, l) in const [(-0.7, 4.0), (0.1, 6.0), (0.6, 3.0)]) {
      pen.c.drawLine(o.translate(d * r * IsoPen.rx, 4), o.translate(d * r * IsoPen.rx, 4 - l), pen.stroke(const Color(0x998A4A22), 1.6));
    }
    pen.cylinder(0.52, 0.49, r + 0.02, h, h + 0.03, shade(f, 0.12), top: shade(f, 0.22));
    pen.oval(0.52, 0.49, h + 0.031, 0.18, pen.stroke(shade(f, -0.25), 0.9));
    pen.c.drawLine(pen.p(0.46, 0.49, h + 0.06), pen.p(0.58, 0.49, h + 0.06), pen.stroke(_chrom, 2));
  }

  /// Runder Schemel mit gepolstertem Sitz.
  void _schemel(IsoPen pen) {
    final bein = pen.stroke(pal.darkWood, 2.4);
    for (final (u, v) in const [(0.34, 0.36), (0.66, 0.36), (0.36, 0.66), (0.64, 0.66)]) {
      pen.c.drawLine(pen.p(u, v, 0), pen.p(0.5 + (u - 0.5) * 0.7, 0.5 + (v - 0.5) * 0.7, 0.28), bein);
    }
    pen.cylinder(0.5, 0.5, 0.2, 0.26, 0.3, pal.wood);
    pen.cylinder(0.5, 0.5, 0.2, 0.3, 0.36, mix(pal.fabric, pal.danger, 0.2), rTop: 0.18);
    pen.c.drawCircle(pen.p(0.5, 0.5, 0.362), 1.1, pen.fill(_brass));
  }

  /// Tragbarer Kassettenrekorder auf dem Klavier.
  void rekorder(IsoPen pen) {
    const z = 0.82, f = Color(0xFF4A4E57);
    pen.box(0.28, 0.2, 0.74, 0.36, z, z + 0.2, f, edge: withAlpha(_white, 0.35));
    pen.onFront(0.36, () {
      final c = pen.c;
      for (final u in const [0.37, 0.65]) {
        c.drawCircle(Offset(u, z + 0.09), 0.065, Paint()..color = _dunkel);
        c.drawCircle(Offset(u, z + 0.09), 0.065, _strich(_chrom, 0.012));
        c.drawCircle(Offset(u, z + 0.09), 0.02, Paint()..color = _stahl);
      }
      c.drawRect(const Rect.fromLTRB(0.45, z + 0.05, 0.57, z + 0.13), Paint()..color = _dunkel);
      for (final u in const [0.485, 0.535]) {
        c.drawCircle(Offset(u, z + 0.09), 0.014, Paint()..color = _white);
      }
      for (var i = 0; i < 5; i++) {
        c.drawRect(Rect.fromLTRB(0.42 + i * 0.037, z + 0.155, 0.447 + i * 0.037, z + 0.18), Paint()..color = i == 0 ? const Color(0xFFD9473A) : _chrom);
      }
    });
    pen.c.drawArc(Rect.fromCenter(center: pen.p(0.51, 0.28, z + 0.21), width: 16, height: 10), math.pi, math.pi, false, pen.stroke(_chrom, 1.4));
  }

  /// Das Lichtband der Jukebox wandert langsam um den Bogen.
  void jukeboxLicht(IsoPen pen, double t) {
    pen.onFront(0.682, () {
      final c = pen.c;
      final bogen = Path()
        ..moveTo(0.155, 0.12)
        ..lineTo(0.155, 0.86)
        ..cubicTo(0.155, 1.12, 0.3, 1.215, 0.5, 1.215)
        ..cubicTo(0.7, 1.215, 0.845, 1.12, 0.845, 0.86)
        ..lineTo(0.845, 0.12);
      final m = bogen.computeMetrics().first;
      const farben = [Color(0xFFFFE08A), Color(0xFF8AE6FF), Color(0xFFFFFFFF)];
      for (var i = 0; i < 3; i++) {
        final a = ((t * 0.12 + i / 3) % 1.0) * m.length;
        final stueck = m.extractPath(a, a + m.length * 0.13);
        c.drawPath(stueck, _strich(withAlpha(farben[i], 0.35), 0.08));
        c.drawPath(stueck, _strich(withAlpha(mix(farben[i], _white, 0.5), 0.95), 0.03));
      }
    });
  }

  /// Ziehbrunnen im Burghof: Steinring, Winde, Dach, daran die Laterne.
  /// Niedrige Laterne aus Gusseisen für die offene Plattform; das Licht sitzt
  /// so hoch wie bei der Stehlampe.
  void _bahnlaterne(IsoPen pen) {
    const eisen = Color(0xFF2A2F39);
    pen.oval(0.5, 0.5, 0, 0.17, pen.fill(withAlpha(_black, 0.35)));
    pen.cylinder(0.5, 0.5, 0.12, 0, 0.06, eisen);
    pen.cylinder(0.5, 0.5, 0.08, 0.06, 0.16, eisen, rTop: 0.04);
    pen.cylinder(0.5, 0.5, 0.032, 0.16, 0.98, eisen);
    for (final z in const [0.2, 0.56, 0.94]) {
      pen.sphere(0.5, 0.5, z, 0.05, z == 0.56 ? _brass : eisen, squash: 0.7);
    }
    pen.box(0.4, 0.4, 0.6, 0.6, 0.98, 1.03, eisen);
    pen.box(0.38, 0.38, 0.62, 0.62, 1.03, 1.29, mix(pal.light, const Color(0xFFFFE9BE), 0.5), edge: eisen);
    for (final (u, v) in const [(0.38, 0.62), (0.62, 0.62), (0.62, 0.38), (0.5, 0.62), (0.62, 0.5)]) {
      pen.c.drawLine(pen.p(u, v, 1.03), pen.p(u, v, 1.29), pen.stroke(eisen, u == 0.5 || v == 0.5 ? 0.8 : 1.3));
    }
    pen.cylinder(0.5, 0.5, 0.18, 1.29, 1.33, eisen);
    pen.cylinder(0.5, 0.5, 0.15, 1.33, 1.42, eisen, rTop: 0.03);
    pen.sphere(0.5, 0.5, 1.45, 0.028, _brass);
  }

  void _ziehbrunnen(IsoPen pen, {bool laterne = true}) {
    const stein = Color(0xFF8A857C), holz = Color(0xFF6A4A2E);
    pen.oval(0.5, 0.5, 0, 0.5, pen.fill(withAlpha(_black, 0.3)));
    pen.cylinder(0.5, 0.5, 0.42, 0, 0.42, stein);
    final u = pen.p(0.5, 0.5, 0), fuge = pen.stroke(withAlpha(shade(stein, -0.6), 0.6), 0.8);
    for (var r = 0; r < 4; r++) {
      final z = r * 0.105;
      pen.c.drawArc(pen.groundOval(0.5, 0.5, z, 0.42), 0, math.pi, false, fuge);
      for (var i = 0; i < 8; i++) {
        final a = math.pi * (i + (r.isOdd ? 0.75 : 0.25)) / 8;
        final o = Offset(math.cos(a) * 0.42 * IsoPen.rx, math.sin(a) * 0.42 * IsoPen.ry);
        pen.c.drawLine(u + o + Offset(0, -z * Iso.unitZ), u + o + Offset(0, -(z + 0.105) * Iso.unitZ), fuge);
      }
    }
    // hinterer Pfosten, Öffnung, Winde
    pen.oval(0.5, 0.5, 0.421, 0.42, pen.fill(shade(stein, 0.2)));
    pen.oval(0.5, 0.5, 0.422, 0.3, pen.fill(const Color(0xFF0E1216)));
    pen.c.drawArc(pen.groundOval(0.5, 0.5, 0.422, 0.3), math.pi, math.pi, false, pen.stroke(shade(stein, -0.4), 1.6));
    pen.box(0.1, 0.47, 0.17, 0.54, 0.4, 1.24, holz);
    pen.c.drawLine(pen.p(0.14, 0.5, 0.86), pen.p(0.86, 0.5, 0.86), pen.stroke(shade(holz, 0.15), 5));
    for (var i = 0; i < 6; i++) {
      pen.c.drawLine(pen.p(0.4 + i * 0.035, 0.5, 0.81), pen.p(0.41 + i * 0.035, 0.5, 0.91), pen.stroke(const Color(0xFFC9B48C), 1.3));
    }
    pen.c.drawLine(pen.p(0.5, 0.5, 0.83), pen.p(0.5, 0.5, 0.56), pen.stroke(const Color(0xFFC9B48C), 1));
    pen.cylinder(0.5, 0.5, 0.07, 0.44, 0.57, shade(holz, 0.2), rTop: 0.09, top: _dunkel);
    pen.box(0.83, 0.47, 0.9, 0.54, 0.4, 1.24, holz);
    pen.c.drawLine(pen.p(0.92, 0.5, 0.86), pen.p(0.92, 0.5, 0.72), pen.stroke(_dunkel, 1.8));
    // Laterne am vorderen Pfosten
    if (laterne) {
      final l = pen.p(0.5, 0.62, 1.06);
      pen.c.drawCircle(l, 11, Paint()..shader = Gradient.radial(l, 11, const [Color(0x88FFE2A8), Color(0x00FFE2A8)]));
      pen.cylinder(0.5, 0.62, 0.05, 0.98, 1.12, const Color(0xFFFFEBC0), top: _dunkel);
      pen.cylinder(0.5, 0.62, 0.065, 1.12, 1.17, _dunkel, rTop: 0.02);
    }
    // Satteldach mit Schindeln
    final hinten = [pen.p(0.02, 0.5, 1.5), pen.p(0.98, 0.5, 1.5), pen.p(0.98, 0.14, 1.2), pen.p(0.02, 0.14, 1.2)];
    final vorn = [pen.p(0.02, 0.5, 1.5), pen.p(0.98, 0.5, 1.5), pen.p(0.98, 0.86, 1.2), pen.p(0.02, 0.86, 1.2)];
    pen.poly(hinten, pen.fill(shade(holz, -0.3)));
    final s = pen.sideU(0.02, 0.98);
    pen.poly([pen.p(s, 0.5, 1.5), pen.p(s, 0.86, 1.2), pen.p(s, 0.14, 1.2)], pen.fill(shade(holz, -0.45)));
    pen.poly(vorn, pen.fill(shade(holz, 0.08)));
    final reihe = pen.stroke(withAlpha(shade(holz, -0.6), 0.7), 0.8);
    for (var i = 1; i < 5; i++) {
      final k = i / 5;
      pen.c.drawLine(pen.p(0.02, 0.5 + 0.36 * k, 1.5 - 0.3 * k), pen.p(0.98, 0.5 + 0.36 * k, 1.5 - 0.3 * k), reihe);
      for (var j = 0; j < 9; j++) {
        final a = 0.02 + (j + (i.isOdd ? 0.5 : 0)) * 0.107;
        if (a > 0.98) continue;
        pen.c.drawLine(pen.p(a, 0.5 + 0.36 * k, 1.5 - 0.3 * k), pen.p(a, 0.5 + 0.36 * (k - 0.2), 1.5 - 0.3 * (k - 0.2)), reihe);
      }
    }
    pen.c.drawLine(vorn[0], vorn[1], pen.stroke(shade(holz, 0.3), 1.8));
    pen.c.drawLine(vorn[2], vorn[3], pen.stroke(shade(holz, -0.4), 1.2));
  }

  // --- Zug -------------------------------------------------------------------

  /// Sortierpult: Fächer voller Briefe, davor ein offener Postsack.
  void _sortierpult(IsoPen pen, Rng rng) {
    final holz = mix(pal.wood, const Color(0xFF6A6F66), 0.2);
    pen.box(0.0, 0.12, 1.0, 0.8, 0, 0.55, holz);
    pen.onFront(0.8, () {
      final c = pen.c;
      for (final u in const [0.04, 0.36, 0.68]) {
        c.drawRect(Rect.fromLTRB(u, 0.08, u + 0.28, 0.5), Paint()..color = shade(holz, 0.07));
        c.drawRect(Rect.fromLTRB(u, 0.08, u + 0.28, 0.5), _strich(shade(holz, -0.5), 0.012));
        c.drawRRect(_rund(u + 0.1, 0.4, u + 0.18, 0.43, 0.01), Paint()..color = _brass);
      }
    });
    pen.box(-0.01, 0.1, 1.01, 0.84, 0.55, 0.61, shade(holz, 0.12), edge: withAlpha(shade(holz, 0.5), 0.6));
    pen.box(0.04, 0.12, 0.96, 0.4, 0.61, 1.0, shade(holz, -0.05));
    pen.onFront(0.4, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.07, 0.64, 0.93, 0.97), Paint()..color = shade(holz, -0.6));
      const post = [Color(0xFFEDE6D2), Color(0xFFD9C9A2), Color(0xFFC9D3D9), Color(0xFFE6D5C5)];
      for (var r = 0; r < 2; r++) {
        for (var i = 0; i < 6; i++) {
          final u = 0.075 + i * 0.142, z = 0.645 + r * 0.165;
          for (var k = 0; k < 2 + rng.nextInt(4); k++) {
            c.drawRect(Rect.fromLTRB(u + 0.012 + k * 0.02, z, u + 0.028 + k * 0.02, z + 0.08 + rng.nextDouble() * 0.05), Paint()..color = post[rng.nextInt(4)]);
          }
        }
      }
      final brett = Paint()..color = shade(holz, 0.15);
      c.drawRect(const Rect.fromLTRB(0.07, 0.8, 0.93, 0.812), brett);
      for (var i = 1; i < 6; i++) {
        c.drawRect(Rect.fromLTRB(0.065 + i * 0.143, 0.64, 0.077 + i * 0.143, 0.97), brett);
      }
    });
    // Bündel Briefe mit Schnur
    pen.box(0.2, 0.52, 0.42, 0.72, 0.61, 0.66, const Color(0xFFEDE6D2));
    pen.topRect(0.3, 0.52, 0.32, 0.72, 0.661, pen.fill(const Color(0xFF9A5B3A)));
    pen.box(0.56, 0.54, 0.76, 0.68, 0.61, 0.64, const Color(0xFFC9D3D9));
  }

  /// Hochkant stehender Schrankkoffer, einen Spalt offen: links Kleider,
  /// rechts Schubfächer.
  void _schrankkoffer(IsoPen pen, Rng rng) {
    const leder = Color(0xFF6B3E26), innen = Color(0xFF8C5F63);
    pen.box(0.06, 0.2, 0.94, 0.7, 0.03, 1.22, leder);
    pen.onFront(0.7, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.1, 0.07, 0.49, 1.18), Paint()..color = shade(innen, -0.45));
      c.drawRect(const Rect.fromLTRB(0.51, 0.07, 0.9, 1.18), Paint()..color = shade(innen, -0.2));
      // Kleider an der Stange
      c.drawLine(const Offset(0.11, 1.1), const Offset(0.48, 1.1), _strich(_brass, 0.018));
      const kleider = [Color(0xFF2F4A5A), Color(0xFF8A2F3A), Color(0xFFD8C8A4), Color(0xFF3D3A4A), Color(0xFF55704F)];
      for (var i = 0; i < 5; i++) {
        final u = 0.12 + i * 0.07;
        final l = 0.28 + rng.nextDouble() * 0.2;
        c.drawPath(Path()..addPolygon([Offset(u + 0.03, 1.08), Offset(u + 0.065, 1.02), Offset(u + 0.075, l), Offset(u - 0.01, l), Offset(u, 1.02)], true), Paint()..color = kleider[i]);
        c.drawLine(Offset(u + 0.03, 1.0), Offset(u + 0.03, l + 0.03), _strich(withAlpha(_black, 0.3), 0.01));
      }
      for (var i = 0; i < 4; i++) {
        final z = 0.09 + i * 0.27;
        c.drawRect(Rect.fromLTRB(0.53, z, 0.88, z + 0.24), Paint()..color = shade(innen, i.isEven ? 0.02 : 0.1));
        c.drawRect(Rect.fromLTRB(0.53, z, 0.88, z + 0.24), _strich(shade(innen, -0.5), 0.01));
        c.drawRRect(_rund(0.66, z + 0.1, 0.75, z + 0.13, 0.01), Paint()..color = _brass);
      }
      c.drawLine(const Offset(0.5, 0.04), const Offset(0.5, 1.21), _strich(_brass, 0.022));
      c.drawRect(const Rect.fromLTRB(0.06, 0.03, 0.94, 1.22), _strich(shade(leder, 0.2), 0.03));
      for (final (u, z) in const [(0.09, 0.06), (0.91, 0.06), (0.09, 1.19), (0.91, 1.19)]) {
        c.drawCircle(Offset(u, z), 0.035, Paint()..color = _brass);
      }
    });
    pen.box(0.05, 0.19, 0.95, 0.71, 1.2, 1.24, shade(leder, 0.15), edge: withAlpha(_brass, 0.7));
  }

  /// Schwerer Überseekoffer: gewölbter Deckel, Holzleisten, Messingecken.
  void _ueberseekoffer(IsoPen pen) {
    const f = Color(0xFF3E4F48), leiste = Color(0xFF9A6C3E);
    // Deckelprofil: steigt nach hinten an, liegt oben flach und fällt wieder.
    const profil = [(0.83, 0.36), (0.83, 0.42), (0.76, 0.48), (0.62, 0.515), (0.4, 0.515), (0.26, 0.48), (0.19, 0.42)];
    pen.box(0.04, 0.19, 0.96, 0.83, 0.02, 0.34, f);
    final s = pen.sideU(0.04, 0.96);
    pen.poly([for (final (v, z) in profil) pen.p(s, v, z), pen.p(s, 0.19, 0.36)], pen.fill(shade(f, -0.3)));
    void bahn(double u0, double u1, Color col, double hoch) {
      pen.poly([pen.p(u0, 0.83, 0.02), pen.p(u1, 0.83, 0.02), pen.p(u1, 0.83, 0.42), pen.p(u0, 0.83, 0.42)], pen.fill(shade(col, -0.05)));
      for (var i = 1; i < profil.length - 1; i++) {
        final (v0, z0) = profil[i];
        final (v1, z1) = profil[i + 1];
        pen.poly([pen.p(u0, v0, z0 + hoch), pen.p(u1, v0, z0 + hoch), pen.p(u1, v1, z1 + hoch), pen.p(u0, v1, z1 + hoch)], pen.fill(shade(col, const [0.0, 0.1, 0.2, 0.24, 0.1, -0.05][i])));
      }
    }

    bahn(0.04, 0.96, f, 0);
    for (final u in const [0.2, 0.73]) {
      bahn(u, u + 0.075, leiste, 0.004);
    }
    pen.onFront(0.83, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.04, 0.335, 0.96, 0.355), Paint()..color = _dunkel);
      c.drawRRect(_rund(0.44, 0.27, 0.56, 0.41, 0.015), Paint()..color = _brass);
      c.drawCircle(const Offset(0.5, 0.31), 0.014, Paint()..color = _dunkel);
      for (final (u, z) in const [(0.07, 0.05), (0.93, 0.05), (0.07, 0.4), (0.93, 0.4)]) {
        c.drawCircle(Offset(u, z), 0.034, Paint()..color = _brass);
      }
      // Aufkleber ferner Häfen, ohne Schrift
      c.drawOval(const Rect.fromLTRB(0.32, 0.1, 0.42, 0.21), Paint()..color = const Color(0xFFD9B55A));
      c.drawRect(const Rect.fromLTRB(0.6, 0.12, 0.7, 0.2), Paint()..color = const Color(0xFFB2574A));
      c.drawRect(const Rect.fromLTRB(0.6, 0.155, 0.7, 0.175), Paint()..color = const Color(0xFFEFE6CF));
    });
  }

  void _schreibmaschine(IsoPen pen) {
    const z = 0.45, eisen = Color(0xFF23262B);
    pen.box(0.28, 0.3, 0.74, 0.66, z, z + 0.05, eisen);
    pen.box(0.3, 0.3, 0.72, 0.46, z + 0.05, z + 0.14, shade(eisen, 0.08), edge: withAlpha(_white, 0.2));
    // Papier in der Walze
    pen.poly([pen.p(0.38, 0.37, z + 0.14), pen.p(0.64, 0.37, z + 0.14), pen.p(0.64, 0.33, z + 0.34), pen.p(0.38, 0.33, z + 0.34)], pen.fill(const Color(0xFFF4EFE0)));
    for (var i = 0; i < 3; i++) {
      pen.c.drawLine(pen.p(0.41, 0.34, z + 0.3 - i * 0.04), pen.p(i == 2 ? 0.52 : 0.61, 0.34, z + 0.3 - i * 0.04), pen.stroke(const Color(0x774A4A58), 0.7));
    }
    pen.c.drawLine(pen.p(0.24, 0.4, z + 0.16), pen.p(0.78, 0.4, z + 0.16), pen.stroke(const Color(0xFF3B3F46), 3.2));
    for (final u in const [0.24, 0.78]) {
      pen.c.drawCircle(pen.p(u, 0.4, z + 0.16), 2, pen.fill(_brass));
    }
    for (var r = 0; r < 3; r++) {
      for (var i = 0; i < 7; i++) {
        pen.oval(0.33 + i * 0.056 + r * 0.01, 0.5 + r * 0.055, z + 0.075 - r * 0.012, 0.018, pen.fill(const Color(0xFFE8E0CC)));
      }
    }
    // Stapel Blätter daneben
    pen.box(0.76, 0.54, 0.9, 0.78, z, z + 0.03, _papier);
  }

  /// Teeglas im Metallhalter, Zeitung und Zuckerdose.
  void _teeglas(IsoPen pen) {
    const z = 0.45;
    pen.poly(pen.topQuad(0.16, 0.5, 0.5, 0.8, z + 0.004), pen.fill(const Color(0xFFE2DCCB)));
    for (var i = 0; i < 5; i++) {
      pen.c.drawLine(pen.p(0.19, 0.55 + i * 0.05, z + 0.005), pen.p(i.isEven ? 0.46 : 0.4, 0.55 + i * 0.05, z + 0.005), pen.stroke(const Color(0x664A4A58), 0.8));
    }
    pen.oval(0.64, 0.5, z + 0.002, 0.09, pen.fill(pal.porcelain));
    pen.cylinder(0.64, 0.5, 0.045, z + 0.01, z + 0.15, const Color(0xCCB56A2C), top: const Color(0xFFC98440));
    pen.cylinder(0.64, 0.5, 0.05, z + 0.01, z + 0.075, _chrom, top: const Color(0x00000000));
    pen.c.drawArc(Rect.fromCenter(center: pen.p(0.7, 0.5, z + 0.05), width: 4, height: 4.6), -1.6, 3.2, false, pen.stroke(_chrom, 1.1));
    pen.cylinder(0.28, 0.3, 0.05, z, z + 0.07, pal.porcelain, rTop: 0.06, top: _white);
  }

  /// Gusseiserner Ofen mit Rohr; hinter dem Fenster brennt es.
  void _ofen(IsoPen pen) {
    const eisen = Color(0xFF2C2D31);
    pen.box(0.06, 0.1, 0.94, 0.86, 0, 0.03, const Color(0xFF7D6A55));
    pen.cylinder(0.5, 0.3, 0.07, 0.8, 1.62, shade(eisen, 0.06));
    pen.cylinder(0.5, 0.3, 0.085, 1.16, 1.2, _brass);
    _beine(pen, 0.2, 0.22, 0.74, 0.68, 0.12, eisen, 0.06);
    pen.box(0.16, 0.18, 0.84, 0.76, 0.12, 0.8, eisen, edge: withAlpha(_white, 0.22));
    pen.onFront(0.76, () {
      final c = pen.c;
      c.drawRRect(_rund(0.24, 0.3, 0.76, 0.7, 0.05), Paint()..color = shade(eisen, 0.14));
      c.drawRRect(_rund(0.24, 0.3, 0.76, 0.7, 0.05), _strich(_brass, 0.016));
      c.drawRRect(_rund(0.3, 0.37, 0.7, 0.64, 0.04), Paint()..shader = Gradient.linear(const Offset(0, 0.36), const Offset(0, 0.66), const [Color(0xFFFFA23A), Color(0xFF5A1C0A)]));
      c.drawRect(const Rect.fromLTRB(0.22, 0.17, 0.78, 0.25), Paint()..color = shade(eisen, 0.1));
      for (var i = 0; i < 7; i++) {
        c.drawRect(Rect.fromLTRB(0.26 + i * 0.07, 0.185, 0.29 + i * 0.07, 0.235), Paint()..color = const Color(0xFF6B2A12));
      }
      c.drawCircle(const Offset(0.8, 0.5), 0.025, Paint()..color = _brass);
    });
    pen.box(0.12, 0.14, 0.88, 0.8, 0.8, 0.85, shade(eisen, 0.12), edge: withAlpha(_brass, 0.6));
    // Kessel auf der Platte
    pen.sphere(0.66, 0.56, 0.93, 0.09, const Color(0xFFB8733F), squash: 0.85);
    pen.c.drawLine(pen.p(0.73, 0.56, 0.93), pen.p(0.81, 0.56, 1.0), pen.stroke(const Color(0xFFB8733F), 2));
    pen.c.drawArc(Rect.fromCenter(center: pen.p(0.66, 0.56, 1.0), width: 7, height: 7), math.pi, math.pi, false, pen.stroke(_dunkel, 1.2));
  }

  /// Glut hinter dem Ofenfenster.
  void ofenGlut(IsoPen pen, double t, int seed) {
    pen.onFront(0.762, () {
      final c = pen.c;
      c.save();
      c.clipRRect(_rund(0.3, 0.37, 0.7, 0.64, 0.04));
      for (var i = 0; i < 4; i++) {
        final u = 0.36 + i * 0.095;
        final h = 0.1 + 0.08 * (0.5 + 0.5 * math.sin(t * (6 + i) + i * 1.7 + seed));
        final s = math.sin(t * 5 + i) * 0.015;
        c.drawPath(
          Path()
            ..moveTo(u - 0.05, 0.37)
            ..quadraticBezierTo(u - 0.03, 0.4 + h * 0.5, u + s, 0.38 + h)
            ..quadraticBezierTo(u + 0.04, 0.4 + h * 0.4, u + 0.05, 0.37)
            ..close(),
          Paint()..shader = Gradient.linear(Offset(u, 0.37), Offset(u, 0.38 + h), const [Color(0xFFFFF0B0), Color(0xCCFF8A2A)]),
        );
      }
      c.restore();
      final stab = _strich(_dunkel, 0.012);
      for (final u in const [0.4, 0.5, 0.6]) {
        c.drawLine(Offset(u, 0.37), Offset(u, 0.64), stab);
      }
    });
  }

  // --- Herrenhaus ------------------------------------------------------------

  /// Sekretär: heruntergeklappte Platte, kleine Fächer, Messinglampe.
  void _sekretaer(IsoPen pen, Rng rng) {
    final holz = mix(pal.wood, const Color(0xFF6B2E1C), 0.35);
    pen.box(0.08, 0.1, 0.92, 0.56, 0, 0.5, holz);
    pen.onFront(0.56, () {
      final c = pen.c;
      for (final z in const [0.06, 0.2, 0.34]) {
        c.drawRect(Rect.fromLTRB(0.13, z, 0.87, z + 0.12), Paint()..color = shade(holz, 0.08));
        c.drawRect(Rect.fromLTRB(0.13, z, 0.87, z + 0.12), _strich(shade(holz, -0.5), 0.012));
        for (final u in const [0.32, 0.68]) {
          c.drawCircle(Offset(u, z + 0.06), 0.017, Paint()..color = _brass);
        }
      }
    });
    pen.box(0.08, 0.1, 0.92, 0.4, 0.5, 1.12, holz);
    pen.onFront(0.4, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.13, 0.53, 0.87, 1.06), Paint()..color = shade(holz, -0.55));
      final brett = Paint()..color = shade(holz, 0.18);
      for (final z in const [0.68, 0.86]) {
        c.drawRect(Rect.fromLTRB(0.13, z, 0.87, z + 0.014), brett);
      }
      for (final u in const [0.31, 0.49, 0.67]) {
        c.drawRect(Rect.fromLTRB(u, 0.53, u + 0.014, 1.06), brett);
      }
      for (var r = 0; r < 3; r++) {
        for (var i = 0; i < 4; i++) {
          final u = 0.145 + i * 0.182, z = 0.545 + r * 0.17;
          switch (rng.nextInt(3)) {
            case 0:
              for (var k = 0; k < 4; k++) {
                c.drawRect(Rect.fromLTRB(u, z + k * 0.02, u + 0.14, z + 0.015 + k * 0.02), Paint()..color = shade(_papier, -0.08 * k));
              }
            case 1:
              c.drawRect(Rect.fromLTRB(u, z, u + 0.15, z + 0.12), Paint()..color = shade(holz, 0.05));
              c.drawCircle(Offset(u + 0.075, z + 0.06), 0.013, Paint()..color = _brass);
            default:
              for (var k = 0; k < 5; k++) {
                c.drawRect(Rect.fromLTRB(u + k * 0.026, z, u + 0.02 + k * 0.026, z + 0.09 + 0.02 * (k % 2)), Paint()..color = [const Color(0xFF7A2430), const Color(0xFF2F4A3A), const Color(0xFFCFC2A2)][k % 3]);
              }
          }
        }
      }
    });
    pen.box(0.05, 0.08, 0.95, 0.44, 1.12, 1.17, shade(holz, 0.12), edge: withAlpha(_brass, 0.5));
    // Klappe als Schreibfläche
    pen.box(0.1, 0.42, 0.9, 0.86, 0.5, 0.53, shade(holz, 0.1), edge: withAlpha(shade(holz, 0.5), 0.6));
    pen.topRect(0.17, 0.48, 0.83, 0.82, 0.531, pen.fill(const Color(0xFF2E5B3E)));
    pen.topRect(0.32, 0.54, 0.6, 0.78, 0.533, pen.fill(_papier));
    pen.cylinder(0.72, 0.56, 0.028, 0.53, 0.575, _dunkel);
    pen.c.drawLine(pen.p(0.72, 0.56, 0.57), pen.p(0.79, 0.5, 0.7), pen.stroke(const Color(0xFFEDE6D6), 1.2));
    for (final v in const [0.48, 0.8]) {
      pen.c.drawLine(pen.p(0.93, 0.42, 0.72), pen.p(0.91, v, 0.53), pen.stroke(withAlpha(_brass, v > 0.7 ? 0.9 : 0), 0.9));
    }
  }

  /// Offener Kasten mit Reagenzgläsern, Mörser und einem Kolben.
  void _chemiekasten(IsoPen pen) {
    const z = 0.45, holz = Color(0xFF7A4B2A);
    // aufgeklappter Deckel hinten
    pen.box(0.2, 0.22, 0.76, 0.27, z, z + 0.26, holz);
    pen.onFront(0.27, () => pen.c.drawRect(const Rect.fromLTRB(0.23, z + 0.03, 0.73, z + 0.23), Paint()..color = const Color(0xFF55313A)));
    pen.box(0.2, 0.27, 0.76, 0.52, z, z + 0.09, holz, edge: withAlpha(_brass, 0.5));
    pen.topRect(0.23, 0.3, 0.73, 0.49, z + 0.091, pen.fill(const Color(0xFF3A2229)));
    const saft = [Color(0xFF66B7A2), Color(0xFFD9B23A), Color(0xFF6C8FD1), Color(0xFFC46A8A), Color(0xFF9CC25A), Color(0xFFE08A4A)];
    for (var i = 0; i < 6; i++) {
      final u = 0.275 + i * 0.082;
      pen.cylinder(u, 0.38, 0.02, z + 0.06, z + 0.13, saft[i]);
      pen.cylinder(u, 0.38, 0.021, z + 0.13, z + 0.19, const Color(0x88D7EEF4), top: const Color(0xCCEFF8FA));
    }
    // Rundkolben im Ring, Mörser mit Stößel
    pen.sphere(0.36, 0.68, z + 0.06, 0.07, const Color(0xAA9AD0C0));
    pen.cylinder(0.36, 0.68, 0.018, z + 0.11, z + 0.2, const Color(0x99D7EEF4), top: const Color(0xCCEFF8FA));
    pen.cylinder(0.64, 0.68, 0.05, z, z + 0.08, const Color(0xFFE6E1D6), rTop: 0.075, top: const Color(0xFF9C978B));
    pen.c.drawLine(pen.p(0.64, 0.68, z + 0.07), pen.p(0.73, 0.62, z + 0.18), pen.stroke(const Color(0xFFD8D2C4), 2.4));
  }

  /// Runder Spieltisch mit grünem Filz, Karten und Spielmarken.
  void _kartentisch(IsoPen pen) {
    final holz = pal.wood;
    pen.cylinder(0.5, 0.5, 0.2, 0, 0.05, pal.darkWood, rTop: 0.13);
    pen.cylinder(0.5, 0.5, 0.055, 0.05, 0.38, pal.darkWood);
    pen.cylinder(0.5, 0.5, 0.44, 0.37, 0.44, holz, top: shade(holz, 0.12));
    pen.oval(0.5, 0.5, 0.442, 0.37, pen.fill(const Color(0xFF23613F)));
    pen.oval(0.5, 0.5, 0.443, 0.37, pen.stroke(withAlpha(_brass, 0.7), 0.9));
    void karte(double u, double v, Color? rueck, Color zeichen) {
      pen.poly(pen.topQuad(u, v, u + 0.085, v + 0.12, 0.447), pen.fill(rueck ?? const Color(0xFFF6F1E4)));
      if (rueck == null) {
        pen.oval(u + 0.042, v + 0.06, 0.449, 0.017, pen.fill(zeichen));
      } else {
        pen.poly(pen.topQuad(u + 0.015, v + 0.02, u + 0.07, v + 0.1, 0.448), pen.stroke(withAlpha(_white, 0.6), 0.6));
      }
    }

    const rot = Color(0xFFC4282F);
    karte(0.36, 0.44, null, rot);
    karte(0.46, 0.44, null, _dunkel);
    karte(0.56, 0.44, null, rot);
    for (var i = 0; i < 3; i++) {
      karte(0.4 + i * 0.05, 0.68, const Color(0xFF8A2F3A), _dunkel);
      karte(0.42 + i * 0.05, 0.22, const Color(0xFF8A2F3A), _dunkel);
    }
    for (final (u, v, n, f) in const [(0.24, 0.52, 4, Color(0xFFD9B23A)), (0.29, 0.4, 2, Color(0xFFEDE6D6)), (0.74, 0.5, 5, Color(0xFF3B6AA0))]) {
      for (var i = 0; i < n; i++) {
        pen.cylinder(u, v, 0.028, 0.445 + i * 0.014, 0.457 + i * 0.014, i.isEven ? f : shade(f, -0.18));
      }
    }
  }

  /// Aufgeschlagenes Buch, Bücherstapel und grüne Leselampe (aus).
  void _buecherUndLampe(IsoPen pen) {
    const z = 0.45;
    pen.poly(pen.topQuad(0.28, 0.5, 0.64, 0.78, z + 0.008), pen.fill(const Color(0xFF5A3A28)));
    pen.poly([pen.p(0.3, 0.52, z + 0.03), pen.p(0.46, 0.52, z + 0.015), pen.p(0.46, 0.76, z + 0.015), pen.p(0.3, 0.76, z + 0.03)], pen.fill(shade(_papier, -0.06)));
    pen.poly([pen.p(0.46, 0.52, z + 0.015), pen.p(0.62, 0.52, z + 0.03), pen.p(0.62, 0.76, z + 0.03), pen.p(0.46, 0.76, z + 0.015)], pen.fill(_papier));
    for (var i = 0; i < 4; i++) {
      for (final u in const [0.33, 0.49]) {
        pen.c.drawLine(pen.p(u, 0.56 + i * 0.045, z + 0.03), pen.p(u + 0.1, 0.56 + i * 0.045, z + 0.03), pen.stroke(const Color(0x664A4A58), 0.6));
      }
    }
    for (final (i, f) in const [(0, Color(0xFF7A2430)), (1, Color(0xFF2F4A3A)), (2, Color(0xFF8C6A2C))]) {
      pen.box(0.2 + i * 0.012, 0.24, 0.42 - i * 0.01, 0.4, z + i * 0.04, z + 0.038 + i * 0.04, f, south: shade(_papier, -0.12));
    }
    pen.cylinder(0.72, 0.32, 0.06, z, z + 0.02, _brass);
    pen.cylinder(0.72, 0.32, 0.013, z + 0.02, z + 0.2, _brass);
    pen.cylinder(0.72, 0.32, 0.12, z + 0.18, z + 0.27, const Color(0xFF2F6B45), rTop: 0.06);
  }

  /// Niedrige Anrichte mit Silber: Tablett, Kanne, Leuchter.
  void _sideboard(IsoPen pen, Rng rng) {
    final holz = mix(pal.wood, const Color(0xFF6B2E1C), 0.25);
    _beine(pen, 0.05, 0.16, 0.89, 0.62, 0.12, shade(holz, -0.3), 0.06);
    pen.box(0.02, 0.12, 0.98, 0.7, 0.1, 0.56, holz);
    pen.onFront(0.7, () {
      final c = pen.c;
      for (final u in const [0.06, 0.37, 0.68]) {
        c.drawRect(Rect.fromLTRB(u, 0.14, u + 0.26, 0.4), Paint()..color = shade(holz, 0.06));
        c.drawRect(Rect.fromLTRB(u + 0.04, 0.18, u + 0.22, 0.36), Paint()..color = shade(holz, -0.14));
        c.drawRect(Rect.fromLTRB(u, 0.43, u + 0.26, 0.53), Paint()..color = shade(holz, 0.08));
        c.drawRect(Rect.fromLTRB(u, 0.43, u + 0.26, 0.53), _strich(shade(holz, -0.5), 0.01));
        c.drawRRect(_rund(u + 0.09, 0.47, u + 0.17, 0.49, 0.008), Paint()..color = _brass);
      }
    });
    pen.box(-0.01, 0.09, 1.01, 0.74, 0.56, 0.61, shade(holz, 0.14), edge: withAlpha(shade(holz, 0.5), 0.6));
    const silber = Color(0xFFC9CED2);
    pen.oval(0.42, 0.42, 0.613, 0.23, pen.fill(shade(silber, -0.25)));
    pen.oval(0.42, 0.42, 0.617, 0.2, pen.fill(shade(silber, 0.05)));
    pen.sphere(0.36, 0.38, 0.7, 0.075, silber, squash: 0.9);
    pen.c.drawLine(pen.p(0.42, 0.38, 0.7), pen.p(0.49, 0.38, 0.77), pen.stroke(silber, 1.8));
    pen.sphere(0.36, 0.38, 0.78, 0.018, shade(silber, -0.2));
    for (final (u, v) in const [(0.5, 0.48), (0.4, 0.54)]) {
      pen.cylinder(u, v, 0.028, 0.62, 0.67, pal.porcelain, rTop: 0.038, top: const Color(0xFF8A5A32));
    }
    for (final u in const [0.12, 0.88]) {
      pen.cylinder(u, 0.34, 0.05, 0.61, 0.63, silber);
      pen.cylinder(u, 0.34, 0.014, 0.63, 0.8, silber);
      pen.cylinder(u, 0.34, 0.02, 0.8, 0.94, const Color(0xFFEDE3C8));
    }
  }

  /// Vorratsregal: Einmachgläser, Säcke, Körbe; auf Wunsch mit einer Torte.
  void _vorratsregal(IsoPen pen, Rng rng, {bool torte = false}) {
    const eingemacht = [Color(0xFFC4553A), Color(0xFFD9A23A), Color(0xFF7E9A3C), Color(0xFF8A3A54), Color(0xFFE0C27A)];
    _regal(pen, 1.5, 4, mix(pal.wood, _white, 0.06), (c, z, h, i) {
      if (torte && i == 2) {
        // Zwei Stockwerke mit Sahnetupfen und Kirschen auf einer Platte
        c.drawRect(Rect.fromLTRB(0.26, z, 0.74, z + 0.02), Paint()..color = _chrom);
        c.drawRRect(_rund(0.3, z + 0.02, 0.7, z + 0.13, 0.02), Paint()..color = const Color(0xFFF6EBD9));
        c.drawRect(Rect.fromLTRB(0.3, z + 0.06, 0.7, z + 0.08), Paint()..color = const Color(0xFFC4553A));
        c.drawRRect(_rund(0.38, z + 0.13, 0.62, z + 0.22, 0.02), Paint()..color = const Color(0xFFFBF3E6));
        c.drawRect(Rect.fromLTRB(0.38, z + 0.165, 0.62, z + 0.18), Paint()..color = const Color(0xFFC4553A));
        for (var k = 0; k < 7; k++) {
          c.drawCircle(Offset(0.32 + k * 0.06, z + 0.135), 0.018, Paint()..color = _white);
        }
        for (var k = 0; k < 4; k++) {
          c.drawCircle(Offset(0.41 + k * 0.06, z + 0.235), 0.017, Paint()..color = const Color(0xFFB0283A));
        }
        return;
      }
      if (i == 0) {
        for (final (u, f) in const [(0.12, Color(0xFFC9B48C)), (0.4, Color(0xFFB59A6E)), (0.67, Color(0xFFD3C4A0))]) {
          c.drawPath(
            Path()
              ..moveTo(u, z)
              ..quadraticBezierTo(u - 0.01, z + 0.2, u + 0.08, z + 0.2)
              ..lineTo(u + 0.06, z + 0.25)
              ..lineTo(u + 0.16, z + 0.25)
              ..lineTo(u + 0.14, z + 0.2)
              ..quadraticBezierTo(u + 0.24, z + 0.2, u + 0.22, z)
              ..close(),
            Paint()..color = f,
          );
          c.drawLine(Offset(u + 0.075, z + 0.2), Offset(u + 0.145, z + 0.2), _strich(const Color(0xFF7A5A34), 0.014));
        }
        return;
      }
      var u = 0.12;
      while (u < 0.84) {
        if (rng.chance(0.2)) {
          // Korb mit Äpfeln
          for (var k = 0; k < 3; k++) {
            c.drawCircle(Offset(u + 0.045 + k * 0.05, z + 0.11), 0.032, Paint()..color = k == 1 ? const Color(0xFF9AAE45) : const Color(0xFFB9402F));
          }
          c.drawRRect(_rund(u, z, u + 0.19, z + 0.1, 0.02), Paint()..color = const Color(0xFF9C7344));
          for (var k = 1; k < 4; k++) {
            c.drawLine(Offset(u + 0.01, z + k * 0.025), Offset(u + 0.18, z + k * 0.025), _strich(const Color(0xFF6E4D28), 0.008));
          }
          u += 0.22;
          continue;
        }
        final f = eingemacht[rng.nextInt(eingemacht.length)];
        final g = 0.12 + rng.nextDouble() * 0.05;
        c.drawRRect(_rund(u, z, u + 0.095, z + g, 0.015), Paint()..color = f);
        c.drawRRect(_rund(u + 0.012, z + 0.02, u + 0.03, z + g - 0.02, 0.008), Paint()..color = withAlpha(_white, 0.35));
        c.drawRect(Rect.fromLTRB(u + 0.005, z + g, u + 0.09, z + g + 0.03), Paint()..color = const Color(0xFFC9B27A));
        c.drawRect(Rect.fromLTRB(u + 0.025, z + 0.04, u + 0.075, z + 0.085), Paint()..color = withAlpha(_papier, 0.85));
        u += 0.115;
      }
    });
  }

  void _geraetekiste(IsoPen pen, {bool offen = false}) {
    const holz = Color(0xFF7D6242);
    pen.box(0.06, 0.2, 0.94, 0.8, 0, 0.4, holz);
    pen.onFront(0.8, () {
      final c = pen.c;
      for (final z in const [0.13, 0.27]) {
        c.drawLine(Offset(0.06, z), Offset(0.94, z), _strich(shade(holz, -0.45), 0.014));
      }
      for (final u in const [0.16, 0.84]) {
        c.drawRect(Rect.fromLTRB(u - 0.035, 0, u + 0.035, 0.4), Paint()..color = shade(holz, -0.12));
        for (final z in const [0.06, 0.2, 0.34]) {
          c.drawCircle(Offset(u, z), 0.012, Paint()..color = _dunkel);
        }
      }
      c.drawRRect(_rund(0.45, 0.3, 0.55, 0.42, 0.012), Paint()..color = _stahl);
    });
    pen.box(0.03, 0.17, 0.97, 0.83, 0.4, 0.45, shade(holz, 0.12), edge: withAlpha(shade(holz, 0.5), 0.5));
    if (offen) return;
    // Gießkanne obenauf
    const zink = Color(0xFF8FA0A2);
    pen.cylinder(0.42, 0.48, 0.12, 0.45, 0.64, zink, top: _dunkel);
    pen.c.drawLine(pen.p(0.52, 0.48, 0.5), pen.p(0.76, 0.48, 0.7), pen.stroke(zink, 2.6));
    pen.sphere(0.77, 0.48, 0.71, 0.035, shade(zink, 0.1));
    pen.c.drawArc(Rect.fromCenter(center: pen.p(0.38, 0.48, 0.66), width: 11, height: 12), math.pi, math.pi, false, pen.stroke(shade(zink, -0.2), 1.6));
  }

  /// Eisschrank aus Eiche mit drei Türen und Messingbeschlägen.
  void _eisschrank(IsoPen pen) {
    const eiche = Color(0xFFA77B47);
    pen.box(0.08, 0.1, 0.92, 0.68, 0, 0.06, shade(eiche, -0.5));
    pen.box(0.08, 0.1, 0.92, 0.68, 0.06, 1.22, eiche);
    pen.onFront(0.68, () {
      final c = pen.c;
      for (final (l, t, r, b) in const [(0.13, 0.12, 0.49, 0.62), (0.53, 0.12, 0.87, 1.16), (0.13, 0.68, 0.49, 1.16)]) {
        c.drawRect(Rect.fromLTRB(l, t, r, b), Paint()..color = shade(eiche, 0.1));
        c.drawRect(Rect.fromLTRB(l + 0.05, t + 0.05, r - 0.05, b - 0.05), Paint()..color = shade(eiche, -0.12));
        c.drawRect(Rect.fromLTRB(l, t, r, b), _strich(shade(eiche, -0.55), 0.012));
        for (final z in [t + 0.09, b - 0.09]) {
          c.drawRRect(_rund(l - 0.02, z - 0.02, l + 0.06, z + 0.02, 0.01), Paint()..color = _brass);
        }
        c.drawRRect(_rund(r - 0.09, (t + b) / 2 - 0.03, r - 0.01, (t + b) / 2 + 0.03, 0.012), Paint()..color = _brass);
        c.drawCircle(Offset(r - 0.05, (t + b) / 2), 0.013, Paint()..color = _dunkel);
      }
    });
    pen.box(0.05, 0.07, 0.95, 0.72, 1.22, 1.28, shade(eiche, 0.12), edge: withAlpha(shade(eiche, 0.5), 0.6));
  }

  // --- Burg ------------------------------------------------------------------

  /// Kupferkessel auf dem Rechaud, mit Kelle und Bechern (Kinderpunsch).
  void _punschkessel(IsoPen pen) {
    const kupfer = Color(0xFFB8693A), eisen = Color(0xFF25262A);
    _tischkasten(pen);
    const z = 0.5;
    for (final (u, v) in const [(0.3, 0.32), (0.62, 0.32), (0.3, 0.6), (0.62, 0.6)]) {
      pen.box(u, v, u + 0.04, v + 0.04, z, z + 0.08, eisen);
    }
    pen.oval(0.48, 0.48, z + 0.02, 0.1, pen.fill(const Color(0xFFFFA040)));
    pen.cylinder(0.48, 0.48, 0.17, z + 0.07, z + 0.18, kupfer, rTop: 0.26);
    pen.cylinder(0.48, 0.48, 0.26, z + 0.18, z + 0.32, kupfer, rTop: 0.25, top: shade(kupfer, -0.35));
    pen.oval(0.48, 0.48, z + 0.315, 0.22, pen.fill(const Color(0xFF8A2430)));
    for (final (u, v) in const [(0.42, 0.44), (0.56, 0.5), (0.46, 0.58)]) {
      pen.oval(u, v, z + 0.318, 0.05, pen.fill(const Color(0xFFE79A3A)));
      pen.oval(u, v, z + 0.32, 0.036, pen.fill(const Color(0xFFF3BE6A)));
    }
    pen.oval(0.48, 0.48, z + 0.322, 0.25, pen.stroke(shade(kupfer, 0.35), 1.6));
    pen.c.drawLine(pen.p(0.58, 0.42, z + 0.3), pen.p(0.78, 0.3, z + 0.52), pen.stroke(_chrom, 1.8));
    for (final (u, v) in const [(0.84, 0.66), (0.72, 0.78), (0.88, 0.5)]) {
      pen.cylinder(u, v, 0.04, z, z + 0.09, const Color(0xFFC9B79A), rTop: 0.048, top: const Color(0xFF8A2430));
    }
  }

  void _tischkasten(IsoPen pen) {
    final holz = pal.wood;
    pen.box(0.06, 0.14, 0.94, 0.86, 0, 0.45, shade(holz, -0.12));
    pen.onFront(0.86, () {
      final c = pen.c;
      for (final u in const [0.28, 0.5, 0.72]) {
        c.drawLine(Offset(u, 0), Offset(u, 0.45), _strich(shade(holz, -0.5), 0.014));
      }
      for (final z in const [0.07, 0.37]) {
        c.drawRect(Rect.fromLTRB(0.06, z, 0.94, z + 0.04), Paint()..color = const Color(0xFF3A3B40));
      }
    });
    pen.box(0.03, 0.11, 0.97, 0.89, 0.45, 0.5, holz, edge: withAlpha(shade(holz, 0.4), 0.6));
  }

  void _kartoffelkiste(IsoPen pen, Rng rng) {
    const holz = Color(0xFF9A7A4C);
    pen.box(0.08, 0.16, 0.92, 0.84, 0, 0.32, holz, drawTop: false);
    pen.topRect(0.08, 0.16, 0.92, 0.84, 0.3, pen.fill(const Color(0xFF3A2A18)));
    for (var r = 0; r < 4; r++) {
      for (var i = 0; i < 6; i++) {
        final u = 0.17 + i * 0.125 + (r.isOdd ? 0.05 : 0), v = 0.26 + r * 0.155;
        if (u > 0.87) continue;
        pen.sphere(u, v, 0.32 + rng.nextDouble() * 0.05, 0.065 + rng.nextDouble() * 0.015, mix(const Color(0xFFB98F55), const Color(0xFF8A6438), rng.nextDouble()), squash: 0.72);
      }
    }
    pen.onFront(0.84, () {
      final c = pen.c;
      for (final z in const [0.03, 0.14, 0.25]) {
        c.drawRect(Rect.fromLTRB(0.08, z, 0.92, z + 0.09), Paint()..color = shade(holz, z == 0.14 ? 0.05 : -0.04));
        c.drawLine(Offset(0.08, z), Offset(0.92, z), _strich(shade(holz, -0.6), 0.01));
      }
      for (final u in const [0.11, 0.84]) {
        c.drawRect(Rect.fromLTRB(u, 0, u + 0.05, 0.36), Paint()..color = shade(holz, -0.2));
      }
    });
  }

  void _tiefkuehltruhe(IsoPen pen) {
    pen.box(0.05, 0.14, 0.95, 0.84, 0, 0.04, _dunkel);
    pen.box(0.03, 0.12, 0.97, 0.86, 0.04, 0.5, _weissBlech, edge: withAlpha(_white, 0.5));
    pen.onFront(0.86, () {
      final c = pen.c;
      for (var i = 0; i < 6; i++) {
        c.drawRect(Rect.fromLTRB(0.68, 0.09 + i * 0.03, 0.9, 0.102 + i * 0.03), Paint()..color = shade(_weissBlech, -0.45));
      }
      c.drawCircle(const Offset(0.12, 0.14), 0.017, Paint()..color = const Color(0xFF5AC27A));
      c.drawCircle(const Offset(0.19, 0.14), 0.017, Paint()..color = const Color(0xFFE4B23C));
      c.drawRect(const Rect.fromLTRB(0.03, 0.44, 0.97, 0.5), Paint()..color = shade(_weissBlech, -0.14));
    });
    pen.box(0.02, 0.11, 0.98, 0.87, 0.5, 0.58, shade(_weissBlech, 0.03), edge: withAlpha(_white, 0.8));
    pen.onFront(0.87, () => pen.c.drawRRect(_rund(0.4, 0.51, 0.6, 0.55, 0.012), Paint()..color = _stahl));
    // Reif an der Dichtung
    for (var i = 0; i < 8; i++) {
      pen.oval(0.1 + i * 0.115, 0.862, 0.5, 0.02, pen.fill(withAlpha(_white, 0.55)));
    }
  }

  /// Grauer Verteilerschrank: Hebel, Zähler, Leitungen nach oben.
  void _sicherungskasten(IsoPen pen) {
    const grau = Color(0xFF6E7A7C);
    for (final u in const [0.32, 0.5, 0.66]) {
      pen.box(u, 0.12, u + 0.05, 0.17, 1.26, 1.62, shade(grau, -0.2));
    }
    pen.box(0.16, 0.1, 0.84, 0.44, 0.2, 1.28, grau, edge: withAlpha(_white, 0.3));
    pen.box(0.2, 0.12, 0.8, 0.4, 0, 0.2, shade(grau, -0.35));
    pen.onFront(0.44, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.2, 0.25, 0.8, 1.23), Paint()..color = shade(grau, 0.12));
      c.drawRect(const Rect.fromLTRB(0.2, 0.25, 0.8, 1.23), _strich(shade(grau, -0.5), 0.014));
      // Zähler mit Scheibe
      c.drawRRect(_rund(0.3, 0.92, 0.7, 1.16, 0.03), Paint()..color = _dunkel);
      c.drawRect(const Rect.fromLTRB(0.36, 1.06, 0.64, 1.11), Paint()..color = _papier);
      c.drawOval(const Rect.fromLTRB(0.37, 0.96, 0.63, 1.01), Paint()..color = _chrom);
      c.drawRect(const Rect.fromLTRB(0.44, 0.965, 0.48, 1.005), Paint()..color = const Color(0xFFD9473A));
      // Zwei Reihen Sicherungen mit weißen Köpfen
      for (var r = 0; r < 2; r++) {
        for (var i = 0; i < 5; i++) {
          final o = Offset(0.29 + i * 0.105, 0.8 - r * 0.14);
          c.drawCircle(o, 0.042, Paint()..color = const Color(0xFFEDEAE0));
          c.drawCircle(o, 0.02, Paint()..color = const Color(0xFF9A9A92));
        }
      }
      // Haupthebel
      c.drawRRect(_rund(0.42, 0.32, 0.58, 0.56, 0.02), Paint()..color = _dunkel);
      c.drawLine(const Offset(0.5, 0.4), const Offset(0.5, 0.53), _strich(const Color(0xFFD9473A), 0.045));
      // Warnzeichen: gelbes Dreieck mit Blitz
      c.drawPath(Path()..addPolygon(const [Offset(0.66, 0.34), Offset(0.78, 0.34), Offset(0.72, 0.46)], true), Paint()..color = const Color(0xFFF2C14E));
      c.drawPath(
        Path()
          ..moveTo(0.725, 0.43)
          ..lineTo(0.71, 0.395)
          ..lineTo(0.73, 0.39)
          ..lineTo(0.715, 0.355),
        _strich(_dunkel, 0.01),
      );
    });
  }

  /// Glasvitrine auf Holzsockel mit Fundstücken aus der Burg.
  void _vitrine(IsoPen pen) {
    final holz = pal.darkWood;
    pen.box(0.08, 0.1, 0.92, 0.76, 0, 0.5, holz);
    pen.onFront(0.76, () {
      final c = pen.c;
      for (final u in const [0.13, 0.53]) {
        c.drawRect(Rect.fromLTRB(u, 0.08, u + 0.34, 0.43), Paint()..color = shade(holz, 0.1));
        c.drawRect(Rect.fromLTRB(u + 0.05, 0.13, u + 0.29, 0.38), Paint()..color = shade(holz, -0.15));
      }
    });
    pen.box(0.1, 0.12, 0.9, 0.74, 0.5, 0.53, const Color(0xFF7A2430));
    pen.box(0.1, 0.12, 0.9, 0.15, 0.53, 1.28, shade(holz, 0.05));
    // Pokal, Schale mit Münzen, Schlüsselbund auf Samt
    const gold = Color(0xFFD9B14A);
    pen.cylinder(0.32, 0.42, 0.06, 0.53, 0.55, gold);
    pen.cylinder(0.32, 0.42, 0.015, 0.55, 0.66, gold);
    pen.cylinder(0.32, 0.42, 0.03, 0.66, 0.8, gold, rTop: 0.075, top: shade(gold, -0.4));
    pen.box(0.52, 0.28, 0.8, 0.5, 0.53, 0.68, shade(holz, 0.16));
    pen.cylinder(0.66, 0.4, 0.05, 0.68, 0.72, const Color(0xFF9AA0A6), rTop: 0.1, top: const Color(0xFF6E7378));
    for (final (u, v) in const [(0.63, 0.38), (0.69, 0.4), (0.66, 0.44)]) {
      pen.oval(u, v, 0.725, 0.025, pen.fill(gold));
    }
    for (final u in const [0.5, 0.58, 0.66]) {
      pen.oval(u, 0.62, 0.534, 0.03, pen.fill(u == 0.58 ? const Color(0xFF9AA0A6) : gold));
    }
    // Glas mit Messingkanten
    final glas = withAlpha(const Color(0xFFCDE9EE), 0.16);
    final s = pen.sideU(0.1, 0.9);
    pen.onSide(s, () => pen.c.drawRect(const Rect.fromLTRB(0.12, 0.53, 0.74, 1.28), Paint()..color = glas));
    pen.onFront(0.74, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.1, 0.53, 0.9, 1.28), Paint()..color = glas);
      c.drawPath(Path()..addPolygon(const [Offset(0.18, 1.26), Offset(0.38, 1.26), Offset(0.24, 0.56), Offset(0.16, 0.56)], true), Paint()..color = withAlpha(_white, 0.16));
      c.drawRect(const Rect.fromLTRB(0.1, 0.53, 0.9, 1.28), _strich(_brass, 0.022));
    });
    pen.onSide(s, () => pen.c.drawRect(const Rect.fromLTRB(0.12, 0.53, 0.74, 1.28), _strich(shade(_brass, -0.25), 0.022)));
    pen.box(0.07, 0.09, 0.93, 0.77, 1.28, 1.34, shade(holz, 0.12), edge: withAlpha(_brass, 0.6));
  }

  /// Weidenkorb voller Wäsche.
  void _waeschekorb(IsoPen pen) {
    const weide = Color(0xFFB08A54);
    pen.cylinder(0.5, 0.52, 0.26, 0, 0.36, weide, rTop: 0.34, top: const Color(0xFF4A3820));
    final u = pen.p(0.5, 0.52, 0), o = pen.p(0.5, 0.52, 0.36);
    for (var r = 1; r < 6; r++) {
      final f = r / 6;
      final m = Offset.lerp(u, o, f)!;
      final b = (0.26 + 0.08 * f) * IsoPen.rx;
      pen.c.drawArc(Rect.fromCenter(center: m, width: b * 2, height: b), 0.05, math.pi - 0.1, false, pen.stroke(withAlpha(shade(weide, r.isEven ? 0.25 : -0.45), 0.7), 1));
    }
    for (var i = 0; i <= 12; i++) {
      final a = math.pi * i / 12;
      pen.c.drawLine(
        o + Offset(math.cos(a) * 0.34 * IsoPen.rx, math.sin(a) * 0.34 * IsoPen.ry),
        u + Offset(math.cos(a) * 0.26 * IsoPen.rx, math.sin(a) * 0.26 * IsoPen.ry),
        pen.stroke(withAlpha(shade(weide, -0.5), 0.45), 0.8),
      );
    }
    for (final (du, dv, z, r, f) in const [(-0.12, -0.02, 0.4, 0.14, Color(0xFFF1EEE6)), (0.12, -0.04, 0.41, 0.13, Color(0xFFB9D5D3)), (0.0, 0.1, 0.42, 0.15, Color(0xFFE6DCC8)), (0.02, -0.02, 0.48, 0.11, Color(0xFFF7F5EF))]) {
      pen.sphere(0.5 + du, 0.52 + dv, z, r, f, squash: 0.6);
    }
    pen.c.drawArc(Rect.fromCenter(center: o, width: 0.68 * IsoPen.rx, height: 0.68 * IsoPen.ry), 0.05, math.pi - 0.1, false, pen.stroke(shade(weide, 0.2), 2.2));
  }

  /// Gestapelte Kunststoffkisten; von oben sieht man nur das Raster.
  void _getraenkekisten(IsoPen pen) {
    void kiste(double u, double v, double z, Color f) {
      pen.box(u, v, u + 0.42, v + 0.34, z, z + 0.24, f, edge: withAlpha(_white, 0.25));
      pen.onFront(v + 0.34, () {
        pen.c.drawRRect(_rund(u + 0.13, z + 0.14, u + 0.29, z + 0.19, 0.012), Paint()..color = shade(f, -0.6));
        for (final a in const [0.04, 0.33]) {
          pen.c.drawRect(Rect.fromLTRB(u + a, z + 0.03, u + a + 0.05, z + 0.2), Paint()..color = shade(f, -0.18));
        }
      });
      pen.topRect(u + 0.03, v + 0.03, u + 0.39, v + 0.31, z + 0.241, pen.fill(shade(f, -0.55)));
      final l = pen.stroke(shade(f, 0.1), 0.9);
      for (var i = 1; i < 4; i++) {
        pen.c.drawLine(pen.p(u + 0.03 + i * 0.09, v + 0.03, z + 0.242), pen.p(u + 0.03 + i * 0.09, v + 0.31, z + 0.242), l);
      }
      for (var i = 1; i < 3; i++) {
        pen.c.drawLine(pen.p(u + 0.03, v + 0.03 + i * 0.093, z + 0.242), pen.p(u + 0.39, v + 0.03 + i * 0.093, z + 0.242), l);
      }
    }

    const rot = Color(0xFFB5402F), blau = Color(0xFF2F6A8F), gelb = Color(0xFFD2A53A);
    pen.part(0.27, 0.3, () {
      kiste(0.06, 0.14, 0, blau);
      kiste(0.06, 0.14, 0.24, blau);
      kiste(0.07, 0.13, 0.48, rot);
    });
    pen.part(0.73, 0.32, () {
      kiste(0.52, 0.14, 0, rot);
      kiste(0.51, 0.15, 0.24, gelb);
    });
    pen.part(0.5, 0.7, () => kiste(0.28, 0.54, 0, gelb));
    pen.flush();
  }

  // --- Fernsehstudio ---------------------------------------------------------

  /// Fernsehkamera auf fahrbarer Säule.
  void _kamera(IsoPen pen) {
    const grau = Color(0xFF66747A);
    for (final (u, v) in const [(0.2, 0.3), (0.8, 0.3), (0.5, 0.84)]) {
      pen.c.drawLine(pen.p(0.5, 0.5, 0.12), pen.p(u, v, 0.05), pen.stroke(_dunkel, 3));
      pen.cylinder(u, v, 0.045, 0, 0.06, _dunkel);
    }
    pen.cylinder(0.5, 0.5, 0.1, 0.08, 0.34, _stahl);
    pen.cylinder(0.5, 0.5, 0.055, 0.34, 0.74, _chrom);
    pen.oval(0.5, 0.5, 0.52, 0.2, pen.stroke(_dunkel, 2));
    pen.box(0.32, 0.18, 0.68, 0.78, 0.74, 1.12, grau, edge: withAlpha(_white, 0.35));
    pen.onFront(0.78, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.35, 0.77, 0.65, 1.09), Paint()..color = shade(grau, -0.25));
      // Revolver mit drei Objektiven
      c.drawCircle(const Offset(0.5, 0.93), 0.135, Paint()..color = _dunkel);
      for (final (u, z, r) in const [(0.5, 1.0, 0.055), (0.435, 0.89, 0.05), (0.565, 0.89, 0.05)]) {
        c.drawCircle(Offset(u, z), r, Paint()..color = _chrom);
        c.drawCircle(Offset(u, z), r - 0.014, Paint()..color = const Color(0xFF17243A));
        c.drawCircle(Offset(u - 0.014, z + 0.014), 0.011, Paint()..color = withAlpha(_white, 0.8));
      }
    });
    final s = pen.sideU(0.32, 0.68);
    pen.onSide(s, () {
      final c = pen.c;
      for (var i = 0; i < 5; i++) {
        c.drawRect(Rect.fromLTRB(0.26 + i * 0.05, 0.82, 0.285 + i * 0.05, 1.04), Paint()..color = shade(grau, -0.5));
      }
      c.drawCircle(const Offset(0.65, 0.94), 0.05, Paint()..color = _chrom);
    });
    pen.box(0.38, 0.22, 0.62, 0.5, 1.12, 1.2, shade(grau, -0.1));
    pen.sphere(0.5, 0.66, 1.16, 0.035, const Color(0xFFE0453A));
    pen.c.drawLine(pen.p(0.5, 0.2, 0.8), pen.p(0.5, 0.02, 0.66), pen.stroke(_dunkel, 2));
  }

  /// Pult mit Reglern, Knöpfen und kleinen Lampen.
  void _pult(IsoPen pen, Rng rng) {
    const grau = Color(0xFF515A63);
    pen.box(0.04, 0.2, 0.96, 0.74, 0, 0.42, shade(grau, -0.25));
    pen.onFront(0.74, () {
      final c = pen.c;
      for (final u in const [0.08, 0.52]) {
        c.drawRect(Rect.fromLTRB(u, 0.05, u + 0.4, 0.38), Paint()..color = shade(grau, -0.05));
        c.drawRect(Rect.fromLTRB(u, 0.05, u + 0.4, 0.38), _strich(shade(grau, -0.6), 0.012));
      }
    });
    // Schräge Platte
    Offset q(double u, double t) => pen.p(u, 0.86 - t * 0.7, 0.42 + t * 0.2);
    pen.poly([pen.p(0.0, 0.86, 0.38), pen.p(1.0, 0.86, 0.38), pen.p(1.0, 0.86, 0.42), pen.p(0.0, 0.86, 0.42)], pen.fill(shade(grau, -0.35)));
    final s = pen.sideU(0, 1);
    pen.poly([pen.p(s, 0.86, 0.38), pen.p(s, 0.86, 0.42), pen.p(s, 0.16, 0.62), pen.p(s, 0.16, 0.38)], pen.fill(shade(grau, -0.4)));
    pen.poly([q(0, 0), q(1, 0), q(1, 1), q(0, 1)], pen.fill(shade(grau, 0.14)));
    for (var i = 0; i < 9; i++) {
      final u = 0.08 + i * 0.07;
      pen.c.drawLine(q(u, 0.08), q(u, 0.46), pen.stroke(_dunkel, 1.3));
      final t = 0.1 + rng.nextDouble() * 0.3;
      pen.poly([q(u - 0.02, t), q(u + 0.02, t), q(u + 0.02, t + 0.07), q(u - 0.02, t + 0.07)], pen.fill(i % 3 == 0 ? const Color(0xFFD9473A) : const Color(0xFFEDE6D6)));
    }
    const lampen = [Color(0xFF6CC27A), Color(0xFFE4B23C), Color(0xFFD9473A), Color(0xFF8FB4D8)];
    for (var r = 0; r < 2; r++) {
      for (var i = 0; i < 9; i++) {
        pen.c.drawCircle(q(0.08 + i * 0.07, 0.6 + r * 0.14), 1.2, pen.fill(rng.chance(0.4) ? lampen[rng.nextInt(4)] : const Color(0xFF2A2D33)));
      }
    }
    // Zwei Zeigerinstrumente
    for (final t in const [0.18, 0.58]) {
      pen.poly([q(0.72, t), q(0.94, t), q(0.94, t + 0.3), q(0.72, t + 0.3)], pen.fill(_dunkel));
      pen.poly([q(0.74, t + 0.03), q(0.92, t + 0.03), q(0.92, t + 0.27), q(0.74, t + 0.27)], pen.fill(const Color(0xFFF3E7BE)));
      pen.c.drawLine(q(0.83, t + 0.05), q(t < 0.3 ? 0.78 : 0.87, t + 0.23), pen.stroke(const Color(0xFFB0283A), 0.9));
    }
  }

  /// Schneidetisch: zwei liegende Filmteller, Betrachter in der Mitte.
  void _schneidetisch(IsoPen pen) {
    _schreibtisch(pen);
    const z = 0.5;
    for (final u in const [0.24, 0.76]) {
      pen.cylinder(u, 0.52, 0.18, z, z + 0.025, _chrom);
      pen.cylinder(u, 0.52, 0.14, z + 0.025, z + 0.05, const Color(0xFF2A2320), top: const Color(0xFF3B2F2A));
      pen.oval(u, 0.52, z + 0.052, 0.09, pen.stroke(withAlpha(const Color(0xFF8A6A50), 0.7), 0.7));
      pen.cylinder(u, 0.52, 0.03, z + 0.05, z + 0.08, _chrom);
    }
    pen.box(0.38, 0.24, 0.62, 0.42, z, z + 0.24, const Color(0xFF59646A), edge: withAlpha(_white, 0.3));
    pen.onFront(0.42, () {
      pen.c.drawRRect(_rund(0.41, z + 0.07, 0.59, z + 0.21, 0.015), Paint()..color = const Color(0xFFDDE6D8));
      pen.c.drawCircle(const Offset(0.5, z + 0.13), 0.028, Paint()..color = const Color(0xFF6B7A78));
      pen.c.drawRect(const Rect.fromLTRB(0.46, z + 0.07, 0.54, z + 0.105), Paint()..color = const Color(0xFF6B7A78));
    });
    pen.c.drawLine(pen.p(0.33, 0.62, z + 0.03), pen.p(0.67, 0.62, z + 0.03), pen.stroke(const Color(0xFF3B2F2A), 1.8));
  }

  /// Schminktisch mit Glühbirnen rund um den Spiegel.
  void _schminktisch(IsoPen pen) {
    _schreibtisch(pen);
    const z = 0.5;
    pen.box(0.14, 0.14, 0.86, 0.2, z, z + 0.7, const Color(0xFFE8DCCB), edge: withAlpha(_white, 0.4));
    pen.onFront(0.2, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.21, z + 0.08, 0.79, z + 0.62), Paint()..shader = Gradient.linear(const Offset(0.2, z + 0.6), const Offset(0.8, z), const [Color(0xFFDCEBEE), Color(0xFF6F8D98)]));
      c.drawPath(Path()..addPolygon(const [Offset(0.27, z + 0.6), Offset(0.42, z + 0.6), Offset(0.32, z + 0.1), Offset(0.23, z + 0.1)], true), Paint()..color = withAlpha(_white, 0.3));
      void birne(double u, double y) {
        c.drawCircle(Offset(u, y), 0.045, Paint()..color = const Color(0x55FFE6A8));
        c.drawCircle(Offset(u, y), 0.025, Paint()..color = const Color(0xFFFFF2C8));
      }

      for (var i = 0; i < 5; i++) {
        birne(0.175, z + 0.1 + i * 0.13);
        birne(0.825, z + 0.1 + i * 0.13);
        if (i > 0 && i < 4) birne(0.175 + i * 0.1625, z + 0.66);
      }
    });
    // Puderdosen, Pinsel im Becher, Schwamm
    pen.cylinder(0.24, 0.5, 0.05, z, z + 0.03, const Color(0xFFE6B8BE));
    pen.cylinder(0.38, 0.42, 0.04, z, z + 0.05, const Color(0xFFC9A24A));
    pen.cylinder(0.72, 0.42, 0.04, z, z + 0.09, const Color(0xFFB9D5D3));
    for (final (du, f) in const [(-0.02, Color(0xFF8A2F3A)), (0.01, Color(0xFF3A2A20)), (0.035, Color(0xFFC98440))]) {
      pen.c.drawLine(pen.p(0.72 + du * 0.5, 0.42, z + 0.09), pen.p(0.72 + du * 1.6, 0.42, z + 0.2), pen.stroke(f, 1.3));
    }
    pen.sphere(0.54, 0.6, z + 0.03, 0.045, const Color(0xFFF0CDB4), squash: 0.6);
  }

  /// Große Tonbandmaschine mit zwei Spulen, Schrankhöhe.
  void _tonband(IsoPen pen) {
    const blech = Color(0xFF8B9490);
    pen.box(0.08, 0.12, 0.92, 0.62, 0, 1.28, blech, edge: withAlpha(_white, 0.3));
    pen.onFront(0.62, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.13, 0.5, 0.87, 1.23), Paint()..color = const Color(0xFF30363A));
      for (final u in const [0.315, 0.685]) {
        final m = Offset(u, 0.99);
        c.drawCircle(m, 0.165, Paint()..color = _chrom);
        c.drawCircle(m, 0.125, Paint()..color = const Color(0xFF3B2A22));
        for (var i = 0; i < 3; i++) {
          final a = i * math.pi * 2 / 3 + (u < 0.5 ? 0.3 : 0.9);
          c.drawLine(m, m + Offset(math.cos(a), math.sin(a)) * 0.15, _strich(_chrom, 0.03));
        }
        c.drawCircle(m, 0.042, Paint()..color = const Color(0xFFEDE6D6));
        c.drawCircle(m, 0.014, Paint()..color = _dunkel);
      }
      final band = _strich(const Color(0xFF5A3A2A), 0.012);
      c.drawLine(const Offset(0.19, 0.89), const Offset(0.4, 0.72), band);
      c.drawLine(const Offset(0.81, 0.89), const Offset(0.6, 0.72), band);
      c.drawRRect(_rund(0.38, 0.66, 0.62, 0.78, 0.02), Paint()..color = _chrom);
      for (var i = 0; i < 5; i++) {
        c.drawRRect(_rund(0.24 + i * 0.11, 0.54, 0.32 + i * 0.11, 0.6, 0.01), Paint()..color = i == 0 ? const Color(0xFFD9473A) : const Color(0xFFEDE6D6));
      }
      for (final u in const [0.16, 0.54]) {
        c.drawRRect(_rund(u, 0.24, u + 0.3, 0.44, 0.02), Paint()..color = const Color(0xFFF3E7BE));
        c.drawArc(Rect.fromCenter(center: Offset(u + 0.15, 0.27), width: 0.22, height: 0.22), 0.5, 2.1, false, _strich(_dunkel, 0.01));
        c.drawLine(Offset(u + 0.15, 0.27), Offset(u + (u < 0.5 ? 0.09 : 0.18), 0.4), _strich(const Color(0xFFB0283A), 0.012));
      }
      for (var i = 0; i < 4; i++) {
        c.drawLine(Offset(0.2, 0.07 + i * 0.035), Offset(0.8, 0.07 + i * 0.035), _strich(shade(blech, -0.5), 0.014));
      }
    });
  }

  static const _stoffe = [Color(0xFF8A2F3A), Color(0xFF2F4A5A), Color(0xFFD8C08A), Color(0xFF55704F), Color(0xFF6A4A78), Color(0xFFE2DCCB), Color(0xFF37393F), Color(0xFFC7774A)];

  /// Ein Kleidungsstück am Bügel in der Wandebene.
  void _amBuegel(Canvas c, double u, double z, double breit, double lang, Color f, {bool leer = false}) {
    c.drawPath(
      Path()
        ..moveTo(u, z)
        ..lineTo(u, z - 0.035)
        ..moveTo(u - breit * 0.5, z - 0.09)
        ..lineTo(u, z - 0.035)
        ..lineTo(u + breit * 0.5, z - 0.09)
        ..close(),
      _strich(leer ? const Color(0xFFB08A54) : _chrom, 0.012),
    );
    if (leer) return;
    c.drawPath(
      Path()
        ..moveTo(u - breit * 0.14, z - 0.045)
        ..lineTo(u - breit * 0.55, z - 0.1)
        ..lineTo(u - breit * 0.62, z - lang)
        ..lineTo(u + breit * 0.62, z - lang)
        ..lineTo(u + breit * 0.55, z - 0.1)
        ..lineTo(u + breit * 0.14, z - 0.045)
        ..close(),
      Paint()..shader = Gradient.linear(Offset(u - breit * 0.6, 0), Offset(u + breit * 0.6, 0), [shade(f, 0.14), shade(f, -0.28)]),
    );
    c.drawLine(Offset(u, z - 0.07), Offset(u, z - lang + 0.02), _strich(withAlpha(_black, 0.28), 0.01));
  }

  /// Fahrbare Stange mit leeren Bügeln, nur ein Schal hängt noch.
  void _kleiderstange(IsoPen pen, Rng rng) {
    for (final (u, v) in const [(0.1, 0.36), (0.1, 0.66), (0.9, 0.36), (0.9, 0.66)]) {
      pen.cylinder(u, v, 0.028, 0, 0.045, _dunkel);
    }
    final rohr = pen.stroke(_chrom, 2.2);
    for (final u in const [0.1, 0.9]) {
      pen.c.drawLine(pen.p(u, 0.36, 0.06), pen.p(u, 0.66, 0.06), rohr);
      pen.c.drawLine(pen.p(u, 0.5, 0.06), pen.p(u, 0.5, 1.36), rohr);
    }
    pen.c.drawLine(pen.p(0.1, 0.5, 0.2), pen.p(0.9, 0.5, 0.2), rohr);
    pen.c.drawLine(pen.p(0.1, 0.5, 1.36), pen.p(0.9, 0.5, 1.36), rohr);
    pen.onFront(0.5, () {
      for (var i = 0; i < 6; i++) {
        _amBuegel(pen.c, 0.2 + i * 0.12, 1.36, 0.2, 0, _papier, leer: true);
      }
      pen.c.drawPath(Path()..addPolygon(const [Offset(0.66, 1.29), Offset(0.74, 1.29), Offset(0.75, 0.86), Offset(0.68, 0.84)], true), Paint()..color = const Color(0xFFC7774A));
    });
  }

  /// Offener Schrank voller Kostüme.
  void _kleiderschrank(IsoPen pen, Rng rng) {
    final holz = pal.darkWood;
    pen.box(0.04, 0.08, 0.96, 0.58, 0, 1.66, holz);
    pen.onFront(0.58, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.09, 0.08, 0.91, 1.6), Paint()..color = shade(holz, -0.6));
      c.drawLine(const Offset(0.09, 1.42), const Offset(0.91, 1.42), _strich(_brass, 0.022));
      final los = rng.nextInt(8);
      for (var i = 0; i < 7; i++) {
        _amBuegel(c, 0.155 + i * 0.115, 1.42, 0.16, 0.75 + rng.nextDouble() * 0.38, _stoffe[(los + i * 3) % _stoffe.length]);
      }
      // Hutschachteln oben, Schuhe unten
      c.drawRect(const Rect.fromLTRB(0.14, 1.46, 0.36, 1.58), Paint()..color = const Color(0xFFD8C8A4));
      c.drawRect(const Rect.fromLTRB(0.14, 1.54, 0.36, 1.56), Paint()..color = const Color(0xFF8A2F3A));
      c.drawRect(const Rect.fromLTRB(0.44, 1.46, 0.7, 1.56), Paint()..color = const Color(0xFF7E95A0));
      for (final u in const [0.18, 0.34, 0.6, 0.74]) {
        c.drawPath(
          Path()
            ..moveTo(u, 0.09)
            ..lineTo(u + 0.1, 0.09)
            ..quadraticBezierTo(u + 0.09, 0.14, u + 0.04, 0.14)
            ..lineTo(u, 0.17)
            ..close(),
          Paint()..color = _stoffe[(u * 20).round() % 3 == 0 ? 6 : 7],
        );
      }
    });
    pen.box(0.01, 0.05, 0.99, 0.62, 1.64, 1.7, shade(holz, 0.12), edge: withAlpha(shade(holz, 0.5), 0.5));
  }

  /// Runde Filmdosen in Stapeln und hochkant.
  void _filmregal(IsoPen pen, Rng rng) {
    const dosen = [Color(0xFF9AA3A8), Color(0xFF7D868D), Color(0xFFB9A06A), Color(0xFF8A5A48), Color(0xFF6B7F86)];
    _regal(pen, 1.5, 4, mix(pal.wood, _stahl, 0.35), (c, z, h, i) {
      var u = 0.1;
      while (u < 0.8) {
        final f = dosen[rng.nextInt(dosen.length)];
        if (rng.chance(0.55)) {
          final n = 3 + rng.nextInt(4);
          for (var k = 0; k < n; k++) {
            final g = dosen[(k + n) % dosen.length];
            c.drawRRect(_rund(u, z + k * 0.042, u + 0.22, z + 0.039 + k * 0.042, 0.01), Paint()..shader = Gradient.linear(Offset(u, 0), Offset(u + 0.22, 0), [shade(g, 0.2), shade(g, -0.35)]));
            c.drawRect(Rect.fromLTRB(u + 0.08, z + 0.01 + k * 0.042, u + 0.14, z + 0.03 + k * 0.042), Paint()..color = withAlpha(_papier, 0.9));
          }
          u += 0.24;
        } else {
          final m = Offset(u + 0.115, z + 0.115);
          c.drawCircle(m, 0.112, Paint()..shader = Gradient.radial(m.translate(-0.03, 0.04), 0.14, [shade(f, 0.25), shade(f, -0.2)]));
          c.drawCircle(m, 0.085, _strich(shade(f, -0.35), 0.008));
          c.drawCircle(m, 0.03, Paint()..color = shade(f, -0.3));
          c.drawRect(Rect.fromLTRB(m.dx - 0.04, m.dy + 0.045, m.dx + 0.04, m.dy + 0.07), Paint()..color = withAlpha(_papier, 0.9));
          u += 0.24;
        }
      }
    });
  }

  /// Köpfe aus Styropor mit Perücken.
  void _perueckenregal(IsoPen pen) {
    const haare = [Color(0xFFD9B25A), Color(0xFF3A2A20), Color(0xFFA0522D), Color(0xFFE3E0D8), Color(0xFF1E1B1C), Color(0xFFC46A3A)];
    _regal(pen, 1.3, 3, mix(pal.wood, _white, 0.12), (c, z, h, i) {
      for (var k = 0; k < 3; k++) {
        final u = 0.22 + k * 0.28;
        final f = haare[(i * 2 + k * 5 + i) % haare.length];
        final lang = (i + k).isEven;
        c.drawPath(
          Path()
            ..moveTo(u - 0.075, z + (lang ? 0.03 : 0.12))
            ..quadraticBezierTo(u - 0.1, z + 0.29, u, z + 0.3)
            ..quadraticBezierTo(u + 0.1, z + 0.29, u + 0.075, z + (lang ? 0.03 : 0.12))
            ..close(),
          Paint()..color = shade(f, -0.2),
        );
        c.drawRect(Rect.fromLTRB(u - 0.022, z, u + 0.022, z + 0.09), Paint()..color = const Color(0xFFD9D3C6));
        c.drawOval(Rect.fromLTRB(u - 0.055, z + 0.07, u + 0.055, z + 0.23), Paint()..color = const Color(0xFFEFEAE0));
        c.drawPath(
          Path()
            ..moveTo(u - 0.065, z + 0.17)
            ..quadraticBezierTo(u - 0.07, z + 0.27, u, z + 0.275)
            ..quadraticBezierTo(u + 0.07, z + 0.27, u + 0.065, z + 0.17)
            ..quadraticBezierTo(u + 0.02, z + 0.23, u - 0.065, z + 0.17)
            ..close(),
          Paint()..color = f,
        );
      }
    });
  }

  /// Aushang an der Wand: Kork mit Zetteln, Nadeln und Fotos.
  void _pinnwand(IsoPen pen, Rng rng) {
    final holz = pal.darkWood;
    pen.box(0.12, 0.1, 0.88, 0.4, 0, 0.42, shade(holz, 0.08));
    pen.box(0.09, 0.08, 0.91, 0.43, 0.42, 0.46, shade(holz, 0.18));
    pen.box(0.04, 0.05, 0.96, 0.1, 0.52, 1.3, holz);
    pen.onFront(0.1, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.08, 0.56, 0.92, 1.26), Paint()..color = const Color(0xFFB98A56));
      const zettel = [Color(0xFFF4EFE0), Color(0xFFF3E3A0), Color(0xFFBFD8DC), Color(0xFFF0C9B8)];
      for (var r = 0; r < 3; r++) {
        for (var i = 0; i < 4; i++) {
          if (rng.chance(0.15)) continue;
          final u = 0.11 + i * 0.205 + rng.nextDouble() * 0.02, z = 0.6 + r * 0.22 + rng.nextDouble() * 0.02;
          final w = 0.12 + rng.nextDouble() * 0.05, h = 0.14 + rng.nextDouble() * 0.04;
          c.drawRect(Rect.fromLTRB(u + 0.008, z - 0.01, u + w + 0.008, z + h - 0.01), Paint()..color = const Color(0x55000000));
          c.drawRect(Rect.fromLTRB(u, z, u + w, z + h), Paint()..color = zettel[rng.nextInt(4)]);
          for (var k = 0; k < 3; k++) {
            c.drawLine(Offset(u + 0.02, z + h - 0.05 - k * 0.03), Offset(u + w - (k == 2 ? 0.06 : 0.02), z + h - 0.05 - k * 0.03), _strich(const Color(0x664A4A58), 0.006));
          }
          c.drawCircle(Offset(u + w / 2, z + h - 0.012), 0.012, Paint()..color = [const Color(0xFFD9473A), const Color(0xFF3B6AA0), const Color(0xFFE4B23C)][rng.nextInt(3)]);
        }
      }
    });
  }

  /// Studioscheinwerfer auf dem Dreibein, mit Torblenden.
  void _scheinwerfer(IsoPen pen) {
    final bein = pen.stroke(_dunkel, 2);
    for (final (u, v) in const [(0.22, 0.34), (0.8, 0.36), (0.48, 0.86)]) {
      pen.c.drawLine(pen.p(0.5, 0.5, 0.55), pen.p(u, v, 0), bein);
    }
    pen.c.drawLine(pen.p(0.5, 0.5, 0.3), pen.p(0.5, 0.5, 1.14), pen.stroke(_stahl, 2.4));
    pen.cylinder(0.5, 0.5, 0.035, 0.52, 0.58, _brass);
    const f = Color(0xFF3A4046);
    pen.box(0.32, 0.32, 0.68, 0.66, 1.1, 1.44, f, edge: withAlpha(_white, 0.3));
    for (var i = 0; i < 3; i++) {
      pen.topRect(0.38, 0.38 + i * 0.09, 0.62, 0.41 + i * 0.09, 1.441, pen.fill(_dunkel));
    }
    pen.onFront(0.66, () {
      final c = pen.c;
      c.drawPath(Path()..addPolygon(const [Offset(0.32, 1.44), Offset(0.68, 1.44), Offset(0.76, 1.56), Offset(0.24, 1.56)], true), Paint()..color = shade(f, -0.2));
      c.drawPath(Path()..addPolygon(const [Offset(0.32, 1.1), Offset(0.32, 1.44), Offset(0.2, 1.5), Offset(0.2, 1.04)], true), Paint()..color = shade(f, 0.1));
      c.drawPath(Path()..addPolygon(const [Offset(0.68, 1.1), Offset(0.68, 1.44), Offset(0.8, 1.5), Offset(0.8, 1.04)], true), Paint()..color = shade(f, -0.1));
      c.drawCircle(const Offset(0.5, 1.27), 0.15, Paint()..color = _chrom);
      c.drawCircle(const Offset(0.5, 1.27), 0.13, Paint()..shader = Gradient.radial(const Offset(0.5, 1.27), 0.13, const [Color(0xFFFFFFFF), Color(0xFFFFE9B0), Color(0xFFE0B060)], const [0, 0.5, 1]));
      for (final r in const [0.05, 0.09]) {
        c.drawCircle(const Offset(0.5, 1.27), r, _strich(const Color(0x55A07838), 0.008));
      }
    });
  }

  /// Übertragungswagen: Kastenwagen mit Streifen und Schüssel auf dem Dach.
  void _uebertragungswagen(IsoPen pen, Color f) {
    const streif = Color(0xFF2F6A8F);
    pen.box(-0.1, 0.14, 1.1, 0.86, 0.12, 0.88, f, edge: withAlpha(_white, 0.4));
    pen.onFront(0.86, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(-0.1, 0.34, 1.1, 0.44), Paint()..color = streif);
      c.drawRect(const Rect.fromLTRB(-0.1, 0.46, 1.1, 0.48), Paint()..color = const Color(0xFFC4553A));
      c.drawRRect(_rund(0.78, 0.5, 1.03, 0.8, 0.03), Paint()..color = pal.glass);
      c.drawRRect(_rund(0.0, 0.54, 0.66, 0.8, 0.02), Paint()..color = shade(f, -0.12));
      for (var i = 0; i < 6; i++) {
        c.drawLine(Offset(0.04, 0.58 + i * 0.036), Offset(0.3, 0.58 + i * 0.036), _strich(shade(f, -0.45), 0.012));
      }
      c.drawRRect(_rund(0.38, 0.59, 0.6, 0.75, 0.02), Paint()..color = const Color(0xFF20262E));
      c.drawLine(const Offset(0.72, 0.18), const Offset(0.72, 0.84), _strich(shade(f, -0.4), 0.012));
      c.drawRect(const Rect.fromLTRB(-0.1, 0.12, 1.1, 0.17), Paint()..color = _chrom);
      for (final u in const [0.12, 0.88]) {
        c.drawCircle(Offset(u, 0.12), 0.14, Paint()..color = const Color(0xFF111113));
        c.drawCircle(Offset(u, 0.12), 0.065, Paint()..color = _chrom);
      }
    });
    pen.onSide(pen.sideU(-0.1, 1.1), () {
      final c = pen.c;
      c.drawRRect(_rund(0.2, 0.5, 0.8, 0.8, 0.04), Paint()..color = shade(pal.glass, 0.1));
      c.drawRect(const Rect.fromLTRB(0.14, 0.34, 0.86, 0.42), Paint()..color = shade(streif, -0.2));
      for (final v in const [0.25, 0.75]) {
        c.drawCircle(Offset(v, 0.27), 0.055, Paint()..color = const Color(0xFFF0E2A0));
      }
      c.drawRect(const Rect.fromLTRB(0.14, 0.12, 0.86, 0.17), Paint()..color = _chrom);
    });
    // Dachträger, Kisten, Schüssel und Mast
    pen.box(0.02, 0.24, 0.98, 0.76, 0.88, 0.91, _stahl);
    pen.box(0.62, 0.32, 0.9, 0.66, 0.91, 1.03, const Color(0xFF4A555C));
    pen.c.drawLine(pen.p(0.3, 0.5, 0.91), pen.p(0.3, 0.5, 1.12), pen.stroke(_dunkel, 2.4));
    final m = pen.p(0.3, 0.52, 1.2);
    pen.c.drawOval(Rect.fromCenter(center: m, width: 20, height: 18), pen.fill(shade(f, -0.3)));
    pen.c.drawOval(Rect.fromCenter(center: m.translate(1.2, -0.4), width: 17, height: 15.5), pen.fill(shade(f, 0.2)));
    pen.c.drawLine(m, m.translate(6.5, -4), pen.stroke(_dunkel, 1.2));
    pen.c.drawCircle(m.translate(6.5, -4), 1.6, pen.fill(const Color(0xFFD9473A)));
  }

  /// Kabeltrommel aus Holz, auf der Kante stehend.
  void _kabeltrommel(IsoPen pen) {
    const holz = Color(0xFFA9824F);
    const r = 0.27;
    void scheibe(double v, Color f, {bool vorn = false}) => pen.onFront(v, () {
          final c = pen.c;
          c.drawCircle(const Offset(0.5, r), r, Paint()..color = f);
          if (!vorn) return;
          for (var i = -2; i <= 2; i++) {
            final h = math.sqrt(math.max(0, r * r - i * i * 0.0081));
            c.drawLine(Offset(0.5 + i * 0.09, r - h), Offset(0.5 + i * 0.09, r + h), _strich(shade(f, -0.4), 0.01));
          }
          c.drawCircle(const Offset(0.5, r), r, _strich(shade(f, 0.25), 0.018));
          c.drawCircle(const Offset(0.5, r), 0.06, Paint()..color = _dunkel);
          for (var i = 0; i < 6; i++) {
            final a = i * math.pi / 3;
            c.drawCircle(Offset(0.5 + math.cos(a) * 0.15, r + math.sin(a) * 0.15), 0.013, Paint()..color = _dunkel);
          }
        });
    for (var i = 0; i < 4; i++) {
      scheibe(0.26 + i * 0.018, shade(holz, -0.2));
    }
    for (var i = 0; i <= 12; i++) {
      final v = 0.34 + i * 0.03;
      pen.onFront(v, () => pen.c.drawCircle(const Offset(0.5, r), 0.205, Paint()..color = i.isEven ? const Color(0xFF26282D) : const Color(0xFF3B3F47)));
    }
    for (var i = 0; i < 5; i++) {
      scheibe(0.7 + i * 0.018, i == 4 ? holz : shade(holz, -0.15), vorn: i == 4);
    }
    pen.c.drawPath(
      Path()
        ..moveTo(pen.p(0.62, 0.56, 0.06).dx, pen.p(0.62, 0.56, 0.06).dy)
        ..quadraticBezierTo(pen.p(0.95, 0.6, 0).dx, pen.p(0.95, 0.6, 0).dy, pen.p(0.9, 0.9, 0).dx, pen.p(0.9, 0.9, 0).dy),
      pen.stroke(const Color(0xFF26282D), 2),
    );
  }

  /// Schaufensterpuppe ohne Gesicht, mit Schärpe, auf rundem Fuß.
  void _puppe(IsoPen pen) {
    const haut = Color(0xFFE3CDB4), kleid = Color(0xFF7B8FA6);
    pen.cylinder(0.5, 0.5, 0.2, 0, 0.04, _dunkel);
    pen.cylinder(0.5, 0.5, 0.02, 0.04, 0.5, _chrom);
    pen.cylinder(0.5, 0.5, 0.24, 0.24, 0.78, kleid, rTop: 0.1);
    pen.cylinder(0.5, 0.5, 0.1, 0.78, 1.06, kleid, rTop: 0.145, top: haut);
    pen.cylinder(0.5, 0.5, 0.108, 0.76, 0.82, const Color(0xFFC4553A));
    final arm = pen.stroke(haut, 3.4);
    for (final (u, s) in const [(0.37, -1), (0.63, 1)]) {
      final o = pen.p(u, 0.5, 1.03), e = pen.p(u + s * 0.1, 0.56, 0.82);
      pen.c.drawLine(o, e, arm);
      pen.c.drawLine(e, pen.p(u + s * 0.03, 0.7, 0.74), arm);
    }
    pen.sphere(0.5, 0.5, 1.07, 0.1, haut, squash: 0.45);
    pen.cylinder(0.5, 0.5, 0.032, 1.06, 1.18, haut);
    pen.sphere(0.5, 0.5, 1.29, 0.09, haut, squash: 1.25);
  }

  /// Goldgerahmtes Landschaftsbild über einer niedrigen Kommode.
  void _gemaelde(IsoPen pen, {bool offen = false}) {
    final holz = pal.wood;
    pen.box(0.1, 0.1, 0.9, 0.5, 0, 0.42, holz);
    pen.onFront(0.5, () {
      for (final z in const [0.05, 0.23]) {
        pen.c.drawRect(Rect.fromLTRB(0.14, z, 0.86, z + 0.15), Paint()..color = shade(holz, 0.08));
        pen.c.drawRect(Rect.fromLTRB(0.14, z, 0.86, z + 0.15), _strich(shade(holz, -0.5), 0.012));
        for (final u in const [0.33, 0.67]) {
          pen.c.drawCircle(Offset(u, z + 0.075), 0.018, Paint()..color = _brass);
        }
      }
    });
    pen.box(0.07, 0.08, 0.93, 0.53, 0.42, 0.46, shade(holz, 0.14));
    if (offen) {
      // Wo das Bild hing, ist die Wand heller geblieben.
      pen.frontRect(0.12, 0.88, 0.56, 1.2, 0.05, pen.fill(withAlpha(shade(pal.wand, 0.2), 0.9)));
      return;
    }
    pen.box(0.12, 0.05, 0.88, 0.1, 0.56, 1.2, _brass);
    pen.onFront(0.1, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.12, 0.56, 0.88, 1.2), Paint()..shader = Gradient.linear(const Offset(0.12, 1.2), const Offset(0.88, 0.56), [shade(_brass, 0.3), shade(_brass, -0.3)]));
      c.save();
      c.clipRect(const Rect.fromLTRB(0.19, 0.63, 0.81, 1.13));
      c.drawRect(const Rect.fromLTRB(0.19, 0.63, 0.81, 1.13), Paint()..shader = Gradient.linear(const Offset(0, 1.13), const Offset(0, 0.8), const [Color(0xFF7FA3B8), Color(0xFFF0D8A8)]));
      c.drawPath(Path()..addPolygon(const [Offset(0.19, 0.8), Offset(0.35, 0.98), Offset(0.48, 0.84), Offset(0.62, 1.04), Offset(0.81, 0.82), Offset(0.81, 0.63), Offset(0.19, 0.63)], true), Paint()..color = const Color(0xFF6B7F8C));
      c.drawPath(
        Path()
          ..moveTo(0.19, 0.76)
          ..quadraticBezierTo(0.45, 0.86, 0.81, 0.72)
          ..lineTo(0.81, 0.63)
          ..lineTo(0.19, 0.63)
          ..close(),
        Paint()..color = const Color(0xFF58703F),
      );
      c.restore();
    });
  }

  void _schnittchen(IsoPen pen) {
    const z = 0.45;
    for (final (u, v, r) in const [(0.36, 0.42, 0.17), (0.66, 0.62, 0.15)]) {
      pen.oval(u, v, z + 0.004, r, pen.fill(shade(_chrom, -0.1)));
      pen.oval(u, v, z + 0.008, r - 0.02, pen.fill(shade(_chrom, 0.15)));
      const belag = [Color(0xFFD96A5A), Color(0xFFF2D06A), Color(0xFF8DB25A), Color(0xFFE8B4A0)];
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        final x = u + math.cos(a) * r * 0.55, y = v + math.sin(a) * r * 0.55;
        pen.box(x - 0.032, y - 0.026, x + 0.032, y + 0.026, z + 0.01, z + 0.03, const Color(0xFFC99449), top: belag[i % 4]);
      }
    }
    pen.box(0.16, 0.66, 0.3, 0.8, z, z + 0.04, const Color(0xFFF6F2E6));
    pen.cylinder(0.76, 0.3, 0.055, z, z + 0.12, _chrom, rTop: 0.045);
    pen.sphere(0.76, 0.3, z + 0.14, 0.02, _dunkel);
  }

  // --- Lager und Grabung -----------------------------------------------------

  void _funkgeraet(IsoPen pen) {
    const z = 0.45, oliv = Color(0xFF5F6844);
    pen.box(0.2, 0.26, 0.72, 0.56, z, z + 0.26, oliv, edge: withAlpha(_white, 0.25));
    pen.onFront(0.56, () {
      final c = pen.c;
      c.drawCircle(const Offset(0.33, z + 0.14), 0.08, Paint()..color = _dunkel);
      for (var i = -2; i <= 2; i++) {
        c.drawLine(Offset(0.27, z + 0.14 + i * 0.025), Offset(0.39, z + 0.14 + i * 0.025), _strich(_stahl, 0.008));
      }
      c.drawRRect(_rund(0.45, z + 0.15, 0.68, z + 0.22, 0.01), Paint()..color = const Color(0xFFF3E7BE));
      c.drawLine(const Offset(0.56, z + 0.155), const Offset(0.56, z + 0.215), _strich(const Color(0xFFB0283A), 0.01));
      for (final u in const [0.48, 0.57, 0.66]) {
        c.drawCircle(Offset(u, z + 0.08), 0.03, Paint()..color = _dunkel);
        c.drawCircle(Offset(u, z + 0.08), 0.012, Paint()..color = _chrom);
      }
    });
    pen.c.drawLine(pen.p(0.66, 0.32, z + 0.26), pen.p(0.76, 0.24, z + 0.95), pen.stroke(_chrom, 1.2));
    pen.c.drawCircle(pen.p(0.76, 0.24, z + 0.95), 1.3, pen.fill(_dunkel));
    // Kopfhörer und Notizblock
    pen.c.drawArc(Rect.fromCenter(center: pen.p(0.36, 0.72, z + 0.05), width: 12, height: 9), math.pi, math.pi, false, pen.stroke(_dunkel, 1.8));
    for (final u in const [0.27, 0.45]) {
      pen.sphere(u, 0.73, z + 0.04, 0.035, _dunkel);
    }
    pen.topRect(0.6, 0.64, 0.8, 0.82, z + 0.004, pen.fill(_papier));
  }

  void _feldbett(IsoPen pen) {
    const holz = Color(0xFF8E6B42), tuch = Color(0xFF8C8A62);
    final bein = pen.stroke(holz, 2.2);
    for (final v in const [0.1, 0.52, 0.94]) {
      pen.c.drawLine(pen.p(0.2, v, 0), pen.p(0.8, v, 0.2), bein);
      pen.c.drawLine(pen.p(0.8, v, 0), pen.p(0.2, v, 0.2), bein);
    }
    pen.box(0.18, 0.03, 0.82, 0.98, 0.19, 0.23, tuch);
    pen.box(0.15, 0.03, 0.2, 0.98, 0.19, 0.24, holz);
    pen.box(0.8, 0.03, 0.85, 0.98, 0.19, 0.24, holz);
    pen.box(0.26, 0.06, 0.74, 0.24, 0.23, 0.31, const Color(0xFFEDE4CE));
    pen.box(0.2, 0.46, 0.8, 0.96, 0.23, 0.29, const Color(0xFF9A5B3A), edge: withAlpha(const Color(0xFFE3C08A), 0.7));
    for (final v in const [0.56, 0.84]) {
      pen.topRect(0.2, v, 0.8, v + 0.05, 0.291, pen.fill(const Color(0xFFE3C08A)));
    }
  }

  /// Bauchige Tonkrüge mit zwei Henkeln, einer liegt schräg.
  void _kruege(IsoPen pen) {
    void krug(double u, double v, double s, Color f) {
      pen.cylinder(u, v, 0.07 * s, 0, 0.06 * s, f, rTop: 0.12 * s);
      pen.sphere(u, v, 0.2 * s, 0.17 * s, f, squash: 1.05);
      pen.cylinder(u, v, 0.06 * s, 0.34 * s, 0.48 * s, f, rTop: 0.075 * s, top: shade(f, -0.6));
      final h = pen.stroke(shade(f, -0.15), 1.8 * s);
      for (final d in const [-1.0, 1.0]) {
        final o = pen.p(u, v, 0.42 * s).translate(d * 3 * s, 0), n = pen.p(u, v, 0.27 * s).translate(d * 6.5 * s, 0);
        pen.c.drawPath(
          Path()
            ..moveTo(o.dx, o.dy)
            ..quadraticBezierTo(o.dx + d * 6 * s, o.dy, n.dx, n.dy),
          h,
        );
      }
      final band = pen.p(u, v, 0.22 * s);
      pen.c.drawArc(Rect.fromCenter(center: band, width: 0.33 * s * IsoPen.rx, height: 0.13 * s * IsoPen.rx), 0.15, math.pi - 0.3, false, pen.stroke(withAlpha(const Color(0xFF5A2A1A), 0.75), 1.3));
    }

    krug(0.36, 0.32, 1.25, const Color(0xFFB9704A));
    krug(0.7, 0.42, 1.0, const Color(0xFFC98A5A));
    krug(0.46, 0.74, 0.75, const Color(0xFFA85F40));
  }

  void _generator(IsoPen pen) {
    const gelb = Color(0xFFD2A53A);
    pen.box(0.08, 0.2, 0.92, 0.26, 0, 0.06, _dunkel);
    pen.box(0.08, 0.76, 0.92, 0.82, 0, 0.06, _dunkel);
    pen.box(0.14, 0.24, 0.86, 0.78, 0.06, 0.4, _stahl);
    pen.box(0.16, 0.26, 0.6, 0.76, 0.4, 0.56, gelb, edge: withAlpha(_white, 0.35));
    pen.cylinder(0.3, 0.5, 0.04, 0.56, 0.59, _dunkel);
    pen.box(0.66, 0.34, 0.82, 0.68, 0.4, 0.5, shade(_stahl, -0.25));
    pen.cylinder(0.76, 0.42, 0.028, 0.5, 0.64, _dunkel);
    pen.onFront(0.78, () {
      final c = pen.c;
      for (var i = 0; i < 6; i++) {
        c.drawRect(Rect.fromLTRB(0.18 + i * 0.045, 0.12, 0.205 + i * 0.045, 0.34), Paint()..color = shade(_stahl, -0.5));
      }
      c.drawCircle(const Offset(0.66, 0.23), 0.1, Paint()..color = _dunkel);
      c.drawCircle(const Offset(0.66, 0.23), 0.06, Paint()..color = _chrom);
      c.drawCircle(const Offset(0.66, 0.23), 0.02, Paint()..color = _dunkel);
    });
    final rohr = pen.stroke(_dunkel, 2.4);
    for (final v in const [0.22, 0.8]) {
      pen.c.drawPath(
        Path()
          ..moveTo(pen.p(0.1, v, 0.04).dx, pen.p(0.1, v, 0.04).dy)
          ..lineTo(pen.p(0.1, v, 0.6).dx, pen.p(0.1, v, 0.6).dy)
          ..lineTo(pen.p(0.9, v, 0.6).dx, pen.p(0.9, v, 0.6).dy)
          ..lineTo(pen.p(0.9, v, 0.04).dx, pen.p(0.9, v, 0.04).dy),
        rohr,
      );
    }
  }

  void _kanister(IsoPen pen) {
    void einer(double u, double v, Color f) {
      pen.box(u, v, u + 0.3, v + 0.17, 0, 0.4, f, edge: withAlpha(_white, 0.25));
      pen.onFront(v + 0.17, () {
        pen.c.drawLine(Offset(u + 0.05, 0.06), Offset(u + 0.25, 0.34), _strich(shade(f, -0.35), 0.022));
        pen.c.drawLine(Offset(u + 0.25, 0.06), Offset(u + 0.05, 0.34), _strich(shade(f, -0.35), 0.022));
      });
      for (final d in const [0.05, 0.085, 0.12]) {
        pen.c.drawLine(pen.p(u + 0.06, v + d, 0.45), pen.p(u + 0.2, v + d, 0.45), pen.stroke(shade(f, -0.2), 1.3));
      }
      pen.cylinder(u + 0.25, v + 0.085, 0.028, 0.4, 0.46, _dunkel);
    }

    einer(0.12, 0.24, const Color(0xFF5F6844));
    einer(0.54, 0.28, const Color(0xFF7B7A52));
    einer(0.3, 0.6, const Color(0xFF5F6844));
  }
}
