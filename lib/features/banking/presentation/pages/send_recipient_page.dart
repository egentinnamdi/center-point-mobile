import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../domain/entities/banking_catalog.dart';
import '../../domain/entities/banking_models.dart';
import '../controllers/banking_controller.dart';

/// `APP-02` — Send Money (Recipient selection & NIP Name Enquiry).
class SendRecipientPage extends StatefulWidget {
  const SendRecipientPage({
    super.key,
    required this.controller,
  });

  final BankingController controller;

  @override
  State<SendRecipientPage> createState() => _SendRecipientPageState();
}

class _SendRecipientPageState extends State<SendRecipientPage> {
  late final TextEditingController _accountController;

  @override
  void initState() {
    super.initState();
    widget.controller.ensureLoaded();
    _accountController = TextEditingController(
      text: widget.controller.recipientAccountNumber,
    );
  }

  @override
  void dispose() {
    _accountController.dispose();
    super.dispose();
  }

  Future<void> _openBankPicker() async {
    final selected = await showModalBottomSheet<BankInfo>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Select bank',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.brandNavy,
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: BankingCatalog.nigerianBanks.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (context, index) {
                      final bank = BankingCatalog.nigerianBanks[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Color(bank.badgeColorHex),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              bank.shortCode,
                              style: AppTypography.captionMedium.copyWith(
                                color: AppColors.surface,
                              ),
                            ),
                          ),
                        ),
                        title: Text(bank.name, style: AppTypography.labelMedium),
                        onTap: () => Navigator.of(context).pop(bank),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null) {
      widget.controller.selectBank(selected);
    }
  }

  Future<void> _openBeneficiariesSheet() async {
    final picked = await showModalBottomSheet<BeneficiaryContact>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        final list = widget.controller.beneficiaries;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Saved beneficiaries',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.brandNavy,
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: list.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (context, index) {
                      final ben = list[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Color(ben.avatarBgHex),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              ben.initials,
                              style: AppTypography.labelMedium.copyWith(
                                color: AppColors.brandNavy,
                              ),
                            ),
                          ),
                        ),
                        title: Text(ben.fullName, style: AppTypography.labelMedium),
                        subtitle: Text(
                          '${ben.bankName} · ${ben.accountNumber}',
                          style: AppTypography.captionMedium,
                        ),
                        onTap: () => Navigator.of(context).pop(ben),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (picked != null) {
      widget.controller.selectBeneficiary(picked);
      _accountController.text = picked.accountNumber;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        return Scaffold(
          backgroundColor: AppColors.canvas,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CpHeader(
                          title: 'Send money',
                          onBack: () => context.pop(),
                        ),
                        const SizedBox(height: 18),

                        // Segmented mode toggle (`7:663`)
                        Container(
                          height: 48,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.borderSubtle,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              _SegmentTab(
                                label: 'To bank account',
                                isActive: !c.isCenterPointInternal,
                                onTap: () => c.setTransferMode(
                                  isCenterPointInternal: false,
                                ),
                              ),
                              const SizedBox(width: 4),
                              _SegmentTab(
                                label: 'To Center Point',
                                isActive: c.isCenterPointInternal,
                                onTap: () => c.setTransferMode(
                                  isCenterPointInternal: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Bank Selector (`7:675`)
                        if (!c.isCenterPointInternal) ...[
                          Text('Bank', style: AppTypography.labelMedium),
                          const SizedBox(height: 8),
                          Material(
                            color: AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(
                                color: AppColors.border,
                                width: 1.5,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              key: const Key('send_bank_selector'),
                              onTap: _openBankPicker,
                              child: SizedBox(
                                height: 52,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: Color(
                                            c.selectedBank.badgeColorHex,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            c.selectedBank.shortCode,
                                            style: AppTypography.captionMedium
                                                .copyWith(
                                              color: AppColors.surface,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          c.selectedBank.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.inputValue,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const CpIcon(
                                        CpIconName.chevronDown,
                                        size: 18,
                                        color: AppColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],

                        // Account Number + Verified Name Pill (`7:683`)
                        Text(
                          c.isCenterPointInternal
                              ? 'Center Point account number'
                              : 'Account number',
                          style: AppTypography.labelMedium,
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 52,
                          child: TextField(
                            key: const Key('send_account_number_input'),
                            controller: _accountController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            onChanged: c.updateRecipientAccountNumber,
                            style: AppTypography.inputValue,
                            cursorColor: AppColors.primaryOrange,
                            decoration: InputDecoration(
                              hintText: '0123456789',
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.primaryOrange,
                                  width: 2,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.primaryOrange,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (c.isResolvingRecipient)
                          Row(
                            children: [
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primaryOrange,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Verifying account name...',
                                style: AppTypography.captionMedium,
                              ),
                            ],
                          )
                        else if (c.resolvedRecipientName != null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.successBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const CpIcon(
                                    CpIconName.check,
                                    size: 14,
                                    color: AppColors.success,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      c.resolvedRecipientName!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.captionMedium.copyWith(
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (c.errorMessage != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            c.errorMessage!,
                            style: AppTypography.captionMedium.copyWith(
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),

                        // Recent beneficiaries (`7:709`)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Recent',
                                style: AppTypography.titleLarge,
                              ),
                            ),
                            GestureDetector(
                              onTap: _openBeneficiariesSheet,
                              child: Text(
                                'Beneficiaries',
                                style: AppTypography.labelMedium.copyWith(
                                  color: AppColors.primaryOrange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (int i = 0; i < c.beneficiaries.length; i++) ...[
                                if (i > 0) const SizedBox(width: 16),
                                GestureDetector(
                                  onTap: () {
                                    final ben = c.beneficiaries[i];
                                    c.selectBeneficiary(ben);
                                    _accountController.text = ben.accountNumber;
                                  },
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 52,
                                        height: 52,
                                        decoration: BoxDecoration(
                                          color: Color(
                                            c.beneficiaries[i].avatarBgHex,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            c.beneficiaries[i].initials,
                                            style: AppTypography.labelMedium
                                                .copyWith(
                                              color: AppColors.brandNavy,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        c.beneficiaries[i].firstName,
                                        style: AppTypography.captionMedium
                                            .copyWith(
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: CpButton(
                    key: const Key('send_recipient_continue_btn'),
                    label: 'Continue',
                    onPressed: c.canProceedToAmount
                        ? () => context.push(AppRoutes.sendAmount)
                        : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: isActive ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelMedium.copyWith(
              color: isActive ? AppColors.brandNavy : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
