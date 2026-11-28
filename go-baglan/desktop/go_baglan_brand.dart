import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart' show translate;

class GoBaglanHeader extends StatelessWidget {
  const GoBaglanHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 2),
      child: Semantics(
        header: true,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Image.asset('assets/go-baglan-baslik.png',
              width: 192, height: 52, fit: BoxFit.contain,
              semanticLabel: 'GO Bağlan'),
        ),
      ),
    );
  }
}

class GoBaglanRecentEmpty extends StatelessWidget {
  const GoBaglanRecentEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (constraints.maxHeight >= 156) ...[
                Image.asset(
                  Theme.of(context).brightness == Brightness.dark
                      ? 'assets/destek-kucuk.png'
                      : 'assets/cihazlar-uygulama.png',
                  width: 180, height: 103,
                  fit: BoxFit.contain, excludeFromSemantics: true,
                ),
                const SizedBox(height: 10),
              ],
              Text(translate('empty_recent_tip'), textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      );
    });
  }
}
