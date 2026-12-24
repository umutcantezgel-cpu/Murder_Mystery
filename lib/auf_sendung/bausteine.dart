import 'package:flutter/material.dart';

import '../stil/stil.dart';

/// Ein Schalter mit Titel und einem Satz dazu.
class SendeSchalter extends StatelessWidget {
  const SendeSchalter({super.key, required this.titel, required this.text, required this.breit, required this.wert, required this.onChanged});
  final String titel, text;
  final bool breit, wert;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: Semantics(
        toggled: wert,
        label: '$titel. $text',
        onTap: () => onChanged(!wert),
        excludeSemantics: true,
        child: MTipp(
          onTap: () => onChanged(!wert),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                ExcludeFocus(child: MSchalter(wert: wert, onChanged: onChanged)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titel, style: s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.2, fontWeight: FontWeight.w700)),
                      Text(text, style: s.leise.copyWith(fontSize: breit ? 17 : 15, height: 1.25)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
