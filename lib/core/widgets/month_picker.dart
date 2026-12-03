import 'package:material_ui/material_ui.dart';

import '../utils/formatters.dart';
import '../utils/ist.dart';
import 'context_ext.dart';

/// ‹ November 2026 › with a list sheet on tap. [months] is newest first ("2026-11").
class MonthPicker extends StatelessWidget {
  const MonthPicker({super.key, required this.months, required this.selected, required this.onChanged});

  final List<String> months;
  final String selected;
  final ValueChanged<String> onChanged;

  /// The server's list, or the last 12 months when it sent none.
  static List<String> fallbackMonths([int count = 12]) {
    final today = Ist.today();
    return [
      for (var i = 0; i < count; i++) Ist.monthKey(DateTime(today.year, today.month - i)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final list = months.isEmpty ? fallbackMonths() : months;
    final index = list.indexOf(selected);
    final older = index >= 0 && index < list.length - 1 ? list[index + 1] : null;
    final newer = index > 0 ? list[index - 1] : null;
    final l = context.l10n;

    return Row(
      children: [
        IconButton(
          tooltip: l.previousMonth,
          onPressed: older == null ? null : () => onChanged(older),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Semantics(
            button: true,
            label: l.chooseMonth(Fmt.monthKey(selected)),
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _openSheet(context, list),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        Fmt.monthKey(selected),
                        style: context.text.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.expand_more_rounded, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: l.nextMonth,
          onPressed: newer == null ? null : () => onChanged(newer),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }

  Future<void> _openSheet(BuildContext context, List<String> list) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.6),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final m in list)
                ListTile(
                  title: Text(Fmt.monthKey(m)),
                  trailing: m == selected ? const Icon(Icons.check_rounded) : null,
                  selected: m == selected,
                  onTap: () => Navigator.of(ctx).pop(m),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && picked != selected) onChanged(picked);
  }
}
