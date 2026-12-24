part of 'portrait.dart';

/// Eine Büste, die lebt: Sie blinzelt, atmet, blickt manchmal zur Seite und
/// bewegt beim Sprechen den Mund. Eine neue [stimmung] geht weich ein.
///
/// Kleidung und Haare werden einmal gerastert, je Bild entsteht nur das
/// Gesicht neu. Steht die Bewegung im System aus, bleibt das Bild ruhig.
///
/// Im Browser ([Schonung]) taktet sich die Büste selbst mit zwanzig Bildern in der Sekunde
/// und atmet nicht: So steht die Seite still, solange niemand blinzelt oder spricht.
class LebendesPortrait extends StatefulWidget {
  const LebendesPortrait({
    super.key,
    required this.look,
    this.size = 320,
    this.stimmung = PortraitStimmung.ruhig,
    this.spricht = false,
    this.background = false,
    this.accent = Noir.brass,
    this.kante,
    this.zucken = 0,
    this.schaut,
  });

  final LookDef look;
  final double size;
  final PortraitStimmung stimmung;
  final bool spricht, background;
  final Color accent;
  final Color? kante;

  /// Jede neue Zahl ist ein nervöser Moment: Der Blick weicht aus, die Lider flattern.
  final int zucken;

  /// Wohin die Augen gehen, je Achse etwa −1 bis 1; ohne Wert wandern sie von selbst.
  final ValueListenable<Offset?>? schaut;

  /// Wie viele Büsten bisher von Grund auf gemalt wurden.
  @visibleForTesting
  static int gemalt = 0;

  @override
  State<LebendesPortrait> createState() => _LebendesPortraitState();
}

/// Was sich von Bild zu Bild ändert.
typedef _Regung = ({Miene miene, double lid, double mund});

class _LebendesPortraitState extends State<LebendesPortrait> with SingleTickerProviderStateMixin {
  late final _uhr = createTicker(_lebe);

  /// Der Takt im Browser ([Ruhetakt]). Ein laufender `Ticker` ließe dort jedes Bild des Monitors die ganze Seite neu zeichnen.
  Timer? _takt;
  late ValueListenable<TickerModeData> _sichtbar;
  late final _z = math.Random(widget.look.hashCode ^ identityHashCode(this));
  late final _regung = ValueNotifier<_Regung>((miene: Miene.fuer(widget.stimmung), lid: 0, mund: 0));
  final _atem = ValueNotifier<double>(0);

  late Miene _von = _regung.value.miene, _nach = _von;
  double _zeit = 0, _seit = 1, _lidschlag = 1.2, _silbe = 0, _silbenlaenge = 0.15, _laut = 0, _mund = 0, _blickwechsel = 3;
  Offset _blick = Offset.zero, _blickZiel = Offset.zero;
  bool _zweimal = false, _ruhig = false;

  /// Sekunden seit dem letzten nervösen Moment.
  double _nervoes = 9;
  _Tafel? _tafel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ruhig = MediaQuery.disableAnimationsOf(context);
    _sichtbar = TickerMode.getValuesNotifier(context);
    if (_ruhig) {
      _uhr.stop();
      _takt?.cancel();
      _takt = null;
      _nach = Miene.fuer(widget.stimmung);
      _regung.value = (miene: _nach, lid: 0, mund: 0);
      _atem.value = 0;
    } else if (Schonung.an) {
      if (_takt == null) _schlage();
    } else if (!_uhr.isActive) {
      _uhr.start();
    }
  }

  @override
  void didUpdateWidget(LebendesPortrait alt) {
    super.didUpdateWidget(alt);
    if (alt.zucken != widget.zucken) _nervoes = 0;
    if (alt.stimmung == widget.stimmung) return;
    _von = _regung.value.miene;
    _nach = Miene.fuer(widget.stimmung);
    _seit = 0;
    if (_ruhig) _regung.value = (miene: _nach, lid: 0, mund: 0);
  }

  @override
  void dispose() {
    _uhr.dispose();
    _takt?.cancel();
    _regung.dispose();
    _atem.dispose();
    _tafel?.gib();
    super.dispose();
  }

  void _schlage() {
    final von = Ruhetakt.uhr();
    _takt = Timer(Ruhetakt.bis, () {
      if (_sichtbar.value.enabled) _lebe(Duration(microseconds: (_zeit * 1e6).round() + Ruhetakt.uhr() - von));
      _schlage();
    });
  }

  void _lebe(Duration seit) {
    final jetzt = seit.inMicroseconds / 1e6, dt = (jetzt - _zeit).clamp(0.0, Schonung.an ? 0.12 : 0.05);
    _zeit = jetzt;
    if (!Schonung.an) _atem.value = math.sin(jetzt * 1.5);
    _seit = math.min(1, _seit + dt / 0.38);
    // Lidschlag: 0,07 s zu, 0,11 s auf, ab und zu doppelt.
    var lid = 0.0;
    final t = jetzt - _lidschlag;
    if (t > 0) {
      lid = t < 0.07 ? t / 0.07 : 1 - (t - 0.07) / 0.11;
      if (t > 0.18) {
        lid = 0;
        _lidschlag = jetzt + (_zweimal ? 0.12 : 2.0 + _z.nextDouble() * 3.6);
        _zweimal = !_zweimal && _z.nextDouble() < 0.18;
      }
    }
    // Silben mit wechselnder Öffnung und kleinen Pausen.
    if (widget.spricht) {
      _silbe += dt;
      if (_silbe > _silbenlaenge) {
        _silbe = 0;
        final pause = _z.nextDouble() < 0.13;
        _silbenlaenge = pause ? 0.22 + _z.nextDouble() * 0.25 : 0.11 + _z.nextDouble() * 0.09;
        _laut = pause ? 0 : 0.18 + _z.nextDouble() * 0.5;
      }
    } else {
      _laut = 0;
    }
    final ziel = _laut * math.sin(math.pi * (_silbe / _silbenlaenge).clamp(0, 1));
    _mund += (ziel - _mund) * (1 - math.exp(-dt * 26));
    if (_mund < 0.004) _mund = 0;
    if (jetzt > _blickwechsel) {
      _blickZiel = _blickZiel == Offset.zero && _z.nextDouble() < 0.6 ? Offset(_z.nextDouble() * 1.1 - 0.55, _z.nextDouble() * 0.4 - 0.15) : Offset.zero;
      _blickwechsel = jetzt + (_blickZiel == Offset.zero ? 2.5 + _z.nextDouble() * 4 : 0.5 + _z.nextDouble() * 0.9);
    }
    if (widget.schaut?.value case final ziel?) {
      _blickZiel = ziel;
      _blickwechsel = jetzt + 0.4;
    }
    _blick += (_blickZiel - _blick) * (1 - math.exp(-dt * 30));
    if ((_blickZiel - _blick).distance < 0.01) _blick = _blickZiel;
    var m = Miene.mische(_von, _nach, Curves.easeInOutCubic.transform(_seit));
    var blick = m.blick + _blick;
    _nervoes += dt;
    if (_nervoes < 1.1) {
      // Zur Seite und zurück, dabei zwei schnelle Lidschläge und die Brauen kurz hoch.
      final weg = (math.sin(math.pi * (_nervoes / 1.1)) * 1.5).clamp(0.0, 1.0);
      m = Miene.mische(m, Miene.fuer(PortraitStimmung.erschrocken), 0.34 * weg);
      blick = Offset.lerp(blick, const Offset(-1.05, 0.42), weg)!;
      for (final beginn in const [0.12, 0.36]) {
        final s = (_nervoes - beginn) / 0.17;
        if (s > 0 && s < 1) lid = math.max(lid, math.sin(math.pi * s));
      }
    }
    // Gleiche Werte lösen kein neues Bild aus.
    _regung.value = (miene: m.mit(blick: blick), lid: lid, mund: _mund);
  }

  PortraitPainter _maler([_Regung? r]) => PortraitPainter(look: widget.look, background: widget.background, accent: widget.accent, kante: widget.kante, miene: r?.miene, lid: r?.lid ?? 0, mund: r?.mund ?? 0);

  @override
  Widget build(BuildContext context) {
    final alt = _tafel;
    _tafel = _Tafel.hole(_maler(), _Tafel.stufe(context, widget.size), MediaQuery.devicePixelRatioOf(context));
    alt?.gib();
    return SizedBox.square(
      dimension: widget.size,
      child: RepaintBoundary(
        child: ValueListenableBuilder(
          valueListenable: _atem,
          child: RepaintBoundary(child: CustomPaint(painter: _Lebensmaler(this, _tafel!))),
          // Atmen: Der Brustkorb hebt sich um weniger als ein Hundertstel.
          builder: (_, a, kind) => Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.diagonal3Values(1 + a * 0.0016, 1 + a * 0.0042, 1),
            child: kind,
          ),
        ),
      ),
    );
  }
}

/// Die ruhenden Ebenen einer Büste als Bilder, geteilt von allen, die sie gerade zeigen.
///
/// Im Browser bleiben sie noch eine Weile liegen: Wer im Gespräch wieder an die Reihe kommt, ist
/// gleich da.
class _Tafel {
  _Tafel._(this.maler, this.groesse, this.dichte) {
    LebendesPortrait.gemalt++;
    final size = Size.square(groesse), kasten = (groesse * dichte).ceil();
    final (a, m) = maler._bereit(size);
    // Eine große Büste ohne Rahmen läuft unten aus, sonst steht dort im Bild eine waagerechte Linie.
    final laeuftAus = maler.kante != null && groesse >= 240;
    void auslaufen(Canvas c) {
      if (!laeuftAus) return;
      c.drawRect(
        Rect.fromLTWH(0, groesse * 0.88, groesse, groesse * 0.13),
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.linear(Offset(0, groesse * 0.88), Offset(0, groesse * 0.995), const [Color(0xFF000000), Color(0x00000000)]),
      );
    }

    ui.Image bild(void Function(Canvas) male) {
      final r = ui.PictureRecorder(), c = Canvas(r)..scale(dichte);
      male(c);
      final p = r.endRecording(), i = p.toImageSync(kasten, kasten);
      p.dispose();
      return i;
    }

    void lege(Canvas c, ui.Image i) => c.drawImage(i, Offset.zero, Paint()..filterQuality = FilterQuality.low);
    // Jeder Strich der Figur wird nur einmal gezogen. Licht und Kante entstehen aus dem fertigen Bild.
    ui.Image roh(_Teil t) => bild((c) => maler._bueste(c..scale(groesse / 100), a, m, size, {t}));
    final hintenRoh = roh(_Teil.hinten), vornRoh = roh(_Teil.vorn);
    ui.Image belichtet(ui.Image i, {bool grund = false}) => bild((c) {
      if (grund) maler._hintergrund(c, size);
      c.save();
      c.scale(groesse / 100);
      maler._imLicht(c, size, (c) => lege(c..scale(100 / (groesse * dichte)), i), mitKante: false);
      c.restore();
      auslaufen(c);
    });
    hinten = belichtet(hintenRoh, grund: maler.background);
    vorn = belichtet(vornRoh);
    if (maler.kante == null) {
      kante = null;
    } else {
      final ganz = bild((c) {
        c.save();
        lege(c..scale(1 / dichte), hintenRoh);
        c.restore();
        c.save();
        maler._bueste(c..scale(groesse / 100), a, m, size, const {_Teil.kopf});
        c.restore();
        lege(c..scale(1 / dichte), vornRoh);
      });
      kante = bild((c) {
        final r = ui.PictureRecorder();
        lege(Canvas(r)..scale(100 / (groesse * dichte)), ganz);
        final p = r.endRecording();
        c.save();
        maler._kantenlicht(c..scale(groesse / 100), const Rect.fromLTWH(0, 0, 100, 100), p);
        c.restore();
        p.dispose();
        auslaufen(c);
      });
      ganz.dispose();
    }
    hintenRoh.dispose();
    vornRoh.dispose();
  }

  final PortraitPainter maler;
  final double groesse, dichte;
  late final ui.Image hinten, vorn;
  late final ui.Image? kante;
  int _nutzer = 0;

  static final _da = <Object, _Tafel>{};

  /// Was gerade niemand zeigt, darf im Browser zusammen so viele Bildpunkte haben (rund 64 MB).
  static int get _platz => Schonung.an ? 16000000 : 0;

  /// Die Tafel zu [maler]. Wer sie holt, muss sie mit [gib] zurückgeben.
  static _Tafel hole(PortraitPainter maler, double groesse, double dichte) {
    final schluessel = (_merkmale(maler.look), maler.background, maler.accent, maler.kante, maler.fein, groesse, dichte);
    final t = _da.remove(schluessel) ?? _Tafel._(maler, groesse, dichte);
    // Zuletzt Gebrauchtes steht hinten.
    return (_da[schluessel] = t).._nutzer += 1;
  }

  void gib() {
    _nutzer--;
    final frei = [for (final e in _da.entries) if (e.value._nutzer == 0) e.key];
    var punkte = frei.fold(0, (n, k) => n + _da[k]!._punkte);
    for (final k in frei) {
      if (punkte <= _platz) return;
      final t = _da.remove(k)!;
      punkte -= t._punkte;
      t.hinten.dispose();
      t.vorn.dispose();
      t.kante?.dispose();
    }
  }

  int get _punkte => hinten.width * hinten.height * (kante == null ? 2 : 3);

  /// In welcher Größe eine Büste von [size] gemalt wird.
  ///
  /// Im Browser fast immer in derselben, die zum Fenster passt: Braucht ein langer Satz mehr Platz,
  /// rücken die Figuren zusammen, und dafür soll nichts neu gemalt werden.
  static double stufe(BuildContext context, double size) {
    if (!Schonung.an || size < 240) return size;
    double auf(double x) => (x / 120).ceil() * 120;
    final fenster = MediaQuery.sizeOf(context);
    final ueblich = auf(math.min(fenster.height * 0.95, fenster.width * 1.1)).clamp(360.0, 1080.0);
    return size <= ueblich && size >= ueblich * 0.45 ? ueblich : auf(size);
  }
}

/// Malt im Browser nach und nach vor, wer in einem Gespräch noch an die Reihe kommt, damit der Satz
/// nicht auf das Gesicht warten muss. Zu sehen ist davon nichts.
class PortraitVorrat extends StatefulWidget {
  const PortraitVorrat(this.leute, {super.key, required this.size});

  /// Aussehen und Farbe wie bei [LebendesPortrait.kante] und [LebendesPortrait.accent].
  final List<(LookDef, Color)> leute;

  /// So groß stehen sie ungefähr im Bild.
  final double size;

  @override
  State<PortraitVorrat> createState() => _PortraitVorratState();
}

class _PortraitVorratState extends State<PortraitVorrat> {
  final _tafeln = <_Tafel>[];
  final _schritt = ValueNotifier<int>(-1);
  Timer? _takt;

  /// Der erste Satz steht schon, wenn das nächste Gesicht entsteht.
  static const _pause = Duration(milliseconds: 240);

  @override
  void initState() {
    super.initState();
    if (Schonung.an) _takt = Timer.periodic(_pause, (_) => _weiter());
  }

  void _weiter() {
    final n = _schritt.value + 1;
    if (n >= widget.leute.length * 3) return _takt?.cancel();
    if (n % 3 == 0) {
      final (look, farbe) = widget.leute[n ~/ 3];
      _tafeln.add(_Tafel.hole(PortraitPainter(look: look, background: false, accent: farbe, kante: farbe), _Tafel.stufe(context, widget.size), MediaQuery.devicePixelRatioOf(context)));
    }
    _schritt.value = n;
  }

  @override
  void dispose() {
    _takt?.cancel();
    _schritt.dispose();
    for (final t in _tafeln) {
      t.gib();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size.square(1), painter: _Vorzeichner(this));
}

/// Ein Bild ist mit `--wasm` erst fertig, wenn es zum ersten Mal gezeichnet wurde. Hier auf einem
/// halben Punkt.
class _Vorzeichner extends CustomPainter {
  _Vorzeichner(this.z) : super(repaint: z._schritt);

  final _PortraitVorratState z;

  @override
  void paint(Canvas c, Size size) {
    final n = z._schritt.value;
    if (n < 0) return;
    final t = z._tafeln[n ~/ 3];
    final i = [t.hinten, t.vorn, t.kante!][n % 3];
    c.drawImageRect(i, Offset.zero & Size(i.width.toDouble(), i.height.toDouble()), Offset.zero & const Size(0.5, 0.5), Paint()..filterQuality = FilterQuality.low);
  }

  @override
  bool shouldRepaint(_Vorzeichner alt) => false;
}

class _Lebensmaler extends CustomPainter {
  _Lebensmaler(this.z, this.tafel) : super(repaint: z._regung);

  final _LebendesPortraitState z;
  final _Tafel tafel;

  @override
  void paint(Canvas c, Size platz) {
    final size = Size.square(tafel.groesse);
    void bild(ui.Image i) => c.drawImageRect(i, Offset.zero & Size(i.width.toDouble(), i.height.toDouble()), Offset.zero & Size(i.width / tafel.dichte, i.height / tafel.dichte), Paint()..filterQuality = FilterQuality.medium);
    final m = z._maler(z._regung.value);
    final (a, masse) = m._bereit(size);
    c
      ..save()
      ..clipRect(Offset.zero & platz)
      ..scale(platz.width / size.width);
    bild(tafel.hinten);
    c
      ..save()
      ..scale(size.width / 100);
    m._imLicht(c, size, (c) => m._bueste(c, a, masse, size, const {_Teil.kopf}), mitKante: false);
    c.restore();
    bild(tafel.vorn);
    if (tafel.kante case final k?) bild(k);
    c.restore();
  }

  @override
  bool shouldRepaint(_Lebensmaler alt) => alt.tafel != tafel;
}
