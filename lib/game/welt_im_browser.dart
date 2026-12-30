part of 'mordakte_game.dart';

/// Wie die Spielwelt im Browser entsteht (siehe [Schonung]).
///
/// Sonst malt das Spiel je Bild: Umgebung, Räume, Licht, Sonne, Rand. Jede dieser Schichten füllt
/// den ganzen Schirm. Im Browser liegt alles, was steht, in fertigen Stücken bereit
/// ([Standbild.fertig]), am Tag schon beleuchtet und samt Rand der Karte. Je Bild werden nur die
/// Rechtecke neu gemalt, in denen sich etwas bewegt, mit denselben Schichten in derselben Folge.
///
/// Beim Betreten eines Ortes entstehen die Stücke nach und nach ([Anlauf]). Alle auf einmal wären
/// über vierzigtausend Zeichenbefehle in einem Bild: Der ganze Rechner stünde sekundenlang still.
extension _ImBrowser on MordakteGame {
  /// Der Verlauf außerhalb der Karte. Er liegt hier fest in der Welt statt am Bildschirm, sonst
  /// müsste er mit jedem Schwenk neu entstehen.
  Paint _randFarbe(SzenenUmgebung u, StaticScene scene) => Paint()
    ..shader = Gradient.radial(scene.worldBounds.center, scene.worldBounds.longestSide * 0.8, [u.mitte, u.rand], const [0.0, 1.0]);

  /// Räume, Möbel und alles, was sich bewegt. `false`, solange der Ort noch entsteht.
  bool _zeichneFertig(
    Canvas canvas,
    Standbild sb,
    StaticScene scene,
    CaseView? cv,
    Rect view,
    Rect cull,
    List<_Ding> dinge, {
    required SzenenUmgebung? umg,
    required bool randUnten,
    required bool tag,
    required double schleier,
  }) {
    // Am Tag gehören auch die Lichtbahnen der Fenster dazu, aber nur in Räumen, die man kennt.
    final offen = tag && _sichtbar != null ? Object.hashAll([for (final r in scene.map.rooms) (_nebel[r.id]?.sicht ?? 1) > 0.5]) : 0;
    final licht = (umg?.mitte, umg?.rand, randUnten, tag, schleier, _sonne != null);
    if (licht != sb.licht) {
      sb.licht = licht;
      sb.verwerfen();
    } else if (offen != sb.offen) {
      sb.veralten();
    }
    sb.offen = offen;
    final rand = umg == null ? null : _randFarbe(umg, scene);
    final auf = _nimmAufsBild(scene, dinge, tag: tag, innen: !randUnten && rand != null);
    dinge = auf.rest;
    void grund(Canvas c, Rect feld) {
      c.drawRect(feld.inflate(3), randUnten && rand != null ? rand : (Paint()..color = backgroundColor()));
      _maleGrund(c, scene, feld);
    }

    void male(Canvas c, Rect feld, Iterable<StaticDrawable> stehend, {bool leben = true, bool nurRuhe = false}) {
      // Ein Stück größer: Sonst endete jede Schicht am Rand des Zuschnitts mit einer blassen Linie.
      final weit = feld.inflate(3);
      if (!leben || !sb.zeichneGrund(c, feld, grund)) grund(c, feld);
      if (leben) _renderGround(c, scene, cv, nurRuhe ? feld.inflate(60) : cull, nurRuhe: nurRuhe);
      final items = <_Ding>[
        if (leben)
          for (final d in dinge)
            if (d.feld.overlaps(feld) && (!nurRuhe || _ruhende.containsKey(d.malen))) d,
        for (final d in stehend)
          if (d.feld.overlaps(feld)) (tiefe: d.depth, rang: 0, feld: d.feld, malen: (c) => _drawStatic(c, d, scene, ruhig: !leben)),
      ]..sort((a, b) {
        final r = a.tiefe.compareTo(b.tiefe);
        return r != 0 ? r : a.rang.compareTo(b.rang);
      });
      for (final it in items) {
        it.malen(c);
      }
      if (tag) _lighting!.tageslicht(c, weit, schleier: schleier, fenster: _fensterLicht(scene, weit), fensterFarbe: _fensterFarbe(scene, tag: true));
      _sonne
        ?..belichten(c, weit)
        ..bahnen(c, weit, 0);
      if (!randUnten && rand != null && !_ganzInnen(scene, feld)) _ausserhalb(c, scene, weit, weit, rand);
    }

    // Ein Bild ist mit --wasm erst fertig, wenn es zum ersten Mal gezeichnet wurde.
    void vorzeichnen(Image? bild) {
      if (bild == null) return;
      canvas.drawImageRect(bild, Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()), view.topLeft & const Size(0.5, 0.5), Paint()..filterQuality = FilterQuality.low);
    }

    scene.runde++;
    sb.beginne(view.inflate(2));
    final amBoden = [..._bodenFelder(scene, cv, ruht: true)];
    void gleicheAb({int? hoechstens}) {
      for (final d in dinge) {
        sb.bewegt(d.feld, ruht: _ruhende.containsKey(d.malen));
      }
      _bodenFelder(scene, cv, ruht: false).forEach(sb.bewegt);
      for (final r in amBoden) {
        sb.bewegt(r, ruht: true);
      }
      for (final d in scene.drawables) {
        if (!d.bounds.overlaps(cull)) continue;
        if (PropPainter.bewegtesFeld(d.prop) case final feld?) sb.bewegt(feld, ruht: true);
      }
      sb.abgleichen(
        stand: _standVon,
        malen: (c, feld, teile) => male(c, feld, teile, leben: false),
        jetzt: _time,
        anlauf: hoechstens != null,
        hoechstens: hoechstens ?? 0,
        takt: SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds,
      );
    }

    if (!identical(sb, _bereitFuer)) {
      final darf = _anlauf.darf(sb, _time) && !wartet;
      if (darf) {
        _anlauf.unterwegs(_time);
        final vorarbeit = _anlauf.vorarbeit ??= _vorarbeit(scene, view, (c) => male(c, view, scene.drawables, leben: false)).iterator;
        for (var rest = _anlauf.kraft; rest > 0;) {
          if (!vorarbeit.moveNext()) {
            _anlauf.vorbereitet = true;
            break;
          }
          // Was eine andere Seite schon gezeichnet hat, ist da.
          final (:bild, :kosten) = vorarbeit.current;
          if (scene.gezeichnet.contains(bild)) continue;
          _anlauf.nimm(bild);
          rest -= kosten + 500;
        }
        if (_anlauf.vorbereitet && _anlauf.neu < 40) _anlauf.kraft = math.max(_anlauf.kraft, 120000);
      }
      _anlauf.unfertig.forEach(vorzeichnen);
      final gemalt = sb.gemalt;
      gleicheAb(hoechstens: darf && _anlauf.vorbereitet ? (_anlauf.kraft / 6000).ceil() : 0);
      sb.zeichne(canvas);
      // Erst wenn auch die letzten Stücke wirklich gezeichnet sind, geht der Vorhang auf.
      if (darf && _anlauf.allein && sb.fehlen == 0 && sb.gemalt == gemalt) _bereitFuer = sb;
      return false;
    }

    _anlauf.vorrat = sb.vorrat..ohneMeldung = !_anlauf._lauscht;
    gleicheAb();
    sb.vorrat.bilder.forEach(vorzeichnen);
    _standfelder.beginne(_anlauf.zeichnet, geht: _unterwegs, felder: _standfiguren.felderDran);

    // Erst alle, die nur dastehen, dann darüber die Stellen, an denen jemand geht: Die malen alles selbst.
    final rege = sb.felder(), ruhig = [
      for (final f in sb.felder(ruht: true))
        if (!rege.any((r) => r.expandToInclude(f.intersect(view)) == r)) f,
    ];
    final nachtlicht = _lighting!, lampe = _lampenfeld(scene, view, [...rege, ...ruhig]);
    final gedraenge = _ruhende.values.where((r) => r.wer != null).length > 2 * Standfiguren.gedraenge;
    void malFeld(Rect feld, {required bool ruht, required bool hell}) {
      if (ruht) {
        final leute = [
          for (final d in dinge)
            if (d.rang == 2 && d.feld.overlaps(feld)) ?_ruhende[d.malen],
        ];
        // Wo sich jemand dreht, kommt das Feld als nächstes an die Reihe.
        final voll = leute.length >= Standfiguren.gedraenge || gedraenge;
        final dreht = {
          if (voll)
            for (final l in leute)
              if (_standfiguren.willSichDrehen(l.wer, l.blick)) l.wer!,
        };
        if (dreht.isNotEmpty) _standfelder.eilt(feld);
        void still(Canvas c) {
          void alle() => male(c, feld, scene.drawables, nurRuhe: true);
          voll ? _standfiguren.imFeld(sb.dichte, alle, wer: [for (final l in leute) ?l.wer], dreht: dreht) : _standfiguren.direkt(alle);
        }

        final da = _standfelder.zeige(canvas, feld, _feldStand(scene, feld, dinge, amBoden, mitBlick: !voll), sb.dichte, still, licht: hell ? (stand: nachtlicht.festStand, lege: nachtlicht.legeFestes) : null);
        if (da) return;
      }
      canvas.save();
      canvas.clipRect(feld, doAntiAlias: false);
      male(canvas, feld, scene.drawables, nurRuhe: ruht);
      if (hell) nachtlicht.legeFestes(canvas);
      canvas.restore();
    }

    void malFelder(bool Function(Rect) wo, {required bool hell}) {
      for (final f in ruhig) {
        if (wo(f)) malFeld(f, ruht: true, hell: hell);
      }
      for (final f in rege) {
        if (wo(f)) malFeld(f, ruht: false, hell: hell);
      }
    }

    if (lampe == null) {
      sb.zeichne(canvas);
      malFelder((_) => true, hell: false);
      // Nachts kommt das Licht hier erst danach über alles.
      final nebel = nachtlicht.tagesschleier, sonne = _sonne;
      _legeAufsBild(canvas, scene, view, auf, farbe: !tag ? null : sonne == null ? (_) => Morgensonne.tageslicht(schleier, nebel) : (o) => sonne.licht(o, schleier, nebel), schneelicht: !tag || sonne == null ? null : (o) => sonne.schneelicht(o, schleier, nebel));
      return true;
    }
    // Nachts liegt das feste Licht schon auf allem. Nur um die Taschenlampe entsteht das Bild wie sonst: erst dunkel, dann ihr Licht.
    _lichtLiegt = true;
    sb.zeichneHell(canvas, nachtlicht.festStand, nachtlicht.legeFestes);
    malFelder((f) => !f.overlaps(lampe), hell: true);
    if (lampe.isEmpty) {
      _legeAufsBild(canvas, scene, view, auf, licht: nachtlicht.legeFestes);
      return true;
    }
    canvas.save();
    canvas.clipRect(lampe, doAntiAlias: false);
    sb.zeichne(canvas);
    malFelder((f) => f.overlaps(lampe), hell: false);
    nachtlicht.legeBewegtes(canvas, lampe, _nacht!.lights, scene.scenario.map.rooms);
    canvas.restore();
    _legeAufsBild(canvas, scene, view, auf, licht: nachtlicht.legeFestes);
    return true;
  }

  /// Wo sich nachts das Licht bewegt, samt allen [felder]n, die dort hineinragen. Leer ohne Taschenlampe, `null`, wenn das
  /// Licht besser im Ganzen über das Bild kommt: am Tag nie, beim Blitz und wenn die Lampe fast überall hinreicht.
  Rect? _lampenfeld(StaticScene scene, Rect view, List<Rect> felder) {
    final nacht = _nacht;
    if (nacht == null || nacht.flash > 0.01 || !_bereiteLicht(scene, view.inflate(4), nacht)) return null;
    Rect? lampe;
    for (final l in nacht.lights) {
      final r = LightingRenderer.reichweite(l);
      lampe = lampe?.expandToInclude(r) ?? r;
    }
    if (lampe == null || !lampe.overlaps(view)) return Rect.zero;
    var feld = lampe.intersect(view);
    for (var i = 0; i < felder.length; i++) {
      final f = felder[i];
      if (!f.overlaps(feld)) continue;
      final beide = feld.expandToInclude(f.intersect(view));
      if (beide == feld) continue;
      feld = beide;
      i = -1; // Jetzt reicht vielleicht auch ein früheres hinein.
    }
    return feld.width * feld.height > view.width * view.height * 0.7 ? null : feld;
  }

  /// Was in [feld] ruht und wie es gerade aussieht. Wer dort geht oder sich bewegt, zählt nicht: Er kommt darüber.
  List<Object?> _feldStand(StaticScene scene, Rect feld, List<_Ding> dinge, List<Rect> amBoden, {required bool mitBlick}) => [
    _phase,
    for (final d in dinge)
      if (_ruhende[d.malen] case final r? when d.feld.overlaps(feld)) ...[d.feld, d.tiefe, r.stand, if (mitBlick) (r.blick / 0.3).round()],
    for (final r in amBoden)
      if (r.overlaps(feld)) r,
    for (final d in scene.drawables)
      if (d.feld.overlaps(feld)) _standVon(d),
  ];

  /// Alles, woraus die Stücke im Bild bestehen, einzeln und nacheinander: Umgebung, Böden,
  /// Sonne, dann Wände und Möbel auf kleinen Bögen.
  Iterable<Rohbild> _vorarbeit(StaticScene scene, Rect view, void Function(Canvas c) male) sync* {
    for (var roh = scene.naechsterGrund(view); roh != null; roh = scene.naechsterGrund(view)) {
      yield roh;
    }
    for (final bild in _sonne?.bilder ?? const <Image?>[]) {
      if (bild != null) yield (bild: bild, kosten: Vorrat.happen);
    }
    // Einmal ins Leere gemalt, sagt die Szene, welche Bilder sie braucht.
    final probe = PictureRecorder();
    male(Canvas(probe));
    probe.endRecording().dispose();
    while (true) {
      final bogen = scene.erfuelleWuensche();
      if (bogen == null) return;
      yield bogen;
    }
  }

  /// Ein Bild über der ganzen Karte, aber nur dort, wo eines der [felder] liegt.
  void _legeStellenweise(Canvas c, Image bild, double res, Offset ecke, Rect sicht, List<Rect> felder, Paint p) {
    final zelle = math.max(48.0, sicht.longestSide / 16);
    for (var y = sicht.top; y < sicht.bottom; y += zelle) {
      double? von;
      for (var x = sicht.left; ; x += zelle) {
        final voll = x < sicht.right && felder.any(Rect.fromLTWH(x, y, zelle, zelle).overlaps);
        if (voll) {
          von ??= x;
          continue;
        }
        if (von != null) {
          final ziel = Rect.fromLTRB(von, y, x, y + zelle).intersect(Rect.fromLTWH(ecke.dx, ecke.dy, bild.width / res, bild.height / res));
          if (ziel.width > 0 && ziel.height > 0) c.drawImageRect(bild, Rect.fromLTRB((ziel.left - ecke.dx) * res, (ziel.top - ecke.dy) * res, (ziel.right - ecke.dx) * res, (ziel.bottom - ecke.dy) * res), ziel, p);
          von = null;
        }
        if (x >= sicht.right) break;
      }
    }
  }

  /// Füllt [feld] ohne den Kreis um [mitte], in dem ohnehin nichts zu sehen wäre.
  void _fuelleRand(Canvas c, Rect feld, Offset mitte, double frei, Paint p) {
    p.isAntiAlias = false;
    const baender = 12;
    final hoch = feld.height / baender;
    for (var i = 0; i < baender; i++) {
      final o = feld.top + i * hoch, u = i == baender - 1 ? feld.bottom : o + hoch;
      final weg = math.max((o - mitte.dy).abs(), (u - mitte.dy).abs());
      if (weg >= frei) {
        c.drawRect(Rect.fromLTRB(feld.left, o, feld.right, u), p);
        continue;
      }
      final halb = math.sqrt(frei * frei - weg * weg);
      if (mitte.dx - halb > feld.left) c.drawRect(Rect.fromLTRB(feld.left, o, mitte.dx - halb, u), p);
      if (mitte.dx + halb < feld.right) c.drawRect(Rect.fromLTRB(mitte.dx + halb, o, feld.right, u), p);
    }
  }

  /// Liegt [feld] ganz in der Karte? Dann gibt es dort keinen Rand zu malen.
  bool _ganzInnen(StaticScene scene, Rect feld) {
    const zelle = 32.0;
    if (!identical(_innenSzene, scene)) {
      _innenSzene = scene;
      _innenZellen.clear();
    }
    final umriss = _kartenUmriss(scene);
    for (var y = (feld.top / zelle).floor(); y * zelle < feld.bottom; y++) {
      for (var x = (feld.left / zelle).floor(); x * zelle < feld.right; x++) {
        final innen = _innenZellen[(x, y)] ??= [
          for (final (dx, dy) in const [(0.0, 0.0), (1.0, 0.0), (0.0, 1.0), (1.0, 1.0), (0.5, 0.5)]) Offset((x + dx) * zelle, (y + dy) * zelle),
        ].every(umriss.contains);
        if (!innen) return false;
      }
    }
    return true;
  }

  /// Alles Licht dieses Bildes, wenn es Nacht ist.
  _Nachtlicht? _nachtlicht(StaticScene scene, SzenenLicht? l, Phase? phase, Rect cull, double t, {required bool aussen}) {
    final s = scene.scenario;
    if (l != null) {
      final modus = MordakteGame.szenenLichtModus(l);
      if (modus.mode == LightMode.day) return null;
      final (lights, glows) = _szenenLichter(scene, l, cull, t);
      return (
        mode: modus.mode,
        darkness: modus.darkness,
        lights: [for (final q in lights) if (!q.fest) q],
        glows: glows,
        flash: 0,
        aussen: aussen,
        festes: () => (
          lights: [for (final p in l.punkte) SceneLight(p.x, p.y, p.radius, strength: 0.85 * (1 - p.flackern * 0.12), farbe: p.farbe, fest: true)],
          litRooms: [for (final r in s.map.rooms) if (l.helleRaeume.contains(r.id)) r],
          glows: [..._glows(scene, Rect.largest, 0), for (final p in l.punkte) GlowLight(p.x, p.y, p.z, p.radius * 0.55, p.farbe, 1 - p.flackern * 0.12)],
          fenster: [..._fensterLicht(scene, Rect.largest), if (l.wandlampen) ..._wandLicht(scene, Rect.largest)],
          fensterFarbe: _fensterFarbe(scene, tag: false),
        ),
      );
    }
    final nachts = phase == Phase.night;
    if (!nachts && phase != Phase.council && phase != Phase.accusation) return null;
    final mode = nachts ? LightMode.night : LightMode.council;
    return (
      mode: mode,
      darkness: nachts ? (1 - s.theme.nightAmbient).clamp(0.3, 0.97) : 0.42,
      lights: _lights(mode),
      glows: _glows(scene, cull, t),
      flash: _flash,
      aussen: aussen,
      festes: () => (
        lights: const [],
        litRooms: [for (final r in s.map.rooms) if (r.lit) r],
        glows: _glows(scene, Rect.largest, 0),
        fenster: _fensterLicht(scene, Rect.largest),
        fensterFarbe: _fensterFarbe(scene, tag: false),
      ),
    );
  }

  /// Sorgt für das feste Licht rund um [view].
  bool _bereiteLicht(StaticScene scene, Rect view, _Nachtlicht nacht) {
    // Es liegt auch auf den Stücken am Rand, die weit über das Bild hinausragen. Etwas mehr reicht dann ein paar Schritte weit.
    const k = Standbild.kante;
    final stuecke = Rect.fromLTRB((view.left / k).floor() * k, (view.top / k).floor() * k, (view.right / k).ceil() * k, (view.bottom / k).ceil() * k);
    if (!identical(_lichtSzene, scene) || _lichtFeld.expandToInclude(stuecke) != _lichtFeld) {
      _lichtSzene = scene;
      _lichtFeld = stuecke.inflate(math.max(96, view.longestSide * 0.15));
      _lichtGeprueft = -1;
    }
    final feld = _lichtFeld;
    return _lighting!.bereite(
      mode: nacht.mode,
      darkness: nacht.darkness,
      raeume: scene.scenario.map.rooms,
      feld: feld,
      aussen: nacht.aussen ? (c) => _lichtUmland(c, scene, feld, feld, Paint()..color = const Color(0xFFFFFFFF)) : null,
      // Lampen gehen selten an oder aus: Fünfmal in der Sekunde nachsehen reicht.
      festes: () {
        if (_lichtGeprueft >= 0 && (_time - _lichtGeprueft).abs() < 0.2) return null;
        _lichtGeprueft = _time;
        return nacht.festes();
      },
    );
  }

  /// Das Licht der Nacht über das ganze Bild, falls es nicht schon in den Stücken liegt, und die Höfe der Lampen.
  void _zeichneRuhigesLicht(Canvas canvas, Rect view, StaticScene scene, _Nachtlicht nacht) {
    if (!_lichtLiegt) {
      _bereiteLicht(scene, view, nacht);
      _lighting!.legeBewegtes(canvas, view, nacht.lights, scene.scenario.map.rooms, flash: nacht.flash);
    }
    _lighting!.hoefe(canvas, nacht.mode, nacht.glows);
  }
}

/// Alles Licht eines Bildes bei Nacht: was sich bewegt, die Höfe der Lampen und auf Nachfrage alles, was fest leuchtet.
typedef _Nachtlicht = ({LightMode mode, double darkness, List<SceneLight> lights, List<GlowLight> glows, double flash, bool aussen, FestesLicht Function() festes});

/// Der Takt, in dem ein Ort entsteht: Der nächste Schritt kommt erst, wenn das Bild mit dem
/// letzten wirklich gezeichnet ist. Ein schneller Rechner bekommt bald mehr auf einmal.
class Anlauf {
  /// So viel passt gerade in ein Bild (in Bytes, siehe [Rohbild]).
  double kraft = 30000;

  /// Bilder, aus denen die Stücke bestehen, und ob alle da sind.
  Iterator<Rohbild>? vorarbeit;
  bool vorbereitet = false;

  /// So viele davon waren neu. Kommt der Ort (fast) fertig aus dem [Ortslager], sind die Stücke schnell gelegt, und
  /// jeder Schritt weniger spart eine Zehntelsekunde: Öfter meldet sich der Browser nicht.
  int neu = 0;

  /// Die Schritte, die unterwegs sind, und ihre Bilder. Sie werden gezeichnet, bis der Schritt bestätigt ist: Unter
  /// Last lässt der Browser einzelne Bilder aus.
  final List<({int seit, double um, List<Image> bilder})> _schritte = [];
  Iterable<Image> get unfertig => _schritte.expand((s) => s.bilder);

  /// Der Browser sagt nur etwa zehnmal in der Sekunde, was fertig ist. Wartet jeder Schritt darauf, steht der
  /// Zeichenfaden mehr als die Hälfte der Zeit still. Deshalb liegt ein zweiter schon bereit, außer davor liest jemand.
  int get _zugleich => sanft ? 1 : 2;

  Standbild? _fuer;
  bool _lauscht = false;

  /// Es ist genug unterwegs, die Meldung steht noch aus.
  bool get offen => _schritte.length >= _zugleich;

  /// Außer dem letzten Schritt ist nichts mehr unterwegs.
  bool get allein => _schritte.length <= 1;

  /// Ruft, sobald der nächste Schritt an der Reihe ist.
  VoidCallback? weiter;

  /// Hört zu, wann der Browser mit einem Bild fertig ist.
  void lausche(bool an) {
    if (an == _lauscht) return;
    _lauscht = an;
    an ? SchedulerBinding.instance.addTimingsCallback(_fertig) : SchedulerBinding.instance.removeTimingsCallback(_fertig);
  }

  /// Darf der nächste Schritt los? Bleibt die Meldung aus, geht es nach drei Sekunden trotzdem weiter.
  bool darf(Standbild sb, double zeit) {
    if (!identical(sb, _fuer)) {
      _fuer = sb;
      vorarbeit = null;
      vorbereitet = false;
      neu = 0;
      _schritte.clear();
    }
    if (_schritte.isNotEmpty && (!_lauscht || (zeit - _schritte.first.um).abs() >= 3)) _bestaetigt();
    return !offen;
  }

  void _bestaetigt() => _fuer?.scene.gezeichnet.addAll(_schritte.removeAt(0).bilder);

  void unterwegs(double zeit) {
    _schritte.add((seit: _lauscht ? SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds : 0, um: zeit, bilder: []));
    if (!_lauscht) kraft = 1e6; // Ohne Fenster (Tests) meldet niemand etwas.
  }

  /// Dieses Bild entsteht mit dem Schritt, der gerade losgeht.
  void nimm(Image bild) {
    neu++;
    _schritte.last.bilder.add(bild);
  }

  /// So viele Millisekunden zeichnet der Browser zurzeit an einem Bild.
  double zeichnet = 0;

  /// Was auf Vorrat unterwegs ist und auf die Meldung wartet.
  Vorrat? vorrat;

  /// Ein Schritt soll kaum auffallen: Davor liest jemand, und Text und Gesichter teilen sich denselben Zeichenfaden.
  bool sanft = false;

  /// So lange dauert ein Bild, in dem nichts Neues entsteht (in Millisekunden).
  double _grund = 12;

  int? _laeuftSeit, _vorher;

  /// Bewegt sich die Welt gerade ohne Pause? Dann zeigt der Abstand der fertigen Bilder, ob der
  /// Rechner mitkommt. Am Takt des Spiels sieht man das nicht: Der läuft weiter, auch wenn der
  /// Browser die Hälfte der Bilder auslässt.
  void bewegt(bool an) {
    if (!an) {
      _laeuftSeit = _vorher = null;
    } else {
      _laeuftSeit ??= SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds;
    }
  }

  /// Wann das letzte Bild fertig war (in Mikrosekunden).
  int _zuletztFertig = 0;

  void _fertig(List<FrameTiming> zeiten) {
    final dauer = <double>[];
    for (final z in zeiten) {
      // Das nächste Bild wartet oft schon, während dieses noch entsteht. Die Wartezeit zählt nicht.
      final ende = z.timestampInMicroseconds(FramePhase.rasterFinish);
      final ms = math.min(z.rasterDuration.inMicroseconds, math.max(0, ende - _zuletztFertig)) / 1000;
      _zuletztFertig = ende;
      dauer.add(ms);
      zeichnet += (ms - zeichnet) * 0.2;
      vorrat?.gezeichnet(z.timestampInMicroseconds(FramePhase.buildStart), ms);
      if (_laeuftSeit case final seit? when z.timestampInMicroseconds(FramePhase.buildStart) >= seit) {
        final fertig = z.timestampInMicroseconds(FramePhase.rasterFinish);
        if (_vorher case final vorher?) Bildwaage.da.bild((fertig - vorher) / 1e6);
        _vorher = fertig;
      }
    }
    if (_schritte.isEmpty) return;
    var gemeldet = false;
    for (final (i, z) in zeiten.indexed) {
      final gebaut = z.timestampInMicroseconds(FramePhase.buildStart), ms = dauer[i];
      if (_schritte.isEmpty || gebaut < _schritte.first.seit) {
        _grund += (ms - _grund) * (ms < _grund ? 0.5 : 0.03);
        continue;
      }
      // Ließ der Browser das Bild eines Schritts aus, brachte erst ein späteres seine Stücke mit.
      while (_schritte.isNotEmpty && gebaut >= _schritte.first.seit) {
        _bestaetigt();
        gemeldet = true;
      }
      // Was das Bild ohnehin kostet, zählt nicht: Sonst schrumpft jeder Schritt auf einem langsamen Rechner bis auf nichts.
      kraft = (kraft * ((sanft ? 26 : 95) / math.max(ms - _grund, 1)).clamp(0.3, 2.0)).clamp(Vorrat.happen / 2, 1e6);
    }
    if (gemeldet) weiter?.call();
  }
}
