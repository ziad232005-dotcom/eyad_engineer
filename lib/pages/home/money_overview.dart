import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../utils/dashboard_stats.dart';
import '../../utils/format.dart';
import '../../widgets/stat_tile.dart';

/// The cash balance, large, beside what came in, went out and is owed.
class MoneyOverview extends StatelessWidget {
  const MoneyOverview({super.key, required this.money});

  final MoneyStats money;

  Widget _tile(String title, double value, Color color) =>
      StatTile(title: title, value: '${formatNumber(value)} ج.م', color: color);

  @override
  Widget build(BuildContext context) {
    final cash = StatTile(
      title: 'رصيد الخزنة',
      value: '${formatNumber(money.cashBalance)} ج.م',
      note: 'المقبوض ناقص المصروف',
      color: AppColors.goldLight,
      highlighted: true,
      large: true,
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        StatRow(
          tiles: [
            _tile('إجمالي المقبوض', money.received, AppColors.positive),
            _tile('إجمالي المصروف', money.spent, AppColors.negative),
          ],
        ),
        StatRow(
          tiles: [
            _tile('ليك عند الناس', money.owedToUs, AppColors.text),
            _tile('عليك للناس', money.weOwe, AppColors.warning),
          ],
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 720) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [cash, details],
          );
        }
        return Row(
          spacing: 14,
          children: [
            Expanded(flex: 3, child: SizedBox(height: 190, child: cash)),
            Expanded(flex: 4, child: details),
          ],
        );
      },
    );
  }
}
