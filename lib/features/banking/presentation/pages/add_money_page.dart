import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_status_pill.dart';
import '../controllers/banking_controller.dart';

/// `APP-12` — Add Money (9PSB NUBAN Virtual Account + USSD + Card Coming Soon).
class AddMoneyPage extends StatefulWidget {
  const AddMoneyPage({
    super.key,
    required this.controller,
  });

  final BankingController controller;

  @override
  State<AddMoneyPage> createState() => _AddMoneyPageState();
}

class _AddMoneyPageState extends State<AddMoneyPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => widget.controller.ensureLoaded());
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final rawDigits = controller.accountNumber.replaceAll(RegExp(r'\s+'), '');
        return Scaffold(
          backgroundColor: AppColors.canvas,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CpHeader(
                    title: 'Add money',
                    onBack: () => context.pop(),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Send money from any Nigerian bank app to this account. It reflects instantly.',
                    style: AppTypography.bodyLarge,
                  ),
                  const SizedBox(height: 16),

                  // Dark Navy Account Card (`9:917`)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.brandNavy,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bank',
                          style: AppTypography.captionMedium.copyWith(
                            color: AppColors.textOnDarkSubtle,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          controller.bankName,
                          style: AppTypography.inputValue.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.surface,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Account number',
                                    style: AppTypography.captionMedium.copyWith(
                                      color: AppColors.textOnDarkSubtle,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      controller.accountNumber,
                                      style: AppTypography.displayMedium
                                          .copyWith(
                                        color: AppColors.surface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Material(
                              color: AppColors.primaryOrange,
                              borderRadius: BorderRadius.circular(10),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                key: const Key('add_money_copy_btn'),
                                onTap: () {
                                  Clipboard.setData(
                                    ClipboardData(text: rawDigits),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Account number $rawDigits copied',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const CpIcon(
                                        CpIconName.copy,
                                        size: 16,
                                        color: AppColors.surface,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Copy',
                                        style: AppTypography.captionMedium
                                            .copyWith(
                                          color: AppColors.surface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Account name',
                          style: AppTypography.captionMedium.copyWith(
                            color: AppColors.textOnDarkSubtle,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          controller.accountHolderName,
                          style: AppTypography.inputValue.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.surface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  CpButton(
                    label: 'Share account details',
                    variant: CpButtonVariant.secondary,
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(
                          text:
                              '${controller.accountHolderName} · ${controller.bankName} · $rawDigits',
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Account details copied to share'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 18),

                  Text(
                    'OTHER WAYS',
                    style: AppTypography.captionMedium.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 12),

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
                        InkWell(
                          onTap: () {
                            Clipboard.setData(
                              ClipboardData(text: '*737*2*5000*$rawDigits#'),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'USSD string *737*2*5000*$rawDigits# copied',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.canvas,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(
                                    child: CpIcon(
                                      CpIconName.phone,
                                      size: 20,
                                      color: AppColors.brandNavy,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'USSD',
                                        style: AppTypography.labelMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Dial *737*…# from your GTBank line',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.captionMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const CpIcon(
                                  CpIconName.chevron,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.canvas,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Center(
                                  child: CpIcon(
                                    CpIconName.card,
                                    size: 20,
                                    color: AppColors.brandNavy,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Fund with debit card',
                                      style: AppTypography.labelMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Coming soon',
                                      style: AppTypography.captionMedium,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const CpStatusPill(
                                status: CpBadgeStatus.info,
                                label: 'Soon',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
