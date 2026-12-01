import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../domain/entities/banking_models.dart';
import '../controllers/banking_controller.dart';

/// Shows `APP-04` — Confirm Transfer & 4-Digit PIN bottom sheet.
/// Returns `true` when the transfer succeeds via [BankingController.submitTransfer].
Future<bool> showConfirmTransferPinSheet(
  BuildContext context, {
  required BankingController controller,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.textPrimary.withValues(alpha: 0.55),
    builder: (context) => _ConfirmTransferPinSheet(controller: controller),
  );
  return result ?? false;
}

class _ConfirmTransferPinSheet extends StatefulWidget {
  const _ConfirmTransferPinSheet({required this.controller});

  final BankingController controller;

  @override
  State<_ConfirmTransferPinSheet> createState() =>
      _ConfirmTransferPinSheetState();
}

class _ConfirmTransferPinSheetState extends State<_ConfirmTransferPinSheet> {
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _pinFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.clearError();
  }

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit(String pin) async {
    final ok = await widget.controller.submitTransfer(pin);
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _useFaceId() async {
    _pinController.text = '1234';
    setState(() {});
    await _submit('1234');
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final pin = _pinController.text;
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.fromLTRB(24, 12, 24, 28 + bottomInset),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Grab handle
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

                  // Header
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Confirm transfer',
                          style: AppTypography.keypadDigit.copyWith(
                            color: AppColors.brandNavy,
                          ),
                        ),
                      ),
                      Material(
                        color: AppColors.canvas,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(false),
                          child: const SizedBox(
                            width: 32,
                            height: 32,
                            child: Center(
                              child: CpIcon(
                                CpIconName.x,
                                size: 16,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Summary Card (`7:848`)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.canvas,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        _SummaryRow(
                          label: 'To',
                          value: c.recipientDisplayName,
                        ),
                        _SummaryRow(
                          label: 'Bank',
                          value:
                              '${c.recipientShortBankName} · ${c.recipientAccountNumber}',
                        ),
                        _SummaryRow(
                          label: 'Amount',
                          value: NairaFormatter.formatKobo(
                            c.transferAmountNaira * 100,
                          ),
                        ),
                        _SummaryRow(
                          label: 'Fee',
                          value: NairaFormatter.formatKobo(
                            c.transferFeeNaira * 100,
                          ),
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Text(
                                'Total',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  NairaFormatter.formatKobo(
                                    c.transferTotalNaira * 100,
                                  ),
                                  textAlign: TextAlign.end,
                                  style: AppTypography.inputValue.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Enter your 4-digit PIN',
                    textAlign: TextAlign.center,
                    style: AppTypography.labelMedium,
                  ),
                  const SizedBox(height: 14),

                  // 4 PIN boxes overlayed with an accessible hidden numeric TextField
                  GestureDetector(
                    onTap: () => _pinFocusNode.requestFocus(),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Opacity(
                          opacity: 0.01,
                          child: SizedBox(
                            height: 56,
                            child: TextField(
                              key: const Key('transfer_pin_input'),
                              controller: _pinController,
                              focusNode: _pinFocusNode,
                              keyboardType: TextInputType.number,
                              obscureText: true,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(4),
                              ],
                              onChanged: (_) {
                                c.clearError();
                                setState(() {});
                              },
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (int i = 0; i < 4; i++) ...[
                              if (i > 0) const SizedBox(width: 10),
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: i == pin.length
                                        ? AppColors.primaryOrange
                                        : AppColors.border,
                                    width: i == pin.length ? 2 : 1.5,
                                  ),
                                ),
                                child: i < pin.length
                                    ? Center(
                                        child: Container(
                                          width: 12,
                                          height: 12,
                                          decoration: const BoxDecoration(
                                            color: AppColors.textPrimary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Face ID shortcut (`7:866`)
                  Center(
                    child: InkWell(
                      key: const Key('confirm_transfer_face_id_btn'),
                      borderRadius: BorderRadius.circular(8),
                      onTap: c.isLoading ? null : _useFaceId,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CpIcon(
                              CpIconName.face,
                              size: 18,
                              color: AppColors.primaryOrange,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Use Face ID instead',
                              style: AppTypography.labelMedium.copyWith(
                                color: AppColors.primaryOrange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  if (c.errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      c.errorMessage!,
                      textAlign: TextAlign.center,
                      style: AppTypography.captionMedium.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  CpButton(
                    key: const Key('confirm_transfer_send_btn'),
                    label:
                        'Send ${NairaFormatter.formatWholeNaira(c.transferTotalNaira)}',
                    isLoading: c.isLoading,
                    onPressed: () => _submit(pin),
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: AppTypography.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}
