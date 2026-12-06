import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../domain/entities/banking_models.dart';
import '../controllers/banking_controller.dart';
import '../widgets/transaction_row_tile.dart';

/// `APP-09` — Transaction History (Tab 2 inside [MainBankingShellPage]).
class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({
    super.key,
    required this.controller,
  });

  final BankingController controller;

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    widget.controller.ensureLoaded();
    _searchController = TextEditingController(
      text: widget.controller.historySearchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final items = c.filteredTransactions;

        // Group items by dateGroup preserving chronological order
        final grouped = <String, List<BankingTransaction>>{};
        for (final tx in items) {
          grouped.putIfAbsent(tx.dateGroup, () => []).add(tx);
        }

        return SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header (`8:860`)
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Transactions',
                        style: AppTypography.headingLarge,
                      ),
                    ),
                    Material(
                      color: AppColors.surface,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: const Key('history_export_btn'),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Account statement exported (PDF & CSV ready)',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: CpIcon(
                              CpIconName.download,
                              size: 20,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Search Bar (`8:870`)
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      const CpIcon(
                        CpIconName.search,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          key: const Key('history_search_input'),
                          controller: _searchController,
                          onChanged: c.updateHistorySearch,
                          style: AppTypography.bodyMedium,
                          cursorColor: AppColors.primaryOrange,
                          decoration: InputDecoration(
                            hintText: 'Search name, bank or reference',
                            hintStyle: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const CpIcon(
                        CpIconName.sliders,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Filter Pills (`8:871`)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (int i = 0;
                          i < TransactionHistoryFilter.values.length;
                          i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        _FilterChip(
                          filter: TransactionHistoryFilter.values[i],
                          isActive: c.historyFilter ==
                              TransactionHistoryFilter.values[i],
                          onTap: () => c.setHistoryFilter(
                            TransactionHistoryFilter.values[i],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                if (grouped.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 36,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Builder(
                      builder: (_) {
                        final hasFilter = c.historySearchQuery.trim().isNotEmpty ||
                            c.historyFilter != TransactionHistoryFilter.all;
                        return Column(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(
                                color: AppColors.canvas,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: CpIcon(
                                hasFilter
                                    ? CpIconName.search
                                    : CpIconName.receipt,
                                size: 24,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              hasFilter
                                  ? 'No matching transactions'
                                  : 'No transactions yet',
                              style: AppTypography.labelMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hasFilter
                                  ? 'Try clearing your search or switching filter.'
                                  : 'Your transfers, deposits, and bill payments will appear here.',
                              textAlign: TextAlign.center,
                              style: AppTypography.captionMedium,
                            ),
                          ],
                        );
                      },
                    ),
                  )
                else
                  for (final entry in grouped.entries) ...[
                    Text(
                      entry.key,
                      style: AppTypography.captionMedium.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < entry.value.length; i++) ...[
                            if (i > 0)
                              const Divider(height: 1, color: AppColors.border),
                            TransactionRowTile(
                              transaction: entry.value[i],
                              onTap: () {
                                c.selectTransaction(entry.value[i]);
                                context.push(AppRoutes.transactionDetails);
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.filter,
    required this.isActive,
    required this.onTap,
  });

  final TransactionHistoryFilter filter;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('history_filter_${filter.name}'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.brandNavy : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          filter.label,
          style: AppTypography.labelMedium.copyWith(
            color: isActive ? AppColors.surface : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
