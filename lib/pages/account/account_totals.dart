import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../utils/format.dart';
import '../../widgets/stat_tile.dart';
import '../people/source.dart';

/// Work, paid and remaining, above the records of one account.
class AccountTotals extends StatelessWidget {
  const AccountTotals({
    super.key,
    required this.source,
    required this.work,
    required this.paid,
    required this.openingBalance,
    this.held = 0,
    this.showHeld = false,
  });

  final Source source;
  final double work;
  final double paid;
  final double openingBalance;
  final double held;

  /// Shows the retention even when nothing is held.
  final bool showHeld;

  @override
  Widget build(BuildContext context) {
    final remaining = openingBalance + work - paid - held;
    // Companies are clients, so their balance is owed to us.
    final owedLabel = source == Source.companies
        ? 'المتبقي عليهم'
        : 'المتبقي ليه';

    return StatRow(
      tiles: [
        StatTile(
          title: 'إجمالي الشغل',
          value: '${formatNumber(work)} ج.م',
          note: openingBalance == 0
              ? null
              : 'رصيد قديم: ${formatNumber(openingBalance)}',
        ),
        StatTile(
          title: 'المدفوع',
          value: '${formatNumber(paid)} ج.م',
          color: AppColors.positive,
        ),
        StatTile(
          title: owedLabel,
          value: '${formatNumber(remaining)} ج.م',
          color: AppColors.goldLight,
          highlighted: true,
        ),
        if (held != 0 || showHeld)
          StatTile(
            title: 'ضمان أعمال محجوز',
            value: '${formatNumber(held)} ج.م',
          ),
      ],
    );
  }
}
