import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart' show translate;

class GoBaglanHeader extends StatelessWidget {
  const GoBaglanHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 2),
      child: Semantics(
        label: 'GO Bağlan',
        header: true,
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/go-imza.png', width: 46, height: 37),
              const SizedBox(width: 9),
              Text(
                'Bağlan',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700, letterSpacing: -0.8,
                ),
              ),
            ],
          ),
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
                  'assets/destek-kucuk.png', width: 152, height: 100,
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
