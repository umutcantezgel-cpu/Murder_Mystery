import 'dart:math' as math;
import 'dart:ui';

import 'gewand.dart';
import 'palette.dart';
import 'zier.dart';

export 'gewand.dart';
export 'zier.dart';

part 'figur_koerper.dart';
part 'figur_kopf.dart';
part 'figur_sitz.dart';
part 'figur_zier.dart';
part 'figur_rokoko.dart';

/// Figuren 3.0: eine per Code gezeichnete, gegliederte Figur (2,5D-Ausschnitt).
///
/// Die Figur dreht sich stufenlos: aus der Blickrichtung auf dem Bildschirm
/// entstehen Gierwinkel, Seitenanteil [_Pose.seite] und Frontanteil [_Pose.front].
/// Daraus folgen Breite der Schultern, Lage der Gesichtszüge, Reihenfolge der
/// Gliedmaßen (fern hinter dem Körper, nah davor) und die Richtung, in die Beine
/// und Arme schwingen. Beine und Arme haben zwei Glieder (Knie, Ellbogen), der
/// Gang hat Bodenkontakt, Knieknick und Schulterschwung. Mantelschöße und Haare
/// schwingen nach. Im Stand atmet die Figur, verlagert das Gewicht und blinzelt.
/// Die Kleidung folgt dem Text des Kanons ([Gewand]).
///
/// Koordinaten: Ursprung an den Füßen, Bildschirm-Pixel bei Zoom 1, y nach oben negativ.
class FigurRig {
  const FigurRig();

  static const _tinte = Color(0xFF14101A);

  /// Gesamthöhe (Scheitel) bei Statur „normal“.
  static const hoehe = 60.0;

  void zeichne(
    Canvas c,
    FigurAussehen a, {
    required double sx,
    required double sy,
    double walk = 0,
    double moveAmt = 0,
    bool ghost = false,
    double ruhe = 0,
    bool suchen = false,
    bool befragen = false,
    double handlungsZeit = 0,
    Taetigkeit taetigkeit = Taetigkeit.keine,
    double taetigkeitsGrad = 0,
    double taetigkeitsZeit = 0,
    double rede = 0,
    double hocke = 0,
    double? sitz,
    SitzTeil teil = SitzTeil.ganz,
    ({double x, double y})? kopf,
    Last? traegt,
    bool schlaeft = false,
  }) {
    final p = _Pose(a, sx, sy, walk, moveAmt, ruhe, suchen, befragen, handlungsZeit,
        taetigkeit: taetigkeit, grad: taetigkeitsGrad, tz: taetigkeitsZeit, rede: rede, hocke: hocke, sitzt: sitz != null, traegt: traegt, schlaeft: schlaeft);
    if (sitz != null && !ghost) {
      // Wer sitzt, dreht nur den Kopf.
      final k = kopf == null
          ? p
          : _Pose(a, kopf.x, kopf.y, 0, 0, ruhe, suchen, befragen, handlungsZeit, taetigkeit: taetigkeit, grad: taetigkeitsGrad, tz: taetigkeitsZeit, rede: rede, sitzt: true, schlaeft: schlaeft);
      return _sitzend(c, p, k, sitz, teil);
    }

    c.save();
    if (suchen) {
      // Vorgebeugt zur Spur, aufrecht im Stand.
      c.translate(p.vorX * 2.2, 0);
    }

    // Reihenfolge: ferner Arm, Beine, Rumpf, naher Arm, Kopf. Im Rücken sind beide
    // Arme vor dem Rumpf zu sehen (an den Seiten), von vorn ebenso.
    if (!ghost) {
      _bein(c, p, p.fernSeite);
      _bein(c, p, p.nahSeite);
    }
    // Der Oberkörper wiegt über dem Standbein und lehnt sich in den Schritt;
    // die Füße bleiben, wo sie stehen.
    c.translate(p.gewicht + p.wiegen, -p.wippen);
    if (p.move > 0) {
      c.translate(0, p.hueftY);
      c.skew(-0.07 * p.vorX * p.move, 0);
      c.translate(0, -p.hueftY);
    }
    // In der Hocke sinkt der Rumpf zwischen die Knie und lehnt sich vor; der Kopf
    // geht mit, bleibt aber, wie er ist.
    if (p.hocke > 0) {
      c.save();
      c.translate(0, p.hueftY + p.sinken);
      c.scale(1 + 0.05 * p.hocke, 1 - _Pose._stauchen * p.hocke);
      c.skew(-0.3 * p.vorX * p.hocke, 0);
      c.translate(0, -p.hueftY);
    }
    if (p.profil) _arm(c, p, p.fernSeite, hinten: true);
    // Langes Haar und Zopf liegen hinter Hals und Schultern.
    _haarHinten(c, _kopfMitte(p), _Kopf._r, p);
    _rumpf(c, p, ghost: ghost);
    if (p.profil) {
      _arm(c, p, p.nahSeite, hinten: false);
    } else {
      _arm(c, p, -1, hinten: false);
      _arm(c, p, 1, hinten: false);
    }
    if (!ghost && a.gewand.zier.contains(Zier.stola)) _stola(c, p);
    if (p.hocke > 0) {
      c.restore();
      c.translate(p.vorX * 5.5 * p.hocke, p.sinken + (p.hueftY - p.schulterY) * _Pose._stauchen * p.hocke + math.max(0, p.vorY) * 1.6 * p.hocke);
    }
    _kopf(c, p);
    if (p.schirm) _schirm(c, p);
    // Beim Schluck liegt die Tasse vor dem Gesicht, der Hörer am Ohr: den Arm noch einmal
    // darüber. Die Lupe im Jubel hält er neben den Hut.
    if (p.armVorKopf) {
      final gestenSeite = p.profil ? p.nahSeite : (p.seite >= 0 ? 1.0 : -1.0);
      _arm(c, p, gestenSeite, hinten: false);
    }
    c.restore();
  }
}

/// Aussehen einer Figur für das Rig: Farben aus dem Kanon plus abgeleitete,
/// feste Merkmale (Frisur, Brille, Bart, Schal). Die Ableitung hängt nur vom
/// Aussehen ab, nie vom Abend: gleiche Figur, gleiches Bild.
class FigurAussehen {
  FigurAussehen({
    required this.mantel,
    required this.haut,
    required this.haar,
    required this.hutFarbe,
    required String hut,
    required this.statur,
    required this.kleid,
    bool? weiblich,
    String? kleidung,
    String? merkmal,
  })  : weiblich = weiblich ?? kleid,
        hut = Merkmale.kopf(hut, kleidung, merkmal),
        merkmale = Merkmale.lies(kleidung, merkmal),
        variante = fnv32('${mantel.toARGB32()}|${haut.toARGB32()}|${haar.toARGB32()}|$hut|$statur|$kleid|${weiblich ?? kleid}') {
    final v = variante;
    final hell = haar.computeLuminance();
    grau = !kind && hell > 0.38 && (haar.r - haar.b).abs() < 0.12;
    frisur = switch (this.hut) {
      'bun' || 'haube' || 'haartuch' => Frisur.kurz,
      _ when merkmale.frisur != null => Frisur.values.byName(merkmale.frisur!),
      _ when kleid || this.weiblich => const [Frisur.lang, Frisur.zopf, Frisur.lang, Frisur.locken, Frisur.seitenscheitel][v % 5],
      _ when grau && v % 3 == 0 => Frisur.glatze,
      _ => const [Frisur.kurz, Frisur.seitenscheitel, Frisur.zurueck, Frisur.locken, Frisur.kurz, Frisur.seitenscheitel][v % 6],
    };
    brille = merkmale.brille ?? (v >> 3) % 5 == 0;
    bart = kind ? 0 : merkmale.bart != null && !this.weiblich ? merkmale.bart! : kleid || this.weiblich ? 0 : const [0, 0, 1, 0, 2, 0, 0][(v >> 5) % 7];
    schal = merkmale.schal ?? (v >> 7) % 6 == 0;
    final dunklerMantel = shade(mantel, -0.5);
    hose = kleid ? shade(haut, -0.42) : mix(dunklerMantel, const Color(0xFF1C1A20), 0.55);
    hemd = const [Color(0xFFEDE6D6), Color(0xFFE2E7EC), Color(0xFFF2E9D8), Color(0xFFDCD3C4)][(v >> 9) % 4];
    krawatte = const [Color(0xFF7A1E28), Color(0xFF243650), Color(0xFF3B2A20), Color(0xFF4A5A30), Color(0xFF6A4A12)][(v >> 11) % 5];
    akzent = const [Color(0xFF9A2A2A), Color(0xFFB8955A), Color(0xFF2F5A6A), Color(0xFF6A3A6A)][(v >> 13) % 4];
    augen = const [Color(0xFF2A1A10), Color(0xFF3A5A7A), Color(0xFF4A3A1A), Color(0xFF2E4A30)][(v >> 15) % 4];
    schuh = const [Color(0xFF0E0C0E), Color(0xFF2A1A12), Color(0xFF151318)][(v >> 17) % 3];
    gewand = Gewand.fuer(
      text: kleidung,
      mantel: mantel,
      hemd: hemd,
      hose: hose,
      schuh: schuh,
      kleid: kleid,
      weiblich: this.weiblich,
      hut: this.hut,
      variante: v,
      merkmale: merkmale,
    );
  }

  final Color mantel;
  final Color haut;
  final Color haar;
  final Color hutFarbe;
  final String hut;
  final String statur;

  /// Ein Kind: kurze Beine, ein rundes Gesicht, weder Bart noch Schminke.
  bool get kind => statur == 'child';
  final bool kleid;

  /// Was der Kanon an Erkennungszeichen nennt.
  final Merkmale merkmale;

  /// Weibliche Figur: kein Bart, Frisuren wie beim Kleid.
  final bool weiblich;

  /// Das Haar ist hochgesteckt (Dutt, Haube, umgebundenes Tuch).
  bool get hochgesteckt => hut == 'bun' || hut == 'haube' || hut == 'haartuch';

  /// Fester Hash des Aussehens (Quelle aller abgeleiteten Merkmale), auf
  /// allen Plattformen gleich (Web wie nativ).
  final int variante;

  late final bool grau;
  late final Frisur frisur;
  late final bool brille;

  /// 0 kein Bart, 1 Schnurrbart, 2 Vollbart.
  late final int bart;
  late final bool schal;
  late final Color hose;
  late final Color hemd;
  late final Color krawatte;
  late final Color akzent;
  late final Color augen;
  late final Color schuh;

  /// Kleidung nach dem Text des Kanons.
  late final Gewand gewand;
}

/// FNV-1a über die Codeeinheiten, 31 Bit. Die Multiplikation läuft in
/// 16-Bit-Hälften, damit sie im Web (Gleitkommazahlen) genau bleibt.
int fnv32(String s) {
  var h = 0x811C9DC5;
  for (final c in s.codeUnits) {
    h = (h ^ c) & 0xffffffff;
    final lo = h & 0xffff, hi = h >> 16;
    h = (lo * 0x01000193 + (((hi * 0x01000193) & 0xffff) << 16)) & 0xffffffff;
  }
  return h & 0x7fffffff;
}

/// Ruhige Tätigkeit einer stehenden Figur (NPC-Leben, nur Darstellung).
enum Taetigkeit { keine, uhr, notiz, tasse, verschraenkt, umsehen, reden, zuhoeren, lachen, jubel, hurra, zeitung, geben, winken, foto, tanz, putzen, wischen, fegen, stricken, lesen, einschenken, telefon, schlafen, lauschen, seil, kette, greifen, ruetteln, musizieren, schwimmen, schaufeln, kohlen, ruehren, falten, schaelen, schneiden, sortieren, zaehlen, essen, malen, kurbeln, klopfen, buegeln }

/// Bei einer Lehne zum Betrachter kommen erst die Beine, dann das Möbel, dann der Rest.
enum SitzTeil { ganz, beine, rumpf }

/// Frisuren des Rigs (aus dem Aussehen abgeleitet).
enum Frisur { kurz, seitenscheitel, zurueck, locken, lang, zopf, glatze, peruecke }

/// Abgeleitete Pose eines Bildes: Drehung, Proportionen, Gang, Ruhe.
class _Pose {
  _Pose(this.a, double sx, double sy, this.walk, double moveAmt, this.ruhe, this.suchen, this.befragen, this.handlungsZeit,
      {this.taetigkeit = Taetigkeit.keine, double grad = 0, this.tz = 0, double rede = 0, this.hocke = 0, this.sitzt = false, this.traegt, bool schlaeft = false})
      : move = moveAmt.clamp(0.0, 1.0),
        grad = (suchen || befragen || moveAmt > 0.3) ? 0.0 : grad.clamp(0.0, 1.0) {
    // Gierwinkel: 0 = zum Betrachter, ±π/2 = seitlich, π = abgewandt.
    final l = math.sqrt(sx * sx + sy * sy);
    final dx = l < 1e-6 ? 0.0 : sx / l, dy = l < 1e-6 ? 1.0 : sy / l;
    seite = dx;
    front = dy;
    seiteAbs = seite.abs();
    frontAbs = front.abs();
    profil = seiteAbs > 0.72;
    nahSeite = seite >= 0 ? 1.0 : -1.0;
    fernSeite = -nahSeite;
    // Vorwärtsrichtung der Glieder auf dem Bildschirm (seitlich flach, frontal verkürzt).
    vorX = seite;
    vorY = front;
    final (w, h) = switch (a.statur) {
      'slim' => (0.86, 1.0),
      'broad' => (1.22, 0.98),
      'tall' => (0.94, 1.12),
      'small' => (0.92, 0.86),
      'child' => (0.84, 0.64),
      _ => (1.0, 1.0),
    };
    wm = w;
    hm = h;
    final atem = ruhe == 0 ? 0.0 : math.sin(ruhe * 1.3);
    atmen = 0.5 + 0.5 * atem;
    gewicht = ruhe == 0 ? 0.0 : math.sin(ruhe * 0.35) * 0.7;
    final drehung = ruhe == 0 ? 0.0 : math.sin(ruhe * 0.21 + 1.3) * 0.5;
    kopfDrehung = taetigkeit == Taetigkeit.umsehen ? drehung + (math.sin(tz * 0.85) * 0.95 - drehung) * this.grad : drehung;
    // Ein Schluck alle fünf Sekunden (1,6 s lang), weich ein und aus.
    final sp = (tz % 5.0) / 1.6;
    final roh = sp < 1 ? math.sin(sp * math.pi) : 0.0;
    schluck = taetigkeit == Taetigkeit.tasse || taetigkeit == Taetigkeit.essen ? roh * roh * (3 - 2 * roh) : 0.0;
    blickRunter = switch (taetigkeit) {
          Taetigkeit.uhr || Taetigkeit.notiz || Taetigkeit.lesen || Taetigkeit.schlafen => 1.0,
          Taetigkeit.zeitung || Taetigkeit.putzen || Taetigkeit.stricken || Taetigkeit.einschenken || Taetigkeit.musizieren => 0.7,
          Taetigkeit.ruehren || Taetigkeit.falten || Taetigkeit.schaelen || Taetigkeit.schneiden || Taetigkeit.sortieren || Taetigkeit.buegeln => 0.75,
          Taetigkeit.wischen || Taetigkeit.fegen || Taetigkeit.greifen || Taetigkeit.schaufeln || Taetigkeit.kohlen || Taetigkeit.kurbeln => 0.5,
          Taetigkeit.malen || Taetigkeit.zaehlen || Taetigkeit.klopfen => 0.25,
          Taetigkeit.tasse || Taetigkeit.essen => 0.35 * (1 - schluck),
          _ => 0.0,
        } *
        this.grad;
    redet = math.max(rede.clamp(0.0, 1.0), taetigkeit == Taetigkeit.reden ? this.grad : 0.0);
    nicken = befragen
        ? math.sin(handlungsZeit * 2.6) * 0.5
        : redet * (math.sin(tz * 3.3) * 0.35 + math.sin(tz * 5.1) * 0.2) +
            switch (taetigkeit) {
              // Zweimal kurz nicken, dann wieder ruhig zuhören.
              Taetigkeit.zuhoeren => tz % 2.6 < 0.9 ? math.pow(math.sin(tz % 2.6 / 0.9 * 2 * math.pi), 2) * 1.0 : 0.0,
              Taetigkeit.lachen => -0.6 + math.sin(tz * 15) * 0.25,
              // Der Kopf sinkt mit jedem Atemzug ein wenig.
              Taetigkeit.schlafen => 0.9 + math.sin(tz * 1.2) * 0.45,
              _ => 0.0,
            } *
            this.grad;
    lachen = taetigkeit == Taetigkeit.lachen ? this.grad : taetigkeit == Taetigkeit.hurra ? this.grad * 0.45 : 0.0;
    // Silben: Der Mund geht unregelmäßig auf und zu, mit kurzen Pausen.
    mundAuf = taetigkeit == Taetigkeit.lachen
        ? (0.75 + 0.25 * math.sin(tz * 15)) * this.grad
        : taetigkeit == Taetigkeit.hurra
        ? 0.8 * this.grad
        : (math.sin(tz * 11.3) * 0.6 + math.sin(tz * 6.7 + 1) * 0.5).clamp(0.0, 1.0) * (math.sin(tz * 1.9 + 0.6) > -0.75 ? redet : 0.0);
    // Am höchsten, wenn die Beine aneinander vorbeigehen, am tiefsten im weiten Schritt.
    wippen = math.cos(walk).abs() * 1.5 * move +
        math.sin(tz * 15).abs() * 0.55 * lachen +
        (taetigkeit == Taetigkeit.jubel ? math.sin(tz * 7).abs() * 1.5 * this.grad : 0) +
        (taetigkeit == Taetigkeit.hurra ? math.sin(tz * 6).abs() * 3.6 * this.grad : 0);
    wiegen = -math.cos(walk) * 0.8 * frontAbs * move;
    // Blinzeln: kurz alle paar Sekunden, je Figur versetzt.
    final takt = handlungsZeit < 0 ? 1.0 : ((ruhe == 0 ? handlungsZeit + walk * 0.1 : ruhe) * 0.7 + a.variante % 97 * 0.13) % 4.3;
    blinzeln = schlaeft || takt < 0.11 || (taetigkeit == Taetigkeit.schlafen || taetigkeit == Taetigkeit.lauschen) && this.grad > 0.5;
  }

  final FigurAussehen a;
  final double walk;
  final double move;

  /// Was sie gerade trägt, statt dessen, was zur Kleidung gehört.
  final Last? traegt;
  bool get schirm => traegt == Last.schirm;

  /// Wie tief die Figur in der Hocke ist (0..1).
  final double hocke;

  /// Sitzt auf einem Stuhl oder einer Bank: Die Hände liegen auf dem Schoß.
  final bool sitzt;

  /// Um wie viel die Hüfte in der Hocke sinkt und der Rumpf kürzer wird.
  double get sinken => 9.0 * hm * hocke;
  static const _stauchen = 0.24;

  final double ruhe;
  final bool suchen;
  final bool befragen;
  final double handlungsZeit;
  final Taetigkeit taetigkeit;

  /// Wie weit die Tätigkeit eingeblendet ist (0..1); 0 beim Gehen und in Gesten.
  final double grad;

  /// Zeit seit Beginn der Tätigkeit (Sekunden).
  final double tz;

  late final double schluck, blickRunter;

  /// Die Hand ist am Gesicht und liegt davor.
  bool get armVorKopf => grad > 0.4 && (schluck > 0.35 || taetigkeit == Taetigkeit.jubel || taetigkeit == Taetigkeit.telefon);

  /// Wie sehr die Figur gerade redet, wie weit der Mund dabei offen steht und
  /// wie sehr sie lacht (0..1).
  late final double redet, mundAuf, lachen;

  late final double seite, front, seiteAbs, frontAbs;
  late final bool profil;
  late final double nahSeite, fernSeite, vorX, vorY;
  late final double wm, hm;
  late final double atmen, gewicht, kopfDrehung, nicken, wippen, wiegen;
  late final bool blinzeln;

  double get _drehbreite => 0.62 + 0.38 * frontAbs;
  double get schulterBreite => (a.weiblich ? 7.7 : 8.7) * wm * _drehbreite;
  double get taillenBreite => (a.weiblich ? 5.7 : a.gewand.gesteppt || a.gewand.schnitt == Schnitt.kapuzenpulli ? 8.1 : 7.3) * wm * _drehbreite;
  double get hueftBreite => 8.4 * wm;

  /// Halbe Weite am Saum: Kleid ausgestellt, Mantel leicht, Jacken gerade.
  double get saumWeite =>
      switch (a.gewand.schnitt) {
        Schnitt.kleid => a.gewand.reifrock ? 18.0 : a.gewand.bodenlang ? 13.6 : 12.2,
        Schnitt.mantel || Schnitt.schuerze => a.weiblich ? 9.8 : 10.4,
        Schnitt.gehrock => 10.0,
        Schnitt.kapuzenpulli || Schnitt.pulli => a.weiblich ? 7.4 : 8.2,
        _ => a.weiblich ? 7.6 : a.gewand.gesteppt ? 8.8 : 8.3,
      } *
      wm *
      _drehbreite;
  double get schulterY => -41.0 * hm;
  double get tailleY => -27.0 * hm;
  double get hueftY => -24.5 * hm;
  double get kopfY => -41.0 * hm - 10.2;
  double get oberschenkel => 11.45 * hm;
  double get unterschenkel => 11.2 * hm;
  double get oberarm => 9.0 * hm;
  double get unterarm => 8.4 * hm;
}
