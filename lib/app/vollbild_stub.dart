/// Außerhalb des Browsers: Dort steuert `Rechner` das Fenster selbst.
bool get vollbildMoeglich => false;
bool get vollbildAn => false;
Future<void> vollbildImBrowser(bool an) async {}
void vollbildBeobachten(void Function(bool an) wechsel) {}
