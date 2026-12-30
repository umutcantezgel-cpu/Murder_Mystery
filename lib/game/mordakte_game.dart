import 'dart:async' show Timer;
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show FocusNode, KeyEventResult;
import 'package:mordakte_core/mordakte_core.dart';

import '../app/bildwaage.dart';
import '../klang/klang.dart';
import '../klang/quellen.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../party/karten_aktion.dart';
import '../session/game_session.dart';
import '../stil/ruhiger_takt.dart';
import '../stil/schonung.dart';
import '../ui/pfade.dart';
import 'iso_math.dart';
import 'ortslager.dart';
import 'scene/belebung.dart';
import 'scene/becken.dart';
import 'scene/figure_painter.dart';
import 'scene/zier.dart' show Zier;
import 'scene/fussspuren.dart';
import 'scene/gruppen.dart';
import 'scene/klassen_ebene.dart';
import 'scene/kleintiere.dart';
import 'scene/lighting.dart';
import 'schleichen.dart';
import 'standfelder.dart';
import 'standfiguren.dart';
import 'szenen_erweiterung.dart';
import 'scene/markers.dart';
import 'scene/menge.dart';
import 'scene/morgensonne.dart';
import 'scene/nebel.dart';
import 'scene/palette.dart';
import 'scene/party_props.dart';
import 'scene/prop_painter.dart';
import 'scene/schatten.dart';
import 'scene/regie_zeichen.dart';
import 'scene/regungen.dart';
import 'scene/ruhestatt.dart';
import 'scene/schleich_zeichen.dart';
import 'scene/ding_oeffnung.dart';
import 'scene/sitzgelegenheit.dart';
import 'scene/spiegel.dart';
import 'scene/standbild.dart';
import 'scene/vorrat.dart';
import 'scene/static_scene.dart';
import 'scene/wahl_zeichen.dart';
import 'scene/wall_painter.dart' show WallPainter, kDoorTop;
import 'scene/weather.dart';
import 'scene/ziehnebel.dart';

part 'auf_dem_bild.dart';
part 'mauszeiger.dart';
part 'welt_im_browser.dart';

/// Ziel des Aktionsknopfs.
class ActionTarget {
  /// Hotspot-, Verdächtigen-, Item- oder Spieler-ID; leer bei `cancel`.
  final String id;
  final String label;

  /// `search`, `lab`, `hide`, `body`, `blood`, `npc`, `item`, `trace`, `revive`, `cancel`.
  final String kind;
  final double x, y, z;
  final String name;

  /// Ziel ist eine Figur (Namensschild über dem Kopf), auch wenn [kind] die
  /// Lupe zeigt, weil die Figur untersucht wird (Partymodus, E-038).
  final bool figur;

  const ActionTarget({
    required this.id,
    required this.label,
    required this.kind,
    required this.x,
    required this.y,
    this.z = 0,
    this.name = '',
    this.figur = false,
  });

  bool get isCancel => kind == 'cancel';

  bool sameAs(ActionTarget? o) => o != null && o.id == id && o.label == label && o.kind == kind;
}

class _Sample {
  final double t, x, y, f;
  const _Sample(this.t, this.x, this.y, this.f);
}

/// Interpolierte Position einer fremden Figur (~120 ms Puffer).
class _Track {
  final List<_Sample> samples = [];
  double x = 0, y = 0;
  double facing = math.pi / 4;

  /// Wohin eine stehende Figur schauen will.
  double wunsch = double.nan;
  double walk = 0;
  double move = 0;
  bool init = false;

  void add(double t, double x, double y, double f) {
    samples.add(_Sample(t, x, y, f));
    if (samples.length > 12) samples.removeAt(0);
  }

  /// Genau diese Stelle, ohne Puffer (exakte Figuren der Szene).
  void setze(double t, double x, double y, double f) {
    samples
      ..clear()
      ..add(_Sample(t, x, y, f));
  }

  /// [teleport]: Sprünge über drei Kacheln setzen die Figur ohne Laufanimation um.
  void step(double rt, double dt, {bool useReportedFacing = true, bool teleport = true}) {
    if (samples.isEmpty) return;
    double nx, ny, nf;
    if (rt <= samples.first.t) {
      nx = samples.first.x;
      ny = samples.first.y;
      nf = samples.first.f;
    } else if (rt >= samples.last.t) {
      nx = samples.last.x;
      ny = samples.last.y;
      nf = samples.last.f;
    } else {
      var i = 0;
      while (i < samples.length - 2 && samples[i + 1].t < rt) {
        i++;
      }
      final a = samples[i], b = samples[i + 1];
      final k = ((rt - a.t) / math.max(1e-6, b.t - a.t)).clamp(0.0, 1.0);
      nx = a.x + (b.x - a.x) * k;
      ny = a.y + (b.y - a.y) * k;
      nf = k < 0.5 ? a.f : b.f;
    }
    if (!init) {
      x = nx;
      y = ny;
      facing = useReportedFacing ? nf : facing;
      init = true;
      return;
    }
    final dx = nx - x, dy = ny - y;
    final d = math.sqrt(dx * dx + dy * dy);
    if (teleport && d > 3) {
      // Teleport
      x = nx;
      y = ny;
      return;
    }
    final speed = dt > 0 ? d / dt : 0.0;
    final moving = speed > 0.3;
    move += ((moving ? 1.0 : 0.0) - move) * math.min(1.0, dt * 10);
    walk += d * 7.5;
    if (moving) {
      facing = _lerpAngle(facing, math.atan2(dy, dx), math.min(1.0, dt * 12));
    } else if (useReportedFacing) {
      facing = _lerpAngle(facing, nf, math.min(1.0, dt * 8));
    }
    x = nx;
    y = ny;
  }
}

double _lerpAngle(double a, double b, double t) {
  var d = (b - a) % (math.pi * 2);
  if (d > math.pi) d -= math.pi * 2;
  if (d < -math.pi) d += math.pi * 2;
  return a + d * t;
}

/// Teilchen der kleinen Effekte (Seifenblasen, Staub, Ruß) in Szenen-Pixeln.
class _Teilchen {
  _Teilchen(this.x, this.y, this.vx, this.vy, this.max, this.r, this.farbe, {this.blase = false, this.wachsen = 0});
  double x, y, vx, vy, r, life = 0;
  final double max, wachsen;
  final Color farbe;
  final bool blase;
}

/// Türblatt mit Feder: Winkel und Winkelgeschwindigkeit.
/// Etwas Gezeichnetes mit seiner Tiefe; [feld] umschließt alles Gemalte.
typedef _Ding = ({double tiefe, int rang, Rect feld, void Function(Canvas c) malen});

class _Tuer {
  double winkel = 0.32, tempo = 0;
  bool offen = false, neu = true;
}

/// Wie weit ein Möbel gerade offen steht (0 zu, 1 offen).
class _DingGang {
  double grad = 0;
  bool offen = false, aus = false;
}

class _Nebel {
  _Nebel(this.sicht)
      : offen = sicht > 0.5,
        erinnert = sicht > 0.5;
  double sicht;
  bool offen;

  /// Der Raum war schon einmal im Sichtfeld: Sein Schleier ist dann leichter.
  bool erinnert;
  Offset? ursprung;
}

class _Smoke {
  double x, y, vx, vy, life, max, r;
  _Smoke(this.x, this.y, this.vx, this.vy, this.max, this.r) : life = 0;
}

class _LocalPing {
  final double x, y;
  final bool ok;
  double age = 0;
  _LocalPing(this.x, this.y, this.ok);
}

/// Die isometrische Spielszene. Liest `session.world.value` direkt pro Frame.
class MordakteGame extends Game with KeyboardEvents {
  MordakteGame({required this.session}) {
    session.world.addListener(_merkeSprung);
  }

  final GameSession session;

  /// Wohin die Sitzung den Detektiv gesetzt hat und ob das hinter einem Fenster geschah. Steht in nur einem Weltbild;
  /// ruht die Szene gerade, kommt schon das nächste, bevor sie hinsieht, und die Figur glitte durch die Wände zum Ziel.
  ({double x, double y, bool verdeckt})? _sprung;

  void _merkeSprung() {
    if (session.world.value case WorldSnapshot(correctX: final x?, correctY: final y?)) _sprung = (x: x, y: y, verdeckt: _verdeckt);
  }

  /// Fokus der Szene (für Tastatur).
  FocusNode? focusNode;

  /// Joystick-Vektor in Bildschirmrichtung, Länge 0..1.
  Offset stick = Offset.zero;

  /// Benutzer-Zoom (Pinch/Mausrad).
  double userZoom = debugInitialZoom;

  /// Nur für Entwicklungs-Vorschau/Screenshots.
  static double debugInitialZoom = 1;

  /// Kamera passt Zoom und Ausschnitt an Detektiv und Ziele an (Partykarte,
  /// braucht eine Sitzung mit [SzenenKamera]); sonst der feste Zoom wie bisher.
  bool kameraPassend = false;

  /// Vom Bedienfeld verdeckter Teil des Bildes; der Ausschnitt liegt im Rest.
  SzenenRand sichtRand = SzenenRand.keiner;

  /// Hintergrund außerhalb der Karte statt reinem Schwarz (Palette der Akte).
  SzenenUmgebung? umgebung;

  /// Aktuelles Ziel für den Aktionsknopf.
  final ValueNotifier<ActionTarget?> target = ValueNotifier(null);

  /// Kennung des goldenen Zeichens, zu dem [triggerAction] führt, solange in Reichweite nichts zu tun ist.
  final ValueNotifier<String?> zumZiel = ValueNotifier(null);

  /// Zeigt die Maus auf etwas, das ein Klick anspricht oder anfasst (PC)? Dann wird der Zeiger zur Hand.
  final ValueNotifier<bool> greifbar = ValueNotifier(false);
  Offset? _maus;
  ActionTarget? _gezeigt;
  double _mausGeprueft = 0;

  /// Fortschritt der eigenen Kanal-Aktion (0..1), für den Aktionsknopf.
  final ValueNotifier<double> channelProgress = ValueNotifier(0);

  /// Farben des aktuellen Szenarios.
  ScenePalette get palette => _pal;

  // --- Szene ---
  StaticScene? _scene;
  String? _scenarioId;

  /// Gebackene Szenen anderer Ebenen ([SzenenEbenen], M7a): Der Weg die
  /// Treppe hinauf und zurück backt nicht neu. Höchstens [_szenenHalten]
  /// neben der gezeigten, die am längsten nicht gezeigte geht zuerst.
  final Map<String, StaticScene> _szenen = {};

  /// So lange wartet diese Welt schon auf den Ort der vorigen Seite ([Ortslager.gleichFrei]).
  double? _ortSeit;
  static const _szenenHalten = 2;

  /// Dauer der Überblendung nach einem Ebenenwechsel (Sekunden).
  static const ebenenBlende = 0.3;

  /// Restzeit der Überblendung (0 ohne Wechsel).
  double _blende = 0;

  /// Restzeit der Überblendung nach einem Ebenenwechsel (Tests).
  @visibleForTesting
  double get blende => _blende;

  /// Szenario-Kennungen, deren Szenen gerade gebacken bereitliegen (Tests).
  @visibleForTesting
  Set<String> get szenenImSpeicher => {..._szenen.keys, ?_scenarioId};

  /// Wie oft eine Szene neu gebacken wurde (Tests).
  @visibleForTesting
  int szenenGebacken = 0;
  bool _buildFailed = false;
  TileGrid? _grid;
  ScenePalette _pal = ScenePalette.fallback;
  final FigurePainter _fig = FigurePainter();
  final TextCache _text = TextCache();
  MarkerPainter? _markers;
  LightingRenderer? _lighting;
  Standbild? _standbild;

  /// Sonne am Morgen draußen ([SzenenLicht.tag]), sonst `null`.
  Morgensonne? _sonne;

  // Zwischenstände der Darstellung im Browser (siehe [_ImBrowser]).
  final Standfiguren _standfiguren = Standfiguren();
  final Standfelder _standfelder = Standfelder();

  /// Was von [_bewegteDinge] nur dasteht, erkannt an seinem Maler: was es gerade tut, wer es ist und wohin er schaut.
  final Map<void Function(Canvas c), ({Object? stand, String? wer, double blick})> _ruhende = {};

  /// Leute und Tiere mit ihren Füßen. [_legeAufsBild] legt sie oben auf das fertige Bild;
  /// wer aus [_standfiguren] kommt (`alsBild`), braucht dafür keine eigene Ebene.
  final Map<void Function(Canvas c), ({Offset fuss, bool alsBild})> _regsame = {};
  StaticScene? _innenSzene, _lichtSzene;
  _Nachtlicht? _nacht;
  bool _lichtLiegt = false;
  final Map<(int, int), bool> _innenZellen = {};
  double _lichtGeprueft = -1;

  /// Steht alles, was im Bild ist? Im Browser entsteht ein Ort nach und nach, bis dahin hängt in
  /// [GameView] ein Vorhang davor. Sonst von Anfang an wahr.
  final ValueNotifier<bool> bereit = ValueNotifier(!Schonung.an);

  /// Ist die eigene Figur schon ein Stück gelaufen, und hat sie schon etwas getan? Danach
  /// richten sich die Hinweise für den Anfang ([ErsteSchritte]).
  final ValueNotifier<bool> gelaufen = ValueNotifier(false), gehandelt = ValueNotifier(false);

  /// Geht oder ging sie schon einmal jemandem von selbst hinterher?
  final ValueNotifier<bool> gefolgt = ValueNotifier(false);
  double _strecke = 0;
  Standbild? _bereitFuer;

  /// Diese Welt liegt über einer anderen, die stillsteht. Zeigen beide denselben Ort, nimmt sie deren Haus mit ([Ortslager.leihe]).
  bool darfLeihen = false;
  StaticScene? _geliehen;

  /// Das Haus, das gerade zu sehen ist (Tests).
  @visibleForTesting
  StaticScene? get ort => _scene;

  /// Die Seite blendet noch ein: Solange fängt die Welt nicht an zu entstehen, sonst bliebe die
  /// Blende auf halbem Weg stehen.
  bool wartet = false;
  final Anlauf _anlauf = Anlauf();
  Rect _lichtFeld = Rect.zero;
  final Ziehnebel _gelaendenebel = Ziehnebel(), _stadtnebel = Ziehnebel();

  /// Spuren der hervorgehobenen Personen (Rückblende).
  Fussspuren? _spuren;

  /// Ruhige Stellen aus dem [Standbild] statt jedes Mal neu (Tests und
  /// Messungen vergleichen beides).
  @visibleForTesting
  static bool mitStandbild = true;

  /// Neu gemalte Bildstücke der laufenden Szene (Tests).
  @visibleForTesting
  int get standbilderGemalt => _standbild?.gemalt ?? 0;
  int get stueckeZuSpaet => _standbild?.zuSpaet ?? 0;
  int get stueckeVoraus => _standbild?.voraus ?? 0;
  WeatherSystem? _weather;

  double _time = 0;
  double _lastDt = 1 / 60;

  // --- Kamera ---
  Offset _cam = Offset.zero;
  bool _camInit = false;
  double _zoom = 1;

  /// Grundzoom der passenden Kamera (ohne Pinch), sanft nachgeführt.
  double _zoomBasis = 1;
  static const double _camY = 0.5;

  // --- eigener Spieler ---
  double _px = 0, _py = 0, _pf = math.pi / 4;
  bool _hasPos = false;
  double _walk = 0, _moveAmt = 0;

  /// Trägheit der eigenen Figur: Anteil der Sollgeschwindigkeit (0..1) und
  /// zuletzt gewünschte Richtung auf dem Bildschirm (Anlaufen und Abbremsen).
  double _tempo = 0;
  Offset _richtung = Offset.zero;

  /// Szenenregie: 0 = freie Kamera, 1 = Zweier-Einstellung auf Detektiv und Handlungsziel.
  double _regie = 0;

  /// Etablierungsschwenk beim ersten Betreten einer Akte (0..1, −1 = aus).
  double _intro = -1;
  bool _introOffen = false;

  /// Der Schwenk läuft nach Wanduhr: Auf langsamen Geräten (gekappte
  /// Bildzeit) dauert er sonst ewig. Ist die Spielzeit weiter, gilt sie.
  final Stopwatch _introUhr = Stopwatch();
  double _introZeit = 0;

  /// Kinobalken während des Schwenks (1 = voll, blendet zum Ende aus).
  double _introBalken = 0;
  static final Set<String> _introGespielt = {};

  // Tippen-zum-Gehen: Wegpunkte (Welt), Ziel einer Handlung und die Zielmarke.
  List<Offset>? _tippWeg;
  String? _tippAktion;
  Offset? _tippMarke;
  double _tippMarkeT = 0;

  /// Ziel des Tippwegs und ob er in Reichweite davor endet (zum Neuplanen).
  Offset? _tippZielPunkt;
  bool _tippNah = false;

  /// Hängenbleiben auf dem Tippweg: Stelle und Zeit seit dem letzten
  /// Fortschritt; ein zweites Hängen nach dem Neuplanen bricht ab.
  Offset _haengAb = Offset.zero;
  double _haengT = 0;
  bool _neuGeplant = false;
  double _lastSendT = -1;
  double _sentX = double.nan, _sentY = double.nan, _sentF = double.nan;
  double _farTimer = 0;

  // --- Netzwerkdaten ---
  WorldSnapshot? _lastWorld;
  double _worldRecvT = 0;
  final Map<String, _Track> _tracks = {};
  Set<Pt> _openDoors = {};
  int _caseVersion = -1;

  // --- Effekte ---
  final List<_Smoke> _smoke = [];
  final List<_LocalPing> _localPings = [];
  final math.Random _rnd = math.Random(3);
  double _nextFlash = 6;
  double _flashT = -1;
  double _flash = 0;
  double _actionPulse = 0;

  @override
  Color backgroundColor() => _pal.background;

  // ---------------------------------------------------------------------------
  // Öffentliche API für GameView

  void triggerAction() {
    if (_fuehrung?.eingabeGesperrt == true) return;
    final t = target.value;
    if (_freiSeit >= 0 && _time - _freiSeit < 0.45) return;
    if (t == null) {
      if (zumZiel.value != null) geheZumZiel();
      return;
    }
    // Unterwegs zu einem angetippten Ort gilt die Taste diesem Ort und nicht der Tür, an der der Weg
    // vorbeiführt: Sonst fällt sie dem Detektiv vor der Nase zu.
    if (t.kind == 'ding' && _tippAktion != null) return;
    if (t.isCancel) {
      session.send(const CancelAction());
    } else {
      // Aktuelle Position zuerst senden, sonst startet der Server den Kanal an
      // einer veralteten Stelle und bricht ihn beim nächsten Move sofort ab.
      _flushPose();
      final ding = t.kind == 'ding' ? _dingVon(t.id) : null;
      if (ding == null) {
        _erledigt = (t.id, Offset(_px, _py));
        session.send(Interact(t.id));
      } else {
        if (_dingStand[(ding.x, ding.y)] == DingStand.verschlossen) _ruettle(ding);
        _greifeZu(Zugriff.greifen, ding.x, ding.y);
        final regung = _letzteRegung;
        _dingSzene?.benutzeDing(ding.x, ding.y);
        // Das Klavier spielt weiter, und ein offener Schrank geht wieder zu. Alles andere ist damit getan, auch das Naschen.
        final offen = _tuerAn(ding.x, ding.y) == null && _dingSzene?.dinge[(ding.x, ding.y)] == DingStand.offen;
        final spielt = _letzteRegung?.nr != regung?.nr && _letzteRegung?.zugriff == Zugriff.musizieren;
        _erledigt = offen || spielt ? null : (t.id, null);
      }
    }
    _actionPulse = 1;
    gehandelt.value = true;
  }

  /// Tippen auf die Szene: auf eine Person oder einen Ort → hingehen und die
  /// Handlung vorschlagen; auf den Boden → dorthin gehen. `false`, wenn nichts
  /// erreichbar ist (oder die Eingabe gesperrt ist).
  bool tippen(Offset local) {
    final grid = _grid;
    if (_scene == null || grid == null || !_hasPos || _fuehrung?.eingabeGesperrt == true) return false;
    _freistellen(grid);
    final ziel = _tippZiel(local);
    _hinterher = false;
    if (_verfolgung case final v? when _meintVerfolgten(local, v, ziel?.$1)) {
      _hinterher = true;
      _hinterherSeit = _time;
      _tippAktion = _tippMarke = _tippZielPunkt = null;
      gefolgt.value = true;
      (session as SzenenVerfolgung).verfolge();
      _planeHinterher(grid, v);
      return true;
    }
    return _geheHin(grid, ziel, ziel?.$2 ?? screenToWorld(local));
  }

  /// Schickt die Figur zum nächsten goldenen Zeichen, wie ein Klick darauf. `false`, wenn es keines gibt.
  bool geheZumZiel() {
    final scene = _scene, grid = _grid;
    if (scene == null || grid == null || !_hasPos || _fuehrung?.eingabeGesperrt == true) return false;
    final alle = _ziele(scene), ziel = alle.where((z) => z.$1 == zumZiel.value).firstOrNull ?? alle.firstOrNull;
    if (ziel == null) return false;
    _freistellen(grid);
    _hinterher = false;
    return _geheHin(grid, ziel, ziel.$2);
  }

  /// Die goldenen Zeichen, das nächste zuerst. Nennt das Ziel keines beim Namen, bleibt das Suchen dem Spieler; auf
  /// Spurensuche ([SzenenSpurensuche]) ist es dann jedes Zeichen, erst die im selben Raum.
  List<(String, Offset)> _ziele(StaticScene scene) {
    final offen = _wahlSzene?.wahlZiele?.genannt == false;
    if (offen && _ext is! SzenenSpurensuche) return const [];
    double weit(({bool wichtig, Offset ort}) z) => dist(_px, _py, z.ort.dx, z.ort.dy) + (z.wichtig ? 0 : 1000);
    final alle = [for (final w in _wahlOrte(scene)) if (w.wichtig || offen) (id: w.id, ort: w.ort, weit: weit((wichtig: w.wichtig, ort: w.ort)))];
    return [for (final z in alle..sort((a, b) => a.weit.compareTo(b.weit))) (z.id, z.ort)];
  }

  /// Stehen mehrere Spuren gleich zur Wahl (Abend) oder nennt das Ziel keine, ist die nächste noch nicht das Ziel.
  bool get freieWahl => switch (_wahlSzene) {
        final w? => w.wahlZiele?.genannt == false || w.wahlZiele == null && w.wahl.length + (_wegzeichen?.wegzeichen.where((z) => z.wichtig && !z.laufen).length ?? 0) > 1,
        null => false,
      };

  Offset _leerOrt = Offset.zero;
  double _leerSeit = 0, _leerSuche = 0;

  /// Steht die Figur eine Weile da, und es gibt nichts zu tun, bietet die Aktionsleiste den Weg zum Ziel an. Wer schleicht
  /// oder jemandem folgt, sucht sich seinen Weg selbst.
  void _sucheZumZiel() {
    final scene = _scene, grid = _grid, ort = Offset(_px, _py);
    if (target.value != null || _tippWeg != null || (ort - _leerOrt).distance > 0.05 || scene == null || grid == null || !_hasPos || !_actionPhase || _ext?.kamera != null || _schleichen?.heimlich == true || _verfolgung != null || _fuehrung?.eingabeGesperrt == true) {
      _leerOrt = ort;
      _leerSeit = _time;
      zumZiel.value = null;
      return;
    }
    if (_time - _leerSeit < 0.6 || _time < _leerSuche) return;
    _leerSuche = _time + 0.5;
    // Das nächste, zu dem ein Weg führt: Hinter einer verschlossenen Tür nützt es nichts.
    zumZiel.value = _ziele(scene).take(freieWahl ? 5 : 1).where((z) => z.$1 == zumZiel.value || _wegZu(grid, z.$2, nah: true) != null).firstOrNull?.$1;
  }

  /// Geht nach [w] und tut dort, was [ziel] vorschlägt.
  bool _geheHin(TileGrid grid, (String, Offset)? ziel, Offset w) {
    // Eigene Zeichen der Szene: Sie führt den Detektiv selbst hin.
    if (_wegzeichen case final z? when ziel != null && z.wegzeichen.any((x) => x.id == ziel.$1 && !x.laufen)) return z.wegzeichenGewaehlt(ziel.$1);
    var weg = ziel == null ? null : _wegZu(grid, w, nah: true);
    if (ziel == null) (w, weg) = _zuFuss(grid, w);
    if (weg == null) return false;
    _tippWeg = weg;
    _tippAktion = ziel?.$1;
    _tippMarke = ziel?.$2 ?? w;
    _tippMarkeT = 0;
    _tippZielPunkt = w;
    _tippNah = ziel != null;
    _haengAb = Offset(_px, _py);
    _haengT = 0;
    _neuGeplant = false;
    // Steht man schon da, gilt die Handlung sofort.
    if (weg.isEmpty && ziel != null) _tippAnkunft();
    return true;
  }

  /// Der Weg zum angeklickten Boden. Wer eine Hauswand, ein Dach oder ein Möbel anklickt, meint den Boden davor: Von dort
  /// geht es auf dem Bildschirm senkrecht nach unten, bis man stehen kann. Beim Wasser hinter der Kaimauer oder der Wand vor
  /// der eigenen Stube zählt der Boden darüber, wenn der Weg dorthin deutlich kürzer ist.
  (Offset, List<Offset>?) _zuFuss(TileGrid grid, Offset w) {
    if (grid.canStand(w.dx, w.dy, Tuning.playerRadius)) return (w, _wegZu(grid, w, nah: false));
    (Offset, List<Offset>, double)? bester;
    for (final (richtung, umweg) in const [(1.0, 0.0), (-1.0, 3.0)]) {
      for (var t = 0.25; t <= _wandhoch; t += 0.25) {
        final p = w.translate(t * richtung, t * richtung);
        if (!grid.canStand(p.dx, p.dy, Tuning.playerRadius)) continue;
        final weg = _wegZu(grid, p, nah: false);
        // Ein verschlossener Raum dazwischen: gleich eine Kachel weiter.
        if (weg == null) {
          t += 0.75;
          continue;
        }
        var laenge = umweg, von = Offset(_px, _py);
        for (final q in weg) {
          laenge += (q - von).distance;
          von = q;
        }
        if (bester == null || laenge < bester.$3) bester = (p, weg, laenge);
        break;
      }
    }
    return bester == null ? (w, _wegZu(grid, w, nah: false)) : (bester.$1, bester.$2);
  }

  /// So weit reicht die höchste Hauswand über ihren Fuß hinaus, in Kacheln.
  static const _wandhoch = 9.0;

  // --- Hinterhergehen -------------------------------------------------------

  Verfolgung? get _verfolgung => switch (session) {
        final SzenenVerfolgung s => s.verfolgung,
        _ => null,
      };

  /// Geht die Figur jemandem von selbst nach? Jede andere Eingabe beendet das.
  bool _hinterher = false;
  double _hinterherT = 0, _hinterherSeit = 0, _hinterherTempo = 0;

  /// Gilt der Klick der verfolgten Person? Ihr Wegweiser und sie selbst zählen,
  /// Leute mit einer eigenen Handlung ([ziel]) gehen vor.
  bool _meintVerfolgten(Offset local, Verfolgung v, String? ziel) =>
      ziel == v.id || (ziel == null || _dingVon(ziel) != null) && _abstandZurFigur(local, v.x, v.y) < 30 * _zoom + 12;

  /// Plant den Weg hinter [v] her. Er endet kurz vor dem gewünschten Abstand, und
  /// je näher der ist, desto genauer passt sich das Tempo an: kein Rennen, kein Stocken.
  void _planeHinterher(TileGrid grid, Verfolgung v) {
    _hinterherT = 0;
    final weg = _wegZu(grid, Offset(v.x, v.y), nah: true);
    if (weg == null) return;
    var von = Offset(_px, _py), laenge = 0.0;
    for (final p in [...weg, Offset(v.x, v.y)]) {
      laenge += (p - von).distance;
      von = p;
    }
    // Solange nichts dazwischensteht, zählt die Luftlinie; um Ecken herum der Weg.
    if (grid.freieBahn(_px, _py, v.x, v.y, 0.05)) laenge = dist(_px, _py, v.x, v.y);
    final fehlt = laenge - v.abstand;
    _hinterherTempo = fehlt > 5 ? Tuning.playerSpeed : v.tempo * (1 + fehlt * 0.6).clamp(0.4, 1.6);
    var rest = fehlt + 0.6;
    final kurz = <Offset>[];
    von = Offset(_px, _py);
    for (final p in weg) {
      if (rest <= 0.05) break;
      final d = (p - von).distance;
      kurz.add(d <= rest ? p : von + (p - von) * (rest / d));
      rest -= d;
      von = p;
    }
    _tippWeg = kurz.isEmpty ? null : kurz;
  }

  /// Abstand auf dem Bildschirm zur Strecke vom Fuß bis zum Kopf einer Figur.
  double _abstandZurFigur(Offset local, double x, double y) {
    final fuss = worldToScreen(x, y), kopf = fuss.translate(0, -58 * _zoom);
    final t = ((local.dy - kopf.dy) / (fuss.dy - kopf.dy)).clamp(0.0, 1.0);
    return (local - Offset.lerp(kopf, fuss, t)!).distance;
  }

  /// Person oder Ort unter dem Finger (Bildschirmabstand), mit Weltposition.
  (String, Offset)? _tippZiel(Offset local) {
    final cv = session.caseView.value;
    final s = session.scenario;
    if (cv == null || s == null) return null;
    final bild = worldToScreen;
    (String, Offset)? best;
    var bestD = double.infinity;
    // Wegweiser und Anstecker der Wahl gelten immer, auch in fernen Räumen.
    for (final z in _wegweiser) {
      if ((local - z.mitte).distance < 24 * _wegweiserMass) return (z.id, z.ort);
    }
    // Geht die Person dahinter spazieren, gleitet ihr Wegweiser am Rand entlang: Er gilt auch, wo er eben noch war.
    for (final z in _wegweiserSpur.reversed) {
      if ((local - z.mitte).distance >= 24 * _wegweiserMass) continue;
      for (final w in _wegweiser) {
        if (w.id == z.id) return (w.id, w.ort);
      }
    }
    if (_scene case final scene?) {
      for (final w in _wahlOrte(scene)) {
        final d = (local - _ansteckerMitte(w.spitze)).distance;
        if (d < 24 && d < bestD) {
          bestD = d;
          best = (w.id, w.ort);
        }
      }
      if (best != null) return best;
    }
    // Um Personen herum ist Platz zum Danebentippen, aber nicht auf dem Möbel, vor dem sie stehen und an dem es etwas gibt.
    final moebelort = _dingUnter(local, nurOrte: true);
    final ext = _ext;
    for (final n in _world?.npcs ?? const <NpcView>[]) {
      if (!n.alive || (ext != null && ext.npcAktion(n.id) == null) || _heimlich(n.id) != null) continue;
      final tr = _tracks['n:${n.id}'];
      final nx = tr?.x ?? n.x, ny = tr?.y ?? n.y;
      if (_nebelSicht(nx, ny) < 0.5) continue;
      final d = _abstandZurFigur(local, nx, ny);
      if (d < (moebelort == null ? 26 * _zoom + 10 : 12 * _zoom) && d < bestD) {
        bestD = d;
        best = (n.id, Offset(nx, ny));
      }
    }
    for (final k in _kleines) {
      if (k.aktion == null) continue;
      final d = (local - bild(k.x, k.y, k.z + 0.25)).distance;
      if (d < 20 * _zoom + 10 && d < bestD) {
        bestD = d;
        best = (k.id, Offset(k.x, k.y));
      }
    }
    for (final e in cv.hotspots.entries) {
      final h = s.hotspotById[e.key];
      if (h == null || e.value == HotspotState.searched) continue;
      if (_nebelSicht(h.x + 0.5, h.y + 0.5) < 0.5) continue;
      final d = (local - bild(h.x + 0.5, h.y + 0.5, 0.5)).distance;
      if (d < 30 * _zoom + 10 && d + 6 < bestD) {
        bestD = d + 6;
        best = (h.id, Offset(h.x + 0.5, h.y + 0.5));
      }
    }
    if (best != null) return best;
    if (_dingUnter(local) case final d?) return d;
    // Knapp neben einem Zeichen der Wahl ist das Zeichen gemeint, nicht der Boden dahinter.
    if (_wahlUnter(local) case final w?) return w;
    for (final z in _wegweiser) {
      if ((local - z.mitte).distance < 38 * _wegweiserMass) return (z.id, z.ort);
    }
    return null;
  }

  /// Freie Möbel und Türen: nur, wer den Körper trifft, meint das Ding und
  /// nicht den Boden davor. Was weiter vorn steht, gewinnt. Gehört zum Möbel
  /// ein Ort, an dem es noch etwas gibt, ist der gemeint.
  (String, Offset)? _dingUnter(Offset local, {bool nurOrte = false}) {
    final dinge = _dingSzene, welt = _scene, s = session.scenario, sitzung = session;
    if (dinge == null || welt == null || s == null) return null;
    final orte = sitzung is SzenenMoebelorte ? sitzung as SzenenMoebelorte : null;
    if (nurOrte && orte == null) return null;
    (String, Offset)? best;
    var vorn = -1.0;
    for (final d in [...welt.propAt.values, ...welt.doors]) {
      final p = Pt(d.x, d.y);
      if (d.depth <= vorn || _nebelSicht(p.x + 0.5, p.y + 0.5) < 0.5) continue;
      final m = worldToScreen(p.x + 0.5, p.y + 0.5), oben = _dingHoehe(d) * Iso.unitZ * _zoom;
      final seite = (local.dx - m.dx).abs();
      if (seite > Iso.halfW * 0.8 * _zoom || local.dy > m.dy + (Iso.halfH * _zoom - seite * 0.5) || local.dy < m.dy - oben - (Iso.halfH * _zoom - seite * 0.5)) continue;
      final ort = s.hotspotById[orte?.ortAmMoebel(p.x, p.y)];
      if (ort == null && (nurOrte || dinge.dingAktion(p.x, p.y) == null)) continue;
      vorn = d.depth;
      best = ort == null ? (_dingKennung(p.x, p.y), Offset(p.x + 0.5, p.y + 0.5)) : (ort.id, Offset(ort.x + 0.5, ort.y + 0.5));
    }
    return best;
  }

  /// Höhe eines Möbels oder einer Tür (die aufgeschnitten niedriger ist).
  static double _dingHoehe(StaticDrawable d) => d.prop != null ? PropPainter.topZ(d.prop!) : d.door?.tall == true && d.cut < 0.5 ? kDoorTop : 0.6;

  static String _dingKennung(int x, int y) => 'ding:$x,$y';

  static Pt? _dingVon(String id) {
    if (!id.startsWith('ding:')) return null;
    final k = id.substring(5).split(',');
    return Pt(int.parse(k[0]), int.parse(k[1]));
  }

  SzenenDinge? get _dingSzene {
    final s = session;
    return s is SzenenDinge ? s as SzenenDinge : null;
  }

  /// Möbel, die offen stehen, auf- oder zugehen, und Lampen, die aus sind.
  final Map<Pt, _DingGang> _dingGaenge = {};

  /// Der erste Stand einer Szene gilt sofort, erst danach bewegt sich etwas.
  bool _dingeNeu = true;

  static const _dingDauer = 0.75;

  /// Der Stand, den die Szene in diesem Bild meldet.
  Map<(int, int), DingStand> _dingStand = const {};

  /// Wie weit das Möbel auf ([x], [y]) gerade offen steht (Tests).
  @visibleForTesting
  double dingGrad(int x, int y) => _dingGaenge[Pt(x, y)]?.grad ?? 0;

  /// Zimmertüren, die die Szene aufgeschlossen oder abgeschlossen hat.
  Set<Pt> _tuerenAuf = const {}, _tuerenZu = const {};

  /// Woran gerade vergeblich gerüttelt wird, und wie lange noch.
  Pt? _ruettelOrt;
  double _ruettelT = 0;

  /// Wann eine Antwort der Welt begonnen hat ([SzenenRegungen]).
  final Map<int, double> _regungAb = {};

  /// Was die eigene Figur gerade anfasst, wo und seit wann.
  ({Zugriff was, int x, int y, double ab})? _zugriff;

  /// So lange ist man in der Luft, in Sekunden.
  static const _hopser = 0.36;

  void _greifeZu(Zugriff was, int x, int y) {
    if (_ruhigeZeichen) return;
    // Wer weiterspielt, setzt die Hände nicht neu an.
    final weiter = _zugriff?.was == was && was == Zugriff.musizieren && _time - _zugriff!.ab < 60 && _time < _zugriffBis;
    _zugriff = (was: was, x: x, y: y, ab: weiter ? _zugriff!.ab : _time);
    _zugriffBis = _time + switch (was) { Zugriff.greifen => 0.6, Zugriff.ruetteln => 0.55, Zugriff.musizieren => 0.9, Zugriff.springen => _hopser };
  }

  double _zugriffBis = 0;

  /// Die Haltung dazu: Tätigkeit, Einblendung und Zeit. Wer losläuft, lässt los.
  (Taetigkeit, double, double)? _zugriffPose(double move) {
    final z = _zugriff, rest = _zugriffBis - _time;
    if (z == null || rest <= 0 || move > 0.3) return null;
    final t = _time - z.ab, grad = math.min(1.0, math.min(t / 0.12, rest / 0.18)) * (1 - move);
    return switch (z.was) {
      Zugriff.greifen => (Taetigkeit.greifen, grad, t),
      Zugriff.ruetteln => (Taetigkeit.ruetteln, grad, t),
      Zugriff.musizieren => (Taetigkeit.musizieren, grad, t),
      Zugriff.springen => null,
    };
  }

  /// Wie hoch der Sprung gerade ist, in Pixeln.
  double get _sprungHoehe {
    final z = _zugriff;
    return z == null || z.was != Zugriff.springen || _time >= _zugriffBis ? 0 : math.sin((_time - z.ab) / _hopser * math.pi) * 13;
  }

  void _updateRegungen() {
    final s = session;
    if (s is! SzenenRegungen) return;
    for (final r in (s as SzenenRegungen).regungen) {
      if (_regungAb.containsKey(r.nr)) continue;
      // Nach einem Sprung spritzt es erst, wenn man wieder unten ist.
      _regungAb[r.nr] = _time + (r.zugriff == Zugriff.springen ? _hopser * 0.8 : 0);
      _greifeZu(r.zugriff, r.x, r.y);
      if (!r.ruck || _ruhigeZeichen) continue;
      _ruettelOrt = Pt(r.x, r.y);
      _ruettelT = 0.45;
    }
  }

  /// Was sich eben geregt hat und wer an ([x], [y]) im selben Raum mitbekommt.
  Regung? _horcht(double x, double y) {
    final s = session, karte = session.scenario?.map;
    if (s is! SzenenRegungen || karte == null) return null;
    final raum = karte.roomAt(x.floor(), y.floor())?.id;
    for (final r in (s as SzenenRegungen).regungen.reversed) {
      final a = r.aufsehen, ab = _regungAb[r.nr];
      if (a == null || ab == null || _time - ab > a.dauer || dist(x, y, r.x + 0.5, r.y + 0.5) > Aufsehen.weite) continue;
      if (karte.roomAt(r.x, r.y)?.id == raum) return r;
    }
    return null;
  }

  /// Wonach jemand sich gerade umsieht oder wem er zuhört. Für Tests.
  @visibleForTesting
  Aufsehen? aufsehenBei(double x, double y) => _horcht(x, y)?.aufsehen;

  void _ruettle(Pt ort) {
    _ruettelOrt = ort;
    _ruettelT = 0.45;
    Klang.instanz.spiele('ruettel', laut: 0.7);
  }

  /// Ausschlag des Rüttelns an ([x], [y]), -1 bis 1.
  double _ruettelnBei(int x, int y) => _ruettelT <= 0 || _ruettelOrt != Pt(x, y) ? 0 : math.sin(_ruettelT * 55) * (_ruettelT / 0.45);

  void _updateTuerStand(StaticScene scene) {
    Set<Pt> mit(DingStand s, bool imPlanZu) => {
          for (final d in scene.doors)
            if (d.door!.locked == imPlanZu && _dingStand[(d.x, d.y)] == s) Pt(d.x, d.y),
        };
    if (scene.fremdeTueren && !identical(scene, _geliehen)) {
      scene.fremdeTueren = false;
      _setzeOffeneTueren();
    }
    final auf = _dingStand.isEmpty ? const <Pt>{} : mit(DingStand.offen, true);
    final zu = _dingStand.isEmpty ? const <Pt>{} : mit(DingStand.verschlossen, false);
    if (!setEquals(zu, _tuerenZu)) {
      _tuerenZu = zu;
      if (!_dingeNeu) Klang.instanz.spiele('riegel', laut: 0.6);
      _grid?.setGesperrt(zu);
    }
    if (!setEquals(auf, _tuerenAuf)) {
      _tuerenAuf = auf;
      _setzeOffeneTueren();
    }
  }

  void _setzeOffeneTueren() {
    final alle = {..._openDoors, ..._tuerenAuf};
    _grid?.setOpenDoors(alle);
    _scene?.setOpenDoors(alle);
  }

  void _updateDinge(double dt) {
    final scene = _scene, stand = _dingSzene?.dinge;
    if (_ruettelT > 0) _ruettelT -= dt;
    _updateRegungen();
    _dingStand = stand ?? const {};
    if (scene != null) _updateTuerStand(scene);
    if (scene == null || stand == null || (stand.isEmpty && _dingGaenge.isEmpty)) {
      _dingeNeu = _dingeNeu && scene == null;
      return;
    }
    final sofort = _dingeNeu || _fuehrung?.bewegungReduziert == true;
    for (final MapEntry(key: (x, y), value: s) in stand.entries) {
      if (s != DingStand.verschlossen && scene.propAt.containsKey(Pt(x, y))) _dingGaenge.putIfAbsent(Pt(x, y), _DingGang.new);
    }
    for (final e in _dingGaenge.entries) {
      final g = e.value, soll = stand[(e.key.x, e.key.y)];
      final offen = soll == DingStand.offen && DingOeffnung.kann(scene.propAt[e.key]!.prop!), aus = soll == DingStand.aus;
      if (!sofort && (offen != g.offen || aus != g.aus) && _hasPos) {
        final weit = dist(_px, _py, e.key.x + 0.5, e.key.y + 0.5);
        if (weit < 7) aus != g.aus ? Klang.instanz.spiele('schalter', laut: 0.5 * (1 - weit / 8)) : Klang.instanz.spiele('schublade', laut: 0.6 * (1 - weit / 8), streuung: 0.08, tonhoehe: offen ? 1 : 1.12);
      }
      if (aus != g.aus) _lampenJeRaum = null;
      g.offen = offen;
      g.aus = aus;
      final ziel = offen ? 1.0 : 0.0;
      g.grad = sofort ? ziel : (g.grad < ziel ? math.min(ziel, g.grad + dt / _dingDauer) : math.max(ziel, g.grad - dt / _dingDauer));
    }
    _dingGaenge.removeWhere((_, g) => !g.offen && !g.aus && g.grad == 0);
    _dingeNeu = false;
  }

  /// Kennung des Ziels der laufenden Wahl unter dem Finger (Anstecker, Figur
  /// oder Ort), für Ansichten ohne Steuerung.
  String? wahlBei(Offset local) => _wahlUnter(local)?.$1;

  (String, Offset)? _wahlUnter(Offset local) {
    final scene = _scene;
    if (scene == null) return null;
    (String, Offset)? best;
    var bestD = 34.0;
    for (final w in _wahlOrte(scene)) {
      final fuss = worldToScreen(w.ort.dx, w.ort.dy);
      final oben = _ansteckerMitte(w.spitze);
      // Abstand zur Strecke vom Boden bis zum Zeichen.
      final t = ((local.dy - oben.dy) / math.max(fuss.dy - oben.dy, 1)).clamp(0.0, 1.0);
      final d = (local - Offset.lerp(oben, fuss, t)!).distance;
      if (d < bestD) {
        bestD = d;
        best = (w.id, w.ort);
      }
    }
    return best;
  }

  /// Weg (Wegpunkte in Weltkoordinaten) zum Punkt [w]; mit [nah] endet er in
  /// Reichweite des Ziels statt darauf. Gerade Strecken werden zusammengefasst,
  /// aber nur, wo der ganze Körper frei durchkommt ([TileGrid.freieBahn]).
  List<Offset>? _wegZu(TileGrid grid, Offset w, {required bool nah}) {
    if (nah && dist(_px, _py, w.dx, w.dy) <= Tuning.interactRange * 0.9) return const [];
    final start = Pt(_px.floor(), _py.floor());
    // Andere Figuren: nicht auf ihnen stehen bleiben und möglichst um sie herum.
    final leute = [
      for (final e in _tracks.entries)
        if (e.key != 'shadow') Offset(e.value.x, e.value.y),
    ];
    // Auf freien Boden getippt: genau dorthin. Sonst auf die beste erreichbare
    // Kachel daneben (die nächste liegt manchmal hinter einer verschlossenen Tür).
    final genau = !nah && grid.canStand(w.dx, w.dy, Tuning.playerRadius);
    final kandidaten = <(Pt, double)>[];
    if (genau) {
      kandidaten.add((Pt(w.dx.floor(), w.dy.floor()), 0));
    } else {
      for (var dy = -2; dy <= 2; dy++) {
        for (var dx = -2; dx <= 2; dx++) {
          final p = Pt(w.dx.floor() + dx, w.dy.floor() + dy);
          final mx = p.x + 0.5, my = p.y + 0.5;
          if (!grid.canStand(mx, my, Tuning.playerRadius)) continue;
          final d = dist(mx, my, w.dx, w.dy);
          // Steht das Ziel in einer Ecke, bleibt nur die Kachel schräg daneben: zur Not auch die.
          if (nah && d > Tuning.interactRange * 0.95) continue;
          final schraeg = nah && d > Tuning.interactRange * 0.85;
          // Ungern auf einer Person stehen bleiben.
          final belegt = leute.any((l) => dist(mx, my, l.dx, l.dy) < 0.6);
          // Neben einer Person stehen, nicht vor ihr.
          final davor = nah ? KartenAktion.imWeg(mx - w.dx, my - w.dy) : 0.0;
          kandidaten.add((p, d + dist(mx, my, _px, _py) * 0.05 + davor + (belegt ? 4 : 0) + (schraeg ? 3 : 0)));
        }
      }
      kandidaten.sort((a, b) => a.$2.compareTo(b.$2));
    }
    final personen = {for (final l in leute) Pt(l.dx.floor(), l.dy.floor())};
    Pt? ziel;
    List<Pt>? kacheln;
    for (final (p, _) in kandidaten) {
      kacheln = grid.findPath(start, p, extraBlockiert: personen);
      if (kacheln != null) {
        ziel = p;
        break;
      }
    }
    if (ziel == null || kacheln == null) return null;
    final punkte = [
      // Erst die eigene Kachelmitte: Von dort ist jeder A*-Schritt frei.
      Offset(start.x + 0.5, start.y + 0.5),
      for (final k in kacheln) Offset(k.x + 0.5, k.y + 0.5),
      if (genau && dist(w.dx, w.dy, ziel.x + 0.5, ziel.y + 0.5) > 1e-6) w,
    ];
    // Abkürzen, wo der Körper frei durchkommt und an niemandem vorbeistreift
    // (keine Treppenstufen im Gang). Nachbarpunkte sind immer frei.
    bool frei(Offset a, Offset b) =>
        grid.freieBahn(a.dx, a.dy, b.dx, b.dy, Tuning.playerRadius) &&
        leute.every((l) => distToSegment(l.dx, l.dy, a.dx, a.dy, b.dx, b.dy) >= 0.5);
    final glatt = <Offset>[];
    var von = Offset(_px, _py);
    var i = 0;
    while (i < punkte.length) {
      var j = punkte.length - 1;
      while (j > i && !frei(von, punkte[j])) {
        j--;
      }
      glatt.add(punkte[j]);
      von = punkte[j];
      i = j + 1;
    }
    // Schon an der Stelle: kein Schritt auf der Stelle.
    if (glatt.length == 1 && dist(_px, _py, glatt.first.dx, glatt.first.dy) < 1e-3) glatt.clear();
    return glatt;
  }

  double _mitgezogen = 0;

  /// Wen man ansprechen will, geht vielleicht weiter. Dann zieht der Weg mit, sonst stünde man da, wo eben noch jemand war.
  void _ziehMit(TileGrid grid) {
    final wer = _tippAktion, war = _tippZielPunkt;
    if (_tippWeg == null || wer == null || war == null || (_time - _mitgezogen).abs() < 0.35) return;
    _mitgezogen = _time;
    final n = _world?.npcs.where((n) => n.id == wer).firstOrNull;
    if (n == null) return;
    final spur = _tracks['n:$wer'], ort = Offset(spur?.x ?? n.x, spur?.y ?? n.y);
    if ((ort - war).distance < 0.5) return;
    final weg = _wegZu(grid, ort, nah: true);
    if (weg == null) return;
    _tippWeg = weg;
    _tippZielPunkt = _tippMarke = ort;
  }

  /// Eingabe aus dem Tippweg (Bildschirmrichtung) oder null.
  Offset _tippEingabe() {
    final weg = _tippWeg;
    if (weg == null) return Offset.zero;
    while (weg.isNotEmpty && dist(_px, _py, weg.first.dx, weg.first.dy) < 1e-3) {
      // Rundungsrest: genau auf den Wegpunkt, er liegt auf der freien Bahn.
      _px = weg.first.dx;
      _py = weg.first.dy;
      weg.removeAt(0);
    }
    if (weg.isEmpty) {
      // Beim Umbau der Oberfläche kommt update(0): Wer da ankommt, meldet sich erst im nächsten Bild.
      if (_lastDt > 0) _tippAnkunft();
      return Offset.zero;
    }
    final z = weg.first;
    final d = Iso.worldDirToScreen(z.dx - _px, z.dy - _py);
    final l = d.distance;
    if (l < 1e-6) return Offset.zero;
    if (_hinterher) return d / l * math.min(1, _hinterherTempo / Tuning.playerSpeed);
    // Auf den letzten Metern langsamer (Ankommen statt Aufprallen).
    final rest = weg.length == 1 ? dist(_px, _py, z.dx, z.dy) : 9.0;
    return d / l * (0.45 + 0.55 * (rest / 0.8).clamp(0.0, 1.0));
  }

  /// Ein Schritt der Länge [schritt] auf dem Tippweg, genau auf der geglätteten
  /// Linie: Wegpunkte werden erreicht, nicht geschnitten. Die Strecken sind
  /// beim Planen geprüft; steht die Figur trotzdem nicht frei (eine Tür ist
  /// inzwischen zu), bleibt sie stehen und plant gleich neu.
  (double, double) _folgeWeg(TileGrid grid, List<Offset> weg, double schritt) {
    var x = _px, y = _py, rest = schritt;
    while (rest > 1e-9 && weg.isNotEmpty) {
      final z = weg.first;
      final d = dist(x, y, z.dx, z.dy);
      final s = math.min(d, rest);
      final nx = s >= d ? z.dx : x + (z.dx - x) * s / d, ny = s >= d ? z.dy : y + (z.dy - y) * s / d;
      if (!grid.canStand(nx, ny, Tuning.playerRadius)) break;
      x = nx;
      y = ny;
      rest -= s;
      if (s >= d) weg.removeAt(0);
    }
    if (weg.isEmpty) _tempo = 0;
    return (x, y);
  }

  /// Ein Schritt der frei gesteuerten Figur um ([dx], [dy]) mit Kollision.
  /// „Hoch“ und „rechts“ auf dem Bildschirm sind Diagonalen der Karte, jede Wand
  /// liegt also schräg dazu: Statt an ihr zu kleben, läuft die Figur an ihr
  /// entlang. Wer gerade auf eine Tür oder Hausecke zuhält und sie knapp
  /// verfehlt, rückt von selbst auf die Öffnung.
  (double, double) _gehe(TileGrid grid, double dx, double dy) {
    const r = Tuning.playerRadius;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len < 1e-9) return (_px, _py);
    if (grid.freieBahn(_px, _py, _px + dx, _py + dy, r)) return (_px + dx, _py + dy);
    final ax = dx.abs() / len, ay = dy.abs() / len;
    // An einer Ecke, wo beides ginge, bleibt sie auf ihrer Seite.
    for (final quer in _entlangX ? const [false, true] : const [true, false]) {
      final a = quer ? ay : ax;
      if (a < 0.3) continue;
      final weit = len * math.max(a, 0.85);
      final nx = quer ? _px : _px + weit * dx.sign, ny = quer ? _py + weit * dy.sign : _py;
      if (!grid.freieBahn(_px, _py, nx, ny, r)) continue;
      _entlangX = !quer;
      return (nx, ny);
    }
    if (math.min(ax, ay) < 0.1) {
      final laengsX = ax > ay;
      final vx = laengsX ? dx.sign * 0.5 : 0.0, vy = laengsX ? 0.0 : dy.sign * 0.5;
      for (final o in const [0.08, -0.08, 0.16, -0.16, 0.24, -0.24, 0.32, -0.32, 0.4, -0.4]) {
        final ox = laengsX ? 0.0 : o, oy = laengsX ? o : 0.0;
        if (!grid.freieBahn(_px, _py, _px + ox, _py + oy, r) || !grid.freieBahn(_px + ox, _py + oy, _px + ox + vx, _py + oy + vy, r)) continue;
        final k = math.min(1.0, len * 0.85 / o.abs());
        return (_px + ox * k, _py + oy * k);
      }
    }
    for (var k = 0.5; k > 0.05; k /= 2) {
      if (grid.freieBahn(_px, _py, _px + dx * k, _py + dy * k, r)) return (_px + dx * k, _py + dy * k);
    }
    return (_px, _py);
  }

  bool _entlangX = true;

  /// Steht die eigene Figur nicht frei (Entwicklerposition, Korrektur in eine
  /// Wand), rückt sie auf die Mitte der nächsten begehbaren Kachel. Sie läuft
  /// nie ohne Kollision weiter.
  void _freistellen(TileGrid grid) {
    if (grid.canStand(_px, _py, Tuning.playerRadius)) return;
    final p = grid.nearestWalkable(_px.floor(), _py.floor());
    if (p == null) return;
    _px = p.x + 0.5;
    _py = p.y + 0.5;
  }

  /// Hängt die Figur auf dem Tippweg fest (weniger als 0,01 Kacheln in 0,3 s),
  /// plant sie einmal vom aktuellen Feld neu; beim zweiten Mal bricht sie ab.
  void _pruefeHaengen(TileGrid grid, double dt, {required bool aktiv}) {
    if (!aktiv || _tippWeg == null || dist(_px, _py, _haengAb.dx, _haengAb.dy) >= 0.01) {
      _haengAb = Offset(_px, _py);
      _haengT = 0;
      return;
    }
    _haengT += dt;
    if (_haengT < 0.3) return;
    _haengT = 0;
    final ziel = _tippZielPunkt;
    final neu = _neuGeplant || ziel == null ? null : _wegZu(grid, ziel, nah: _tippNah);
    if (neu == null) {
      _tippWeg = null;
      _tippAktion = null;
      _tempo = 0;
    } else {
      _tippWeg = neu;
      _neuGeplant = true;
    }
  }

  /// Joystick und Tasten rasten auf die acht Weltrichtungen (Achsen und
  /// Diagonalen der Karte): So läuft die Figur genau einen Gang entlang,
  /// statt schräg an der Wand zu schaben.
  static Offset _rasten(Offset d) {
    if (d.distance < 1e-9) return Offset.zero;
    return _weltRichtungen[(math.atan2(d.dy, d.dx) / (math.pi / 4)).round() % 8];
  }

  static const double _diag = 0.7071067811865476;
  static const _weltRichtungen = [
    Offset(1, 0), Offset(_diag, _diag), Offset(0, 1), Offset(-_diag, _diag),
    Offset(-1, 0), Offset(-_diag, -_diag), Offset(0, -1), Offset(_diag, -_diag),
  ];

  void _tippAnkunft() {
    final aktion = _tippAktion;
    _tippWeg = null;
    _tippAktion = null;
    // Angekommen: stehen, nicht über das Ziel hinausrutschen.
    _tempo = 0;
    if (aktion == null) return;
    // Bei gleich weiten Zielen gilt das angetippte (Wendeltreppe neben der Hoftür, M7a).
    _bevorzugtesZiel = aktion;
    _updateTarget();
    _bevorzugtesZiel = null;
    if (target.value?.id == aktion) triggerAction();
  }

  /// Ziel, das bei Gleichstand gewinnt (gerade angetippt).
  String? _bevorzugtesZiel;

  /// Bildschirmpunkt (lokal im Widget) → Welt-Kachelkoordinaten.
  Offset screenToWorld(Offset local) {
    final ws = (local - Offset(size.x / 2, size.y * _camY)) / _zoom + _cam;
    return Iso.toWorld(ws.dx, ws.dy);
  }

  /// Welt-Kachelkoordinaten (Höhe [z]) → Bildschirmpunkt lokal im Widget.
  Offset worldToScreen(double x, double y, [double z = 0]) =>
      (Iso.toScreen(x, y, z) - _cam) * _zoom + Offset(size.x / 2, size.y * _camY);

  /// Eigene Position in Kachelkoordinaten (Tests).
  @visibleForTesting
  Offset get eigenePosition => Offset(_px, _py);

  /// Restliche Wegpunkte des Tippwegs; `null` ohne Tippweg (Tests).
  @visibleForTesting
  List<Offset>? get tippWeg => _tippWeg == null ? null : List.unmodifiable(_tippWeg!);

  /// Alles, was zur Wahl steht, mit der Mitte seines Zeichens auf dem Bildschirm (Tests).
  @visibleForTesting
  List<({String id, Offset mitte})> get wahlZeichen => [
        if (_scene case final scene?)
          for (final w in _wahlOrte(scene)) (id: w.id, mitte: _ansteckerMitte(w.spitze)),
      ];

  /// Kennung der Person, Stelle oder des Möbels unter einem Klick (Tests).
  @visibleForTesting
  String? zielUnter(Offset local) => _tippZiel(local)?.$1;

  /// Musste der laufende oder letzte Tippweg nach einem Hängen neu geplant werden? (Tests)
  @visibleForTesting
  bool get tippNeuGeplant => _neuGeplant;

  /// Gezeichnete Stelle einer fremden Figur, `null` ohne Spur (Tests).
  @visibleForTesting
  Offset? figurPosition(String npcId) {
    final t = _tracks['n:$npcId'];
    return t == null ? null : Offset(t.x, t.y);
  }

  /// Langes Drücken → Ping. Gibt `false` zurück, wenn keine Pings übrig sind.
  bool ping(Offset local) {
    if (_scene == null || _fuehrung?.eingabeGesperrt == true) return false;
    final w = screenToWorld(local);
    final cv = session.caseView.value;
    final ok = cv == null || cv.pingsLeft > 0;
    _localPings.add(_LocalPing(w.dx, w.dy, ok));
    if (ok) {
      session.send(Signal(kind: 'ping', value: 'look', x: (w.dx * 100).round() / 100, y: (w.dy * 100).round() / 100));
    }
    return ok;
  }

  void dispose() {
    session.world.removeListener(_merkeSprung);
    _belebung?.dispose();
    _standfiguren.vergiss();
    _standfelder.vergiss();
    _szenen.values.forEach(Ortslager.gib);
    _szenen.clear();
    if (_geliehen case final ort?) {
      _geliehen = null;
      _standbild?.dispose();
      Ortslager.bringe(ort);
    } else if (_scene case final ort? when Schonung.an) {
      Ortslager.gib(ort..standbild = _standbild);
    } else {
      if (_scene case final ort?) Ortslager.gib(ort);
      _standbild?.dispose();
    }
    _scene = null;
    _standbild = null;
    _nebelBild?.dispose();
    _gelaendenebel.dispose();
    _stadtnebel.dispose();
    _nebelBild = null;
    _aussenBild?.dispose();
    _aussenBild = null;
    _aussenSzene = null;
    _sonne?.dispose();
    _sonne = null;
    _fig.farbe = null;
    _lighting?.dispose();
    _text.dispose();
    target.dispose();
    zumZiel.dispose();
    greifbar.dispose();
    bereit.dispose();
    gelaufen.dispose();
    gehandelt.dispose();
    gefolgt.dispose();
    channelProgress.dispose();
  }

  // ---------------------------------------------------------------------------
  // Tastatur

  static final _moveKeys = {
    LogicalKeyboardKey.keyW,
    LogicalKeyboardKey.keyA,
    LogicalKeyboardKey.keyS,
    LogicalKeyboardKey.keyD,
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
  };

  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    // Steuert gerade jemand anderes (die Kamera im Anschlag, ein Film), gehören ihm auch die Tasten.
    if (begleitet) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.keyE || k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.enter) {
      // Solange die Welt noch hinter dem Vorhang entsteht, greift niemand blind nach etwas.
      if (event is KeyDownEvent && bereit.value) triggerAction();
      return KeyEventResult.handled;
    }
    if (_moveKeys.contains(k)) {
      _wecke();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Offset _keyboardDir() {
    final node = focusNode;
    if (node != null && !node.hasFocus) return Offset.zero;
    final keys = HardwareKeyboard.instance.logicalKeysPressed;
    if (keys.isEmpty) return Offset.zero;
    var dx = 0.0, dy = 0.0;
    if (keys.contains(LogicalKeyboardKey.keyW) || keys.contains(LogicalKeyboardKey.arrowUp)) dy -= 1;
    if (keys.contains(LogicalKeyboardKey.keyS) || keys.contains(LogicalKeyboardKey.arrowDown)) dy += 1;
    if (keys.contains(LogicalKeyboardKey.keyA) || keys.contains(LogicalKeyboardKey.arrowLeft)) dx -= 1;
    if (keys.contains(LogicalKeyboardKey.keyD) || keys.contains(LogicalKeyboardKey.arrowRight)) dx += 1;
    final l = math.sqrt(dx * dx + dy * dy);
    return l < 1e-6 ? Offset.zero : Offset(dx / l, dy / l);
  }

  // ---------------------------------------------------------------------------
  // Update

  @override
  void update(double dt) {
    if (_tippMarke != null) _tippMarkeT += dt;
    // Nur gegen Hänger begrenzen (wie die Engine mit 250 ms). Die eigene Figur
    // läuft in Teilschritten ≤ 50 ms, damit sie auch bei < 20 fps volle
    // Geschwindigkeit hat und die Wandkollision pro Schritt greift.
    final frameDt = dt.clamp(0.0, 0.25);
    dt = math.min(frameDt, 0.05);
    _lastDt = dt;
    _takteBilder();
    final vorher = (_cam, _zoom, _camY);
    _time += frameDt;
    _syncScenario();
    if (_scene == null) return;
    if (_blende > 0) _blende = math.max(0, _blende - frameDt);
    // Beim Einhängen ruft die Engine update(0) mitten im Aufbau der Oberfläche:
    // Dort darf sich nichts melden, das nächste Bild holt es nach.
    // Solange der Ort noch entsteht, sieht ihn niemand: Uhr, Wachen und Figur warten.
    final spielt = bereit.value;
    if (frameDt > 0 && spielt) _fuehrung?.szenenSchritt(frameDt);
    _ingestWorld();
    _syncCase();
    var rem = spielt ? frameDt : 0.0;
    do {
      final s = math.min(rem, 0.05);
      _updatePlayer(s);
      rem -= s;
    } while (rem > 1e-9);
    _updateTracks(dt);
    _updateCamera(dt);
    _updateNebel(frameDt);
    if (frameDt > 0) {
      _updateTarget();
      _pruefeMaus();
      _sucheZumZiel();
    }
    _updateEffects(dt);
    _updateWahl(frameDt);
    _updateHaltungen(frameDt);
    _updateTueren(dt);
    _updateDinge(dt);
    _strasse?.zumBild = worldToScreen;
    _updateSchleichen(spielt ? frameDt : 0);
    _updateHinlenken(frameDt);
    _schrittKlang();
    if (_hasPos && !stumm) Klangquellen.instanz.hoere(_grid, _px, _py, frameDt);
    if (_donnerIn >= 0) {
      _donnerIn -= frameDt;
      if (_donnerIn < 0 && !stumm) Klang.instanz.spiele('donner', laut: 0.75, streuung: 0.1);
    }
    final sicht = Rect.fromCenter(center: _cam, width: size.x / _zoom, height: size.y / _zoom * 1.5).inflate(40);
    // Die Kamera darf langsam treiben (Bildpunkte und Zoom je Sekunde).
    _stillstand = (_cam - vorher.$1).distance * _zoom <= 45 * frameDt &&
        (_zoom - vorher.$2).abs() <= 0.09 * frameDt &&
        (_camY - vorher.$3).abs() <= 0.05 * frameDt &&
        _moveAmt < 0.02 &&
        _schleichen == null &&
        _blende <= 0 &&
        _flash <= 0.01 &&
        _donnerIn < 0 &&
        _tracks.values.every((t) => t.move < 0.02 || !sicht.contains(Iso.toScreen(t.x, t.y)) || _nebelSicht(t.x, t.y) < 0.02) &&
        _tueren.values.every((t) => t.tempo == 0) &&
        _dingGaenge.values.every((g) => g.grad == (g.offen ? 1.0 : 0.0)) &&
        _nebel.values.every((n) => n.sicht == (n.offen ? 1.0 : 0.0));
  }

  /// Gezeichnete Bilder (Tests, Messung).
  int gezeichnet = 0;

  /// Nichts läuft, schwenkt oder blendet: Es regen sich nur noch Atem,
  /// Flammen und Wetter.
  bool _stillstand = false;
  Object? _getaktet;
  double _gespart = 0;

  /// Schont auf dem Handy den Akku: höchstens rund 60 Bilder in der Sekunde,
  /// im Stillstand 30. Die Zeit läuft dabei unverändert weiter.
  void _takteBilder() {
    if (Schonung.an || (defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS) || !isAttached) return;
    final schleife = renderBox.gameLoop;
    if (schleife == null || identical(schleife, _getaktet)) return;
    _getaktet = schleife;
    _gespart = 0;
    schleife.callback = (dt) {
      _gespart += dt;
      if (_gespart < (_stillstand ? 0.03 : 0.0105)) return;
      final gesamt = _gespart;
      _gespart = 0;
      renderBox.gameLoopCallback(gesamt);
    };
  }

  // --- Takt im Browser ---------------------------------------------------------
  //
  // Jedes Bild der Spielwelt füllt dort die ganze Seite neu (siehe [Schonung]). Die Schleife der
  // Engine liefe mit dem Monitor mit. Stattdessen bestellt das Spiel seine Bilder selbst: alle,
  // solange etwas läuft oder schwenkt, sonst so viele, wie Regen und Flammen brauchen.

  /// Verdeckt ein Fenster die Welt? Dann bleibt im Browser nach einem Augenblick das letzte Bild stehen.
  bool get verdeckt => _verdeckt;
  bool _verdeckt = false;
  set verdeckt(bool v) {
    if (v == _verdeckt) return;
    _verdeckt = v;
    _verdecktSeit = 0;
    if (!v) _wecke();
  }

  /// Hinter dem Fenster hat sich etwas geändert: Die Welt lebt noch einmal kurz auf.
  void ruehre() {
    _verdecktSeit = 0;
    _wecke();
  }

  /// Nur Bühne hinter einem Text: Dafür reicht ein ruhigerer Takt.
  bool get begleitet => _begleitet;
  bool _begleitet = false;
  set begleitet(bool wert) {
    if (_begleitet && !wert) _freiSeit = _time;
    _begleitet = wert;
  }

  /// Seit wann man wieder selbst läuft. Der Knopf der Karte liegt, wo eben noch „Weiter“ stand: Ein Druck zu viel soll
  /// niemanden auf den nächsten Stuhl setzen.
  double _freiSeit = -1;

  /// Zeitstempel des letzten Bildes; leer nach einer Pause, die im Spiel nicht zählt.
  Duration? _letztesBild;
  Timer? _naechstes;
  bool _bestellt = false;
  double _verdecktSeit = 0;

  /// Das stehende Bild der verdeckten Welt. Wer zu Beginn eines Kapitels hereinkommt, geht erst zu Ende.
  Image? _stehbild;
  bool get _steht => Schonung.an && _verdeckt && bereit.value && _me?.moving != true && _verdecktSeit > 0.7 && (_stillstand || _verdecktSeit > 2.5) && (ueberholteStuecke == 0 || _verdecktSeit > 8);

  /// So viele Stücke der Welt sind noch nicht auf dem neuen Stand. Vorher bleibt sie nicht stehen:
  /// Alte und neue Stücke stießen sonst mit geraden Kanten aneinander.
  @visibleForTesting
  int get ueberholteStuecke => _standbild?.ueberholt ?? 0;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    // Ein neues Fenstermaß braucht ein neues Bild, auch hinter einem Fenster.
    _verdecktSeit = 0;
    _wecke();
  }

  void _taktBeginnen() {
    if (!Schonung.an) return;
    pauseEngine();
    _letztesBild = null;
    _anlauf
      ..sanft = stumm
      ..weiter = _wecke
      ..lausche(true);
    _wecke();
  }

  void _taktBeenden() {
    _anlauf.lausche(false);
    _naechstes?.cancel();
    _naechstes = null;
    _stehbild?.dispose();
    _stehbild = null;
  }

  /// Das nächste Bild sofort, etwa weil jemand eine Taste drückt.
  void _wecke() {
    if (!Schonung.an) return;
    _naechstes?.cancel();
    _naechstes = null;
    if (_bestellt || !isAttached) return;
    _bestellt = true;
    SchedulerBinding.instance.scheduleFrameCallback(_schritt);
  }

  void _schritt(Duration zeit) {
    _bestellt = false;
    if (!isAttached) return;
    final dt = _letztesBild == null ? 0.0 : (zeit - _letztesBild!).inMicroseconds / 1e6;
    _letztesBild = zeit;
    final da = _buildFailed || !mitStandbild || (_standbild != null && identical(_standbild, _bereitFuer));
    if (da != bereit.value) {
      bereit.value = da;
      // Hinter einem Titel gleich das stehende Bild, nicht erst ein lebendes.
      _verdecktSeit = da ? 1 : 0;
    }
    if (_verdeckt) _verdecktSeit += math.min(dt, 0.25);
    stepEngine(stepTime: dt);
    _anlauf.bewegt(bereit.value && !_steht && !_stillstand);
    if (!bereit.value) {
      if (!_anlauf.offen) return _wecke();
      // Bis der Schritt gemeldet ist, wäre jedes weitere Bild vergeudet. Nur ab und zu eines:
      // Der Browser sammelt seine Meldungen und gibt sie erst mit einem späteren Bild heraus.
      _naechstes = Timer(const Duration(milliseconds: 100), _wecke);
      return;
    }
    if (_steht) {
      _letztesBild = null;
      return;
    }
    if (!_stillstand) return _wecke();
    // Braucht der Rechner lange für ein Bild, bekommt er dazwischen Luft für alles andere.
    _naechstes = Timer(begleitet ? Ruhetakt.bis : Duration(milliseconds: (_anlauf.zeichnet * 1.6).round().clamp(40, 140)), _wecke);
  }

  /// Zeichnet die verdeckte Welt als ein einziges Bild; `false`, wenn sie lebt.
  bool _zeichneStehbild(Canvas canvas) {
    if (!_steht) {
      _stehbild?.dispose();
      _stehbild = null;
      return false;
    }
    final dichte = math.min(1.5, PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 1.0);
    final b = (size.x * dichte).round(), h = (size.y * dichte).round();
    if (b < 1 || h < 1) return false;
    if (_stehbild case final alt? when alt.width != b || alt.height != h) {
      alt.dispose();
      _stehbild = null;
    }
    if (_stehbild == null) {
      final rec = PictureRecorder();
      _zeichneWelt(Canvas(rec)..scale(b / size.x, h / size.y));
      final pic = rec.endRecording();
      try {
        _stehbild = pic.toImageSync(b, h);
      } catch (_) {
        return false;
      } finally {
        pic.dispose();
      }
      // Hat sich gerade noch das Licht geändert, geht es mit dem nächsten Bild weiter.
      if (!_steht) _wecke();
    }
    canvas.drawImageRect(_stehbild!, Rect.fromLTWH(0, 0, b.toDouble(), h.toDouble()), Rect.fromLTWH(0, 0, size.x, size.y), Paint()..filterQuality = FilterQuality.low);
    return true;
  }

  // Schwingende Türen (M4): Unverschlossene Türen stehen einen Spalt offen,
  // schwingen auf, wenn jemand nahe kommt, und federn danach zurück.
  final Map<Pt, _Tuer> _tueren = {};

  void _updateTueren(double dt) {
    final scene = _scene;
    if (scene == null) return;
    final ruhig = _fuehrung?.bewegungReduziert == true;
    final leute = <Offset>[
      if (_hasPos) Offset(_px, _py),
      for (final t in _tracks.values) Offset(t.x, t.y),
    ];
    for (final d in scene.doors) {
      final info = d.door!;
      if (info.locked) continue;
      final t = _tueren.putIfAbsent(Pt(d.x, d.y), _Tuer.new);
      final cx = d.x + 0.5, cy = d.y + 0.5;
      final stand = _dingStand[(d.x, d.y)];
      final nah = stand != DingStand.verschlossen && (stand == DingStand.offen || leute.any((p) => (p.dx - cx).abs() < 1.2 && (p.dy - cy).abs() < 1.2));
      final ziel = nah ? 1.5 : stand == DingStand.verschlossen ? 0.0 : 0.32;
      if (nah && !t.offen && !t.neu && _hasPos && dist(_px, _py, cx, cy) < 7) {
        Klang.instanz.spiele('tuer', laut: 0.45 * (1 - dist(_px, _py, cx, cy) / 8), streuung: 0.12);
      }
      t.offen = nah;
      t.neu = false;
      if (ruhig) {
        t.winkel = ziel;
        t.tempo = 0;
        continue;
      }
      t.tempo += (40 * (ziel - t.winkel) - 6.5 * t.tempo) * dt;
      t.winkel += t.tempo * dt;
      if ((ziel - t.winkel).abs() < 0.004 && t.tempo.abs() < 0.03) {
        t.winkel = ziel;
        t.tempo = 0;
      }
    }
  }

  /// Auflösung der Bildbögen: passend zu Grundzoom und Pixeldichte des Geräts,
  /// damit Wände und Möbel auf Handy wie PC scharf bleiben.
  double get _bogenAufloesung {
    final dichte = PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 1.0;
    final kurz = hasLayout ? math.min(size.x, size.y) : 400.0;
    final zoom = (kurz / (7.2 * Iso.tileW)).clamp(0.42, 2.6);
    return (zoom * dichte * 1.25).clamp(1.5, 3.0);
  }

  /// Auflösung der Stücke des Standbilds. Im Browser genau die des Bildschirms: Kleinere Stücke
  /// sind schneller gemalt und brauchen weniger Speicher auf der Grafikkarte.
  /// In Schritten, bei denen Kacheln und Stücke auf ganzen Bildpunkten beginnen.
  double get _stueckAufloesung => Schonung.an ? ((_bogenAufloesung / 1.25).clamp(1.2, 2.6) * Iso.halfH).round() / Iso.halfH : _bogenAufloesung;

  /// So scharf wie Wände und Möbel, auch wenn der Ort von einer anderen Seite kommt ([Ortslager]).
  Standbild _neuesStandbild(StaticScene ort, {bool sonnig = false}) =>
      Standbild(ort, Schonung.an ? ort.bogenAufloesung : _stueckAufloesung, fertig: Schonung.an)..sonnig = sonnig;

  /// Zeigte die vorige Seite denselben Ort, geht es mit ihren fertigen Stücken weiter.
  Standbild _standbildZu(StaticScene ort) {
    final da = ort.standbild;
    ort.standbild = null;
    return (da?..uebernehmen()) ?? _neuesStandbild(ort);
  }

  void _syncScenario() {
    final s = session.scenario;
    if (s == null) return;
    if (s.id == _scenarioId && (_scene != null || _buildFailed)) return;
    if (wartet && _scene == null) return;
    if (!stumm) Ortslager.vorbau?.call();
    // Die vorige Seite blendet noch aus und zeigt denselben Ort. Gleich gibt sie ihn her.
    if (Schonung.an && _scene == null && Ortslager.gleichFrei(s) && _time - (_ortSeit ??= _time) < 1.5) return;
    final ebenen = session is SzenenEbenen ? (session as SzenenEbenen).ebenenSzenarien : const <String>{};
    final alt = _scene, altId = _scenarioId;
    // Ebenenwechsel: die alte Szene bleibt gebacken, die neue kommt aus dem Speicher.
    final wechsel = alt != null && altId != null && ebenen.contains(altId) && ebenen.contains(s.id);
    if (wechsel) {
      // Bis man zurückkommt, wirft der Browser vielleicht weg, was er davon gezeichnet hat.
      _szenen[altId] = alt..gezeichnet.clear();
      while (_szenen.length > _szenenHalten) {
        Ortslager.gib(_szenen.remove(_szenen.keys.firstWhere((k) => k != s.id))!);
      }
    } else if (alt != null) {
      identical(alt, _geliehen) ? Ortslager.bringe(alt) : Ortslager.gib(alt);
      _geliehen = null;
    }
    _scene = null;
    _buildFailed = false;
    try {
      final gespeichert = _szenen.remove(s.id);
      final ort =
          gespeichert ??
          (darfLeihen && alt == null ? _geliehen = Ortslager.leihe(s, _stueckAufloesung) : null) ??
          Ortslager.nimm(s, _stueckAufloesung, () {
            szenenGebacken++;
            return StaticScene.build(s, bogenAufloesung: _stueckAufloesung);
          });
      // Türen wie frisch gebacken: Den Stand der Ebene setzt gleich _syncCase.
      _scene = ort..setOpenDoors(const {});
    } catch (e, st) {
      debugPrint('Mordakte: Szene konnte nicht gebaut werden: $e\n$st');
      _scene = null;
      _scenarioId = s.id;
      _buildFailed = true;
      return;
    }
    _scenarioId = s.id;
    _ortSeit = null;
    _pal = _scene!.pal;
    _grid = TileGrid(s.map);
    _openDoors = {};
    _dingGaenge.clear();
    _dingeNeu = true;
    _tuerenAuf = _tuerenZu = const {};
    _oeffnung = null;
    _caseVersion = -1;
    _markers = MarkerPainter(_pal, _text);
    _klassenEbene = KlassenEbene(_pal, _text);
    _standbild?.dispose();
    _standbild = _standbildZu(_scene!);
    _lighting?.dispose();
    _lighting = LightingRenderer(_pal);
    _belebung?.dispose();
    _standfiguren.vergiss();
    _standfelder.vergiss();
    _belebung = Belebung(_pal);
    _weather = WeatherSystem(ThemeDef.weathers.contains(s.theme.weather) ? s.theme.weather : 'none', _pal);
    _tracks.clear();
    _hasPos = false;
    _camInit = false;
    _introOffen = true;
    _intro = -1;
    _playerRoom = null;
    _nebel.clear();
    _blende = 0;
    if (wechsel) {
      // Kein Kameraflug über die neue Ebene: Sie blendet am Ankunftspunkt auf.
      _introGespielt.add(s.id);
      _blende = ebenenBlende;
    }
    if (_angemeldet) Klang.instanz.atmosphaereSpielen(_atmosphaere);
  }

  // --- Hinlenken bei Untätigkeit (M5) ---
  /// Der Detektiv geht oder will gehen, auch wenn gerade eine Bank im Weg steht.
  bool get _unterwegs => _moveAmt > 0.3 || _tempo > 0.3;

  double _untaetig = 0;
  Offset? _leuchtZiel;

  /// Nach zehn Sekunden ohne Eingabe zeigt eine Lichtsäule das nächste Ziel,
  /// die Kamera schaut kurz hin und kehrt zurück. Jede Eingabe setzt zurück.
  void _updateHinlenken(double dt) {
    final sitzung = session;
    final gefuehrt = _fuehrung?.eingabeGesperrt == true;
    final eingabe = stick.distance > 0.05 || _keyboardDir().distance > 0.05 || _tippWeg != null;
    if (eingabe || gefuehrt || !_hasPos || _moveAmt > 0.05 || sitzung is! SzenenKamera || _intro >= 0) {
      _untaetig = 0;
      _leuchtZiel = null;
      return;
    }
    _untaetig += dt;
    if (_untaetig < 10) return;
    if (_leuchtZiel == null) {
      final ziele = (sitzung as SzenenKamera).kameraZiele;
      if (ziele.isEmpty) return;
      _leuchtZiel = ziele.reduce((a, b) => dist(a.dx, a.dy, _px, _py) <= dist(b.dx, b.dy, _px, _py) ? a : b);
    }
  }

  /// Lichtsäule über dem Ziel: weicher Strahl und ein Ring am Boden.
  void _zeichneLeuchtzeichen(Canvas c) {
    final z = _leuchtZiel;
    if (z == null) return;
    final t = _untaetig - 10;
    final ein = (t / 0.6).clamp(0.0, 1.0);
    final puls = 0.6 + 0.4 * math.sin(_time * 3);
    final fuss = Iso.toScreen(z.dx, z.dy);
    final hoehe = 150.0;
    // Sechs schmaler werdende Streifen übereinander: Der Strahl hat keine Kante, auch nicht über der Person.
    for (var i = 1; i <= 6; i++) {
      final strahl = Rect.fromLTRB(fuss.dx - 2.2 * i, fuss.dy - hoehe, fuss.dx + 2.2 * i, fuss.dy + 2);
      c.drawRect(
        strahl,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = Gradient.linear(
            strahl.bottomCenter,
            strahl.topCenter,
            [withAlpha(_pal.light, 0), withAlpha(_pal.light, 0.07 * ein * puls), withAlpha(_pal.light, 0)],
            const [0, 0.12, 1],
          ),
      );
    }
    c.save();
    c.translate(fuss.dx, fuss.dy);
    Iso.applyGround(c);
    final r = 0.35 + ((_time * 0.8) % 1) * 0.7;
    c.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.05
        ..color = withAlpha(_pal.light, 0.6 * ein * (1 - (r - 0.35) / 0.7)),
    );
    c.restore();
  }

  // --- Ton (M7) ---
  bool _angemeldet = false;

  /// Niemand sieht diese Welt (`Ortsvorbau`), also soll sie auch niemand hören.
  bool stumm = false;
  double _donnerIn = -1;
  int _letzterSchrittKlang = 0;

  /// Das Wetter der Akte macht Pause ([SzenenLicht.windstill]).
  bool get _windstill => _ext?.licht?.windstill ?? false;
  bool _warWindstill = false;

  /// Atmosphäre der Akte nach Kulisse, sonst nach Wetter.
  String? get _atmosphaere {
    final t = _scene?.scenario.theme;
    if (t == null || _windstill) return null;
    return switch (t.backdrop) {
      'keller' => 'atmo_keller',
      'burg' || 'burgsommer' || 'schloss' || 'hoehe' => 'atmo_wind',
      'wueste' => 'atmo_wueste',
      'kleingarten' || 'altstadt' when t.weather == 'snow' || t.herbst => 'atmo_wind',
      'garten' || 'moor' || 'kleingarten' || 'tannenhoehe' || 'altstadt' => 'atmo_regen',
      'gleis' => 'atmo_zug',
      'motel' => 'atmo_neon',
      _ => switch (t.weather) {
          'rain' => 'atmo_regen',
          'snow' => 'atmo_wind',
          'neon' => 'atmo_neon',
          _ => null,
        },
    };
  }

  @override
  void onAttach() {
    super.onAttach();
    _taktBeginnen();
    _angemeldet = !stumm;
    if (_angemeldet) Klang.instanz.atmosphaereSpielen(_atmosphaere);
  }

  @override
  void onDetach() {
    _taktBeenden();
    if (_angemeldet) Klang.instanz.atmosphaereSpielen(null);
    _angemeldet = false;
    super.onDetach();
  }

  /// Schrittklang der eigenen Figur je Boden (leiser auf Teppich). Die Beine wirbeln beim Laufen fast achtmal je Sekunde,
  /// das klänge wie ein Trommelwirbel: Zu hören ist nur jeder zweite Schritt, abwechselnd etwas heller und dunkler.
  void _schrittKlang() {
    final schritt = (_walk / (2 * math.pi)).floor();
    if (schritt == _letzterSchrittKlang) return;
    _letzterSchrittKlang = schritt;
    if (_moveAmt < 0.4 || !_hasPos) return;
    final raum = _grid?.roomAtPos(_px, _py);
    final aussen = raum?.outdoor ?? false;
    final boden = _scene?.aufTeppich(_px, _py) ?? false ? 'carpet' : raum?.floor ?? 'stone';
    final wetter = _scene?.scenario.theme.weather;
    final (name, laut) = switch (boden) {
      'snow' => ('schritt_schnee', 0.35),
      _ when aussen && (_scene?.scenario.theme.verschneit ?? false) => ('schritt_schnee', 0.35),
      'grass' => ('schritt_gras', 0.35),
      // Im Herbst raschelt jeder Schritt.
      _ when aussen && (_scene?.scenario.theme.herbst ?? false) => ('schritt_gras', 0.32),
      'gravel' when wetter == 'dust' => ('schritt_sand', 0.35),
      'gravel' || 'asphalt' => ('schritt_kies', 0.3),
      'parquet' || 'planks' => ('schritt_holz', 0.32),
      'carpet' => ('schritt_teppich', 0.32),
      _ => ('schritt_stein', 0.3),
    };
    Klang.instanz.spiele(name, varianten: const {'schritt_sand', 'schritt_gras', 'schritt_teppich'}.contains(name) ? 5 : 2, laut: laut * 1.15, tonhoehe: schritt.isEven ? 0.98 : 1.04, streuung: 0.05);
  }

  WorldSnapshot? get _world => session.world.value;

  DetectiveView? get _me => _world?.detective(session.playerId);

  void _ingestWorld() {
    final w = _world;
    if (w == null || identical(w, _lastWorld)) return;
    _lastWorld = w;
    _worldRecvT = _time;
    if (w.ackSeq != _ackSeen) {
      _ackSeen = w.ackSeq;
      _unackedSince = null;
    }
    final present = <String>{};
    for (final d in w.detectives) {
      if (d.id == session.playerId) continue;
      final key = 'd:${d.id}';
      present.add(key);
      (_tracks[key] ??= _Track()).add(_time, d.x, d.y, d.facing);
    }
    final exakt = _ext?.exakteFiguren == true;
    for (final n in w.npcs) {
      final key = 'n:${n.id}';
      present.add(key);
      final tr = _tracks[key] ??= _Track();
      if (exakt) {
        tr.setze(_time, n.x, n.y, 0);
      } else {
        tr.add(_time, n.x, n.y, 0);
      }
    }
    final sh = w.shadow;
    if (sh != null) {
      present.add('shadow');
      (_tracks['shadow'] ??= _Track()).add(_time, sh.x, sh.y, 0);
    }
    // Nur entfernen, was im Snapshot fehlt – bei Funkstille bleibt die letzte Pose stehen.
    _tracks.removeWhere((k, _) => !present.contains(k));
    // Eigene Position: Start, Korrektur, Teleport.
    final me = w.detective(session.playerId);
    if (me != null) {
      if (!_hasPos) {
        _px = me.x;
        _py = me.y;
        _pf = me.facing;
        _hasPos = true;
        _sentX = _px;
        _sentY = _py;
        _sentF = _pf;
      }
    }
    if (_sprung ?? (w.correctX != null && w.correctY != null ? (x: w.correctX!, y: w.correctY!, verdeckt: _verdeckt) : null) case final s?) {
      // Hinter einem Fenster ist die Kamera beim Öffnen schon da, statt quer durchs Haus hinterherzufliegen.
      if (s.verdeckt && dist(s.x, s.y, _px, _py) > 3) _camInit = false;
      _sprung = null;
      _px = s.x;
      _py = s.y;
      _sentX = _px;
      _sentY = _py;
      _hasPos = true;
    }
  }

  void _syncCase() {
    final cv = session.caseView.value;
    if (cv == null || cv.version == _caseVersion) return;
    _caseVersion = cv.version;
    final open = <Pt>{
      for (final d in cv.openDoors)
        if (d.length >= 2) Pt(d[0], d[1]),
    };
    if (open.length != _openDoors.length || !open.containsAll(_openDoors)) {
      _openDoors = open;
      _setzeOffeneTueren();
    }
  }

  Phase? get _phase => _world?.phase ?? session.caseView.value?.phase;

  /// Interaktionen sind nur in Ermittlung und Nacht erlaubt (wie in der Engine).
  bool get _actionPhase {
    final p = _phase;
    return p == Phase.investigation || p == Phase.night;
  }

  bool get _canMovePhase {
    final p = _phase;
    return p == Phase.investigation || p == Phase.council || p == Phase.night || p == Phase.accusation;
  }

  double _effectMul(DetectiveView? d, double Function(Modifiers) f) {
    if (d == null) return 1;
    var m = 1.0;
    for (final e in d.effects) {
      final def = effectCatalog[e];
      if (def != null) m *= f(def.mods);
    }
    return m;
  }

  void _updatePlayer(double dt) {
    final me = _me;
    final grid = _grid;
    if (!_hasPos || grid == null) {
      _moveAmt = 0;
      return;
    }
    // Geführte Partyaktionen besitzen ihre Pose. Joystick, Vorhersage und
    // _sendPose dürfen den A*-Lauf weder überschreiben noch zurückmelden.
    if (_fuehrung?.eingabeGesperrt == true && me != null) {
      _tippWeg = null;
      _tippAktion = null;
      // Die Kamera unterbricht das Hinterhergehen nur, ein Ende beendet es.
      if (_verfolgung == null) _hinterher = false;
      _walk += dist(_px, _py, me.x, me.y) * 7.5;
      _px = _sentX = me.x;
      _py = _sentY = me.y;
      _sentF = me.facing;
      _pf = _lerpAngle(_pf, me.facing, math.min(1.0, dt * 14));
      _moveAmt = me.moving && _fuehrung?.bewegungReduziert != true ? 1 : 0;
      _following = false;
      _farTimer = _idleT = _followT = 0;
      _unackedSince = null;
      final raum = grid.roomAtPos(_px, _py);
      if (raum != null && !_isDoorTile(_px, _py)) _playerRoom = raum.id;
      return;
    }
    // Die Serverposition gilt nur, wenn der Snapshot frisch ist und der Server
    // unsere letzten Moves bestätigt hat – sonst zieht ein Funkloch uns zurück.
    final w = _world;
    final unacked = _unackedSince;
    final meTrusted =
        w != null && _time - _worldRecvT < 0.5 && (w.ackSeq == 0 || unacked == null || _time - unacked < 0.8);
    if (!meTrusted) {
      _farTimer = 0;
      _followT = 0;
    }
    // Sicherheitsnetz: Server sieht uns ganz woanders (Teleport ohne Korrektur).
    if (me != null && meTrusted) {
      final far = dist(me.x, me.y, _px, _py) > 4;
      _farTimer = far ? _farTimer + dt : 0;
      if (_farTimer > 1.2) {
        _px = me.x;
        _py = me.y;
        _farTimer = 0;
      }
    }
    var input = stick;
    if (input.distance < 0.05) input = _keyboardDir();
    if (input.distance >= 0.05) {
      // Eigene Steuerung bricht einen Tippweg ab.
      _tippWeg = null;
      _tippAktion = null;
      _hinterher = false;
    } else {
      if (_hinterher && (_hinterherT += dt) >= 0.3) {
        if (_verfolgung case final v?) {
          _planeHinterher(grid, v);
        } else {
          _hinterher = false;
          _tippWeg = null;
        }
      }
      _ziehMit(grid);
      input = _tippEingabe();
    }
    final mag = math.min(1.0, input.distance);
    final canMove = me != null && _canMovePhase && me.life != LifeState.downed && !me.hidden;
    var moved = 0.0;
    // Folgemodus: Ohne eigene Eingabe übernimmt der Client die Serverposition
    // (Autopilot, Versetzen in der Beratung), ohne sie zurückzusenden.
    final idle = mag <= 0.05;
    _idleT = idle ? _idleT + dt : 0;
    if (!idle) {
      _following = false;
      _followT = 0;
    } else if (me != null && meTrusted && _idleT > 0.25) {
      final d = dist(me.x, me.y, _px, _py);
      _followT = d > 0.12 ? _followT + dt : 0;
      if (_followT > 0.45) _following = true;
      if (_following && d > 0.001) {
        final k = math.min(1.0, dt * 10);
        final nx = _px + (me.x - _px) * k, ny = _py + (me.y - _py) * k;
        moved = dist(nx, ny, _px, _py);
        if (moved > 0.004) _pf = _lerpAngle(_pf, math.atan2(ny - _py, nx - _px), math.min(1.0, dt * 12));
        _px = nx;
        _py = ny;
        _sentX = _px;
        _sentY = _py;
        _sentF = _pf;
      }
    }
    // Anlaufen in ~0,2 s, Abbremsen etwas schneller; die Richtung folgt sofort.
    final soll = canMove && mag > 0.05 ? mag : 0.0;
    if (!canMove) {
      _tempo = 0;
    } else {
      _tempo += (soll - _tempo) * (1 - math.exp(-dt * (soll > _tempo ? 11 : 16)));
      if (_tempo < 0.015 && soll == 0) _tempo = 0;
    }
    if (soll > 0) _richtung = input;
    final weg = _tippWeg != null && _tippWeg!.isNotEmpty ? _tippWeg : null;
    if (canMove && _tempo > 0 && _richtung.distance > 0.05) {
      // Statt der früheren Notluke ohne Kollision: zuerst auf freien Boden.
      _freistellen(grid);
      // Der Tippweg gibt die Richtung genau vor; Joystick und Tasten rasten.
      final dir = weg != null ? Offset(weg.first.dx - _px, weg.first.dy - _py) : _rasten(Iso.screenDirToWorld(_richtung.dx, _richtung.dy));
      final dl = dir.distance;
      if (dl > 1e-6) {
        // Geister sind wie in der Engine (PlayerState.speedMul) 10 % schneller.
        // Laufschritt der Detektivklasse (A-055): nur das Tempo der eigenen Figur.
        final speed = Tuning.playerSpeed * (me.life == LifeState.ghost ? 1.1 : _effectMul(me, (m) => m.speed)) * _tempo * (_schleichen?.leise == true ? 0.66 : _klasse?.tempoFaktor ?? 1);
        final step = speed * dt;
        final (nx, ny) = weg != null ? _folgeWeg(grid, weg, step) : _gehe(grid, dir.dx / dl * step, dir.dy / dl * step);
        moved = dist(nx, ny, _px, _py);
        // An einer Wand entlang schaut sie dorthin, wo sie läuft.
        final (bx, by) = weg == null && moved > step * 0.6 ? (nx - _px, ny - _py) : (dir.dx, dir.dy);
        _px = nx;
        _py = ny;
        _pf = _lerpAngle(_pf, math.atan2(by, bx), math.min(1.0, dt * 16));
      }
    }
    _pruefeHaengen(grid, dt, aktiv: canMove && weg != null);
    final r = grid.roomAtPos(_px, _py);
    if (r != null && !_isDoorTile(_px, _py)) _playerRoom = r.id;
    _walk += moved * 7.5;
    if (!gelaufen.value && !idle && !_hinterher && (_strecke += moved) > 1.5) gelaufen.value = true;
    _moveAmt += ((moved > 1e-4 ? 1.0 : 0.0) - _moveAmt) * math.min(1.0, dt * 12);
    // Senden: ≤ 15 Hz und nur bei Änderung.
    if (me != null && _time - _lastSendT >= 1 / 15) {
      final changed = (_px - _sentX).abs() > 0.004 || (_py - _sentY).abs() > 0.004 || (_angleDiff(_pf, _sentF)) > 0.05;
      if (changed || _sentX.isNaN) _sendPose();
    }
  }

  void _sendPose() {
    if (_fuehrung?.eingabeGesperrt == true) return;
    session.move(_px, _py, _pf);
    _sentX = _px;
    _sentY = _py;
    _sentF = _pf;
    _lastSendT = _time;
    _unackedSince ??= _time;
  }

  /// Sendet die vorhergesagte Position sofort (ohne 15-Hz-Drossel), falls sie sich geändert hat.
  void _flushPose() {
    final me = _me;
    if (!_hasPos || me == null || me.life == LifeState.downed || me.hidden) return;
    final changed = (_px - _sentX).abs() > 0.004 || (_py - _sentY).abs() > 0.004 || (_angleDiff(_pf, _sentF)) > 0.05;
    if (changed || _sentX.isNaN) _sendPose();
  }

  String? _playerRoom;

  /// Raum, in dem die eigene Figur zuletzt stand (nicht auf einer Tür): Vor
  /// ihm schneidet der Renderer die Wände auf.
  @visibleForTesting
  String? get spielerRaum => _playerRoom;
  int _ackSeen = -1;
  double? _unackedSince;
  double _idleT = 0, _followT = 0;
  bool _following = false;

  bool _isDoorTile(double x, double y) {
    final c = _scene?.map.charAt(x.floor(), y.floor());
    return c == TileChar.door || c == TileChar.lockedDoor;
  }

  double _angleDiff(double a, double b) {
    if (a.isNaN || b.isNaN) return 10;
    var d = (a - b) % (math.pi * 2);
    if (d > math.pi) d = math.pi * 2 - d;
    return d.abs();
  }

  /// Wer beieinander steht und plaudert; zweimal je Sekunde neu eingeteilt.
  final _gruppen = Gruppen();
  double _gruppenAlter = 1;

  void _updateGruppen(double dt) {
    if (_ext?.ruheAnimation != true) return;
    _gruppenAlter += dt;
    if (_gruppenAlter < 0.5) return;
    _gruppenAlter = 0;
    final map = _scene?.map;
    if (map == null) return;
    final tot = _world?.npcs.where((n) => !n.alive).map((n) => n.id).toSet() ?? const <String>{};
    _gruppen.stelle(
      [
        for (final e in _tracks.entries)
          if (e.key.startsWith('n:') && !tot.contains(e.key.substring(2))) (id: e.key.substring(2), x: e.value.x, y: e.value.y, steht: e.value.move < 0.1),
      ],
      (a, b) => map.roomAt(a.x.floor(), a.y.floor())?.id == map.roomAt(b.x.floor(), b.y.floor())?.id,
    );
  }

  void _updateTracks(double dt) {
    _updateGruppen(dt);
    final belebt = _ext?.ruheAnimation == true;
    final exakt = _ext?.exakteFiguren == true;
    final rt = _time - 0.12;
    for (final e in _tracks.entries) {
      final isNpc = e.key.startsWith('n:');
      final heimlich = isNpc ? _schleichen?.gefuehrte.where((f) => f.id == e.key.substring(2)).firstOrNull : null;
      if (heimlich != null) e.value.setze(_time, heimlich.x, heimlich.y, heimlich.blick);
      final genau = exakt && isNpc || heimlich != null;
      e.value.step(genau ? _time : rt, dt, useReportedFacing: heimlich != null || !isNpc && e.key != 'shadow', teleport: !genau);
      if (isNpc && heimlich == null && e.value.move < 0.3) {
        // NPCs schauen Spieler in der Nähe an, sonst zu denen, mit denen sie
        // zusammenstehen, oder ungefähr in die Kamera.
        final t = e.value;
        final id = e.key.substring(2);
        final d = dist(t.x, t.y, _px, _py);
        final nah = belebt && _gruppen.inRunde(id) ? 2.0 : 4.0;
        final sitz = _scene?.sitzplatz(t.x, t.y)?.sitz?.blick ?? _spiel?.sitzt(id)?.blick;
        final laut = _schlaeft(id) ? null : _horcht(t.x, t.y);
        var want = _spiel?.blickVon(id) ?? (laut != null ? math.atan2(laut.y + 0.5 - t.y, laut.x + 0.5 - t.x) : d < nah && _hasPos && _foto == null ? math.atan2(_py - t.y, _px - t.x) : sitz != null && !(belebt && _gruppen.inRunde(id)) ? sitz : _foto == null && belebt ? _gruppen.blick(id, _time) : Gruppen.kamera);
        // Im Sitzen dreht sich nur der Kopf, und der nicht ganz herum.
        if (sitz != null) want = sitz + (_lerpAngle(sitz, want, 1) - sitz).clamp(-1.3, 1.3);
        // Niemand folgt jedem Schritt mit den Augen: Erst wenn der Detektiv ein Stück weiter ist oder stehen bleibt, dreht man
        // sich nach. Sonst drehte sich ein voller Platz in jedem Bild, und im Browser entstünden alle neu.
        final daneben = _angleDiff(t.wunsch, want);
        if (daneben > 0.5 || (daneben > 0.1 && _moveAmt < 0.1)) t.wunsch = want;
        t.facing = _angleDiff(t.facing, t.wunsch) < 0.02 ? t.wunsch : _lerpAngle(t.facing, t.wunsch, math.min(1.0, dt * 4));
      }
    }
  }

  void _updateCamera(double dt) {
    if (size.x <= 0 || size.y <= 0) return;
    final short = math.min(size.x, size.y);
    // Näher an den Figuren (Figuren 2.0): rund 7 Kacheln über die kurze Seite.
    final base = (short / (7.2 * Iso.tileW)).clamp(0.42, 2.6);
    final user = userZoom.clamp(0.6, 1.8);
    final ruhig = _fuehrung?.bewegungReduziert == true;
    final festeKamera = _ext?.kamera;
    final passend = festeKamera == null ? _passendeKamera(base, user) : null;
    final k = 1 - math.exp(-dt * 7);
    if (passend == null) {
      _zoomBasis = base;
    } else if (!_camInit || ruhig) {
      _zoomBasis = passend.zoom;
    } else {
      _zoomBasis += (passend.zoom - _zoomBasis) * k;
    }
    // Szenenregie: Beim Befragen oder Untersuchen fährt die Kamera langsam auf
    // Detektiv und Ziel heran (Zweier-Einstellung), Kinobalken blenden ein.
    final ziel = festeKamera == null && _hasPos ? _fuehrung?.handlungsZiel : null;
    final zielRegie = ziel == null ? 0.0 : 1.0;
    _regie = ruhig || !_camInit ? zielRegie : _regie + (zielRegie - _regie) * (1 - math.exp(-dt * 2.4));
    if (_regie > 0.001) {
      final regieZoom = math.min(base * 1.75, 2.6);
      _zoomBasis += (regieZoom - _zoomBasis) * _regie * (ruhig ? 1 : (1 - math.exp(-dt * 3)));
    }
    if (_vorfuehrung case final r? when festeKamera != null) {
      final nah = base * (1 + 0.95 * r.naehe);
      _zoomBasis = !_camInit || ruhig ? nah : _regieZoom + (nah - _regieZoom) * (1 - math.exp(-dt * 3));
      _regieZoom = _zoomBasis;
    }
    if (_foto case final f?) _zoomBasis = math.min(size.x / f.ausschnitt.width, size.y / f.ausschnitt.height).clamp(0.4, 4.0);
    _zoom = _zoomBasis * user;
    // Totale: Der Zoom gleitet zwischen Übersicht und Detektiv.
    final sitzung = session;
    final totale = sitzung is SzenenWeitblick && _hasPos ? (sitzung as SzenenWeitblick).weitblick : null;
    final soll = totale == null ? 0.0 : 1.0;
    _weit = ruhig || !_camInit ? soll : _weit + (soll - _weit) * (1 - math.exp(-dt * 1.6));
    if (totale != null) _weitFeld = totale;
    if (_weit > 0.002) {
      final frei = _freierBereich();
      final fern = math.min(frei.width / _weitFeld.width, frei.height / _weitFeld.height).clamp(0.2, 2.6) * user;
      _zoom = math.exp(math.log(_zoom) * (1 - _weit) + math.log(fern) * _weit);
    }
    Offset targetCam;
    if (festeKamera != null) {
      targetCam = Iso.toScreen(festeKamera.dx, festeKamera.dy, 0.6);
    } else if (passend != null) {
      // Die Mitte des Ausschnitts liegt in der Mitte des freien Bildteils.
      final frei = _freierBereich();
      targetCam = passend.mitte - (frei.center - Offset(size.x / 2, size.y * _camY)) / _zoom;
    } else if (_hasPos) {
      targetCam = Iso.toScreen(_px, _py, 0.6);
    } else {
      final m = _scene!.map;
      final sp = m.spawn.isNotEmpty ? m.spawn.first : Pt(m.width ~/ 2, m.height ~/ 2);
      targetCam = Iso.toScreen(sp.x + 0.5, sp.y + 0.5, 0.6);
    }
    if (_weit > 0.002) {
      targetCam = Offset.lerp(targetCam, _weitFeld.center - (_freierBereich().center - Offset(size.x / 2, size.y * _camY)) / _zoom, _weit)!;
    }
    final leucht = _leuchtZiel;
    if (leucht != null && !ruhig) {
      // Blick zum Ziel: hin in 1,2 s, kurz halten, zurück (Glocke über 4 s).
      final t = ((_untaetig - 10) / 4).clamp(0.0, 1.0);
      final glocke = math.sin(math.pi * t);
      targetCam = Offset.lerp(targetCam, Iso.toScreen(leucht.dx, leucht.dy, 0.6), 0.55 * glocke)!;
    }
    if (ziel != null && _regie > 0.001) {
      // Mitte zwischen Detektiv und Ziel, im freien Bildteil, etwas über Kopfhöhe.
      final paar = (Iso.toScreen(_px, _py, 0.9) + Iso.toScreen(ziel.dx, ziel.dy, 0.9)) / 2;
      final frei = _freierBereich();
      final regieCam = paar - (frei.center - Offset(size.x / 2, size.y * _camY)) / _zoom;
      targetCam = Offset.lerp(targetCam, regieCam, _regie)!;
    }
    // Etablierungsschwenk (M5): Beim ersten Betreten einer Akte zeigt die
    // Kamera den ganzen Schauplatz samt Kulisse, hält kurz und fährt dann zum
    // Detektiv. Eigene Eingabe, ruhige Bewegung oder feste Kamera brechen ab.
    // Im Browser liegt so lange der Vorhang davor: Niemand sähe den Flug, und für ihn entstünde erst die ganze Karte.
    if (_introOffen && _hasPos) {
      _introOffen = false;
      if (!Schonung.an && _ext != null && festeKamera == null && !ruhig && sitzung is! SzenenBuehne && _introGespielt.add(_scenarioId ?? '')) {
        _intro = 0;
        _introZeit = 0;
        _introUhr
          ..reset()
          ..start();
      }
    }
    if (_intro >= 0) {
      if (ruhig || festeKamera != null || stick.distance > 0.05 || _tippWeg != null || _keyboardDir().distance > 0.05) {
        _intro = -1;
      } else {
        const halt = 1.4, dauer = 4.6;
        _introZeit = math.max(_introZeit + dt, _introUhr.elapsedMicroseconds / 1e6);
        _intro = _introZeit / dauer;
        if (_intro < 1) {
          final m = _scene!.map;
          final frei = _freierBereich();
          // Weit genug für das ganze Haus samt Kulisse dahinter; im Hochformat
          // etwas näher, sonst bleibt es klein.
          final weit = math.min(_zoom, math.min(frei.width / ((m.width + m.height) * Iso.halfW * (frei.width < frei.height ? 0.86 : 1.1)), frei.height * 0.8 / ((m.width + m.height) * Iso.halfH * 1.05 + 90)).clamp(0.2, 2.0));
          final s = _intro * dauer, t = ((s - halt) / (dauer - halt)).clamp(0.0, 1.0);
          final e = t * t * t * (t * (t * 6 - 15) + 10);
          final ziel = _zoom;
          // Schon beim Halten zieht die Kamera kaum merklich heran.
          final start = weit * (1 + 0.05 * math.min(1, s / halt));
          _zoom = start * math.pow(ziel / start, e);
          final mitte = Iso.toScreen(m.width / 2, m.height / 2, 0.8) + (Offset(size.x / 2, size.y * _camY) - frei.center) / _zoom;
          // So wandert die Kamera, dass sie auf den Detektiv zufliegt statt
          // erst seitlich zu fahren.
          final naeher = ziel - start < 1e-3 ? e : (1 / start - 1 / _zoom) / (1 / start - 1 / ziel);
          _cam = Offset.lerp(mitte, targetCam, naeher)!;
          _introBalken = 1 - e;
          _camInit = true;
          return;
        }
        _intro = -1;
      }
    }
    _introBalken = 0;
    if (!_camInit || ruhig) {
      _cam = targetCam;
      _camInit = true;
    } else {
      _cam = Offset.lerp(_cam, targetCam, k)!;
    }
  }

  /// Der Teil des Bildes, den kein Bedienfeld verdeckt (mit kleinem Rand).
  Rect _freierBereich() => Rect.fromLTRB(
        sichtRand.links + 8,
        sichtRand.oben + 8,
        size.x - sichtRand.rechts - 8,
        size.y - sichtRand.unten - 8,
      );

  /// Zoom und Mitte (Welt-Bildpunkt), bei denen der Detektiv und seine Ziele
  /// den freien Bildteil füllen, ohne unter den Grundzoom [base] · 0,85 zu
  /// fallen. Ziele, die dafür zu weit weg liegen, bleiben außen vor. Beim
  /// Belauschen und Verfolgen zählen die beobachteten Personen, dafür darf der
  /// Ausschnitt weiter werden: Man steht oft im Nebenraum. Mit
  /// [SzenenKamera.kameraBlick] steht jene Stelle statt des Detektivs im Bild. `null` ohne
  /// [kameraPassend], ohne [SzenenKamera] oder ohne Position.
  ({double zoom, Offset mitte})? _passendeKamera(double base, double user) {
    final sitzung = session;
    final beobachtet = _schleichen?.figuren;
    if ((!kameraPassend && beobachtet == null) || sitzung is! SzenenKamera || !_hasPos) return null;
    final frei = _freierBereich();
    if (frei.width < 120 || frei.height < 120) return null;
    // Platz für Namen und Sprechblasen über den Köpfen.
    Rect punkt(double x, double y) {
      final o = Iso.toScreen(x, y);
      return Rect.fromLTRB(o.dx - 44, o.dy - 96, o.dx + 44, o.dy + 16);
    }

    // Mindestgröße des Ausschnitts, damit ein einzelnes Ziel nicht übergroß wird.
    Rect weiten(Rect r) => Rect.fromCenter(
          center: r.center,
          width: math.max(r.width, 330.0),
          height: math.max(r.height, 230.0),
        );
    double zoomFuer(Rect r) {
      final b = weiten(r);
      return math.min(frei.width / b.width, frei.height / b.height);
    }

    final zMin = base * (beobachtet == null ? 0.85 : 0.6);
    final zMax = math.min(base * 1.8, 2.6);
    final blick = beobachtet == null ? (sitzung as SzenenKamera).kameraBlick : null;
    final ich = blick == null ? punkt(_px, _py) : punkt(blick.dx, blick.dy);
    final nah = Iso.toScreen(_px, _py);
    final ziele = [if (blick != null) ...const <Offset>[] else if (beobachtet == null) ...(sitzung as SzenenKamera).kameraZiele else for (final f in beobachtet) if (f is! Waechter || _nebelSicht(f.x, f.y) > 0.5) Offset(f.x, f.y)]
      ..sort((a, b) => (Iso.toScreen(a.dx, a.dy) - nah).distanceSquared.compareTo((Iso.toScreen(b.dx, b.dy) - nah).distanceSquared));
    var box = ich;
    for (final z in ziele) {
      final erweitert = box.expandToInclude(punkt(z.dx, z.dy));
      if (zoomFuer(erweitert) >= zMin) box = erweitert;
    }
    final zoom = zoomFuer(box).clamp(zMin, zMax);
    var mitte = weiten(box).center;
    // Wer hineinzoomt, folgt dem Detektiv statt dem Ausschnitt.
    final folgen = ((user - 1) / 0.4).clamp(0.0, 1.0);
    mitte = Offset.lerp(mitte, ich.center, folgen)!;
    // Der Detektiv bleibt immer im freien Bildteil.
    final zf = zoom * user;
    // Im Nachteinsatz mit Abstand zum Rand: Wer von der Wache wegläuft, muss sehen, wohin.
    final innen = beobachtet != null && beobachtet.every((f) => f is Waechter) ? 0.7 : 1.0;
    final halbB = innen * frei.width / (2 * zf), halbH = innen * frei.height / (2 * zf);
    final minX = ich.right - halbB, maxX = ich.left + halbB;
    final minY = ich.bottom - halbH, maxY = ich.top + halbH;
    mitte = Offset(
      minX <= maxX ? mitte.dx.clamp(minX, maxX) : ich.center.dx,
      minY <= maxY ? mitte.dy.clamp(minY, maxY) : ich.center.dy,
    );
    return (zoom: zoom, mitte: mitte);
  }

  void _updateTarget() {
    final prog = _me?.channel?.progress ?? 0.0;
    if ((prog - channelProgress.value).abs() > 0.005) channelProgress.value = prog;
    var t = _computeTarget();
    if (t != null && _istErledigt(t)) t = null;
    final cur = target.value;
    if (t == null) {
      if (cur != null) target.value = null;
    } else if (!t.sameAs(cur)) {
      target.value = t;
    } else if (cur != null && (cur.x != t.x || cur.y != t.y)) {
      // gleiche Aktion, neue Position (NPC läuft) – ohne Benachrichtigung aktualisieren
      _targetPos = Offset(t.x, t.y);
      return;
    }
    _targetPos = t == null ? null : Offset(t.x, t.y);
  }

  Offset? _targetPos;

  Regung? get _letzteRegung => session is SzenenRegungen ? (session as SzenenRegungen).regungen.lastOrNull : null;

  /// Womit man zuletzt zu tun hatte, und wo man dabei stand. Ohne Ort sitzt man vielleicht noch: Er zählt erst, wenn
  /// man wieder steht.
  (String, Offset?)? _erledigt;

  /// Gibt es bei [t] gerade nichts Neues mehr, und das Ziel wartet anderswo, macht es [zumZiel] Platz. Sonst
  /// spräche dieselbe Taste immer wieder dieselbe Person an. Ein Schritt zur Seite, und [t] steht wieder da.
  bool _istErledigt(ActionTarget t) {
    final e = _erledigt, scene = _scene;
    if (e == null || scene == null) return false;
    final ort = Offset(_px, _py), da = e.$2;
    if (da == null) {
      if (_grid?.canStand(_px, _py, 0.1) != true) return false;
      _erledigt = (e.$1, ort);
    } else if ((da - ort).distance > 0.3) {
      _erledigt = null;
      return false;
    }
    return t.id == e.$1 && t.id != _bevorzugtesZiel && _schleichen?.heimlich != true && _ziele(scene).isNotEmpty && !_wahlOrte(scene).any((w) => w.id == t.id);
  }

  /// Was die eigene Figur gerade in Reichweite hat. Mit [nur] zählt allein das Ding, der Ort oder die Person dieser
  /// Kennung, und zwar auch von fern.
  ActionTarget? _computeTarget({String? nur}) {
    if (_fuehrung?.eingabeGesperrt == true) return null;
    final me = _me;
    final cv = session.caseView.value;
    final s = session.scenario;
    if (me == null || cv == null || s == null || !_hasPos) return null;
    if (!_actionPhase) return null;
    final ch = me.channel;
    if (ch != null) {
      if (nur != null) return null;
      return ActionTarget(id: '', label: oberflaeche.common_cancel, kind: 'cancel', x: _px, y: _py, name: '');
    }
    if (me.life == LifeState.downed) return null;
    const range = Tuning.interactRange;
    ActionTarget? best;
    var bestD = double.infinity;
    // Wohin das Ziel gerade führt, geht vor: Der Dackel läuft Herrn Wieland sonst immer in die Taste.
    final scene = _scene;
    final gold = nur != null || _bevorzugtesZiel != null || scene == null || _wahlSzene?.wahlZiele?.genannt == false
        ? const <String>{}
        : {for (final w in _wahlOrte(scene)) if (w.wichtig && dist(_px, _py, w.ort.dx, w.ort.dy) <= range) w.id};
    void consider(ActionTarget t, double d, [double bias = 0]) {
      if (nur != null ? t.id != nur : d > range) return;
      if (gold.contains(t.id)) bias -= range;
      // Was man angetippt hat, meint man, auch wenn jemand näher steht.
      if (t.id == _bevorzugtesZiel) bias -= range;
      if (d + bias < bestD) {
        bestD = d + bias;
        best = t;
      }
    }

    final ghost = me.life == LifeState.ghost;
    for (final e in cv.hotspots.entries) {
      final h = s.hotspotById[e.key];
      if (h == null) continue;
      if (me.hidden && h.kind != HotspotKind.hide) continue;
      if (e.value == HotspotState.searched && h.kind != HotspotKind.lab && h.kind != HotspotKind.hide) continue;
      if (_nebelSicht(h.x + 0.5, h.y + 0.5) < 0.5) continue;
      final label = _ext?.hotspotAktion(h.id) ?? switch (h.kind) {
        HotspotKind.search => oberflaeche.ziel_durchsuchen,
        HotspotKind.lab => oberflaeche.ziel_analysieren,
        HotspotKind.hide => me.hidden ? oberflaeche.ziel_rauskommen : oberflaeche.ziel_verstecken,
        _ => oberflaeche.ziel_untersuchen,
      };
      final prop = _scene?.propAt[Pt(h.x, h.y)]?.prop;
      final z = prop != null ? PropPainter.topZ(prop) : 0.0;
      final hx = h.x + 0.5, hy = h.y + 0.5;
      final d = dist(_px, _py, hx, hy);
      consider(
        ActionTarget(id: h.id, label: label, kind: h.kind, x: hx, y: hy, z: z, name: h.name.resolve()),
        me.hidden ? math.min(d, range - 0.01) : d,
      );
    }
    if (me.hidden) return best;
    if (!ghost) {
      final dead = cv.deadNpcs.toSet();
      final held = <String>{for (final c in cv.notebook) c.id, for (final c in cv.board) c.id};
      for (final n in _world?.npcs ?? const <NpcView>[]) {
        if (!n.alive || dead.contains(n.id)) {
          // Leiche durchsuchen (Engine: Suche nach den Hinweisen dieses NPCs),
          // solange er noch Hinweise hat, die wir nicht kennen.
          if (me.life != LifeState.alive) continue;
          if (!s.clues.any((d) => d.source.npc == n.id && !held.contains(d.id))) continue;
          final tr = _tracks['n:${n.id}'];
          final nx = tr?.x ?? n.x, ny = tr?.y ?? n.y;
          final sus = s.suspectById[n.id];
          consider(
            ActionTarget(
              id: n.id,
              label: oberflaeche.ziel_durchsuchen,
              kind: 'search',
              x: nx,
              y: ny,
              z: 0.2,
              name: sus?.name.resolve() ?? n.id,
            ),
            dist(_px, _py, nx, ny),
          );
          continue;
        }
        final ext = _ext;
        final aktion = ext == null ? oberflaeche.dialogue_topics : ext.npcAktion(n.id);
        if (aktion == null || _heimlich(n.id) != null) continue;
        final tr = _tracks['n:${n.id}'];
        final nx = tr?.x ?? n.x, ny = tr?.y ?? n.y;
        final sus = s.suspectById[n.id];
        consider(
          ActionTarget(
            id: n.id,
            label: aktion,
            // Eine Figur, die untersucht wird, bekommt die Lupe statt der Sprechblase (E-038).
            kind: ext != null && ext.npcUntersuchen(n.id) ? HotspotKind.search : 'npc',
            figur: true,
            x: nx,
            y: ny,
            z: 1.5,
            name: sus?.name.resolve() ?? n.id,
          ),
          dist(_px, _py, nx, ny),
          // Steht jemand, der nichts Neues weiß, genau vor einem Fund, geht der Fund vor.
          session is SzenenMoebelorte && ext is SzenenWahl && !(ext as SzenenWahl).wahl.containsKey(n.id) ? 0.6 : -0.05,
        );
      }
      for (final it in cv.items) {
        final isTrace = it.type == 'trace';
        consider(
          ActionTarget(
            id: it.id,
            label: isTrace ? oberflaeche.ziel_spur : oberflaeche.ziel_aufheben,
            kind: isTrace ? 'trace' : 'item',
            x: it.x,
            y: it.y,
            z: isTrace ? 0.1 : 0.5,
            name: oberflaeche.itemName(it.type),
          ),
          dist(_px, _py, it.x, it.y),
        );
      }
      if (me.life == LifeState.alive) {
        for (final d in _world?.detectives ?? const <DetectiveView>[]) {
          if (d.id == me.id || d.life != LifeState.downed) continue;
          final tr = _tracks['d:${d.id}'];
          final dx = tr?.x ?? d.x, dy = tr?.y ?? d.y;
          consider(
            ActionTarget(id: d.id, label: oberflaeche.ziel_wiederbeleben, kind: 'revive', x: dx, y: dy, z: 0.4, name: d.name),
            dist(_px, _py, dx, dy),
            -0.3,
          );
        }
      }
    }
    for (final k in _kleines) {
      if (k.aktion case final aktion?) consider(ActionTarget(id: k.id, label: aktion, kind: 'kleines', x: k.x, y: k.y, z: k.z + 0.3, name: k.name), dist(_px, _py, k.x, k.y));
    }
    // Freie Möbel und Türen nur, wenn sonst nichts in Reichweite ist oder man genau darauf getippt hat. Wer gerade zu
    // jemandem unterwegs ist, dem bietet nicht jede Bank am Weg einen Platz an.
    final kennung = nur ?? _bevorzugtesZiel, gewollt = kennung == null ? null : _dingVon(kennung);
    final vorbei = nur == null && gewollt == null && _tippWeg != null && _tippAktion != null;
    if (_dingSzene case final dinge? when !vorbei && (best == null || gewollt != null) && me.life == LifeState.alive) {
      final mitte = nur == null || gewollt == null ? Pt(_px.floor(), _py.floor()) : gewollt;
      for (var y = mitte.y - 1; y <= mitte.y + 1; y++) {
        for (var x = mitte.x - 1; x <= mitte.x + 1; x++) {
          final d = _scene?.propAt[Pt(x, y)] ?? _tuerAn(x, y);
          final aktion = d == null ? null : dinge.dingAktion(x, y);
          if (aktion == null) continue;
          // Wovor der Detektiv steht und wohin er schaut, das meint er.
          final hin = math.cos(math.atan2(y + 0.5 - _py, x + 0.5 - _px) - _pf);
          consider(
            ActionTarget(id: _dingKennung(x, y), label: aktion.aktion, kind: 'ding', x: x + 0.5, y: y + 0.5, z: _dingHoehe(d!), name: aktion.name),
            dist(_px, _py, x + 0.5, y + 0.5),
            gewollt == Pt(x, y) ? -2 : -0.3 * hin,
          );
        }
      }
    }
    return best;
  }

  /// Tür mit einem Blatt, das schwingt (anders als die im Plan verschlossenen).
  static bool _schwingt(StaticDrawable d) => d.door != null && !d.door!.locked;

  StaticDrawable? _tuerAn(int x, int y) {
    if (!_isDoorTile(x + 0.5, y + 0.5)) return null;
    for (final d in _scene?.doors ?? const <StaticDrawable>[]) {
      if (d.x == x && d.y == y) return d;
    }
    return null;
  }

  // --- kleine Effekte (Partymodus) ---
  LookDef? _pfeifeVon;
  bool _pfeifeDa = false;

  /// Trägt der eigene Detektiv die Seifenblasenpfeife aus dem Text?
  bool get _hatPfeife {
    final look = _ext?.detektivAussehen;
    if (!identical(look, _pfeifeVon)) {
      _pfeifeVon = look;
      _pfeifeDa = look != null && aussehenAus(FigureLook.fromLook(look)).gewand.zier.contains(Zier.pfeife);
    }
    return _pfeifeDa;
  }

  final List<_Teilchen> _teilchen = [];
  double _stillT = 0, _blasenT = 0;
  final Map<String, double> _gagSperre = {};

  void _updateKleineEffekte(double dt) {
    final scene = _scene;
    if (scene == null || _ext?.kleineEffekte != true || !_hasPos) return;
    // Seifenblasen aus der Pfeife, wenn das Geburtstagskind kurz stillsteht. Wer keine Pfeife hat
    // (der selbst ausgestattete Detektiv), macht auch keine, und mit dem Rücken zum Bild sieht man sie nicht.
    // Wer nachts durchs Haus schleicht, lässt die Pfeife stecken.
    _stillT = _moveAmt < 0.08 && _schleichen is! Nachtwache ? _stillT + dt : 0;
    if (_stillT > 1.4 && _ext?.kamera == null && _hatPfeife && math.cos(_pf) + math.sin(_pf) > -0.2) {
      _blasenT -= dt;
      if (_blasenT <= 0) {
        _blasenT = 0.35 + _rnd.nextDouble() * 0.5;
        final quer = (math.cos(_pf) - math.sin(_pf)) / math.sqrt2;
        final o = Iso.toScreen(_px, _py).translate((quer < -0.2 ? -1 : 1) * (6.5 + 5 * quer.abs()), -48);
        _teilchen.add(_Teilchen(o.dx, o.dy, 4 + _rnd.nextDouble() * 8, -16 - _rnd.nextDouble() * 10, 2.2 + _rnd.nextDouble(), 2.2 + _rnd.nextDouble() * 2.4, const Color(0xFFE8F4FF), blase: true));
      }
    }
    // Gags an Rüstung und Kamin, höchstens alle 10 s je Stück.
    for (final p in scene.scenario.map.props) {
      if (p.type != 'party_ruestung' && p.type != 'party_kamin') continue;
      final k = '${p.type}@${p.x},${p.y}';
      _gagSperre[k] = math.max(0, (_gagSperre[k] ?? 0) - dt);
      if (_gagSperre[k]! > 0 || dist(_px, _py, p.x + 0.5, p.y + 0.5) > 1.7) continue;
      _gagSperre[k] = 10;
      if (p.type == 'party_ruestung') {
        // Das Visier klappert: Staub rieselt vom Helm, ein kurzes Blitzen.
        final o = Iso.toScreen(p.x + 0.5, p.y + 0.5, 1.45);
        for (var i = 0; i < 9; i++) {
          _teilchen.add(_Teilchen(o.dx + (_rnd.nextDouble() - 0.5) * 10, o.dy, (_rnd.nextDouble() - 0.5) * 14, 6 + _rnd.nextDouble() * 18, 1.2 + _rnd.nextDouble() * 0.6, 1.2, const Color(0xFFBFB8AA)));
        }
        _teilchen.add(_Teilchen(o.dx + 4, o.dy - 2, 0, 0, 0.45, 6, const Color(0xFFFFFFFF), wachsen: 18));
      } else {
        // Aus dem kalten Kamin pufft eine Rußwolke.
        final o = Iso.toScreen(p.x + 0.5, p.y + 0.9, 0.3);
        for (var i = 0; i < 14; i++) {
          _teilchen.add(_Teilchen(o.dx + (_rnd.nextDouble() - 0.5) * 18, o.dy, (_rnd.nextDouble() - 0.5) * 22, -10 - _rnd.nextDouble() * 22, 1.4 + _rnd.nextDouble() * 0.8, 3 + _rnd.nextDouble() * 3, const Color(0xFF3B3632), wachsen: 7));
        }
      }
    }
    _trittWoelkchen(scene);
    for (var i = _teilchen.length - 1; i >= 0; i--) {
      final t = _teilchen[i];
      t.life += dt;
      t.x += t.vx * dt + (t.blase ? math.sin(t.life * 3 + i) * 6 * dt : 0);
      t.y += t.vy * dt;
      t.r += t.wachsen * dt;
      if (t.life >= t.max) _teilchen.removeAt(i);
    }
  }

  double _letzterTritt = 0;

  /// Bei jedem Schritt ein Wölkchen am Fuß: Schnee, Kies und Staub draußen,
  /// Pfützenspritzer im Regen, drinnen nur ein Hauch.
  void _trittWoelkchen(StaticScene scene) {
    final schritt = (_walk / math.pi).floor();
    if (schritt == _letzterTritt || _moveAmt < 0.4) {
      _letzterTritt = schritt.toDouble();
      return;
    }
    _letzterTritt = schritt.toDouble();
    final raum = _grid?.roomAtPos(_px, _py);
    final aussen = raum?.outdoor ?? false;
    final wetter = scene.scenario.theme.weather;
    final boden = raum?.floor ?? 'stone';
    final (farbe, menge, groesse) = switch ((aussen, boden, wetter)) {
      (true, _, 'snow') || (_, 'snow', _) => (const Color(0xFFF2F6FA), 4, 1.5),
      (true, _, 'rain') => (const Color(0xFFBFD0E0), 4, 1.6),
      (true, _, 'laub') => (const Color(0xFFD79A33), 3, 1.8),
      (true, 'grass', _) => (const Color(0xFF9DB07A), 2, 1.3),
      (true, _, _) => (const Color(0xFFC9BCA4), 4, 2.0),
      _ => (const Color(0xFFD8CFC0), schritt.isEven ? 2 : 0, 1.5),
    };
    if (menge == 0) return;
    final seite = schritt.isEven ? 1.0 : -1.0;
    final fuss = Iso.toScreen(_px, _py).translate(seite * 2.5, 1);
    for (var i = 0; i < menge; i++) {
      _teilchen.add(_Teilchen(
        fuss.dx + (_rnd.nextDouble() - 0.5) * 9,
        fuss.dy + (_rnd.nextDouble() - 0.5) * 3,
        (_rnd.nextDouble() - 0.5) * 20,
        -4 - _rnd.nextDouble() * 8,
        0.45 + _rnd.nextDouble() * 0.35,
        groesse * (0.6 + _rnd.nextDouble() * 0.6),
        farbe,
        wachsen: 3,
      ));
    }
  }

  /// Schwebestaub im Lampenlicht: ruhig kreisende Fünkchen, nur aus der Uhr
  /// berechnet (kein Zustand).
  void _lichtStaub(Canvas c, StaticScene scene, Rect cull) {
    final p = Paint()..blendMode = BlendMode.plus;
    var n = 0;
    for (final l in scene.lightProps) {
      final o = Iso.toScreen(l.x + 0.5, l.y + 0.5, 0.9);
      if (!cull.contains(o)) continue;
      if (++n > 12) break;
      final seed = l.x * 7 + l.y * 13;
      for (var i = 0; i < 6; i++) {
        final ph = seed * 0.37 + i * 1.91;
        final t = _time * (0.18 + i * 0.02);
        final pos = o.translate(math.sin(t + ph) * 22 + math.sin(t * 2.3 + ph) * 5, math.cos(t * 0.8 + ph * 1.3) * 14 - 6);
        final a = 0.5 + 0.5 * math.sin(_time * 1.3 + ph * 2);
        p.color = withAlpha(scene.pal.light, 0.10 + 0.22 * a);
        c.drawCircle(pos, 0.8 + 0.5 * a, p);
      }
    }
  }

  void _zeichneKleineEffekte(Canvas c) {
    for (final t in _teilchen) {
      final a = (1 - t.life / t.max).clamp(0.0, 1.0);
      final o = Offset(t.x, t.y);
      if (t.blase) {
        c.drawCircle(o, t.r, Paint()..color = withAlpha(t.farbe, 0.10 * a));
        c.drawCircle(
          o,
          t.r,
          Paint()
            ..color = withAlpha(t.farbe, 0.65 * a)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.7,
        );
        c.drawCircle(o.translate(-t.r * 0.35, -t.r * 0.35), t.r * 0.25, Paint()..color = withAlpha(const Color(0xFFFFFFFF), 0.8 * a));
      } else {
        c.drawCircle(o, t.r, Paint()..color = withAlpha(t.farbe, 0.55 * a));
      }
    }
  }

  void _updateEffects(double dt) {
    _updateKleineEffekte(dt);
    _actionPulse = math.max(0, _actionPulse - dt * 3);
    for (var i = _localPings.length - 1; i >= 0; i--) {
      _localPings[i].age += dt;
      if (_localPings[i].age > 1.6) _localPings.removeAt(i);
    }
    // Rauch des Schattens
    final sh = _tracks['shadow'];
    final shadowVisible = sh != null && _world?.shadow != null;
    if (shadowVisible) {
      final o = Iso.toScreen(sh.x, sh.y);
      final n = (dt * 26).ceil();
      for (var i = 0; i < n && _smoke.length < 42; i++) {
        _smoke.add(
          _Smoke(
            o.dx + (_rnd.nextDouble() - 0.5) * 26,
            o.dy - _rnd.nextDouble() * 10,
            (_rnd.nextDouble() - 0.5) * 10,
            -12 - _rnd.nextDouble() * 18,
            0.9 + _rnd.nextDouble() * 0.9,
            4 + _rnd.nextDouble() * 5,
          ),
        );
      }
    }
    for (var i = _smoke.length - 1; i >= 0; i--) {
      final p = _smoke[i];
      p.life += dt;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.r += dt * 6;
      if (p.life >= p.max) _smoke.removeAt(i);
    }
    // Blitze
    final theme = _scene!.scenario.theme;
    if (theme.lightning && !_windstill && _phase == Phase.night) {
      _nextFlash -= dt;
      if (_nextFlash <= 0) {
        _flashT = 0;
        // Der Donner folgt dem Blitz mit Abstand.
        _donnerIn = 0.5 + _rnd.nextDouble() * 1.2;
        _nextFlash = 6 + _rnd.nextDouble() * 9;
      }
    }
    if (_flashT >= 0) {
      _flashT += dt;
      final t = _flashT;
      _flash = t < 0.07
          ? 1.0
          : t < 0.14
          ? 0.25
          : t < 0.22
          ? 0.85
          : math.max(0.0, 0.85 * (1 - (t - 0.22) / 0.5));
      if (t > 0.75) {
        _flashT = -1;
        _flash = 0;
      }
    }
    // Wetter
    final room = _hasPos ? _grid?.roomAtPos(_px, _py) : null;
    final outdoor = room?.outdoor ?? false;
    final wk = _weather?.kind ?? 'none';
    final ruht = _windstill;
    if (ruht != _warWindstill) {
      _warWindstill = ruht;
      if (_angemeldet) Klang.instanz.atmosphaereSpielen(_atmosphaere);
    }
    final want = ruht ? 0.0 : wetterZiel(wk, draussen: outdoor, tag: _weather != null && (_ext?.licht?.tag ?? false));
    final camBefore = _lastCamForWeather;
    _lastCamForWeather = _cam;
    final pan = camBefore == null ? Offset.zero : (_cam - camBefore) * _zoom;
    _weather?.update(dt, Size(size.x, size.y), want, pan);
  }

  Offset? _lastCamForWeather;

  // ---------------------------------------------------------------------------
  // Render

  /// Was zwischen den Leisten der Oberfläche zu sehen ist, in den Maßen der Szene.
  Rect get _freiesBild {
    Offset zurueck(double x, double y) => (Offset(x, y) - Offset(size.x / 2, size.y * _camY)) / _zoom + _cam;
    return Rect.fromPoints(zurueck(sichtRand.links + 8, sichtRand.oben + 4), zurueck(size.x - sichtRand.rechts - 8, size.y - 8));
  }

  Offset _toView(Offset worldScreen) => (worldScreen - _cam) * _zoom + Offset(size.x / 2, size.y * _camY);

  @override
  void render(Canvas canvas) {
    gezeichnet++;
    if (!_zeichneStehbild(canvas)) _zeichneWelt(canvas);
  }

  void _zeichneWelt(Canvas canvas) {
    final scene = _scene;
    final viewSize = Size(size.x, size.y);
    if (scene == null || viewSize.isEmpty) return;
    final markers = _markers!;
    final w = _world;
    final cv = session.caseView.value;
    final s = scene.scenario;
    final t = _time;
    final phase = _phase;

    canvas.save();
    if (_vorfuehrung?.wucht case final w? when !w.funken && !_ruhigeZeichen) {
      final b = RegieZeichen.beben(w.alter);
      canvas.translate(b.dx, b.dy);
    }
    canvas.translate(size.x / 2, size.y * _camY);
    canvas.scale(_zoom);
    canvas.translate(-_cam.dx, -_cam.dy);
    final view = Rect.fromCenter(
      center: _cam.translate(0, (0.5 - _camY) * size.y / _zoom),
      width: size.x / _zoom,
      height: size.y / _zoom,
    );
    final cull = view.inflate(48);

    // Umgebung der Akte: nachts zuunterst, die Lichtkarte lässt sie aus.
    // Am Tag deckt sie wie bisher erst nach dem Licht alles außerhalb ab.
    final umg = umgebung;
    final szLicht = _ext?.licht;
    final umgUnten = umg != null && (szLicht != null ? !szLicht.tag : (phase == Phase.night || phase == Phase.council || phase == Phase.accusation));
    final sb = mitStandbild ? _standbild : null, fertig = sb != null && sb.fertig;
    if (umgUnten && !fertig) canvas.drawRect(view, _umgebungsFarbe(umg));
    final sonnig = szLicht?.tag ?? false;

    // 0) bis 3) Kulisse, Böden, Bodendekor und tiefensortierte Objekte
    _blendeObjekte(scene, cull);
    _stelleMenge(scene);
    final dinge = _bewegteDinge(canvas, scene, cv, cull);
    if (!identical(_sonne?.scene, sonnig ? scene : null)) {
      // Mit der Sonne wechseln die Schatten auf dem Boden.
      _sonne?.dispose();
      final sonne = _sonne = sonnig ? Morgensonne(scene) : null;
      _fig.farbe = sonne == null ? null : (o) => sonne.scheintAuf(o) ? sonne.figurenfarbe : null;
      // Stücke der vorigen Seite tragen die Sonne vielleicht schon.
      if (_standbild?.sonnig != sonnig) {
        _standbild?.dispose();
        _standbild = _neuesStandbild(scene, sonnig: sonnig);
      }
    }
    final tag = szLicht == null ? phase != Phase.night && phase != Phase.council && phase != Phase.accusation : szLicht.tag;
    final rand = sonnig ? const SzenenUmgebung(mitte: Morgensonne.dunstMitte, rand: Morgensonne.dunstRand) : umg;
    _nacht = fertig ? _nachtlicht(scene, szLicht, phase, cull, t, aussen: umgUnten) : null;
    _lichtLiegt = false;
    if (fertig) {
      final steht = _zeichneFertig(canvas, sb, scene, cv, view, cull, dinge, umg: umg == null ? null : rand, randUnten: umgUnten, tag: tag, schleier: tag ? _tagschleier(szLicht, s) : 0);
      if (!steht) return canvas.restore();
    } else if (sb != null) {
      _gleicheStandbildAb(sb, scene, cv, view.inflate(2), dinge);
      if (sb.lohnt) {
        sb.zeichne(canvas);
        canvas.save();
        canvas.clipPath(sb.lebendig, doAntiAlias: false);
        _renderWelt(canvas, scene, cv, cull, dinge, sb.beruehrt);
        canvas.restore();
      } else {
        _renderWelt(canvas, scene, cv, cull, dinge, null);
      }
    } else {
      _renderWelt(canvas, scene, cv, cull, dinge, null);
    }

    // 4) Licht
    void aussen(Canvas c) => _lichtAussen(c, scene, view.inflate(32), cull);
    if (szLicht != null) {
      _renderSzenenLicht(canvas, view, scene, szLicht, cull, t, umgUnten ? aussen : null);
    } else {
      _renderPhasenLicht(canvas, view, scene, phase, s, cull, t, umgUnten ? aussen : null);
    }

    if (_sonne case final sonne? when !fertig) {
      sonne.belichten(canvas, view.inflate(4));
      sonne.bahnen(canvas, view.inflate(4), _fuehrung?.bewegungReduziert == true ? 0 : t);
    }

    // 4a) Staub im Licht, Funken, Atem, Bodennebel
    if (_fuehrung?.bewegungReduziert != true) _renderBelebung(canvas, scene, cull, t, nacht: umgUnten);
    final stadtnebel = _strasse != null && scene.scenario.theme.weather == 'fog';
    if (stadtnebel) {
      final zeit = _fuehrung?.bewegungReduziert == true ? 0.0 : t;
      void nebel(Canvas c, Rect feld) => _belebung?.bodennebel(c, feld, scene.worldBounds, zeit, 0.85);
      Schonung.an ? _stadtnebel.zeichne(canvas, scene, cull, zeit, nebel) : nebel(canvas, cull);
    }

    // 4b) Nebel des Krieges (Partymodus), nur im Sichtbereich
    _renderNebel(canvas, scene, cull);

    // 4c) Detektivklasse (A-055): Leuchten im Umkreis, Türen und Treppen
    if (_klasse case final k? when _hasPos) {
      final glanz = session is SzenenGlanz ? (session as SzenenGlanz).glanzpunkte : const <SzenenGlanzPunkt>[];
      _klassenEbene?.boden(canvas, k, scene: scene, fall: cv, glanz: glanz, ich: Offset(_px, _py), offen: _openDoors, cull: cull, t: t,
          ruhig: _fuehrung?.bewegungReduziert == true);
    }

    final nurBild = _strasse?.nurBild ?? false;
    if (_schleichen case final s? when !nurBild) {
      SchleichZeichen.boden(canvas, s, _time, sicht: _nebelSicht, ruhig: _ruhigeZeichen);
      for (final f in s.figuren) {
        final tr = _tracks['n:${f.id}'];
        if (tr == null) continue;
        final kopf = Iso.toScreen(tr.x, tr.y).translate(0, -68), zuSehen = _nebelSicht(tr.x, tr.y) >= 0.4;
        if (zuSehen) SchleichZeichen.kopf(canvas, kopf, s, f, _time, massstab: _zeichenMass, ruhig: _ruhigeZeichen);
        if ((session as SzenenSchleichen).satzVon(f.id) case final satz?) SchleichZeichen.satz(canvas, kopf, satz, _text, massstab: _zeichenMass, gehoert: !zuSehen, platz: _freiesBild);
      }
      if (_hasPos) SchleichZeichen.ich(canvas, Iso.toScreen(_px, _py).translate(0, -66 + 6 * _geduckt), s, _time, massstab: _zeichenMass, ruhig: _ruhigeZeichen);
    }

    if (session case final SzenenGetuschel s) {
      for (final n in w?.npcs ?? const <NpcView>[]) {
        final tr = _tracks['n:${n.id}'], satz = tr == null || !n.alive || _nebelSicht(tr.x, tr.y) < 0.4 ? null : s.getuschelVon(n.id);
        if (satz != null) SchleichZeichen.satz(canvas, Iso.toScreen(tr!.x, tr.y).translate(0, -68), satz, _text, massstab: _zeichenMass, platz: _freiesBild);
      }
    }

    // 5) Über der Dunkelheit: Augen, Pings, Notsignale
    if (!nurBild) _renderPostLight(canvas, scene, w, cv, cull);
    canvas.restore();

    // 5b) Außerhalb der Karte: Palette der Akte statt Schwarz
    if (umg != null && !umgUnten && !fertig) _renderUmgebung(canvas, scene, rand!, view, cull);

    // 6) Wetter (Bildschirm)
    _weather?.render(canvas, viewSize, t, draussen: _wetterFlaeche(scene));
    if (stadtnebel) _renderSchleier(canvas, viewSize);

    // 7) Bildschirm-Overlays: Namen, Blasen, Ringe, Ziel
    if (!nurBild) _renderOverlays(canvas, scene, w, markers);

    // 8) Vignette + Blitz
    final vr = Rect.fromLTWH(0, 0, size.x, size.y);
    final taghell = szLicht?.tag ?? false;
    final night = (szLicht != null && !taghell) || phase == Phase.night;
    // Mit Umgebung der Akte: leichterer Rand in einem dunklen Ton der Akte, nie reines Schwarz.
    final vignette = umg == null ? const Color(0xFF000000) : Color.lerp(umg.rand, const Color(0xFF000000), 0.45)!;
    final schatten = Paint()
      ..shader = Gradient.radial(
        vr.center,
        vr.longestSide * 0.72,
        [vignette.withValues(alpha: 0), withAlpha(vignette, vignettenStaerke(nacht: night, tag: taghell, umgebung: umg != null))],
        const [0.45, 1.0],
      );
    if (fertig) {
      _fuelleRand(canvas, vr, vr.center, vr.longestSide * 0.72 * 0.45, schatten);
    } else {
      canvas.drawRect(vr, schatten);
    }
    if (_flash > 0.01) {
      canvas.drawRect(vr, Paint()..color = withAlpha(const Color(0xFFE6EEFF), 0.22 * _flash));
    }

    // 9) Kinobalken der Szenenregie: vom Bildrand bis in den freien Bildteil hinein,
    // damit über und unter den Balken keine Karte durchscheint.
    final balkenGrad = math.max(_regie, _introBalken);
    if (balkenGrad > 0.01) {
      final frei = _freierBereich();
      final r = balkenGrad.clamp(0.0, 1.0);
      final h = frei.height * 0.085 * (1 - (1 - r) * (1 - r));
      const dunkel = Color(0xFF050407);
      if (size.x < size.y || size.y - frei.bottom > size.y * 0.25) {
        // Im Hochformat und während eines Gesprächs stehen Überschrift und Text dort: Die Balken laufen weich aus.
        final oben = frei.top + 2.2 * h, unten = frei.bottom - 2.2 * h;
        Paint verlauf(double von, double nach) => Paint()
          ..shader = Gradient.linear(Offset(0, von), Offset(0, nach), [withAlpha(dunkel, 0.94 * r), withAlpha(dunkel, 0.7 * r), withAlpha(dunkel, 0)], const [0, 0.45, 1]);
        canvas.drawRect(Rect.fromLTRB(0, 0, size.x, oben), verlauf(0, oben));
        canvas.drawRect(Rect.fromLTRB(0, unten, size.x, size.y), verlauf(size.y, unten));
      } else {
        final balken = Paint()..color = withAlpha(dunkel, 0.94 * r);
        canvas.drawRect(Rect.fromLTRB(0, 0, size.x, frei.top + h), balken);
        canvas.drawRect(Rect.fromLTRB(0, frei.bottom - h, size.x, size.y), balken);
      }
    }

    // 10) Ebenenwechsel (M7a): aus dem Dunkel der Akte aufblenden.
    if (_blende > 0) {
      final a = (_blende / ebenenBlende).clamp(0.0, 1.0);
      canvas.drawRect(vr, Paint()..color = withAlpha(_pal.background, a * a * (3 - 2 * a)));
    }
  }

  Path? _freiluft;
  String? _freiluftFuer;

  /// Ob ein Punkt des Bildschirms außerhalb der geschlossenen Räume liegt: Hier
  /// fällt Regen oder Schnee auch, solange der Detektiv drinnen steht. `null`,
  /// wenn das Wetter der Akte nicht vom Himmel fällt.
  bool Function(double x, double y)? _wetterFlaeche(StaticScene scene) {
    final wetter = _weather;
    if (wetter == null || !wetter.faellt || _windstill || wetter.intensity >= 0.98) return null;
    final links = _cam.dx - size.x / 2 / _zoom, oben = _cam.dy - size.y * _camY / _zoom;
    return (x, y) => _imFreien(scene, links + x / _zoom, oben + y / _zoom);
  }

  /// Felder von acht Pixeln und ob ihre Mitte im Freien liegt, jedes nur einmal nachgesehen.
  final Map<(int, int), bool> _freieFelder = {};

  bool _imFreien(StaticScene scene, double x, double y) {
    const feld = 8.0;
    final frei = _freiluftWelt(scene), i = (x / feld).floor(), j = (y / feld).floor();
    return _freieFelder[(i, j)] ??= frei.contains(Offset((i + 0.5) * feld, (j + 0.5) * feld));
  }

  /// Fläche im Freien in Weltkoordinaten: alles außer den Innenräumen.
  Path _freiluftWelt(StaticScene scene) {
    final id = scene.scenario.id;
    if (_freiluft == null || _freiluftFuer != id) {
      final m = scene.scenario.map;
      // Auf dem Turm zieht der Nebel nur unten im Tal. Wände, die sich für den
      // Blick in den Raum absenken, zählen niedrig: davor ist freie Luft.
      final turm = scene.scenario.theme.backdrop == 'hoehe';
      final flach = {for (final d in scene.drawables) if (d.kind != StaticKind.prop && (d.lowPicture != null || d.height < 1)) Pt(d.x, d.y)};
      final innen = _umrissAus(
        m,
        (x, y) => m.charAt(x, y) != TileChar.void_ && (turm || !(m.roomAt(x, y)?.outdoor ?? false)),
        flach: flach,
      );
      _freiluft = nurEcken(verschneide(PathOperation.difference, Path()..addRect(scene.worldBounds.inflate(4000)), innen));
      _freiluftFuer = id;
      _freieFelder.clear();
    }
    return _freiluft!;
  }

  /// Dichter Nebel in der Stadt: Um den Detektiv sieht man noch etwas, nach
  /// außen verschwinden Häuser und Leute.
  void _renderSchleier(Canvas canvas, Size s) {
    final mitte = Offset(s.width / 2, s.height * _camY), r = math.max(s.width, s.height) * 0.62;
    final f = (_ext?.licht?.tag ?? false) ? const Color(0xFFB7C1CB) : const Color(0xFF74859A);
    canvas.drawRect(
      Offset.zero & s,
      Paint()..shader = Gradient.radial(mitte, r, [f.withValues(alpha: 0.1), f.withValues(alpha: 0.2), f.withValues(alpha: 0.52), f.withValues(alpha: 0.8)], const [0, 0.34, 0.68, 1]),
    );
  }

  Belebung? _belebung;

  /// Tische mit heißem Tee.
  List<({Regsam art, double x, double y, double z})> _rege = const [];
  StaticScene? _regeSzene;

  List<StaticDrawable> _spiegel = const [];
  StaticScene? _spiegelSzene;

  List<StaticDrawable> _spiegelIn(StaticScene scene) {
    if (!identical(_spiegelSzene, scene)) {
      _spiegelSzene = scene;
      _spiegel = [for (final p in scene.map.props) if (Spiegelglas.hat(p)) ?scene.propAt[Pt(p.x, p.y)]];
    }
    return _spiegel;
  }

  /// Figuren im Schnee, deren Atem man sieht (aus [_merkeSchatten]).
  final List<Atmender> _atmende = [];

  /// Kulissen mit feuchtem Boden: Nachts zieht dort Nebel.
  static const _nebelKulissen = {'garten', 'moor', 'kleingarten', 'tannenhoehe', 'altstadt', 'bergbahnhof', 'burg', 'burgsommer', 'schloss', 'gleis', 'hoehe', 'hafen', 'lagune'};

  /// Kleine Bewegungen in der Luft, nach dem Licht und unter dem Schleier.
  void _renderBelebung(Canvas c, StaticScene scene, Rect cull, double t, {required bool nacht}) {
    final b = _belebung;
    if (b == null) return;
    final map = scene.map;
    final faellt = !_windstill && (_weather?.faellt ?? false);
    scene.kulisse?.meer?.brandung(c, cull, t);
    scene.kulisse?.moor?.leben(c, cull, t);
    scene.kulisse?.sender?.leben(c, cull, t);
    scene.kulisse?.bergbahn?.leben(c, cull, t);
    scene.kulisse?.hafen?.leben(c, cull, t, nacht: nacht);
    scene.kulisse?.schloss?.leben(c, cull, t, nacht: nacht);
    if (nacht && _nebelKulissen.contains(scene.scenario.theme.backdrop)) {
      void nebel(Canvas c, Rect feld) {
        c.clipPath(_freiluftWelt(scene));
        b.bodennebel(c, feld, scene.worldBounds, t, 0.42);
      }

      if (Schonung.an) {
        _gelaendenebel.zeichne(c, scene, cull, t, nebel, frei: (x, y) => _imFreien(scene, x, y));
      } else {
        c.save();
        nebel(c, cull);
        c.restore();
      }
    }
    if (nacht) {
      for (final l in _glows(scene, cull, t)) {
        final raum = map.roomAt(l.x.floor(), l.y.floor());
        if (raum == null || raum.outdoor) {
          if (!faellt) b.falter(c, cull, l, t);
        } else if (_nebelSicht(l.x, l.y) > 0.5) {
          b.lampenStaub(c, cull, l, t);
        }
      }
    }
    for (final p in scene.lightProps) {
      if (p.type != 'fireplace' || p.gestalt != null || _dingGaenge[Pt(p.x, p.y)]?.aus == true || _nebelSicht(p.x + 0.5, p.y + 0.5) < 0.5) continue;
      final ost = scene.propAt[Pt(p.x, p.y)]?.east ?? false;
      b.funken(c, cull, p.x + (ost ? 0.6 : 0.5), p.y + (ost ? 0.5 : 0.6), t);
    }
    if (!identical(_regeSzene, scene)) {
      _regeSzene = scene;
      final schnee = scene.scenario.theme.verschneit;
      _rege = [
        for (final p in map.props)
          if (PartyProps.dampft(p)) (art: Regsam.dampf, x: p.x + 0.58, y: p.y + 0.5, z: 0.59) else ?Belebung.rege(p, east: scene.propAt[Pt(p.x, p.y)]?.east ?? false, schnee: schnee),
      ];
    }
    for (final r in _rege) {
      if (_nebelSicht(r.x, r.y) < 0.5) continue;
      switch (r.art) {
        case Regsam.dampf:
          b.dampf(c, cull, r.x, r.y, r.z, t);
        case Regsam.bienen:
          b.bienen(c, cull, r.x, r.y, r.z, t);
        case Regsam.kerzen:
          b.kerzen(c, cull, r.x, r.y, r.z, t);
      }
    }
    for (final p in scene.becken) {
      final sicht = _nebelSicht(p.feld.center.dx, p.feld.center.dy);
      if (sicht > 0.1) p.glanz(c, cull, t, regen: faellt, kraft: sicht * (nacht ? 1.0 : 0.6));
    }
    // Regen und Schnee vor den Scheiben. Helle Striche nach dem Licht: So darf
    // die Wand selbst stehen bleiben (Standbild).
    for (final d in scene.wetterFenster) {
      if (d.cut > 0.5 || !d.bounds.overlaps(cull) || _nebelSicht(d.x + 0.5, d.y + 1.5) < 0.5 && _nebelSicht(d.x + 1.5, d.y + 0.5) < 0.5) continue;
      final scheibe = WallPainter.fensterFeld(d.wall!);
      final verdeckt = _tracks.values.any((p) => p.x + p.y > d.depth && Rect.fromLTWH(Iso.sx(p.x, p.y) - 16, Iso.sy(p.x, p.y) - 58, 32, 56).overlaps(scheibe)) ||
          (_hasPos && Rect.fromLTWH(Iso.sx(_px, _py) - 16, Iso.sy(_px, _py) - 58, 32, 56).overlaps(scheibe));
      if (!verdeckt) scene.wallPainter.paintWindowWeather(c, d.wall!, _windstill ? 'none' : scene.scenario.theme.weather, t, _flash);
    }
    if (nacht && (_ext?.licht?.wandlampen ?? false)) {
      for (final f in _wandLicht(scene, cull)) {
        if (f.art == WandLicht.lampe) b.lampenHof(c, cull, f);
      }
    }
    for (final f in _fensterLicht(scene, cull)) {
      if (f.farbe case final farbe?) {
        if (nacht) b.fensterHof(c, cull, f, farbe);
        continue;
      }
      b.fensterStaub(c, cull, f, t, nacht ? 0.55 : 0.4);
    }
    for (final a in _atmende) {
      b.atem(c, cull, a, t);
    }
  }

  /// Silhouette der Karte (Kacheln samt Wandhöhe) in Welt-Bildkoordinaten, zeilenweise.
  Path? _umriss;
  String? _umrissFuer;

  Path _kartenUmriss(StaticScene scene) {
    final id = scene.scenario.id;
    if (_umriss != null && _umrissFuer == id) return _umriss!;
    final m = scene.scenario.map;
    _umrissFuer = id;
    return _umriss = _umrissAus(m, (x, y) => m.charAt(x, y) != TileChar.void_);
  }

  /// Umriss aller Kacheln, für die [gehoert] gilt, samt Wandhöhe. Kacheln aus
  /// [flach] zählen nur bis zur Höhe einer abgesenkten Wand.
  static Path _umrissAus(MapDef m, bool Function(int x, int y) gehoert, {Set<Pt> flach = const {}}) {
    final p = Path();
    for (var y = 0; y < m.height; y++) {
      var x = 0;
      while (x < m.width) {
        if (!gehoert(x, y)) {
          x++;
          continue;
        }
        final a = x;
        final tief = flach.contains(Pt(x, y));
        while (x < m.width && gehoert(x, y) && flach.contains(Pt(x, y)) == tief) {
          x++;
        }
        // Lauf [a, x) in Zeile y: Boden samt hochgezogenem Rand als Sechseck.
        final p1 = Iso.toScreen(a.toDouble(), y.toDouble());
        final p2 = Iso.toScreen(x.toDouble(), y.toDouble());
        final p3 = Iso.toScreen(x.toDouble(), y + 1.0);
        final p4 = Iso.toScreen(a.toDouble(), y + 1.0);
        final hub = Offset(0, -(tief ? 0.55 : 1.6) * Iso.unitZ);
        p.addPolygon([p1 + hub, p2 + hub, p2, p3, p4, p4 + hub], true);
      }
    }
    return p;
  }

  /// Verlauf außerhalb der Karte in Weltkoordinaten, fest am Bildschirm.
  Paint _umgebungsFarbe(SzenenUmgebung u) => Paint()
    ..shader = Gradient.radial(
      (_freierBereich().center - Offset(size.x / 2, size.y * _camY)) / _zoom + _cam,
      math.max(size.x, size.y) * 0.75 / _zoom,
      [u.mitte, u.rand],
      const [0.0, 1.0],
    );

  /// Verlauf außerhalb der Karte: Die Silhouette wird aus einer Ebene mit dem
  /// Verlauf ausgestanzt, innen bleibt die Szene unverändert.
  void _renderUmgebung(Canvas canvas, StaticScene scene, SzenenUmgebung u, Rect view, Rect cull) {
    canvas.save();
    canvas.translate(size.x / 2, size.y * _camY);
    canvas.scale(_zoom);
    canvas.translate(-_cam.dx, -_cam.dy);
    _ausserhalb(canvas, scene, view, cull, _umgebungsFarbe(u));
    canvas.restore();
  }

  /// Außerhalb der Karte rechnet die Lichtkarte nicht: Dort bleibt sie weiß.
  /// Am weichen Rand der Kulisse gilt noch das Licht, sonst schiene er zu hell.
  void _lichtAussen(Canvas c, StaticScene scene, Rect view, Rect cull) {
    final weiss = Paint()..color = const Color(0xFFFFFFFF);
    if (!identical(_aussenSzene, scene)) {
      _aussenSzene = scene;
      _aussenBild?.dispose();
      final feld = _aussenFeld = _kartenUmriss(scene).getBounds().expandToInclude(scene.kulisse?.grenzen ?? Rect.zero).inflate(8);
      _aussenBild = LightingRenderer.rastern(feld, _aussenRes, (b) => _lichtUmland(b, scene, feld, feld, weiss));
    }
    final bild = _aussenBild, feld = _aussenFeld;
    if (bild == null) return _lichtUmland(c, scene, view, cull, weiss);
    final (w, h) = (bild.width / _aussenRes, bild.height / _aussenRes);
    c.drawImageRect(
      bild,
      Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()),
      Rect.fromLTWH(feld.left, feld.top, w, h),
      Paint()..filterQuality = FilterQuality.low,
    );
    // Rund um das Bild ist alles weiß.
    final innen = feld.deflate(2);
    for (final r in [
      Rect.fromLTRB(view.left, view.top, view.right, innen.top),
      Rect.fromLTRB(view.left, innen.bottom, view.right, view.bottom),
      Rect.fromLTRB(view.left, view.top, innen.left, view.bottom),
      Rect.fromLTRB(innen.right, view.top, view.right, view.bottom),
    ]) {
      if (r.width > 0 && r.height > 0) c.drawRect(r, weiss);
    }
  }

  /// Weiß jenseits der Kulisse. Unter dem Turm liegt das Tal zu tief für die
  /// Lampen der Karte: Dort scheint nur gleichmäßig der Mond.
  void _lichtUmland(Canvas c, StaticScene scene, Rect view, Rect cull, Paint weiss) {
    if (scene.scenario.theme.backdrop == 'hoehe') {
      c.drawPath(_freiluftWelt(scene), Paint()..color = const Color(0xFF8C9AC0));
    }
    _ausserhalb(c, scene, view, cull, weiss, schaerfe: 3);
  }

  /// [_lichtAussen] für die ganze Szene, einmal gerastert.
  Image? _aussenBild;
  StaticScene? _aussenSzene;
  Rect _aussenFeld = Rect.zero;
  static const _aussenRes = 0.5;

  /// Füllt alles außerhalb der Karte mit [farbe]. Die Kulisse bleibt frei und
  /// läuft weich in die Füllung aus.
  void _ausserhalb(Canvas c, StaticScene scene, Rect view, Rect cull, Paint farbe, {int schaerfe = 1}) {
    c.saveLayer(view, Paint());
    c.drawRect(view, farbe);
    c.drawPath(
      _kartenUmriss(scene),
      Paint()
        ..blendMode = BlendMode.dstOut
        ..color = const Color(0xFF000000),
    );
    for (var i = 0; i < schaerfe; i++) {
      scene.kulisse?.zeichne(c, cull, Paint()..blendMode = BlendMode.dstOut);
    }
    c.restore();
  }

  /// Stärke des Schleiers am Tag. Im Browser steckt er schon in den Stücken des Standbilds.
  double _tagschleier(SzenenLicht? l, ScenarioDef s) => l == null ? ((1 - s.theme.dayAmbient) * 0.55).clamp(0.0, 0.5) : szenenLichtModus(l).dayTint;

  void _renderPhasenLicht(Canvas canvas, Rect view, StaticScene scene, Phase? phase, ScenarioDef s, Rect cull, double t, void Function(Canvas)? aussen) {
    final lightMode = phase == Phase.night
        ? LightMode.night
        : (phase == Phase.council || phase == Phase.accusation)
        ? LightMode.council
        : LightMode.day;
    final fertig = mitStandbild && (_standbild?.fertig ?? false);
    if (_nacht case final nacht? when fertig) return _zeichneRuhigesLicht(canvas, view.inflate(4), scene, nacht);
    _lighting!.render(
      canvas,
      view.inflate(4),
      mode: lightMode,
      darkness: lightMode == LightMode.night ? (1 - s.theme.nightAmbient).clamp(0.3, 0.97) : 0.42,
      lights: _lights(lightMode),
      litRooms: lightMode == LightMode.day
          ? const []
          : [
              for (final r in s.map.rooms)
                if (r.lit) r,
            ],
      glows: _glows(scene, cull, t),
      flash: _flash,
      dayTint: fertig ? 0 : _tagschleier(null, s),
      raeume: s.map.rooms,
      fenster: fertig ? const [] : _fensterLicht(scene, cull),
      fensterFarbe: _fensterFarbe(scene, tag: lightMode == LightMode.day),
      zeit: t,
      aussen: aussen,
    );
  }

  /// Fenster zum Innenraum im Sichtbereich: Licht von draußen fällt als
  /// Bahn auf den Boden.
  List<FensterLicht> _fensterLicht(StaticScene scene, Rect cull) => [
        for (final f in scene.fensterLichter)
          if (cull.inflate(60).contains(Iso.toScreen(f.x, f.y)) && _nebelSicht(f.x, f.y) > 0.5) f,
      ];

  /// Wandlampen und Lichterketten im Sichtbereich.
  List<FensterLicht> _wandLicht(StaticScene scene, Rect cull) => [
        for (final f in scene.wandLichter)
          if (cull.inflate(70).contains(Iso.toScreen(f.x, f.y)) && _nebelSicht(f.x, f.y) > 0.5) f,
      ];

  /// Farbe des Lichts von draußen: Mond, Neonreklame oder Tag.
  Color _fensterFarbe(StaticScene scene, {required bool tag}) {
    if (tag) return const Color(0xFFFFE9C4);
    if (scene.scenario.theme.weather == 'neon') return Color.lerp(_pal.accent, const Color(0xFF8FA6FF), 0.35)!;
    return const Color(0xFF9DB8F2);
  }

  // ---------------------------------------------------------------------------
  // Szenen-Erweiterung (Partymodus, E-030): Licht nach Master 7.13, Nebel des
  // Krieges je Raum, Umrisse in der Rückblende. Ohne Erweiterung ungenutzt.

  GefuehrteSzene? get _fuehrung {
    final s = session;
    return s is GefuehrteSzene ? s as GefuehrteSzene : null;
  }

  SzenenErweiterung? get _ext {
    final s = session;
    return s is SzenenErweiterung ? s as SzenenErweiterung : null;
  }

  SzenenKlasse? get _klasse {
    final s = session;
    return s is SzenenKlasse ? s as SzenenKlasse : null;
  }

  /// Wo ein Toter dieser Szene ruht; `null` in Szenen, die es nicht sagen.
  Ruhestatt? _ruhestatt(NpcView n) {
    final s = session;
    if (n.alive || s is! SzenenFundort) return null;
    return (s as SzenenFundort).ruhende[n.id];
  }

  SzenenRegie? get _vorfuehrung {
    final s = session;
    return s is SzenenRegie ? s as SzenenRegie : null;
  }

  SzenenFoto? get _foto {
    final s = session;
    return s is SzenenFoto ? s as SzenenFoto : null;
  }

  /// Jubel auf dem Gruppenfoto: Jede Figur setzt etwas versetzt ein, holt nach
  /// ein paar Sprüngen Luft und strahlt in die Kamera.
  (Taetigkeit, double, double) _fotoPose(String id, SzenenFoto f, Taetigkeit jubel) {
    final war = id == f.taeter, jubelt = f.jubel != war;
    if (war && !jubelt) return (Taetigkeit.verschraenkt, 1, _time);
    if (_ruhigeZeichen) return jubelt ? (jubel, 1, fnv32(id) % 7 * 0.13) : (Taetigkeit.zuhoeren, 1, 1);
    final s = fnv32('foto:$id'), lang = 5.4 + s % 5 * 0.4, t = (_time + s % 11 * 0.21) % lang, an = 3.4 + s % 3 * 0.5;
    final grad = t > an ? 0.0 : math.min(1.0, math.min(t, an - t) / 0.22);
    if (grad <= 0) return (Taetigkeit.zuhoeren, 1, 1);
    return (jubelt ? jubel : Taetigkeit.lachen, grad, t);
  }

  /// Wie weit die Kamera in der Totale ist (0 bis 1), und deren Ausschnitt.
  double _weit = 0;
  Rect _weitFeld = Rect.zero;

  /// Zoom der Vorführung aus dem letzten Bild.
  double _regieZoom = 1;

  /// Haltung je Figur in der Vorführung, weich übergeblendet (0 bis 1).
  final Map<String, ({double geduckt, double liegt})> _haltungen = {};

  void _updateHaltungen(double dt) {
    final r = _vorfuehrung, nacht = switch (_schleichen) { final Nachtwache n => n, _ => null };
    final spiel = _spiel;
    if (r == null && nacht == null && spiel == null) return;
    // Wer nachts auf seinem Posten schläft, sitzt in der Hocke.
    final schlafend = {for (final w in nacht?.waechter ?? const <Waechter>[]) if (!w.wach) w.id};
    double zu(double ist, bool soll, double tempo) => soll ? math.min(1, ist + dt * tempo) : math.max(0, ist - dt * tempo);
    for (final n in _world?.npcs ?? const <NpcView>[]) {
      final h = r?.haltungVon(n.id) ??
          (_schlaeft(n.id) && !_imSitzen(n)
              ? Koerperhaltung.liegt
              : schlafend.contains(n.id) || (spiel?.buecktSich(n.id) ?? false)
              ? Koerperhaltung.geduckt
              : Koerperhaltung.steht);
      // Wer schon schläft, wenn man dazukommt, legt sich nicht erst noch hin.
      final alt = _haltungen[n.id] ?? (geduckt: 0.0, liegt: spiel != null && h == Koerperhaltung.liegt ? 1.0 : 0.0);
      _haltungen[n.id] = (geduckt: zu(alt.geduckt, h == Koerperhaltung.geduckt, 4), liegt: zu(alt.liegt, h == Koerperhaltung.liegt, 3.2));
    }
  }

  bool _imSitzen(NpcView n) => _scene?.sitzplatz(n.x, n.y) != null || _spiel?.sitzt(n.id) != null;

  bool _schlaeft(String id) => _spiel?.spieltGerade(id) == Taetigkeit.schlafen.name;

  /// Über Schlafenden steigen kleine Z auf.
  void _zeichneTraeume(Canvas c) {
    if (_spiel == null) return;
    for (final n in _world?.npcs ?? const <NpcView>[]) {
      if (!n.alive || !_schlaeft(n.id) || _nebelSicht(n.x, n.y) < 0.5) continue;
      final o = Iso.toScreen(n.x, n.y), liegt = (_haltungen[n.id]?.liegt ?? 0) > 0.5;
      SchleichZeichen.schlaeft(c, liegt ? RegieZeichen.kopfLiegend(o).translate(2, -9) : o.translate(4, _imSitzen(n) ? -58 : -66), _time + fnv32(n.id) % 5, 1, _ruhigeZeichen);
    }
  }

  /// Zeichnet die Figur [id] bei [o] in ihrer Haltung.
  void _inHaltung(Canvas c, String id, Offset o, void Function(double hocke) malen) {
    final h = _haltungen[id];
    h == null ? malen(0) : RegieZeichen.inHaltung(c, o, h.liegt, () => malen(h.geduckt));
  }

  /// Knall, Schlag und die Sternchen über Benommenen, über der Dunkelheit.
  void _zeichneVorfuehrung(Canvas c) {
    final r = _vorfuehrung;
    if (r == null) return;
    for (final n in _world?.npcs ?? const <NpcView>[]) {
      final liegt = _haltungen[n.id]?.liegt ?? 0;
      final tr = _tracks['n:${n.id}'];
      if (tr == null || liegt < 0.6) continue;
      RegieZeichen.benommen(c, RegieZeichen.kopfLiegend(Iso.toScreen(tr.x, tr.y)), _time, (liegt - 0.6) / 0.4);
    }
    final w = r.wucht;
    if (w == null) return;
    final o = RegieZeichen.ort(w.ort);
    w.funken ? RegieZeichen.funken(c, o, w.alter) : RegieZeichen.schlag(c, o, w.alter);
  }

  // --- Belauschen und Folgen -----------------------------------------------------

  Schleichen? _schleichen;

  /// Wie weit sich der Detektiv duckt (0 bis 1).
  double _geduckt = 0;
  bool _unruhig = false;

  /// Zeichen über den Köpfen bleiben auch weit herausgezoomt lesbar.
  double get _zeichenMass => (1.15 / _zoom).clamp(0.8, 1.7);

  SchleichFigur? _heimlich(String id) => _schleichen?.figuren.where((f) => f.id == id).firstOrNull;

  /// Straßenszene: Leute mit Tätigkeiten, und der Weg von der Karte ins Bild.
  List<Kleines> get _kleines => session is SzenenKleines ? (session as SzenenKleines).kleines : const [];
  SzenenStrasse? get _strasse => session is SzenenStrasse ? session as SzenenStrasse : null;
  SzenenSpiel? get _spiel => session is SzenenSpiel ? session as SzenenSpiel : null;
  SzenenGarderobe? get _garderobe => session is SzenenGarderobe ? session as SzenenGarderobe : null;

  /// Seit wann (Spielzeit) jemand auf der Straße etwas Bestimmtes tut.
  final Map<String, (String, double)> _tutSeit = {};

  (Taetigkeit, double, double, double)? _strassenTaetigkeit(String id, String? tut) {
    final alt = _tutSeit[id];
    if (tut == null) {
      if (alt == null) return null;
      // Noch kurz ausklingen lassen.
      _tutSeit.remove(id);
      return null;
    }
    if (alt?.$1 != tut) _tutSeit[id] = (tut, _time);
    final t = _time - _tutSeit[id]!.$2, tat = Taetigkeit.values.asNameMap()[tut] ?? Taetigkeit.keine;
    final grad = math.min(1.0, t / 0.35);
    return (tat, grad, t, tat == Taetigkeit.reden ? grad : 0);
  }

  void _updateSchleichen(double dt) {
    final sitzung = session;
    final s = sitzung is SzenenSchleichen ? (sitzung as SzenenSchleichen).schleichen : null;
    if (!identical(s, _schleichen)) {
      _schleichen = s;
      _unruhig = false;
      s?.helligkeit = _helligkeitBei;
    }
    final tief = s?.leise == true ? 1.0 : 0.0;
    _geduckt += (tief - _geduckt) * math.min(1, dt * 7);
    if ((tief - _geduckt).abs() < 0.004) _geduckt = tief;
    if (s == null || !_hasPos || _fuehrung?.eingabeGesperrt == true && !s.laeuftWeiter || s.ende != null) return;
    s.schritt(dt, _px, _py);
    final unruhig = s is! Nachtwache && s.figuren.any((f) => f.unruhe > 0);
    if (unruhig && !_unruhig) Klang.instanz.spiele('blatt', laut: 0.35, tonhoehe: 1.3);
    _unruhig = unruhig;
    // Die Nachtwache hat dafür eigene Einsätze (`Einsatzton`).
    if (s is Nachtwache) return;
    if (s.ende == SchleichEnde.gelungen) Klang.instanz.spiele('erfolg', laut: 0.7);
    if (s.ende == SchleichEnde.entdeckt || s.ende == SchleichEnde.verloren) Klang.instanz.spiele('pech', laut: 0.7);
  }

  /// Sind in einem Zimmer alle Lampen aus, sieht man dort schlechter.
  double _helligkeitBei(double x, double y) {
    final scene = _scene, licht = _ext?.licht;
    if (scene == null || licht == null || licht.tag) return 1;
    final raum = scene.map.roomAt(x.floor(), y.floor());
    if (raum == null || licht.helleRaeume.contains(raum.id)) return 1;
    return _lampenIn(scene, raum.id).isEmpty ? 0.15 : 1;
  }

  SzenenWahl? get _wahlSzene {
    final s = session;
    return s is SzenenWahl ? s as SzenenWahl : null;
  }

  SzenenWegzeichen? get _wegzeichen {
    final s = session;
    return s is SzenenWegzeichen ? s as SzenenWegzeichen : null;
  }

  /// Seit wann (Spielzeit) ein Anstecker der laufenden Wahl steht.
  final Map<String, double> _wahlSeit = {};

  /// Ausgang der letzten Handlung und seit wann er zu sehen ist. Was beim
  /// Öffnen der Karte schon vorbei war, wird nicht nachgeholt.
  SzenenAusgang? _ausgang;
  int? _ausgangNummer;
  double _ausgangT = 0;

  void _updateWahl(double dt) {
    final s = _wahlSzene;
    if (s == null) return;
    final da = {...s.wahl.keys, ...?_wegzeichen?.wegzeichen.map((z) => z.id)};
    _wahlSeit.removeWhere((id, _) => !da.contains(id));
    for (final id in da) {
      // Leicht versetzt, damit die Zeichen nacheinander aufspringen.
      _wahlSeit[id] ??= _time + (_wahlSeit.length % 5) * 0.09;
    }
    _rueckeZeichen(dt);
    final a = s.ausgang;
    final nummer = a?.nummer ?? 0;
    if (_ausgangNummer == null) {
      _ausgangNummer = nummer;
    } else if (nummer != _ausgangNummer) {
      _ausgangNummer = nummer;
      _ausgang = a;
      _ausgangT = 0;
    } else if (_ausgang case final alt?) {
      _ausgangT += dt;
      if (_ausgangT > (alt.gelungen ? WahlZeichen.fundDauer : WahlZeichen.spukDauer)) _ausgang = null;
    }
  }

  static Handlungsbild _bildFuer(ZielArt art) => art == ZielArt.person ? Handlungsbild.sprechen : Handlungsbild.suchen;

  bool get _ruhigeZeichen => _fuehrung?.bewegungReduziert == true;

  /// Alles, was zur Wahl steht: Weltpunkt und Spitze des Ansteckers (Szene).
  Iterable<({String id, Handlungsbild bild, Offset ort, Offset spitze, bool figur, bool wichtig})> _wahlOrte(StaticScene scene) sync* {
    final ziele = _wahlSzene?.wahlZiele;
    for (final e in (_wahlSzene?.wahl ?? const <String, ZielArt>{}).entries) {
      final wichtig = ziele == null || ziele.gold.contains(e.key);
      if (_tracks['n:${e.key}'] case final tr?) {
        yield (id: e.key, bild: _bildFuer(e.value), ort: Offset(tr.x, tr.y), spitze: Iso.toScreen(tr.x, tr.y).translate(0, -67), figur: true, wichtig: wichtig);
      } else if (scene.scenario.hotspotById[e.key] case final h?) {
        final x = h.x + 0.5, y = h.y + 0.5;
        yield (id: e.key, bild: _bildFuer(e.value), ort: Offset(x, y), spitze: _ueberDing(scene, x, y).translate(_zeichenRuck[e.key] ?? 0, 0), figur: false, wichtig: wichtig);
      }
    }
    for (final z in _wegzeichen?.wegzeichen ?? const <Wegzeichen>[]) {
      if (_tracks['n:${z.id}'] case final tr?) {
        yield (id: z.id, bild: z.bild, ort: Offset(tr.x, tr.y), spitze: Iso.toScreen(tr.x, tr.y).translate(0, -67), figur: true, wichtig: z.wichtig);
      } else {
        yield (id: z.id, bild: z.bild, ort: Offset(z.x, z.y), spitze: _ueberDing(scene, z.x, z.y).translate(_zeichenRuck[z.id] ?? 0, 0), figur: false, wichtig: z.wichtig);
      }
    }
  }

  /// So weit steht das Zeichen eines Möbels gerade neben der Mitte.
  final Map<String, double> _zeichenRuck = {};

  /// Steht jemand vor einem Möbel, läge dessen Zeichen auf dem Gesicht. Es rückt zur Seite.
  void _rueckeZeichen(double dt) {
    final scene = _scene;
    if (scene == null) return;
    final mass = _ansteckerMass, frei = 11 + 8 * mass;
    final koepfe = [
      for (final e in _tracks.entries)
        if (e.key != 'shadow') Iso.toScreen(e.value.x, e.value.y).translate(0, -50),
    ];
    for (final w in [..._wahlOrte(scene)]) {
      if (w.figur) continue;
      final ruck = _zeichenRuck[w.id] ?? 0, mitte = w.spitze.translate(-ruck, -16 * mass);
      var hin = 0.0;
      for (final k in koepfe) {
        final d = mitte - k;
        if (d.distance >= frei) continue;
        final seite = ruck != 0 ? ruck.sign : (d.dx < 0 ? -1.0 : 1.0);
        final weg = seite * math.sqrt(frei * frei - d.dy * d.dy) - d.dx;
        if (weg.abs() > hin.abs()) hin = weg;
      }
      final neu = _ruhigeZeichen || !_wahlGerueckt ? hin : ruck + (hin - ruck) * math.min(1, dt * 6);
      neu.abs() < 0.1 ? _zeichenRuck.remove(w.id) : _zeichenRuck[w.id] = neu;
    }
    _wahlGerueckt = _tracks.isNotEmpty;
  }

  /// Beim ersten Mal stehen die Zeichen gleich richtig.
  bool _wahlGerueckt = false;

  /// Punkt der Szene knapp über dem Möbel bei [x], [y] (oder über dem Boden).
  Offset _ueberDing(StaticScene scene, double x, double y) {
    final prop = scene.propAt[Pt(x.floor(), y.floor())]?.prop;
    return Iso.toScreen(x, y, prop == null ? 0.2 : PropPainter.topZ(prop) + 0.12);
  }

  /// Auch in der Übersicht mindestens 9 Pixel Halbmesser, nah nie riesig.
  double get _ansteckerMass => ((_zoom * 10).clamp(9.0 * _schriftMass, 14.0 * _schriftMass)) / (_zoom * 10);

  /// Schilder und Zeichen wachsen auf großen Bildschirmen mit.
  double get _schriftMass => (math.min(size.x, size.y) / 520).clamp(1.0, 1.6);

  /// Mitte eines Ansteckers auf dem Bildschirm.
  Offset _ansteckerMitte(Offset spitze) => _toView(spitze).translate(0, -16 * _ansteckerMass * _zoom);

  /// Wegweiser am Bildrand aus dem letzten Bild (zum Antippen).
  final List<({String id, Offset ort, Offset mitte})> _wegweiser = [];

  /// Wo die Wegweiser in der letzten Sekunde waren.
  final List<({double zeit, String id, Offset mitte})> _wegweiserSpur = [];

  double get _wegweiserMass => (math.min(size.x, size.y) / 430).clamp(1.0, 1.8);

  /// Wegweiser am Bildrand (Tests).
  @visibleForTesting
  List<({String id, Offset ort, Offset mitte})> get wegweiser => List.unmodifiable(_wegweiser);

  /// Anstecker über allem, was zur Wahl steht, und der Auftritt des Fundes.
  /// Sie liegen über der Dunkelheit und verdecken das nahe Ziel nicht: Dort
  /// steht schon sein Name.
  void _zeichneWahl(Canvas c, StaticScene scene, Rect cull) {
    final nah = target.value?.id;
    final vorgemerkt = _wahlSzene?.vorgemerkt;
    final ziele = switch (_wahlSzene?.wahlZiele) { (:final gold, genannt: true) => gold, _ => const <String>{} };
    for (final w in _wahlOrte(scene)) {
      if ((w.id == nah && w.id != vorgemerkt) || !cull.inflate(20).contains(w.spitze)) continue;
      // Steht der Detektiv schon da, verdeckt ihn das Zeichen nicht.
      if (!w.figur && _hasPos && dist(_px, _py, w.ort.dx, w.ort.dy) < 1.1) continue;
      final auftritt = ((_time - (_wahlSeit[w.id] ?? _time)) / 0.4).clamp(0.0, 1.0);
      (w.wichtig ? WahlZeichen.anstecker : WahlZeichen.merkzeichen)(
        c,
        w.spitze,
        w.bild,
        _time,
        w.id.hashCode % 13,
        massstab: _ansteckerMass * (w.id == vorgemerkt || ziele.contains(w.id) ? 1.3 : 1),
        auftritt: _ruhigeZeichen ? 1 : auftritt,
        // Ist eines vorgemerkt, treten die anderen zurück.
        deckung: vorgemerkt == null || w.id == vorgemerkt ? 0.6 + 0.4 * _nebelSicht(w.ort.dx, w.ort.dy) : 0.5,
        ruhig: _ruhigeZeichen,
      );
    }
    final a = _ausgang;
    if (a == null || _nebelSicht(a.ort.dx, a.ort.dy) < 0.5) return;
    if (a.gelungen) {
      final prop = a.person ? null : scene.propAt[Pt(a.ort.dx.floor(), a.ort.dy.floor())]?.prop;
      final o = Iso.toScreen(a.ort.dx, a.ort.dy, prop == null ? 0.3 : PropPainter.topZ(prop));
      WahlZeichen.fund(c, a.person ? o.translate(0, -50) : o, _ausgangT, person: a.person, fotos: a.fotos, nach: (Offset(size.x - (size.x > 1100 ? 290 : 90), 44) - Offset(size.x / 2, size.y * _camY)) / _zoom + _cam, massstab: _ansteckerMass * 0.9, ruhig: _ruhigeZeichen);
    } else {
      WahlZeichen.spuk(c, Iso.toScreen(a.ort.dx, a.ort.dy, 0.5), _ausgangT, ruhig: _ruhigeZeichen);
    }
  }

  /// Was zur Wahl steht, aber nicht im freien Bildteil liegt, bekommt einen
  /// Wegweiser am Rand. Nennt das Ziel nichts beim Namen, weisen sie nur auf die
  /// nächsten drei: Ein Rand voller Pfeile weist nirgendwohin.
  void _zeichneWegweiser(Canvas c, StaticScene scene) {
    _wegweiserSpur
      ..removeWhere((z) => (_time - z.zeit).abs() > 1)
      ..addAll([for (final z in _wegweiser) (zeit: _time, id: z.id, mitte: z.mitte)]);
    _wegweiser.clear();
    if (_fuehrung?.eingabeGesperrt == true || !_hasPos || _ext?.kamera != null || _intro >= 0) return;
    final frei = _freierBereich();
    // Unten bleibt Platz für Joystick und Aktionsknopf.
    // Auf großen Bildschirmen sind sie größer, sonst übersieht man sie.
    final mass = _wegweiserMass;
    final rand = Rect.fromLTRB(frei.left + 20 * mass, frei.top + 22 * mass, frei.right - 20 * mass, frei.bottom - 74);
    if (rand.width < 80 || rand.height < 60) return;
    final mitte = rand.center;
    final frage = _wahlSzene?.wahlZiele?.genannt == false;
    var orte = [
      for (final w in _wahlOrte(scene))
        if ((w.wichtig || frage) && w.id != target.value?.id && !frei.contains(_ansteckerMitte(w.spitze))) w,
    ];
    if (frage && orte.length > 3) {
      double weit(Offset o) => dist(_px, _py, o.dx, o.dy);
      orte = (orte..sort((a, b) => weit(a.ort).compareTo(weit(b.ort)))).take(3).toList();
    }
    for (final w in orte) {
      final p = _ansteckerMitte(w.spitze);
      final d = p - mitte;
      final k = math.min(rand.width / 2 / math.max(d.dx.abs(), 1e-3), rand.height / 2 / math.max(d.dy.abs(), 1e-3));
      var o = mitte + d * math.min(1, k);
      // In den unteren Ecken liegen Joystick und Aktionsknopf.
      final ueberKnopf = frei.bottom - 136;
      if (o.dy > ueberKnopf && ueberKnopf > rand.top && (o.dx > frei.right - 128 || o.dx < frei.left + 128)) o = Offset(o.dx, ueberKnopf);
      // Liegen zwei übereinander, rückt der zweite am Rand entlang.
      for (var i = 0; i < 4 && _wegweiser.any((z) => (z.mitte - o).distance < 30 * mass); i++) {
        o = (o.dx - rand.left).abs() < 1 || (o.dx - rand.right).abs() < 1
            ? Offset(o.dx, o.dy + (o.dy > mitte.dy ? -31 : 31) * mass)
            : Offset(o.dx + (o.dx > mitte.dx ? -31 : 31) * mass, o.dy);
      }
      WahlZeichen.wegweiser(c, o, (p - o).direction, w.bild, _time + w.id.hashCode % 5, massstab: mass, ruhig: _ruhigeZeichen);
      _wegweiser.add((id: w.id, ort: w.ort, mitte: o));
    }
  }

  /// Platz der Beweistafel an einem durchsuchten Ort: auf dem Boden davor,
  /// sonst auf dem Möbel selbst.
  ({Offset ort, double z}) _tafelPlatz(StaticScene scene, int x, int y) {
    final prop = scene.propAt[Pt(x, y)]?.prop;
    if (prop == null) return (ort: Offset(x + 0.72, y + 0.72), z: 0);
    final grid = _grid;
    for (final (dx, dy) in const [(0, 1), (1, 0)]) {
      if (grid != null && grid.walkable(x + dx, y + dy) && scene.scenario.map.roomAt(x + dx, y + dy)?.id == scene.scenario.map.roomAt(x, y)?.id) {
        return (ort: Offset(x + (dx == 1 ? 1.16 : 0.66), y + (dy == 1 ? 1.16 : 0.66)), z: 0);
      }
    }
    return (ort: Offset(x + 0.5, y + 0.5), z: PropPainter.topZ(prop));
  }

  KlassenEbene? _klassenEbene;

  /// Stärke der Vignette am Bildrand: nachts kräftig, am Tag leichter; mit
  /// der Umgebung der Akte ein mittlerer Ton, bei Tageslicht ([SzenenLicht.tag],
  /// M7b) schwächer.
  @visibleForTesting
  static double vignettenStaerke({required bool nacht, required bool tag, required bool umgebung}) =>
      umgebung ? (tag ? 0.32 : 0.5) : (nacht ? 0.62 : 0.38);

  /// Lichtmodus einer Szene mit eigenem Licht: nachts die Dunkelheit der Szene
  /// mit Mondlicht ([LightMode.night], wie bisher), bei Tageslicht
  /// ([SzenenLicht.tag], Morgen im langen Abend, M7b) der Tag-Modus ohne
  /// Dunkelheitsebene und Mondlicht, nur ein leichter Schleier aus dem Grunddunkel
  /// und keine Taschenlampe.
  ///
  /// [laternen]: Glühen der leuchtenden Requisiten (Laternen) und der Laternen
  /// der Kulisse; tagsüber aus (Morgen im langen Abend, M7b), nachts wie bisher.
  @visibleForTesting
  static ({LightMode mode, double darkness, double dayTint, bool taschenlampe, bool laternen}) szenenLichtModus(SzenenLicht l) => l.tag
      ? (mode: LightMode.day, darkness: 0, dayTint: (l.dunkel * 0.2).clamp(0.0, 0.15), taschenlampe: false, laternen: false)
      : (mode: LightMode.night, darkness: l.dunkel.clamp(0.0, 1.0), dayTint: 0, taschenlampe: l.taschenlampe, laternen: true);

  /// Zahl der glühenden Laternen (Requisiten und Kulisse) im letzten Bild mit
  /// eigenem Licht der Szene (Tests).
  @visibleForTesting
  int laternenGezeichnet = 0;

  /// Wie dicht das Wetter einer Szene ([art], `theme.weather`) fällt (0 bis 1):
  /// draußen voll, drinnen Staub und Neon schwächer, sonst nichts. Tagsüber
  /// ([tag], Morgen im langen Abend, M7b) wirbelt kaum noch Staub; alles
  /// andere bleibt, wie es war.
  @visibleForTesting
  static double wetterZiel(String art, {required bool draussen, bool tag = false}) => switch (art) {
        'dust' => (draussen ? 1.0 : 0.55) * (tag ? 0.3 : 1.0),
        'neon' => draussen ? 1.0 : 0.35,
        _ => draussen ? 1.0 : 0.0,
      };

  void _renderSzenenLicht(Canvas canvas, Rect view, StaticScene scene, SzenenLicht l, Rect cull, double t, void Function(Canvas)? aussen) {
    final modus = szenenLichtModus(l);
    final fertig = mitStandbild && (_standbild?.fertig ?? false);
    if (_nacht case final nacht? when fertig) {
      _zeichneRuhigesLicht(canvas, view.inflate(4), scene, nacht);
    } else {
      final (lights, glows) = _szenenLichter(scene, l, cull, t);
      _lighting!.render(
        canvas,
        view.inflate(4),
        mode: modus.mode,
        darkness: modus.darkness,
        lights: lights,
        litRooms: [
          for (final r in scene.scenario.map.rooms)
            if (l.helleRaeume.contains(r.id)) r,
        ],
        glows: glows,
        flash: 0,
        dayTint: fertig ? 0 : modus.dayTint,
        raeume: scene.scenario.map.rooms,
        fenster: fertig ? const [] : [..._fensterLicht(scene, cull), if (l.wandlampen && !l.tag) ..._wandLicht(scene, cull)],
        fensterFarbe: _fensterFarbe(scene, tag: l.tag),
        zeit: t,
        aussen: aussen,
      );
    }
    // Umrisse und Hervorhebungen über der Dunkelheit (Rückblende)
    final ext = _ext!;
    for (final n in _world?.npcs ?? const <NpcView>[]) {
      if ((ext.hervorhebung(n.id) ?? 0) <= 0) continue;
      if (_tracks['n:${n.id}'] case final tr?) (_spuren ??= Fussspuren()).merke(n.id, tr.x, tr.y, t);
    }
    _spuren?.male(canvas, t, _pal.accent);
    for (final n in _world?.npcs ?? const <NpcView>[]) {
      final h = ext.hervorhebung(n.id);
      if (h == null) continue;
      final tr = _tracks['n:${n.id}'];
      if (tr == null || _nebelSicht(tr.x, tr.y) < 0.5) continue;
      final o = Iso.toScreen(tr.x, tr.y);
      if (!cull.contains(o)) continue;
      final sus = scene.scenario.suspectById[n.id];
      final look = FigureLook.fromLook(_garderobe?.traegtJetzt(n.id) ?? sus?.look ?? const LookDef());
      if (h > 0) {
        canvas.save();
        canvas.translate(o.dx, o.dy);
        Iso.applyGround(canvas);
        final ph = 0.5 + 0.5 * math.sin(t * 3);
        canvas.drawCircle(
          Offset.zero,
          0.42 + 0.06 * ph,
          Paint()
            ..color = withAlpha(_pal.accent, 0.55 + 0.35 * ph)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.07,
        );
        canvas.restore();
      }
      canvas.saveLayer(Rect.fromCenter(center: o.translate(0, -24), width: 124, height: 104), Paint()..color = Color.fromRGBO(0, 0, 0, h > 0 ? 0.92 : 0.2));
      _inHaltung(canvas, n.id, o, (hocke) => _fig.standing(canvas, o, look, facing: tr.facing, walk: tr.walk, moveAmt: tr.move, shadow: false, hocke: hocke));
      canvas.restore();
    }
  }

  /// Die Lichter der Szene ([SzenenLicht]) und ihre Höfe.
  (List<SceneLight>, List<GlowLight>) _szenenLichter(StaticScene scene, SzenenLicht l, Rect cull, double t) {
    final modus = szenenLichtModus(l);
    final lights = <SceneLight>[];
    if (modus.taschenlampe && _hasPos) {
      lights.add(SceneLight(_px, _py, Tuning.nightLightRadius, cone: _pf));
      lights.add(SceneLight(_px, _py, 1.2, strength: 0.75));
    }
    // Tagsüber sind Laternen und das Glühen der Kulisse aus (M7b); die Lichtpunkte der Szene bleiben.
    final glows = modus.laternen ? _glows(scene, cull, t) : <GlowLight>[];
    laternenGezeichnet = glows.length;
    for (final p in l.punkte) {
      final seed = (p.x * 3 + p.y * 7).round();
      final fl = 1 - p.flackern * 0.3 * (0.5 + 0.5 * math.sin(t * 7 + seed) * math.sin(t * 4.1 + seed * 2));
      lights.add(SceneLight(p.x, p.y, p.radius, strength: 0.85 * fl, farbe: p.farbe, fest: true));
      glows.add(GlowLight(p.x, p.y, p.z, p.radius * 0.55 * fl, p.farbe, fl, grundRadius: p.radius * 0.55));
    }
    return (lights, glows);
  }

  // ---------------------------------------------------------------------------
  // NPC-Leben (M4): ruhige Tätigkeiten im Stand, nur Darstellung. Sie hängen nur
  // von der Kennung der Figur und der Uhr ab, nie vom Täterpfad oder Spielstand.

  static const _taetigkeiten = [
    Taetigkeit.keine,
    Taetigkeit.uhr,
    Taetigkeit.umsehen,
    Taetigkeit.notiz,
    Taetigkeit.keine,
    Taetigkeit.tasse,
    Taetigkeit.verschraenkt,
  ];

  /// Tätigkeit, Einblendung (0..1), Zeit seit Beginn und wie sehr die Figur
  /// gerade redet (0..1). Wer befragt wird, antwortet; wem der Detektiv nahe
  /// kommt, der hält inne und schaut auf.
  (Taetigkeit, double, double, double) _npcTaetigkeit(String id, double x, double y, double move) {
    if (_foto case final f?) {
      final (tat, grad, tz) = _fotoPose(id, f, Taetigkeit.hurra);
      return (tat, grad, tz, 0);
    }
    if (_horcht(x, y)?.aufsehen?.tut case final tut? when move < 0.1 && !_schlaeft(id) && _spiel?.blickVon(id) == null) return _strassenTaetigkeit(id, tut)!;
    if (_spiel?.spieltGerade(id) case final tut?) return _strassenTaetigkeit(id, move > 0.3 || tut.isEmpty ? null : tut) ?? (Taetigkeit.keine, 0, 0, 0);
    if (_strasse case final s?) return _strassenTaetigkeit(id, move > 0.3 && s.tutGerade(id) != 'tanz' ? null : s.tutGerade(id)) ?? (Taetigkeit.keine, 0, 0, 0);
    if (move > 0.1) return (Taetigkeit.keine, 0, 0, 0);
    final gespraech = session is SzenenGespraech ? (session as SzenenGespraech).gespraechsGeste : null;
    if (gespraech != null && gespraech.npc == id) return _gespraechsTaetigkeit(id, gespraech.geste);
    final ziel = _fuehrung?.handlungsZiel;
    if (ziel != null && (ziel.dx - x).abs() + (ziel.dy - y).abs() < 1.2) {
      if (_fuehrung?.figurenPose != SzenenPose.befragen) return (Taetigkeit.keine, 0, 0, 0);
      // Frage und Antwort wechseln sich ab.
      final k = _time % 3.4;
      final grad = k < 0.8 ? 0.0 : math.min(1.0, math.min(k - 0.8, 3.4 - k) / 0.35);
      return (Taetigkeit.reden, grad, _time, grad);
    }
    var nah = 1.0;
    if (_hasPos) {
      final d = math.sqrt((x - _px) * (x - _px) + (y - _py) * (y - _py));
      nah = ((d - 1.6) / 0.8).clamp(0.0, 1.0);
    }
    if (_gruppen.plausch(id, _time) case (final tat, final grad, final tz)) return (tat, grad * nah, tz, 0);
    final s = fnv32(id);
    final lang = 8.0 + s % 5;
    final t = _time + (s % 17);
    final k = (t / lang).floor();
    final tat = _taetigkeiten[fnv32('$id:$k') % _taetigkeiten.length];
    final tz = t - k * lang;
    final rein = math.min(1.0, math.min(tz, lang - tz) / 0.7);
    return (tat, rein * rein * (3 - 2 * rein) * nah, tz, 0);
  }

  /// Seit wann (Spielzeit) eine Figur ihre aktuelle Gesprächsgeste zeigt.
  final Map<String, (SzenenGeste, double)> _gesteSeit = {};

  /// Zeile, an der die befragte Figur gerade spricht, und seit wann.
  (String, double) _zeileSeit = ('', 0);

  /// Geste der aktuellen Gesprächszeile, ab ihrem Wechsel sanft eingeblendet.
  /// Solange sie spricht, bewegt sich der Mund, wer nichts verbirgt, redet mit
  /// den Händen.
  (Taetigkeit, double, double, double) _gespraechsTaetigkeit(String id, SzenenGeste geste) {
    final rede = (session as SzenenGespraech).gespraechsRede;
    var spricht = 0.0;
    if (rede != null) {
      final zeile = '$id:${rede.zeile}';
      if (_zeileSeit.$1 != zeile) _zeileSeit = (zeile, _time);
      final t = _time - _zeileSeit.$2;
      spricht = math.min(t / 0.25, (rede.dauer - t) / 0.4).clamp(0.0, 1.0);
      if (geste == SzenenGeste.zuhoeren && spricht > 0) return (Taetigkeit.reden, spricht, t, spricht);
    }
    final alt = _gesteSeit[id];
    if (alt == null || alt.$1 != geste) _gesteSeit[id] = (geste, _time);
    final tz = _time - _gesteSeit[id]!.$2;
    final tat = switch (geste) {
      SzenenGeste.abwehr => Taetigkeit.verschraenkt,
      SzenenGeste.nachdenken => Taetigkeit.umsehen,
      SzenenGeste.zuhoeren => Taetigkeit.zuhoeren,
    };
    final rein = math.min(1.0, tz / 0.45);
    return (tat, rein * rein * (3 - 2 * rein), tz, spricht);
  }

  /// Sichtbarkeit je Raum (0 schwarz … 1 sichtbar) mit radialem Aufblenden.
  final Map<String, _Nebel> _nebel = {};

  /// Nebelräume, die außerhalb des Sichtbereichs nicht gezeichnet wurden (Tests).
  @visibleForTesting
  int nebelVerworfen = 0;
  Set<String>? _sichtbar;

  void _updateNebel(double dt) {
    final ext = _ext;
    final scene = _scene;
    if (ext == null || scene == null || !_hasPos) {
      _sichtbar = null;
      return;
    }
    final sicht = ext.sichtbareRaeume(_px, _py);
    _sichtbar = sicht;
    if (sicht == null) return;
    // Zeigt die Kamera einen Ort, den man aus der Liste gewählt hat, brennt dort so lange Licht.
    final blick = session is SzenenKamera ? (session as SzenenKamera).kameraBlick : null;
    for (final r in scene.scenario.map.rooms) {
      final n = _nebel.putIfAbsent(r.id, () => _Nebel(sicht.contains(r.id) ? 1 : 0));
      final gezeigt = blick != null && blick.dx >= r.x && blick.dx < r.x + r.w && blick.dy >= r.y && blick.dy < r.y + r.h;
      final soll = gezeigt || sicht.contains(r.id);
      if (sicht.contains(r.id)) n.erinnert = true;
      if (soll && !n.offen) {
        n.offen = true;
        n.ursprung = gezeigt ? blick : Offset(_px, _py);
      } else if (!soll && n.offen) {
        n.offen = false;
        n.ursprung = null;
      }
      // 0,4 s bis zur vollen Sicht (Master 7.13).
      n.sicht = (n.sicht + (n.offen ? dt : -dt) / 0.4).clamp(0.0, 1.0);
    }
  }

  /// Sichtbarkeit an einer Kachelposition (1 ohne Nebel).
  double _nebelSicht(double x, double y) {
    if (_sichtbar == null) return 1;
    final s = session.scenario;
    if (s == null) return 1;
    for (final r in s.map.rooms) {
      if (x >= r.x && x < r.x + r.w && y >= r.y && y < r.y + r.h) return _nebel[r.id]?.sicht ?? 1;
    }
    return 1;
  }

  /// Weicher Schleier statt schwarzer Fläche: unbekannte Räume liegen zu
  /// höchstens 62 % im Dunst, bekannte zu 38 % ([nebelDeckkraft]).
  ///
  /// Nur Räume, deren Umriss den Sichtbereich [cull] berührt (große Ebenen
  /// des langen Abends, M7a): Der weiche Rand kostet je Raum einen Weichzeichner.
  /// Schleier aller Räume, klein gerastert: Der weiche Rand kostet sonst je
  /// Raum und Bild einen Weichzeichner. Neu entsteht er nur, wenn sich die
  /// Sicht ändert.
  Image? _nebelBild;
  String _nebelStand = '';
  static const _nebelRes = 0.25;

  void _renderNebel(Canvas c, StaticScene scene, Rect cull) {
    if (_sichtbar == null) return;
    final welt = scene.worldBounds;
    final stand = StringBuffer(scene.scenario.id);
    final felder = <Rect>[];
    var sichtbar = false;
    for (final r in scene.scenario.map.rooms) {
      final n = _nebel[r.id];
      if (n == null || n.sicht >= 0.999 || nebelDeckkraft(n.sicht, erinnert: n.erinnert) < 0.01) continue;
      final umriss = _nebelForm(r).$1.inflate(18);
      if (umriss.overlaps(cull)) {
        sichtbar = true;
        felder.add(umriss);
      } else {
        nebelVerworfen++;
      }
      stand.write('|${r.id}:${(n.sicht * 200).round()}${n.offen}${n.erinnert}${n.ursprung}');
    }
    if (!sichtbar) return;
    final neu = '$stand';
    if (_nebelStand != neu) {
      final rec = PictureRecorder();
      _maleNebel(
        Canvas(rec)
          ..scale(_nebelRes)
          ..translate(-welt.left, -welt.top),
        scene,
        welt,
      );
      final pic = rec.endRecording();
      _nebelBild?.dispose();
      try {
        _nebelBild = pic.toImageSync((welt.width * _nebelRes).ceil(), (welt.height * _nebelRes).ceil());
      } catch (_) {
        _nebelBild = null;
      } finally {
        pic.dispose();
      }
      _nebelStand = neu;
    }
    final bild = _nebelBild;
    if (bild == null) {
      _maleNebel(c, scene, cull);
      return;
    }
    // Beim Eröffnungsflug ist das ganze Haus zu ahnen, nur die Leute nicht.
    final p = Paint()
      ..filterQuality = FilterQuality.low
      ..color = withAlpha(const Color(0xFF000000), 1 - 0.6 * _introBalken);
    if (Schonung.an) return _legeStellenweise(c, bild, _nebelRes, welt.topLeft, cull, felder, p..isAntiAlias = false);
    c.drawImageRect(
      bild,
      Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()),
      Rect.fromLTWH(welt.left, welt.top, bild.width / _nebelRes, bild.height / _nebelRes),
      p,
    );
  }

  /// Umriss eines Raums samt eigenen Rückwänden: Boden randgenau, nur die
  /// hinteren Kanten angehoben.
  static (Rect, Path) _nebelForm(RoomDef r) {
    const wand = 1.6;
    final x0 = r.x.toDouble(), y0 = r.y.toDouble(), x1 = (r.x + r.w).toDouble(), y1 = (r.y + r.h).toDouble();
    final ah = Iso.toScreen(x0, y0, wand), bh = Iso.toScreen(x1, y0, wand), eh = Iso.toScreen(x0, y1, wand);
    final path = Path()..addPolygon([ah, bh, Iso.toScreen(x1, y0), Iso.toScreen(x1, y1), Iso.toScreen(x0, y1), eh], true);
    return (path.getBounds(), path);
  }

  void _maleNebel(Canvas c, StaticScene scene, Rect cull) {
    final schleier = nebelSchleier(_pal);
    for (final r in scene.scenario.map.rooms) {
      final n = _nebel[r.id];
      if (n == null || n.sicht >= 0.999) continue;
      final deckkraft = nebelDeckkraft(n.sicht, erinnert: n.erinnert);
      if (deckkraft < 0.01) continue;
      final (umriss, path) = _nebelForm(r);
      if (!umriss.overlaps(cull)) continue;
      // Weicher Rand statt harter Kante zwischen Schleier und sichtbarem Raum.
      final paint = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      final u = n.ursprung;
      if (n.offen && u != null) {
        // Radialer Übergang von der Stelle, an der der Raum ins Sichtfeld kam.
        final o = Iso.toScreen(u.dx, u.dy);
        // Beide Diagonalen des Bodens: So weit reicht der offene Kreis am Ende.
        final w = r.w.toDouble(), h = r.h.toDouble();
        final weit = Iso.toScreen(w, h).distance + (Iso.toScreen(w, 0) - Iso.toScreen(0, h)).distance;
        final rad = math.max(1.0, weit * n.sicht);
        final klar = schleier.withValues(alpha: 0);
        final voll = schleier.withValues(alpha: nebelDeckkraft(0, erinnert: n.erinnert));
        paint.shader = Gradient.radial(o, rad, [klar, klar, voll], const [0.0, 0.7, 1.0]);
      } else {
        paint.color = schleier.withValues(alpha: deckkraft);
      }
      c.drawPath(path, paint);
    }
  }

  /// Zeichen und Schatten auf dem Boden; mit [nurRuhe] ohne alles, was gerade von der Stelle kommt.
  void _renderGround(Canvas c, StaticScene scene, CaseView? cv, Rect cull, {bool nurRuhe = false}) {
    final s = scene.scenario;
    final w = _world;
    // Weg und Zielmarke des Tippens: Punkte bis zum Ziel, die unter den Füßen
    // verschwinden; nach der Ankunft verblasst die Marke.
    final marke = nurRuhe ? null : _tippMarke;
    if (marke != null) {
      final weg = _tippWeg;
      final t = (_tippMarkeT / 0.9).clamp(0.0, 1.0);
      if (t >= 1 && weg == null) {
        _tippMarke = null;
      } else {
        if (weg != null) WahlZeichen.spur(c, Offset(_px, _py), WahlZeichen.spurPunkte(Offset(_px, _py), weg), _pal.accent, _time, ruhig: _ruhigeZeichen);
        WahlZeichen.zielmarke(c, marke, _pal.accent, _tippMarkeT, deckung: weg == null ? 1 - t : 1, ruhig: _ruhigeZeichen);
      }
    }
    if (_hinterher && !nurRuhe && !(_strasse?.nurBild ?? false)) {
      if (_verfolgung case final v?) WahlZeichen.zielmarke(c, Offset(v.x, v.y), _pal.accent, _time - _hinterherSeit, ruhig: _ruhigeZeichen);
    }
    // Führt die Szene selbst, zeigt dieselbe Spur ihren Weg.
    if (_szenenSpur case final spur when spur.isNotEmpty && !nurRuhe) {
      WahlZeichen.spur(c, Offset(_px, _py), spur, _pal.accent, _time, ruhig: _ruhigeZeichen);
    }
    // Wer zur Wahl steht, steht in einem goldenen Kreis.
    for (final id in _wahlSzene?.wahl.keys ?? const <String>[]) {
      final tr = _tracks['n:$id'];
      if (tr == null || !cull.contains(Iso.toScreen(tr.x, tr.y)) || _nebelSicht(tr.x, tr.y) < 0.5) continue;
      WahlZeichen.standkreis(c, tr.x, tr.y, _time, id.hashCode % 13, ruhig: _ruhigeZeichen);
    }
    // Opfer
    final vh = s.hotspotById[s.victim.hotspot];
    if (vh != null) {
      final o = Iso.toScreen(vh.x + 0.5, vh.y + 0.5);
      if (cull.contains(o)) {
        _fig.lying(c, vh.x + 0.5, vh.y + 0.5, FigureLook.fromLook(s.victim.look), rot: 0.5, chalk: true, scale: 1.35);
      }
    }
    // Tote NPCs
    final deadIds = <String>{...?cv?.deadNpcs};
    for (final n in w?.npcs ?? const <NpcView>[]) {
      if (!n.alive && _ruhestatt(n) == null) deadIds.add(n.id);
    }
    final npcPos = {for (final n in w?.npcs ?? const <NpcView>[]) n.id: n};
    for (final id in deadIds) {
      final sus = s.suspectById[id];
      if (sus == null) continue;
      final tr = _tracks['n:$id'];
      final nv = npcPos[id];
      final x = tr?.x ?? nv?.x ?? sus.x + 0.5, y = tr?.y ?? nv?.y ?? sus.y + 0.5;
      if (!cull.contains(Iso.toScreen(x, y))) continue;
      _fig.lying(c, x, y, FigureLook.fromLook(sus.look), rot: 2.2 + (id.length % 3) * 0.7, scale: 1.25);
    }
    // Niedergeschlagene Detektive
    for (final d in w?.detectives ?? const <DetectiveView>[]) {
      if (d.life != LifeState.downed) continue;
      final isMe = d.id == session.playerId;
      final tr = _tracks['d:${d.id}'];
      final x = isMe ? _px : (tr?.x ?? d.x), y = isMe ? _py : (tr?.y ?? d.y);
      if (!cull.contains(Iso.toScreen(x, y))) continue;
      final pulse = 0.5 + 0.5 * math.sin(_time * 5);
      _fig.lying(
        c,
        x,
        y,
        FigureLook.detective(d.coat, d.hat, d.id),
        rot: 0.9,
        scale: 1.25,
        glow: withAlpha(_pal.danger, 0.35 + 0.35 * pulse),
      );
    }
    // Schatten der stehenden Figuren, von den Lampen weg
    if (_schatten.isNotEmpty) {
      c.save();
      Iso.applyGround(c);
      for (final f in _schatten) {
        if (nurRuhe && !f.ruht) continue;
        for (final w in f.wuerfe) {
          if (Schonung.an && !wurfFelder(f.x, f.y, w, f.breite).any(cull.overlaps)) continue;
          figurSchatten(c, f.x, f.y, w, f.breite);
        }
      }
      c.restore();
    }
    // Spuren des Schattens
    for (final it in cv?.items ?? const <ItemView>[]) {
      if (it.type != 'trace') continue;
      if (!cull.contains(Iso.toScreen(it.x, it.y))) continue;
      _markers!.traceGround(c, it.x, it.y, _time, it.id.hashCode % 7);
    }
    // Zielring
    final tp = _targetPos;
    final tg = target.value;
    if (tp != null && tg != null && !tg.isCancel) {
      _markers!.targetRing(c, tp.dx, tp.dy, _time);
    }
    if (_gezeigterFuss case final p?) _markers!.zeigeRing(c, p.dx, p.dy);
  }

  /// Böden, Bodendekor und alles Stehende nach Tiefe; mit [beruehrt] nur, was
  /// eine bewegte Stelle des Standbilds berührt.
  void _renderWelt(Canvas c, StaticScene scene, CaseView? cv, Rect cull, List<_Ding> dinge, bool Function(Rect)? beruehrt) {
    _maleGrund(c, scene, cull, beruehrt);
    _renderGround(c, scene, cv, cull);
    final items = [
      ...dinge,
      for (final d in scene.drawables)
        if (d.feld.overlaps(cull) && (beruehrt == null || beruehrt(d.feld)))
          (tiefe: d.depth, rang: 0, feld: d.feld, malen: (c) => _drawStatic(c, d, scene)),
    ];
    items.sort((a, b) {
      final r = a.tiefe.compareTo(b.tiefe);
      return r != 0 ? r : a.rang.compareTo(b.rang);
    });
    for (final it in items) {
      it.malen(c);
    }
  }

  DingOeffnung? _oeffnung;
  static double _sanft(double t) => t * t * (3 - 2 * t);

  static final Paint _weich = Paint()..filterQuality = FilterQuality.medium;

  /// Im Browser liegen die Bilder schon im Raster des Bildschirms: Verkleinerungsstufen kosten dort nur Speicher und Zeit.
  static final Paint _genau = Paint()
    ..filterQuality = FilterQuality.low
    ..isAntiAlias = false;
  static Paint get _grundPaint => Schonung.an ? _genau : _weich;

  /// Kulisse jenseits der Karte (Gelände, Bäume, Gleise …) und Böden.
  void _maleGrund(Canvas c, StaticScene scene, Rect feld, [bool Function(Rect)? beruehrt]) {
    scene.kulisse?.zeichne(c, feld, _grundPaint, beruehrt);
    for (final f in scene.floors) {
      if (!f.dst.overlaps(feld) || (beruehrt != null && !beruehrt(f.dst))) continue;
      f.zeichne(c, _grundPaint);
    }
    _sonne?.boden(c);
  }

  /// Meldet dem Standbild alles Bewegte und lässt veraltete Stücke neu malen.
  void _gleicheStandbildAb(Standbild sb, StaticScene scene, CaseView? cv, Rect sicht, List<_Ding> dinge) {
    sb.beginne(sicht);
    for (final d in dinge) {
      sb.bewegt(d.feld);
    }
    _bodenFelder(scene, cv).forEach(sb.bewegt);
    for (final d in scene.drawables) {
      if (!d.bounds.overlaps(sicht)) continue;
      final feld = PropPainter.bewegtesFeld(d.prop);
      if (feld != null) sb.bewegt(feld);
    }
    sb.abgleichen(
      stand: _standVon,
      malen: (c, feld, teile) {
        _maleGrund(c, scene, feld);
        for (final d in teile) {
          _drawStatic(c, d, scene, ruhig: true);
        }
      },
      hoechstens: kIsWeb ? 1 : 3,
    );
  }

  /// Zustand eines Objekts im Standbild; `null`, solange er sich ändert.
  int? _standVon(StaticDrawable d) {
    if (d.mensch != null) return d.fort ? 1 : 0;
    if (_ruettelnBei(d.x, d.y) != 0) return null;
    var stand = 0;
    if (Schonung.an && d.alpha < 0.99) {
      if (d.alpha != _verblasst) return null;
      stand |= 1 << 15;
    }
    if (d.lowPicture != null) {
      if (d.cut > 0 && d.cut < 1) return null;
      if (d.cut >= 1) stand |= 1;
    }
    final tuer = d.door;
    if (tuer != null) {
      if (tuer.locked) {
        if (_openDoors.contains(Pt(d.x, d.y)) || _tuerenAuf.contains(Pt(d.x, d.y))) stand |= 2;
      } else {
        final t = _tueren[Pt(d.x, d.y)];
        if (t != null && t.tempo != 0) return null;
        stand |= ((t?.winkel ?? 0.32) * 100).round() << 2;
        if (_tuerenZu.contains(Pt(d.x, d.y))) stand |= 1 << 14;
      }
    }
    if (d.prop != null) {
      if (_dingGaenge[Pt(d.x, d.y)] case final g?) {
        if (g.grad > 0 && g.grad < 1) return null;
        stand |= (g.grad == 1 ? 1 << 12 : 0) | (g.aus ? 1 << 13 : 0);
      }
    }
    return stand;
  }

  /// Punkte der Wegspur, wenn die Szene den Detektiv selbst führt.
  List<Offset> get _szenenSpur {
    final weg = _wegzeichen?.laufWeg ?? const <Offset>[];
    return weg.isEmpty ? const [] : WahlZeichen.spurPunkte(Offset(_px, _py), weg);
  }

  /// Rechteck eines Kreises auf dem Boden mit Radius [r] in Kacheln.
  static Rect _bodenFeld(double x, double y, double r) =>
      Rect.fromCenter(center: Iso.toScreen(x, y), width: r * Iso.groundScale * 2, height: r * Iso.groundScale).inflate(4);

  /// Stellen, an denen [_renderGround] zeichnet, auf Wunsch nur, was dort bleibt ([ruht], auch wenn es pulst), oder nur, was
  /// von der Stelle kommt.
  Iterable<Rect> _bodenFelder(StaticScene scene, CaseView? cv, {bool? ruht}) sync* {
    final s = scene.scenario;
    // Weg und Marke des Tippens verschwinden unter den Füßen.
    final marke = ruht == true ? null : _tippMarke;
    if (marke != null) {
      yield _bodenFeld(marke.dx, marke.dy, 0.85);
      if (_tippWeg case final weg?) {
        final spur = WahlZeichen.spurPunkte(Offset(_px, _py), weg);
        for (final p in spur.skip(WahlZeichen.spurAb(spur))) {
          yield _bodenFeld(p.dx, p.dy, 0.1);
        }
      }
    }
    final spur = ruht == true ? const <Offset>[] : _szenenSpur;
    for (final p in spur.skip(WahlZeichen.spurAb(spur))) {
      yield _bodenFeld(p.dx, p.dy, 0.1);
    }
    if (ruht != true && _hinterher) {
      if (_verfolgung case final v?) yield _bodenFeld(v.x, v.y, 0.85);
    }
    for (final f in _schatten) {
      if (ruht != null && f.ruht != ruht) continue;
      for (final w in f.wuerfe) {
        yield* wurfFelder(f.x, f.y, w, f.breite);
      }
    }
    if (ruht == false) return;
    for (final id in _wahlSzene?.wahl.keys ?? const <String>[]) {
      if (_tracks['n:$id'] case final tr?) yield _bodenFeld(tr.x, tr.y, 0.65);
    }
    final vh = s.hotspotById[s.victim.hotspot];
    if (vh != null) yield _bodenFeld(vh.x + 0.5, vh.y + 0.5, 1);
    final deadIds = <String>{...?cv?.deadNpcs};
    for (final n in _world?.npcs ?? const <NpcView>[]) {
      if (!n.alive || deadIds.contains(n.id)) {
        final tr = _tracks['n:${n.id}'];
        yield _bodenFeld(tr?.x ?? n.x, tr?.y ?? n.y, 1);
        deadIds.remove(n.id);
      }
    }
    for (final id in deadIds) {
      final sus = s.suspectById[id];
      final tr = _tracks['n:$id'];
      if (sus != null) yield _bodenFeld(tr?.x ?? sus.x + 0.5, tr?.y ?? sus.y + 0.5, 1);
    }
    for (final d in _world?.detectives ?? const <DetectiveView>[]) {
      if (d.life != LifeState.downed) continue;
      final isMe = d.id == session.playerId;
      final tr = _tracks['d:${d.id}'];
      yield _bodenFeld(isMe ? _px : (tr?.x ?? d.x), isMe ? _py : (tr?.y ?? d.y), 1);
    }
    for (final it in cv?.items ?? const <ItemView>[]) {
      if (it.type == 'trace') yield _bodenFeld(it.x, it.y, 0.6);
    }
    final tp = _targetPos;
    if (tp != null) yield _bodenFeld(tp.dx, tp.dy, 0.75);
    if (_gezeigterFuss case final p?) yield _bodenFeld(p.dx, p.dy, 0.6);
  }

  /// Absenken und Verblassen der Wände, bevor gezeichnet wird.
  /// Deckkraft hoher Dinge, hinter denen der Detektiv steht.
  static const _verblasst = 0.32;

  /// Stellen rings um den Detektiv, die kein Haus verdecken soll.
  static final _umkreis = [
    for (final r in const [3.0, 5.5])
      for (var i = 0; i < 8; i++) (math.cos(i * math.pi / 4) * r, math.sin(i * math.pi / 4) * r),
  ];

  void _blendeObjekte(StaticScene scene, Rect cull) {
    // Verdeckungsrechteck des eigenen Spielers
    Rect? meRect;
    double meDepth = 0;
    if (_hasPos) {
      final o = Iso.toScreen(_px, _py);
      meRect = Rect.fromLTRB(o.dx - 13, o.dy - 58, o.dx + 13, o.dy + 2);
      meDepth = _px + _py;
    }
    final fade = math.min(1.0, _lastDt * 10);
    final cutK = math.min(1.0, _lastDt * 7);
    final room = _playerRoom;
    // Häuser geben den Blick frei, wenn jemand Wichtiges dahinter steht.
    final wichtig = scene.map.bauten.isEmpty
        ? const <Offset>[]
        : [
            if (_hasPos) ...[
              Offset(_px, _py),
              // Auch die Straße ringsum: Wohin man als Nächstes geht, soll man sehen.
              for (final (dx, dy) in _umkreis)
                if (_grid?.walkable((_px + dx).floor(), (_py + dy).floor()) ?? false) Offset(_px + dx, _py + dy),
            ],
            if (session case final SzenenHausblick s) ...s.hinterHaeusern,
          ];
    final frei = {
      for (final h in {for (final d in scene.drawables) ?d.haus})
        if (wichtig.any((p) => h.verdeckt(p.dx, p.dy))) h,
    };
    // Ein Haus besteht aus Scheiben und senkt sich im Ganzen. Zählte jede Scheibe für sich, stünde
    // am Bildrand die eine Hälfte noch da, während die andere schon weg ist.
    final haeuser = {
      for (final d in scene.drawables)
        if (d.haus case final h? when d.bounds.overlaps(cull)) h,
    };
    for (final d in scene.drawables) {
      // Außerhalb des Bildes gleich fertig: Bliebe eine Wand auf halbem Weg stehen, würde das
      // Bildstück, in das sie ragt, nie wieder neu gemalt ([_standVon]).
      final zuSehen = d.haus != null ? haeuser.contains(d.haus) : d.bounds.overlaps(cull);
      if (d.lowPicture != null) {
        final want = (d.haus != null ? frei.contains(d.haus) : room != null && d.backRooms.contains(room)) ? 1.0 : 0.0;
        d.cut += (want - d.cut) * cutK;
        if (!zuSehen || (d.cut - want).abs() < 0.01) d.cut = want;
      }
      if (!zuSehen) {
        d.alpha = 1;
        continue;
      }
      var targetAlpha = 1.0;
      if (d.tall && d.cut < 0.5 && meRect != null && d.depth > meDepth + 0.05 && d.occludes(meRect)) targetAlpha = _verblasst;
      // Auf einem Foto steht nichts halb durchsichtig da.
      if (_strasse?.nurBild ?? false) d.alpha = targetAlpha = 1;
      d.alpha += (targetAlpha - d.alpha) * fade;
      if ((d.alpha - targetAlpha).abs() < 0.01) d.alpha = targetAlpha;
    }
  }

  /// Wie weit jede Scheibe der Häuser gesenkt ist, je Haus alle Werte.
  @visibleForTesting
  Iterable<Set<double>> get haeuserGesenkt {
    final je = <Object, Set<double>>{};
    for (final d in _scene?.drawables ?? const <StaticDrawable>[]) {
      if (d.haus case final h?) (je[h] ??= {}).add(d.cut);
    }
    return je.values;
  }

  /// Kommen viele Leute oder gehen sie, stehen sie ab jetzt am Ort. Auf wessen Stuhl man sich selbst setzt, der steht auf.
  void _stelleMenge(StaticScene scene) {
    final soll = session is SzenenMenge ? (session as SzenenMenge).menge : const <Mensch>[];
    if (!identical(soll, scene.menge)) {
      final felder = scene.setzeMenge(soll);
      _standbild?.anderes(felder);
    }
    for (final d in scene.leute) {
      d.fort = (_px - d.mensch!.x).abs() < 0.5 && (_py - d.mensch!.y).abs() < 0.5;
    }
  }

  /// Alles, was sich zwischen den stehenden Objekten bewegt, mit Tiefe und Feld.
  List<_Ding> _bewegteDinge(Canvas c, StaticScene scene, CaseView? cv, Rect cull) {
    final s = scene.scenario;
    final w = _world;
    final items = <_Ding>[];
    _schatten.clear();
    _atmende.clear();
    // Figur samt Fußschatten; mit [weit] auch Ring, ausgestreckte Arme und Wellen
    Rect figur(Offset o, {bool weit = true}) => weit ? Rect.fromLTRB(o.dx - 36, o.dy - 80, o.dx + 36, o.dy + 14) : Rect.fromLTRB(o.dx - 24, o.dy - 80, o.dx + 24, o.dy + 10);
    Rect zeichen(Offset o) => Rect.fromCircle(center: o, radius: 26);
    // Im Browser wird, wer nur dasteht, nicht in jedem Bild neu gemalt.
    final sparen = Schonung.an && _foto == null;
    if (sparen) _standfiguren.beginne(c, _anlauf.zeichnet, geht: _unterwegs);
    _ruhende.clear();
    _regsame.clear();
    // Was nur funkelt oder pulst, darf in einem aufgehobenen Feld liegen.
    void Function(Canvas c) ruht(void Function(Canvas c) malen, {Object? stand, String? wer, double blick = 0}) {
      _ruhende[malen] = (stand: stand, wer: wer, blick: blick);
      return malen;
    }

    // Wer sich regt, liegt im Browser oben auf dem fertigen Bild. Was ruht, kommt aus einem aufgehobenen Bild.
    void Function(Canvas c) regt(Offset fuss, void Function(Canvas c) malen, {bool alsBild = false, bool trocken = true}) {
      if (sparen && trocken) _regsame[malen] = (fuss: fuss, alsBild: alsBild || _ruhende.containsKey(malen));
      return malen;
    }

    void Function(Canvas c) steht(String id, Offset o, Rect feld, {required bool ruhig, bool starr = false, required double blick, required Object stand, required void Function(Canvas c) malen}) {
      if (!sparen || !ruhig) return malen;
      void zeige(Canvas c) => _standfiguren.zeige(c, id, o, feld, starr: starr, stand: stand, blick: blick, malen: malen);
      return ruht(zeige, stand: stand, wer: id, blick: blick);
    }

    // Wer in vollem Schritt geht, wiederholt sich. In der Sonne bekommt er eine andere Farbe.
    void Function(Canvas c)? geht(String id, Offset o, Rect feld, {required bool ruhig, required double move, required double walk, required double blick, required Object stand, required void Function(Canvas c, double walk) malen}) =>
        sparen && ruhig && move > 0.97 ? regt(o, (c) => _standfiguren.gehe(c, id, o, feld, walk: walk, blick: blick, stand: (stand, _fig.farbe?.call(o)), malen: malen), alsBild: true) : null;
    // Hotspots
    for (final e in cv?.hotspots.entries ?? const <MapEntry<String, String>>[]) {
      final h = s.hotspotById[e.key];
      if (h == null) continue;
      if (_nebelSicht(h.x + 0.5, h.y + 0.5) < 0.5) continue;
      if (_wahlSzene case final wahl?) {
        // Der Anstecker der Wahl liegt über dem Licht ([_zeichneWahl]).
        if (wahl.wahl.containsKey(e.key)) continue;
        if (e.value == HotspotState.searched) {
          final platz = _tafelPlatz(scene, h.x, h.y);
          final o = Iso.toScreen(platz.ort.dx, platz.ort.dy, platz.z);
          if (!cull.contains(o)) continue;
          final a = _ausgang;
          final neu = a != null && a.gelungen && !_ruhigeZeichen && (a.ort - Offset(h.x + 0.5, h.y + 0.5)).distance < 0.1;
          items.add((
            tiefe: platz.ort.dx + platz.ort.dy + (platz.z > 0 ? 0.02 : 0),
            rang: 1,
            feld: Rect.fromLTRB(o.dx - 9, o.dy - 17, o.dx + 12, o.dy + 5),
            malen: (c) => WahlZeichen.tafel(c, o, auftritt: neu ? ((_ausgangT - 0.25) / 0.4).clamp(0.0, 1.0) : 1),
          ));
          continue;
        }
      }
      final prop = scene.propAt[Pt(h.x, h.y)];
      final z = prop != null ? PropPainter.topZ(prop.prop!) + 0.22 : 0.42;
      final o = Iso.toScreen(h.x + 0.5, h.y + 0.5, z);
      if (!cull.contains(o)) continue;
      final seed = h.id.hashCode % 13;
      items.add((
        tiefe: h.x + h.y + 1.0 + (prop != null ? 0.01 : 0),
        rang: 1,
        feld: zeichen(o),
        malen: ruht((c) => _markers!.hotspot(c, o, e.value, h.kind, _time, seed)),
      ));
    }
    // Was von selbst läuft oder fließt: Laufband, Schokoladenbrunnen
    if (_fuehrung?.bewegungReduziert != true) {
      for (final (:d, :anfang, :ende) in scene.bewegte) {
        if (!d.bounds.overlaps(cull) || _nebelSicht(d.x + 0.5, d.y + 0.5) < 0.3) continue;
        items.add((
          tiefe: d.depth + 0.005,
          rang: 1,
          feld: d.bounds,
          malen: ruht((c) => scene.propPainter.paintBewegt(c, d.prop!, _time, east: d.east, anfang: anfang, ende: ende)),
        ));
      }
    }
    // Freiwillige Funkelstellen der Szene (offene Abstecher): kühles Funkeln,
    // damit sie nicht mit den goldenen Hotspots der Entscheidung verwechselt werden.
    final glanz = session is SzenenGlanz ? (session as SzenenGlanz).glanzpunkte : const <SzenenGlanzPunkt>[];
    for (final g in glanz) {
      if (_nebelSicht(g.x, g.y) < 0.5) continue;
      final o = Iso.toScreen(g.x, g.y, 0.42);
      if (!cull.contains(o)) continue;
      final seed = g.id.hashCode % 13;
      items.add((
        tiefe: g.x + g.y + 1.0,
        rang: 1,
        feld: zeichen(o),
        malen: ruht((c) => _markers!.hotspot(c, o, 'fresh', 'lab', _time, seed)),
      ));
    }
    // Items (Spuren: nur der Rauchfaden steht im Raum)
    for (final it in cv?.items ?? const <ItemView>[]) {
      if (it.type == 'trace') {
        final o = Iso.toScreen(it.x, it.y);
        if (cull.contains(o)) {
          items.add((
            tiefe: it.x + it.y,
            rang: 1,
            feld: Rect.fromLTRB(o.dx - 12, o.dy - 36, o.dx + 12, o.dy + 2),
            malen: ruht((c) => _markers!.traceSmoke(c, it.x, it.y, _time, it.id.hashCode % 7)),
          ));
        }
        continue;
      }
      final o = Iso.toScreen(it.x, it.y);
      if (!cull.contains(o)) continue;
      final seed = it.id.hashCode % 11;
      items.add((
        tiefe: it.x + it.y,
        rang: 1,
        feld: zeichen(o.translate(0, -12)),
        malen: ruht((c) => _markers!.item(c, o, it.type, _time, seed)),
      ));
    }
    // NPCs
    final deadIds = <String>{...?cv?.deadNpcs};
    final zurWahl = _wahlSzene?.wahl;
    for (final n in w?.npcs ?? const <NpcView>[]) {
      if (!n.alive || deadIds.contains(n.id)) continue;
      final sus = s.suspectById[n.id];
      final tr = _tracks['n:${n.id}'];
      if (tr == null) continue;
      final o = Iso.toScreen(tr.x, tr.y);
      if (!cull.contains(o)) continue;
      // Wer zur Wahl steht, ist auch im dunklen Raum zu ahnen: Sonst schwebt sein Zeichen über leerem Boden.
      if (_nebelSicht(tr.x, tr.y) < 0.02 && !(zurWahl?.containsKey(n.id) ?? false)) continue;
      final deutlich = _strasse?.sichtbarkeit(n.id) ?? 1;
      if (deutlich < 0.03) continue;
      final traegt = Last.values.asNameMap()[_strasse?.traegt(n.id) ?? _spiel?.haelt(n.id)];
      final look = FigureLook.fromLook(_garderobe?.traegtJetzt(n.id) ?? sus?.look ?? const LookDef());
      final ruhe = _ext?.ruheAnimation == true && (tr.move < 0.3 || _strasse?.tutGerade(n.id) == 'tanz') ? _time * (1.1 + (n.id.hashCode % 7) * 0.08) + n.id.hashCode % 13 : 0.0;
      final (tat, grad, tz, rede) = ruhe == 0 ? (Taetigkeit.keine, 0.0, 0.0, 0.0) : _npcTaetigkeit(n.id, tr.x, tr.y, tr.move);
      final blick = tat == Taetigkeit.umsehen ? tr.facing + math.sin(tz * 0.6) * 0.7 * grad : tr.facing;
      // Wer schwimmt, zieht seine Bahnen durch das ganze Becken, und nur der Kopf schaut heraus.
      if (tat == Taetigkeit.schwimmen) {
        if (scene.becken.where((b) => b.tiefe(tr.x, tr.y) > 0).firstOrNull?.bahn(_time) case (:final ort, blick: final wohin, :final zug)?) {
          final p = Iso.toScreen(ort.dx, ort.dy);
          items.add((
            tiefe: ort.dx + ort.dy,
            rang: 2,
            feld: Rect.fromLTRB(p.dx - 52, p.dy - 44, p.dx + 52, p.dy + 36),
            malen: (c) => Becken.schwimmt(c, p, wohin, zug, _time, () => _fig.standing(c, p, look, facing: wohin, shadow: false)),
          ));
          continue;
        }
      }
      final liegt = _haltungen[n.id]?.liegt ?? 0;
      if (liegt < 0.5) _merkeSchatten(scene, 'n:${n.id}', tr.x, tr.y, look, blick, ruht: tr.move < 0.02);
      final platz = tr.move < 0.3 && liegt == 0 ? scene.sitzplatz(tr.x, tr.y) : null;
      final haltung = _haltungen[n.id], ruhig = tr.move < 0.02 && rede == 0 && deutlich == 1 && (liegt == 0 || liegt == 1);
      final stand = (tat, traegt, haltung?.geduckt, haltung?.liegt, platz);
      if (platz != null) {
        final sitz = platz.sitz!;
        final feld = figur(o).expandToInclude(platz.feld);
        items.add((
          tiefe: platz.depth + 0.01,
          rang: 2,
          feld: feld,
          malen: steht(n.id, o, feld, ruhig: ruhig, blick: tr.facing, stand: stand, malen: (c) => _aufSitz(c, scene, platz, (teil) => _fig.standing(c, o + sitz.versatz, look, facing: sitz.blick, kopf: tr.facing, sitz: sitz.hoehe, teil: teil, shadow: false, ruhe: ruhe,
              taetigkeit: tat, taetigkeitsGrad: grad, taetigkeitsZeit: tz, rede: rede, traegt: traegt))),
        ));
        continue;
      }
      final sitzt = tr.move < 0.3 && liegt == 0 ? _spiel?.sitzt(n.id) : null;
      if (sitzt != null) {
        final auf = Sitzgelegenheit.values.byName(sitzt.auf);
        final feld = figur(o).inflate(12);
        items.add((
          tiefe: tr.x + tr.y,
          rang: 2,
          feld: feld,
          malen: steht(n.id, o, feld, ruhig: ruhig, blick: tr.facing, stand: (stand, auf), malen: (c) {
            auf.male(c, o, scene.propPainter, east: math.cos(sitzt.blick).abs() > 0.5);
            _fig.standing(c, o, look, facing: sitzt.blick, kopf: tr.facing, sitz: auf.hoehe, shadow: auf == Sitzgelegenheit.boden, ruhe: ruhe, taetigkeit: tat, taetigkeitsGrad: grad, taetigkeitsZeit: tz, rede: rede, traegt: traegt);
          }),
        ));
        continue;
      }
      final feld = figur(o, weit: scene.wassertiefe(tr.x, tr.y) > 0), ganz = liegt > 0 ? feld.inflate(26) : feld;
      items.add((
        tiefe: tr.x + tr.y,
        rang: 2,
        feld: ganz,
        malen: geht(n.id, o, ganz, ruhig: tat == Taetigkeit.keine && ruhe == 0 && deutlich == 1 && liegt == 0 && (haltung?.geduckt ?? 0) == 0 && scene.wassertiefe(tr.x, tr.y) == 0, move: tr.move, walk: tr.walk, blick: blick, stand: stand,
                malen: (c, walk) => _fig.standing(c, o, look, facing: blick, walk: walk, moveAmt: 1, handlungsZeit: -1, traegt: traegt)) ??
            regt(o, trocken: scene.wassertiefe(tr.x, tr.y) == 0, steht(n.id, o, ganz, ruhig: ruhig, blick: tr.facing, stand: stand, malen: (c) {
          if (deutlich < 1) c.saveLayer(feld.inflate(26), Paint()..color = Color.fromRGBO(0, 0, 0, deutlich));
          final zugedeckt = liegt > 0.5 && tat == Taetigkeit.schlafen;
          if (zugedeckt) RuhestattMaler.schatten(c, o);
          Becken.waten(c, o, scene.wassertiefe(tr.x, tr.y), _time, () => _inHaltung(c, n.id, o, (hocke) {
                _fig.standing(c, o, look,
                    shadow: !zugedeckt, hocke: hocke, facing: zugedeckt ? math.pi / 4 : blick, walk: tr.walk, moveAmt: tat == Taetigkeit.tanz ? math.min(0.28, tr.move) : tr.move, ruhe: ruhe, taetigkeit: tat, taetigkeitsGrad: grad, taetigkeitsZeit: tz, rede: rede, traegt: traegt);
                if (zugedeckt) RuhestattMaler.zudecken(c, o, fnv32(n.id), _time, klein: look.build == 'child');
              }));
          if (deutlich < 1) c.restore();
        })),
      ));
    }
    // Wer nicht mehr aufsteht. In der Rückblende geht das Opfer noch umher.
    for (final n in w?.npcs ?? const <NpcView>[]) {
      final r = _ruhestatt(n);
      final sus = r == null ? null : s.suspectById[n.id];
      if (r == null || sus == null || _nebelSicht(r.x, r.y) < 0.02) continue;
      final (:feld, :tiefe) = RuhestattMaler.lage(scene, r);
      if (!cull.overlaps(feld)) continue;
      items.add((
        tiefe: tiefe,
        rang: 2,
        feld: feld,
        malen: (c) => RuhestattMaler.male(c, _fig, scene, r, FigureLook.fromLook(sus.look), moebel: (d) => _drawStatic(c, d, scene)),
      ));
    }
    // Detektive
    final spiegel = _spiegelIn(scene);
    for (final d in w?.detectives ?? const <DetectiveView>[]) {
      if (d.life == LifeState.downed) continue;
      final isMe = d.id == session.playerId;
      if (d.hidden && !isMe) continue;
      final tr = _tracks['d:${d.id}'];
      if (!isMe && tr == null) continue;
      if (isMe && (_ext?.kamera != null || session is SzenenBuehne || (_strasse?.nurBild ?? false)) && _foto == null) continue;
      final x = isMe ? _px : tr!.x, y = isMe ? _py : tr!.y;
      final o = Iso.toScreen(x, y);
      if (!cull.contains(o)) continue;
      final eigenesAussehen = isMe ? _ext?.detektivAussehen : (session is SzenenMitspieler ? (session as SzenenMitspieler).aussehenVon(d.id) : null);
      final look = eigenesAussehen != null ? FigureLook.fromLook(eigenesAussehen) : FigureLook.detective(d.coat, d.hat, d.id);
      final facing = isMe ? _pf : tr!.facing;
      final walk = isMe ? _walk : tr!.walk;
      final move = isMe ? _moveAmt : tr!.move;
      final ghost = d.life == LifeState.ghost;
      if (!ghost && !d.hidden) _merkeSchatten(scene, 'd:${d.id}', x, y, look, facing, ruht: move < 0.02);
      for (final sp in ghost || d.hidden ? const <StaticDrawable>[] : spiegel) {
        if (!sp.bounds.overlaps(cull)) continue;
        final b = Spiegelglas.bild(sp.prop!, east: sp.east, x: x, y: y, blick: facing);
        if (b == null) continue;
        void imGlas(Canvas c) => Spiegelglas.male(c, b, (c) => _fig.standing(c, Offset.zero, look, facing: b.blick, walk: walk, moveAmt: move, shadow: false, ruhe: _ruhigeZeichen ? 0 : _time));
        items.add((
          tiefe: sp.depth + 0.004,
          rang: 1,
          feld: b.glas.getBounds(),
          malen: move < 0.02 ? ruht(imGlas) : imGlas,
        ));
      }
      // Auf ein Möbel kommt man nur, wenn die Sitzung einen hinsetzt (Dein Büro).
      final platz = move < 0.3 && !ghost && !d.hidden && _foto == null ? scene.sitzplatz(x, y) : null;
      if (platz != null) {
        final sitz = platz.sitz!;
        // Der Kopf dreht sich mit, aber nicht ganz herum.
        final kopf = sitz.blick + (_lerpAngle(sitz.blick, facing, 1) - sitz.blick).clamp(-1.3, 1.3);
        items.add((
          tiefe: platz.depth + 0.01,
          rang: 2,
          feld: figur(o).expandToInclude(platz.feld),
          malen: (c) => _aufSitz(c, scene, platz, (teil) => _fig.standing(c, o + sitz.versatz, look, facing: sitz.blick, kopf: kopf, sitz: sitz.hoehe, teil: teil, shadow: false, ruhe: _ruhigeZeichen ? 0 : _time)),
        ));
        continue;
      }
      final feld = ghost ? figur(o).inflate(8) : figur(o), tief = ghost ? 0.0 : scene.wassertiefe(x, y);
      items.add((
        // Genau auf einer Höhe mit jemandem steht die eigene Figur vorn. Sonst flackerte das beim Gehen.
        tiefe: x + y + (isMe ? 0.003 : 0),
        rang: 2,
        feld: feld,
        // Die eigene Figur atmet nicht: Solange sie steht und nichts tut, ändert sich an ihr gar nichts.
        malen: geht(isMe ? 'ich' : 'd:${d.id}', o, feld, ruhig: tief == 0 && !ghost && !d.hidden && (!isMe || _tutNichts && (_geduckt == 0 || _geduckt == 1)), move: move, walk: walk, blick: facing, stand: (d.coat, d.hat, eigenesAussehen, isMe ? _geduckt : 0),
                malen: (c, walk) => _drawDetective(c, o, look, facing, walk, 1, ghost: false, hidden: false, isMe: isMe, hocke: isMe ? _geduckt : 0, augenOffen: true)) ??
            regt(o, trocken: tief == 0 && !ghost && !d.hidden, steht('ich', o, feld, ruhig: isMe && move < 0.02 && tief == 0 && !ghost && !d.hidden && _tutNichts, starr: true, blick: facing, stand: (d.coat, d.hat, eigenesAussehen, _geduckt),
            malen: (c) => Becken.waten(c, o, tief, _time, () => _drawDetective(c, o, look, facing, walk, move, ghost: ghost, hidden: d.hidden, isMe: isMe, hocke: isMe && !ghost ? _geduckt : 0)))),
      ));
    }
    // Tiere und Kleinkram
    for (final k in _kleines) {
      final o = Iso.toScreen(k.x, k.y);
      if (k.bis case (final bx, final by, _)) {
        final feld = Kleintiere.feld(o, k);
        if (cull.overlaps(feld)) items.add((tiefe: math.max(k.x + k.y, bx + by), rang: 2, feld: feld, malen: regt(o, (c) => Kleintiere.male(c, o, k, _ruhigeZeichen ? 0 : _time))));
        continue;
      }
      if (!cull.contains(o)) continue;
      final tiefe = switch (k.stuetze) { null => k.x + k.y, (final x, final y) => math.max(k.x + k.y, x + y + 1.02) };
      if (k.art != 'stelle') items.add((tiefe: tiefe, rang: 2, feld: Kleintiere.feld(o, k), malen: regt(o, (c) => Kleintiere.male(c, o, k, _ruhigeZeichen ? 0 : _time))));
      if (k.funkelt && !(_strasse?.nurBild ?? false)) {
        final p = Iso.toScreen(k.x, k.y, k.z + 0.5);
        items.add((tiefe: k.x + k.y + 0.02, rang: 1, feld: zeichen(p), malen: ruht((c) => _markers!.hotspot(c, p, 'fresh', 'lab', _time, k.id.hashCode % 13))));
      }
    }
    // Was nach einer Berührung durch die Luft fliegt
    for (final r in session is SzenenRegungen && !_ruhigeZeichen ? (session as SzenenRegungen).regungen : const <Regung>[]) {
      final t = _time - (_regungAb[r.nr] ?? _time), prop = scene.propAt[Pt(r.x, r.y)]?.prop;
      if (t < 0 || t >= r.art.dauer) continue;
      final o = Iso.toScreen(r.x + 0.5, r.y + 0.5), hoch = prop == null ? 0.0 : math.min(PropPainter.topZ(prop), 2.2) * Iso.unitZ;
      final feld = RegungsMaler.feld(o, hoch);
      if (cull.overlaps(feld)) items.add((tiefe: r.x + r.y + 1.6, rang: 2, feld: feld, malen: (c) => RegungsMaler.male(c, o, hoch, r.art, t, r.nr * 31 + r.x)));
    }
    // Schatten
    final sh = w?.shadow;
    final st = _tracks['shadow'];
    if (sh != null && st != null) {
      final o = Iso.toScreen(st.x, st.y);
      if (cull.contains(o)) {
        final alpha = sh.mode == 'flee' ? 0.3 + 0.15 * math.sin(_time * 9) : 1.0;
        items.add((
          tiefe: st.x + st.y,
          rang: 2,
          feld: _smoke.fold(figur(o).inflate(12), (r, q) => r.expandToInclude(Rect.fromCircle(center: Offset(q.x, q.y), radius: q.r))),
          malen: (c) {
            _drawSmoke(c, alpha);
            _fig.shadowFigure(c, o, _time, facing: st.facing, mode: sh.mode, alpha: alpha);
          },
        ));
      }
    }
    return items;
  }

  /// Steht die eigene Figur einfach nur da?
  bool get _tutNichts =>
      _fuehrung?.figurenPose == null && _ausgang == null && _time >= _zugriffBis && _strasse?.detektivTut == null && !_tutSeit.containsKey('detektiv');

  /// Schatten der Figuren im letzten Bild: Ort, halbe Breite und Würfe.
  final List<({double x, double y, double breite, List<Wurf> wuerfe, bool ruht})> _schatten = [];

  /// Raum, dessen Lampen eine Figur gerade beleuchten, und wie weit ihr
  /// Schatten eingeblendet ist: An der Tür wechselt er weich.
  final Map<String, ({String? raum, double grad})> _schattenRaum = {};

  /// Lampen je Raum (feste Requisiten), einmal je Szene gesammelt und neu,
  /// sobald eine an- oder ausgeht.
  Map<String?, List<Lampe>>? _lampenJeRaum;
  StaticScene? _lampenSzene;

  List<Lampe> _lampenIn(StaticScene scene, String? raum) {
    if (_lampenJeRaum == null || !identical(_lampenSzene, scene)) {
      _lampenSzene = scene;
      final je = _lampenJeRaum = {};
      for (final p in scene.lightProps) {
        final l = scene.propPainter.light(p);
        if (l != null && _dingGaenge[Pt(p.x, p.y)]?.aus != true) (je[scene.map.roomAt(p.x, p.y)?.id] ??= []).add(Lampe(p.x + 0.5, p.y + 0.5, l.radius));
      }
    }
    final fest = _lampenJeRaum![raum] ?? const <Lampe>[];
    final sz = _ext?.licht;
    if (sz == null || sz.tag || sz.punkte.isEmpty) return fest;
    return [
      ...fest,
      for (final p in sz.punkte)
        if (scene.map.roomAt(p.x.floor(), p.y.floor())?.id == raum) Lampe(p.x, p.y, p.radius * 0.7),
    ];
  }

  /// Merkt den Schatten einer Figur bei ([x], [y]) vor; gezeichnet wird er mit
  /// dem Boden, also unter allen Möbeln.
  void _merkeSchatten(StaticScene scene, String id, double x, double y, FigureLook look, double blick, {required bool ruht}) {
    final hier = scene.map.roomAt(x.floor(), y.floor());
    if (scene.scenario.theme.verschneit && (hier?.outdoor ?? false)) {
      _atmende.add((x: x, y: y, blick: blick, takt: fnv32(id)));
    }
    var z = _schattenRaum[id] ?? (raum: hier?.id, grad: 1.0);
    // Türen gehören keinem Raum: Dort gilt der letzte Raum weiter.
    final wechselt = hier != null && hier.id != z.raum;
    final grad = (z.grad + (wechselt ? -6 : 6) * _lastDt).clamp(0.0, 1.0);
    z = _schattenRaum[id] = wechselt && grad <= 0 ? (raum: hier.id, grad: 0.0) : (raum: z.raum, grad: grad);
    if (z.grad <= 0 || scene.wassertiefe(x, y) > 0.1) return;
    final (breit, hoch) = FigurePainter.buildScale(look.build);
    final hoehe = 1.3 * hoch;
    final draussen = hier?.outdoor ?? false;
    final tag = _ext?.licht?.tag ?? _phase != Phase.night;
    final sonne = _ext?.licht?.tag ?? false;
    final wurf = [
      if (draussen && sonne) sonnenWurf(hoehe) else ...[
        if (draussen) mondWurf(hoehe),
        ...wuerfe(x, y, hoehe, _lampenIn(scene, z.raum)),
      ],
    ];
    if (wurf.isEmpty) return;
    final k = z.grad * (tag && !sonne ? 0.65 : 1.0);
    _schatten.add((
      x: x,
      y: y,
      breite: 0.2 * breit,
      wuerfe: [for (final w in wurf) (dx: w.dx, dy: w.dy, laenge: w.laenge, kraft: w.kraft * k)],
      ruht: ruht && (grad == 0 || grad == 1),
    ));
  }

  static final Paint _bogenWeich = Paint()..filterQuality = FilterQuality.medium, _bogenGenau = Paint()..filterQuality = FilterQuality.low;
  static Paint get _bogenPaint => Schonung.an ? _bogenGenau : _bogenWeich;

  /// Bild eines statischen Objekts: vom Bildbogen, sonst als Picture.
  void _statischesBild(Canvas c, StaticDrawable d, {bool tief = false, bool offen = false, bool aus = false}) {
    if (aus) {
      c.saveLayer(d.bounds, Paint()..colorFilter = _ohneLicht);
      _statischesBild(c, d, tief: tief, offen: offen);
      c.restore();
      return;
    }
    if (offen && d.offenPicture != null) {
      c.drawPicture(d.offenPicture!);
      return;
    }
    final b = tief ? d.lowBild : d.bild;
    if (b != null) {
      b.seite?.benutzt = _scene?.runde ?? 0;
      c.drawImageRect(b.bogen, b.quelle, b.ziel ?? d.bounds, _bogenPaint);
      return;
    }
    if (Schonung.an) _scene?.wuensche(d, tief: tief);
    final p = tief ? d.lowPicture : d.picture;
    if (p != null) c.drawPicture(p);
  }

  /// Eine ausgeschaltete Lampe: dunkler und fast ohne Farbe.
  static const _ohneLicht = ColorFilter.matrix([
    0.42, 0.14, 0.05, 0, 0, //
    0.10, 0.44, 0.05, 0, 0,
    0.10, 0.14, 0.40, 0, 4,
    0, 0, 0, 1, 0,
  ]);

  /// [ruhig]: fürs Standbild, ohne alles, was sich regt. Verblasst wird dort nur im Browser.
  void _drawStatic(Canvas c, StaticDrawable d, StaticScene scene, {bool ruhig = false}) {
    if (d.picture == null || d.fort) return;
    final faded = (!ruhig || Schonung.an) && d.alpha < 0.99;
    if (faded) {
      c.saveLayer(d.feld, Paint()..color = Color.fromRGBO(0, 0, 0, d.alpha));
    }
    // Verschlossen: Das Ding wackelt, wenn jemand daran rüttelt.
    final ruck = _schwingt(d) ? 0.0 : _ruettelnBei(d.x, d.y);
    if (ruck != 0) {
      c.save();
      c.translate(ruck * 0.9, 0);
    }
    final gang = d.prop == null ? null : _dingGaenge[Pt(d.x, d.y)];
    final low = d.lowPicture;
    if (low != null && d.cut > 0.01) {
      _statischesBild(c, d, tief: true);
      if (d.cut < 0.99) {
        c.saveLayer(d.bounds, Paint()..color = Color.fromRGBO(0, 0, 0, 1 - d.cut));
        _statischesBild(c, d);
        c.restore();
      }
    } else {
      _statischesBild(c, d, offen: gang != null && gang.grad > 0, aus: gang?.aus ?? false);
    }
    final p = d.prop;
    if (gang != null && gang.grad > 0) {
      (_oeffnung ??= DingOeffnung(_pal, kulisse: scene.scenario.theme.backdrop)).male(c, p!, _sanft(gang.grad), east: d.east);
    }
    if (p != null && gang?.aus != true && PropPainter.regung(p) != null && !(ruhig && PropPainter.bewegtesFeld(p) != null)) {
      scene.propPainter.paintDynamic(c, p, _time, east: d.east, night: _phase == Phase.night ? 1 : 0);
    }
    final tuer = d.door;
    if (tuer != null && _schwingt(d)) {
      final hoch = tuer.tall ? kDoorTop : 0.6;
      final hoehe = hoch + (0.55 - hoch) * d.cut.clamp(0.0, 1.0);
      scene.wallPainter.paintDoorLeaf(c, tuer, (_tueren[Pt(d.x, d.y)]?.winkel ?? 0.32) + _ruettelnBei(d.x, d.y).abs() * 0.05, hoehe, schloss: _tuerenZu.contains(Pt(d.x, d.y)));
    }
    if (ruck != 0) c.restore();
    if (faded) c.restore();
  }

  /// Jemand sitzt auf [platz]. [male] malt die Figur oder nur einen Teil davon.
  void _aufSitz(Canvas c, StaticScene scene, StaticDrawable platz, void Function(SitzTeil teil) male) {
    final sitz = platz.sitz!;
    if (!sitz.davor) return male(SitzTeil.ganz);
    // Die Lehne steht vor der Figur: erst die Beine, dann das Möbel, dann der Rest.
    male(SitzTeil.beine);
    _drawStatic(c, platz, scene);
    male(SitzTeil.rumpf);
    c.save();
    c.clipPath(sitz.lehne(platz.x, platz.y));
    _drawStatic(c, platz, scene);
    c.restore();
  }

  void _drawDetective(
    Canvas c,
    Offset o,
    FigureLook look,
    double facing,
    double walk,
    double move, {
    required bool ghost,
    required bool hidden,
    required bool isMe,
    double hocke = 0,
    bool augenOffen = false,
  }) {
    if (isMe && !ghost && !hidden && _foto == null) {
      // dezenter Ring unter dem eigenen Detektiv
      c.save();
      c.translate(o.dx, o.dy);
      Iso.applyGround(c);
      c.drawCircle(
        Offset.zero,
        0.36,
        Paint()
          ..color = withAlpha(_pal.accent, 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.035,
      );
      c.restore();
    }
    if (ghost) {
      final float = math.sin(_time * 2.2) * 3 - 6;
      final rect = Rect.fromLTRB(o.dx - 30, o.dy - 90, o.dx + 30, o.dy + 10);
      c.saveLayer(
        rect,
        Paint()
          ..colorFilter = const ColorFilter.matrix([
            0.25, 0.25, 0.25, 0, 30, //
            0.3, 0.3, 0.3, 0, 50,
            0.35, 0.35, 0.35, 0, 90,
            0, 0, 0, 0.5, 0,
          ]),
      );
      c.drawCircle(
        o.translate(0, -30 + float),
        26,
        Paint()
          ..shader = Gradient.radial(o.translate(0, -30 + float), 26, [
            const Color(0x557FA8FF),
            const Color(0x007FA8FF),
          ]),
      );
      _fig.standing(c, o.translate(0, float), look, facing: facing, walk: walk, moveAmt: move * 0.3, ghost: true);
      c.restore();
      return;
    }
    if (hidden) {
      final rect = Rect.fromLTRB(o.dx - 30, o.dy - 80, o.dx + 30, o.dy + 10);
      c.saveLayer(rect, Paint()..color = const Color.fromRGBO(0, 0, 0, 0.32));
      _fig.standing(c, o, look, facing: facing, walk: walk, moveAmt: 0, hocke: hocke);
      c.restore();
      return;
    }
    final pose = isMe ? _fuehrung?.figurenPose : null;
    // Nach einem Fund: die Lupe hoch, zur Tischrunde gedreht.
    final jubel = isMe && pose == null && !_ruhigeZeichen && _ausgang?.gelungen == true
        ? math.min(_ausgangT / 0.2, (WahlZeichen.fundDauer - _ausgangT) / 0.35).clamp(0.0, 1.0) * (1 - move)
        : 0.0;
    if (_foto case final f? when isMe) {
      final (tat, grad, tz) = _fotoPose('detektiv', f, Taetigkeit.jubel);
      _fig.standing(c, o, look, facing: Gruppen.kamera, ruhe: _ruhigeZeichen ? 0 : _time * 1.4, taetigkeit: tat, taetigkeitsGrad: grad, taetigkeitsZeit: tz);
      return;
    }
    if (isMe && move < 0.3) {
      if (_strassenTaetigkeit('detektiv', _strasse?.detektivTut) case (final tat, final grad, final tz, _)) {
        _fig.standing(c, o, look, facing: facing, walk: walk, moveAmt: move, ruhe: _ruhigeZeichen ? 0 : _time, taetigkeit: tat, taetigkeitsGrad: grad * (1 - move), taetigkeitsZeit: tz);
        return;
      }
    }
    if (isMe && pose == null) {
      if (_zugriffPose(move) case (final tat, final grad, final tz)) {
        final z = _zugriff!, hin = math.atan2(z.y + 0.5 - _py, z.x + 0.5 - _px);
        _fig.standing(c, o, look, facing: _lerpAngle(facing, hin, grad), walk: walk, moveAmt: move, ruhe: _time, taetigkeit: tat, taetigkeitsGrad: grad, taetigkeitsZeit: tz);
        return;
      }
      if (_sprungHoehe case final h when h > 0) return _fig.standing(c, o.translate(0, -h), look, facing: facing, walk: walk, moveAmt: move);
    }
    var blick = facing;
    if (jubel > 0) {
      final weg = (math.pi / 4 - facing + math.pi) % (2 * math.pi) - math.pi;
      blick = facing + weg * jubel;
    }
    _fig.standing(c, o, look, facing: blick, walk: walk, moveAmt: move,
      suchen: pose == SzenenPose.suchen, befragen: pose == SzenenPose.befragen,
      handlungsZeit: augenOffen ? -1 : (_fuehrung?.bewegungReduziert == true ? 0 : _time),
      taetigkeit: jubel > 0 ? Taetigkeit.jubel : Taetigkeit.keine, taetigkeitsGrad: jubel, taetigkeitsZeit: _ausgangT, hocke: hocke,
    );
  }

  void _drawSmoke(Canvas c, double alpha) {
    final p = Paint();
    for (final s in _smoke) {
      final k = s.life / s.max;
      p.color = withAlpha(const Color(0xFF0A0812), (1 - k) * 0.55 * alpha);
      c.drawCircle(Offset(s.x, s.y), s.r, p);
    }
  }

  List<SceneLight> _lights(LightMode mode) {
    if (mode == LightMode.day) return const [];
    final out = <SceneLight>[];
    final w = _world;
    for (final d in w?.detectives ?? const <DetectiveView>[]) {
      final isMe = d.id == session.playerId;
      if (d.hidden && !isMe) continue;
      final tr = _tracks['d:${d.id}'];
      if (!isMe && tr == null) continue;
      final x = isMe ? _px : tr!.x, y = isMe ? _py : tr!.y;
      final f = isMe ? _pf : tr!.facing;
      if (mode == LightMode.council) {
        out.add(SceneLight(x, y, 5.5));
        continue;
      }
      switch (d.life) {
        case LifeState.alive:
          if (d.hidden) {
            out.add(SceneLight(x, y, 1.6, strength: 0.8));
          } else {
            final r = Tuning.nightLightRadius * _effectMul(d, (m) => m.light);
            out.add(SceneLight(x, y, math.max(0.8, r), cone: f));
          }
        case LifeState.downed:
          out.add(SceneLight(x, y, 1.3, strength: 0.7));
        case LifeState.ghost:
          if (isMe) out.add(SceneLight(x, y, 3.2, strength: 0.85));
      }
    }
    for (final lp in _localPings) {
      out.add(SceneLight(lp.x, lp.y, 1.0 * (1 - lp.age / 1.6), strength: 0.6));
    }
    return out;
  }

  List<GlowLight> _glows(StaticScene scene, Rect cull, double t) {
    final out = <GlowLight>[];
    for (final p in scene.lightProps) {
      final o = Iso.toScreen(p.x + 0.5, p.y + 0.5);
      if (!cull.inflate(200).contains(o)) continue;
      final l = scene.propPainter.light(p);
      if (l == null || _dingGaenge[Pt(p.x, p.y)]?.aus == true) continue;
      final seed = p.x * 3 + p.y * 7;
      final fl = 1 - l.flicker * 0.25 * (0.5 + 0.5 * math.sin(t * 9 + seed) * math.sin(t * 5.3 + seed * 2));
      out.add(GlowLight(p.x + 0.5, p.y + 0.5, l.z, l.radius * fl, l.color, fl, grundRadius: l.radius));
    }
    for (final g in scene.kulisse?.lichter ?? const <GlowLight>[]) {
      if (cull.inflate(200).contains(Iso.toScreen(g.x, g.y))) out.add(g);
    }
    return out;
  }

  void _renderPostLight(Canvas c, StaticScene scene, WorldSnapshot? w, CaseView? cv, Rect cull) {
    if (_ext?.kleineEffekte == true && _fuehrung?.bewegungReduziert != true) _lichtStaub(c, scene, cull);
    _zeichneLeuchtzeichen(c);
    _zeichneWahl(c, scene, cull);
    _zeichneVorfuehrung(c);
    _zeichneTraeume(c);
    if (_teilchen.isNotEmpty) _zeichneKleineEffekte(c);
    // Augen des Schattens
    final sh = w?.shadow;
    final st = _tracks['shadow'];
    if (sh != null && st != null) {
      final o = Iso.toScreen(st.x, st.y);
      if (cull.contains(o) &&
          !_occluded(scene, Rect.fromCenter(center: o.translate(0, -51), width: 10, height: 6), st.x + st.y)) {
        final alpha = sh.mode == 'flee' ? 0.35 : 1.0;
        _fig.shadowEyes(c, o, _time, facing: st.facing, mode: sh.mode, alpha: alpha);
      }
    }
    // Glimmen der Spuren (nachts, wenn nicht verdeckt)
    if (_phase == Phase.night) {
      for (final it in cv?.items ?? const <ItemView>[]) {
        if (it.type != 'trace') continue;
        final o = Iso.toScreen(it.x, it.y);
        if (!cull.contains(o) || _occluded(scene, Rect.fromCenter(center: o, width: 8, height: 6), it.x + it.y)) {
          continue;
        }
        _markers!.traceGlow(c, it.x, it.y, _time, it.id.hashCode % 7);
      }
    }
    // Niedergeschlagene: roter Puls, auch im Dunkeln sichtbar
    for (final d in w?.detectives ?? const <DetectiveView>[]) {
      if (d.life != LifeState.downed) continue;
      final isMe = d.id == session.playerId;
      final tr = _tracks['d:${d.id}'];
      final x = isMe ? _px : (tr?.x ?? d.x), y = isMe ? _py : (tr?.y ?? d.y);
      final o = Iso.toScreen(x, y);
      if (!cull.contains(o)) continue;
      final ph = (_time * 0.8) % 1.0;
      c.save();
      c.translate(o.dx, o.dy);
      Iso.applyGround(c);
      c.drawCircle(
        Offset.zero,
        0.3 + ph * 0.6,
        Paint()
          ..color = withAlpha(_pal.danger, (1 - ph) * 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.05,
      );
      c.restore();
    }
    // Pings
    final recvAge = _time - _worldRecvT;
    for (final sg in w?.signals ?? const <SignalView>[]) {
      if (sg.kind != 'ping' || sg.x == null || sg.y == null) continue;
      final age = sg.ageMs / 1000 + recvAge;
      const life = Tuning.signalLifetimeMs / 1000;
      if (age > life) continue;
      if (!cull.contains(Iso.toScreen(sg.x!, sg.y!))) continue;
      _markers!.ping(c, sg.x!, sg.y!, age, life, _coatOf(sg.by) ?? _pal.accent);
    }
    for (final lp in _localPings) {
      final col = lp.ok ? _pal.accent : const Color(0xFF8A8A8A);
      c.save();
      final o = Iso.toScreen(lp.x, lp.y);
      c.translate(o.dx, o.dy);
      Iso.applyGround(c);
      final k = lp.age / 1.6;
      c.drawCircle(
        Offset.zero,
        0.2 + k * 1.1,
        Paint()
          ..color = withAlpha(col, (1 - k) * 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.06,
      );
      c.restore();
    }
  }

  /// Wird [r] (Bildschirm) von einem hohen statischen Objekt vor [depth] verdeckt?
  bool _occluded(StaticScene scene, Rect r, double depth) {
    for (final d in scene.drawables) {
      if (!d.tall || d.cut > 0.5 || d.depth <= depth + 0.05) continue;
      if (d.occludes(r)) return true;
    }
    return false;
  }

  Color? _coatOf(String id) {
    final d = _world?.detective(id);
    if (d == null) return null;
    return parseHex(detectiveCoats[d.coat.abs() % detectiveCoats.length]);
  }

  void _renderOverlays(Canvas c, StaticScene scene, WorldSnapshot? w, MarkerPainter m) {
    final headPx = 54.0 * _zoom, gross = m.schrift = _schriftMass;
    // Namensschilder und Kanal-Ringe; merkt sich die Oberkante für Sprechblasen.
    final stackTop = <String, Offset>{};
    final placed = <Rect>[];
    // Zielbeschriftung zuerst vermessen, damit Namensschilder darüber ausweichen
    // statt vom Banner verdeckt zu werden (gezeichnet wird sie zuletzt).
    final tg = target.value;
    final tp = _targetPos;
    Offset? targetAnchor;
    if (tg != null && tp != null && !tg.isCancel && tg.kind != 'revive' && tg.name.isNotEmpty) {
      final figur = tg.kind == 'npc' || tg.figur;
      final z = figur ? 0.0 : tg.z;
      final a = _toView(Iso.toScreen(tp.dx, tp.dy, z));
      targetAnchor = a.translate(0, figur ? -headPx - 10 : -18 * _zoom - 10);
      // Steht man selbst davor, rückt das Schild über den Hut statt vors Gesicht.
      final ich = _hasPos && !(_me?.hidden ?? false) ? _toView(Iso.toScreen(_px, _py)) : null;
      if (ich != null) {
        final hut = headPx + switch (_me?.hat) { 'top' => 18, 'none' => 4, _ => 13 } * _zoom;
        final kopf = Rect.fromLTRB(ich.dx - 17 * _zoom, ich.dy - hut, ich.dx + 17 * _zoom, ich.dy - 26 * _zoom);
        final schild = m.targetLabelRect(targetAnchor, tg.name, bild: _zielBild(tg));
        if (schild.overlaps(kopf)) targetAnchor = targetAnchor.translate(0, kopf.top - 4 - schild.bottom);
      }
      placed.add(m.targetLabelRect(targetAnchor, tg.name, bild: _zielBild(tg)).inflate(1));
    }
    for (final d in w?.detectives ?? const <DetectiveView>[]) {
      final isMe = d.id == session.playerId;
      if (d.hidden && !isMe) continue;
      final tr = _tracks['d:${d.id}'];
      if (!isMe && tr == null) continue;
      final x = isMe ? _px : tr!.x, y = isMe ? _py : tr!.y;
      // Wer hinter einer Wand im Dunkeln steht, trägt dort auch kein Schild.
      if (!isMe && _nebelSicht(x, y) < 0.4) continue;
      final feet = _toView(Iso.toScreen(x, y));
      if (feet.dx < -60 || feet.dy < -60 || feet.dx > size.x + 60 || feet.dy > size.y + 100) continue;
      final down = d.life == LifeState.downed;
      final ghostLift = d.life == LifeState.ghost ? 8 * _zoom : 0.0;
      var top = down
          ? feet.translate(0, -16 * _zoom)
          : feet.translate(0, -headPx - switch (d.hat) { 'top' => 18, 'none' => 4, _ => 13 } * _zoom - ghostLift);
      if (!isMe) {
        final col = parseHex(detectiveCoats[d.coat.abs() % detectiveCoats.length]) ?? _pal.accent;
        // Überlappende Schilder nach oben schieben.
        var anchor = top.translate(0, -4);
        for (var guard = 0; guard < 4; guard++) {
          final r = Rect.fromCenter(center: anchor.translate(0, -9 * gross), width: 70 * gross, height: 18 * gross);
          final hit = placed.where((p) => p.overlaps(r)).toList();
          if (hit.isEmpty) break;
          anchor = Offset(anchor.dx, hit.map((h) => h.top).reduce(math.min) - 2);
        }
        placed.add(Rect.fromCenter(center: anchor.translate(0, -9 * gross), width: 70 * gross, height: 18 * gross));
        m.nameTag(c, anchor, d.name, col, alpha: d.life == LifeState.ghost ? 0.5 : (d.connected ? 1 : 0.55));
        top = Offset(top.dx, anchor.dy - 20 * gross);
      }
      final ch = d.channel;
      if (ch != null) {
        final bild = switch (ch.kind) { 'talk' => Handlungsbild.sprechen, 'search' => Handlungsbild.suchen, _ => null };
        WahlZeichen.fortschritt(c, top.translate(0, -15), ch.progress, _pal.accent, bild);
        top = top.translate(0, -31);
      }
      stackTop[d.id] = top;
    }
    // Sprechende NPCs
    for (final n in w?.npcs ?? const <NpcView>[]) {
      if (n.talkingTo == null || !n.alive) continue;
      final tr = _tracks['n:${n.id}'];
      if (tr == null) continue;
      final top = _toView(Iso.toScreen(tr.x, tr.y)).translate(0, -headPx - 6 * _zoom);
      m.bubble(c, top, 'quick', '...', 0.9, 0.75);
    }
    // Emotes / Schnellchat
    final recvAge = _time - _worldRecvT;
    for (final sg in w?.signals ?? const <SignalView>[]) {
      if (sg.kind != 'emote' && sg.kind != 'quick') continue;
      final age = sg.ageMs / 1000 + recvAge;
      const life = Tuning.signalLifetimeMs / 1000;
      if (age > life) continue;
      final top = stackTop[sg.by];
      if (top == null) continue;
      var anchor = top.translate(0, -2);
      for (var guard = 0; guard < 4; guard++) {
        final r = Rect.fromLTRB(anchor.dx - 18, anchor.dy - 36, anchor.dx + 18, anchor.dy);
        final hit = placed.where((p) => p.overlaps(r)).toList();
        if (hit.isEmpty) break;
        anchor = Offset(anchor.dx, hit.map((h) => h.top).reduce(math.min) - 2);
      }
      placed.add(Rect.fromLTRB(anchor.dx - 18, anchor.dy - 36, anchor.dx + 18, anchor.dy));
      final alpha = (life - age).clamp(0.0, 1.0);
      final pop = age < 0.25 ? _easeOutBack(age / 0.25) : 1.0;
      m.bubble(c, anchor, sg.kind, sg.value, alpha, pop);
    }
    // Detektivklasse (A-055): Gesprächsmarker, Stimmung und Gerüchte über den Köpfen
    if (_klasse case final k? when _hasPos) {
      _klassenEbene?.ueberKoepfen(
        c,
        k,
        figuren: [
          for (final n in w?.npcs ?? const <NpcView>[])
            if (_tracks['n:${n.id}'] case final tr? when n.alive && _nebelSicht(tr.x, tr.y) >= 0.5)
              (
                id: n.id,
                // Über dem Anstecker der Wahl bleibt Platz für beides.
                kopf: _toView(Iso.toScreen(tr.x, tr.y)).translate(0, -headPx - 6 * _zoom - (_wahlSzene?.wahl.containsKey(n.id) == true ? WahlZeichen.ansteckerHoehe * _zoom + 8 : 0)),
                abstand: dist(tr.x, tr.y, _px, _py),
              ),
        ],
        gespraech: session is SzenenGespraech ? (session as SzenenGespraech).gespraechsGeste : null,
        t: _time,
        dt: _lastDt,
      );
    }
    _zeichneWegweiser(c, scene);
    for (final id in _vorfuehrung?.sprechende ?? const <String>{}) {
      final tr = _tracks['n:$id'];
      if (tr != null) m.bubble(c, _toView(Iso.toScreen(tr.x, tr.y)).translate(0, -headPx - 4 * _zoom), 'quick', '...', 0.95, (0.62 * _zoom).clamp(0.6, 1.1));
    }
    _zeichneGezeigtes(c, scene, m, headPx);
    // Zielbeschriftung
    if (tg != null && targetAnchor != null) m.targetLabel(c, targetAnchor, tg.name, 1, bild: _zielBild(tg));
  }

  static Handlungsbild? _zielBild(ActionTarget t) => switch (t.kind) {
        _ when t.label == oberflaeche.haende_anpacken => Handlungsbild.haende,
        'npc' => Handlungsbild.sprechen,
        HotspotKind.search || HotspotKind.body || HotspotKind.blood || 'trace' => Handlungsbild.suchen,
        _ => null,
      };

  double _easeOutBack(double x) {
    const c1 = 1.70158, c3 = c1 + 1;
    return 1 + c3 * math.pow(x - 1, 3) + c1 * math.pow(x - 1, 2);
  }
}
