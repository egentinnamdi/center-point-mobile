import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_text_field.dart';
import '../../domain/entities/banking_catalog.dart';
import '../../domain/entities/banking_models.dart';
import '../controllers/banking_controller.dart';

/// `APP-08` — Pay Electricity (Disco Picker, Prepaid/Postpaid, Meter Verification).
class PayElectricityPage extends StatefulWidget {
  const PayElectricityPage({
    super.key,
    required this.controller,
  });

  final BankingController controller;

  @override
  State<PayElectricityPage> createState() => _PayElectricityPageState();
}

class _PayElectricityPageState extends State<PayElectricityPage> {
  late final TextEditingController _meterController;
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    widget.controller.ensureLoaded();
    _meterController = TextEditingController(
      text: widget.controller.meterNumber,
    );
    _amountController = TextEditingController(
      text: NairaFormatter.formatWholeNaira(widget.controller.electricityAmount),
    );
  }

  @override
  void dispose() {
    _meterController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _openDiscoPicker() async {
    final picked = await showModalBottomSheet<String>(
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
                  'Select distribution company',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.brandNavy,
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: BankingCatalog.electricityDiscos.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (context, index) {
                      final disco = BankingCatalog.electricityDiscos[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.warningBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: CpIcon(
                              CpIconName.bolt,
                              size: 16,
                              color: AppColors.warning,
                            ),
                          ),
                        ),
                        title: Text(disco, style: AppTypography.labelMedium),
                        onTap: () => Navigator.of(context).pop(disco),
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
      widget.controller.selectDisco(picked);
    }
  }

  Future<void> _onPayElectricity() async {
    final tx = await widget.controller.submitElectricityPayment();
    if (tx != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${tx.title} paid — token saved in your receipt!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pushReplacement(AppRoutes.transactionDetails);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final meter = c.verifiedMeter;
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
                          title: 'Electricity',
                          onBack: () => context.pop(),
                        ),
                        const SizedBox(height: 14),

                        // Distribution company selector (`8:814`)
                        Text(
                          'Distribution company',
                          style: AppTypography.labelMedium,
                        ),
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
                            key: const Key('electricity_disco_picker'),
                            onTap: _openDiscoPicker,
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
                                        color: AppColors.warningBg,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Center(
                                        child: CpIcon(
                                          CpIconName.bolt,
                                          size: 16,
                                          color: AppColors.warning,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        c.selectedDisco,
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
                        const SizedBox(height: 14),

                        // Prepaid / Postpaid Segmented Toggle (`8:801`)
                        Container(
                          height: 48,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.borderSubtle,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              _MeterSegment(
                                label: 'Prepaid',
                                isActive: c.isPrepaidMeter,
                                onTap: () => c.setPrepaidMeter(true),
                              ),
                              const SizedBox(width: 4),
                              _MeterSegment(
                                label: 'Postpaid',
                                isActive: !c.isPrepaidMeter,
                                onTap: () => c.setPrepaidMeter(false),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Meter Number
                        CpTextField(
                          label: 'Meter number',
                          controller: _meterController,
                          keyboardType: TextInputType.number,
                          hintText: 'Enter meter number',
                          onChanged: c.updateMeterNumber,
                        ),
                        const SizedBox(height: 14),

                        // Verified Customer Card (`8:822`)
                        if (c.isVerifyingMeter)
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
                                'Verifying meter details...',
                                style: AppTypography.captionMedium,
                              ),
                            ],
                          )
                        else if (meter != null)
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF2FBF5),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFBFE8CF),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: const BoxDecoration(
                                    color: AppColors.successBg,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: CpIcon(
                                      CpIconName.check,
                                      size: 16,
                                      color: AppColors.success,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        meter.customerName,
                                        style: AppTypography.labelMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        meter.customerAddress,
                                        style: AppTypography.captionMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 14),

                        // Amount Field
                        CpTextField(
                          label: 'Amount',
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          hintText: '₦10,000',
                          onChanged: c.updateElectricityAmount,
                        ),
                        const SizedBox(height: 12),

                        Text(
                          'Token will be sent by SMS and saved in your receipts.',
                          style: AppTypography.captionMedium,
                        ),

                        if (c.errorMessage != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            c.errorMessage!,
                            style: AppTypography.captionMedium.copyWith(
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: CpButton(
                    key: const Key('pay_electricity_submit_btn'),
                    label:
                        'Pay ${NairaFormatter.formatWholeNaira(c.electricityAmount)}',
                    isLoading: c.isLoading,
                    onPressed: meter != null && c.electricityAmount >= 500
                        ? _onPayElectricity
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

class _MeterSegment extends StatelessWidget {
  const _MeterSegment({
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
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: isActive ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: isActive ? AppColors.brandNavy : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
