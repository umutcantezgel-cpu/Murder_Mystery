import 'dart:math' as math;
import 'dart:ui';

/// Was in dem kleinen [feld] der Welt zu sehen ist, auch ein paar Bildpunkte über den Rand hinaus.
class Aufnahme {
  Aufnahme(this.feld, this.bild) : bytes = bild.approximateBytesUsed;

  final Rect feld;
  final Picture bild;

  /// So groß ist die Aufnahme. Ein Zeichenbefehl sind etwa vierzig Bytes.
  final int bytes;
}

/// Ein frisches Bild und was es kostet, es zu zeichnen (in Bytes seiner Aufnahme).
typedef Rohbild = ({Image bild, int kosten});

/// Ein Stück der Welt, das als Bild entsteht, wenn es zum ersten Mal gebraucht wird, oder schon vorher in Ruhe.
class Ausschnitt {
  Ausschnitt(this._aufnahmen, this.dichte) : dst = _aufnahmen.map((a) => a.feld).reduce((a, b) => a.expandToInclude(b)), kosten = _aufnahmen.fold(0, (s, a) => s + a.bytes);

  /// Rundum etwas mehr Bild: So mischt die Glättung an den Stößen Nachbarpunkte statt Leere hinein.
  static const rand = 2.0;

  List<Aufnahme> _aufnahmen;

  /// Wo es in der Welt liegt.
  final Rect dst;

  /// Bildpunkte je Welt-Bildpunkt.
  final double dichte;

  /// Siehe [Rohbild].
  final int kosten;
  Image? _bild;
  bool _versucht = false;

  /// Wo dieser Teil in seinem Bild liegt.
  Rect get quelle => Rect.fromLTWH(rand, rand, dst.width * dichte, dst.height * dichte);

  bool get wartet => !_versucht;

  Image? get bild {
    if (!_versucht) {
      _versucht = true;
      final rec = PictureRecorder();
      _male(Canvas(rec)
        ..translate(rand, rand)
        ..scale(dichte)
        ..translate(-dst.left, -dst.top));
      final pic = rec.endRecording();
      try {
        _bild = pic.toImageSync((dst.width * dichte).ceil() + 2 * rand.toInt(), (dst.height * dichte).ceil() + 2 * rand.toInt());
        _lasseLos();
      } catch (_) {
        // Dann wird es jedes Mal gezeichnet.
      } finally {
        pic.dispose();
      }
    }
    return _bild;
  }

  /// Zeichnet es auf Vorrat, `null`, wenn es schon da ist.
  Rohbild? get roh {
    if (!wartet) return null;
    final b = bild;
    return b == null ? null : (bild: b, kosten: kosten);
  }

  void zeichne(Canvas c, Paint p) {
    if (bild case final b?) {
      c.drawImageRect(b, quelle, dst, p);
    } else if (_aufnahmen.isNotEmpty) {
      c
        ..save()
        ..clipRect(dst)
        ..saveLayer(dst, Paint());
      _male(c);
      c
        ..restore()
        ..restore();
    }
  }

  /// Jede Aufnahme zeigt nur ihr Feld, am Rand des Ganzen auch die Punkte darum herum.
  void _male(Canvas c) {
    for (final Aufnahme(feld: f, :bild) in _aufnahmen) {
      const r = 3.0;
      c
        ..save()
        ..clipRect(Rect.fromLTRB(f.left == dst.left ? f.left - r : f.left, f.top == dst.top ? f.top - r : f.top, f.right == dst.right ? f.right + r : f.right, f.bottom == dst.bottom ? f.bottom + r : f.bottom), doAntiAlias: false)
        ..drawPicture(bild)
        ..restore();
    }
  }

  void _lasseLos() {
    for (final a in _aufnahmen) {
      a.bild.dispose();
    }
    _aufnahmen = const [];
  }

  void dispose() {
    _versucht = true;
    _lasseLos();
    _bild?.dispose();
    _bild = null;
  }
}

/// Bilder, die gleich gebraucht werden und die noch niemand sieht.
///
/// Mit --wasm entsteht ein Bild erst, wenn der Zeichenfaden es zum ersten Mal malt. Darum liegen sie winzig klein mit auf
/// dem Schirm, bis er ein Bild fertig meldet, in dem sie waren. Erst dann kommt Nachschub: Unter Last lässt der Browser
/// ganze Bilder aus, und alles Versäumte käme auf einmal.
class Vorrat {
  final List<({Image bild, int kosten, int zeit, int runde})> _offen = [];
  int _runde = 0;

  /// So viel Aufnahme (in Bytes) wird höchstens auf einmal gemalt.
  static const happen = 14000;

  /// So viel darf zugleich unterwegs sein (in Bytes, siehe [Rohbild]). Ein schneller Rechner bekommt bald mehr.
  double kraft = happen * 1.0;

  /// Um so viele Millisekunden darf Nachschub ein Bild verlängern. Solange der Spieler steht, stört auch mehr niemanden.
  double get spielraum => _spielraum;
  double _spielraum = beimGehen;
  set spielraum(double ms) {
    kraft = (kraft * ms / _spielraum).clamp(1000.0, _hoechstens);
    _spielraum = ms;
  }

  static const beimGehen = 12.0, imStehen = 60.0;

  /// Meldet niemand, wann ein Bild fertig ist (Tests ohne Fenster), zählt jedes sofort.
  bool ohneMeldung = false;

  /// So viele Millisekunden dauert ein Bild ohne Nachschub.
  double _ruhig = 0;

  int get _unterwegs => _offen.fold(0, (s, o) => s + o.kosten);
  bool get frei => _offen.isEmpty || _unterwegs < kraft;
  Iterable<Image> get bilder => _offen.map((o) => o.bild);

  /// Beginnt ein Bild des Spiels. Bleibt die Meldung aus, geht es nach einer halben Sekunde trotzdem weiter.
  void beginne() {
    _runde++;
    _raeume((o) => ohneMeldung || _runde - o.runde > 30);
  }

  /// [roh] ist zur Stelle [zeit] (Mikrosekunden des Bildtakts) dazugekommen.
  void gib(Rohbild roh, int zeit) => _offen.add((bild: roh.bild.clone(), kosten: math.max(1500, roh.kosten), zeit: zeit, runde: _runde));

  /// Ein Bild, das bei [begonnen] losging, ist nach [ms] gezeichnet.
  void gezeichnet(int begonnen, double ms) {
    final voll = !frei, vorher = _unterwegs;
    _raeume((o) => o.zeit <= begonnen);
    final kosten = vorher - _unterwegs, mehr = ms - _ruhig;
    if (kosten == 0) {
      _ruhig = _ruhig == 0 ? ms : _ruhig + mehr * 0.2;
    } else if (mehr > _spielraum / 2) {
      final passt = kosten / mehr * _spielraum;
      kraft = (kraft + (passt - kraft) * (passt < kraft ? 0.5 : 0.25)).clamp(1000.0, _hoechstens);
    } else if (voll) {
      // Beim Gehen schwankt die Zeit eines Bildes. Wer sich da schnell steigert, malt bald viel zu viel auf einmal.
      kraft = math.min(_hoechstens, kraft * (_spielraum > beimGehen ? 1.5 : 1.15));
    }
  }

  static const _hoechstens = 300000.0;

  void _raeume(bool Function(({Image bild, int kosten, int zeit, int runde})) weg) => _offen.removeWhere((o) {
    if (!weg(o)) return false;
    o.bild.dispose();
    return true;
  });

  void dispose() => _raeume((_) => true);
}
