import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_pnd_banner.dart';
import '../controllers/individual_kyc_controller.dart';

/// `IND-05 · Account created (PND)` (`3:518`).
class AccountCreatedPndPage extends StatefulWidget {
  const AccountCreatedPndPage({super.key, required this.controller});

  final IndividualKycController controller;

  @override
  State<AccountCreatedPndPage> createState() => _AccountCreatedPndPageState();
}

class _AccountCreatedPndPageState extends State<AccountCreatedPndPage> {
  bool _copied = false;

  Future<void> _copyAccountNumber() async {
    final acct = widget.controller.provisionedAccountNumber.replaceAll(' ', '');
    await Clipboard.setData(ClipboardData(text: acct));
    if (!mounted) return;
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Account number copied'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final ctrl = widget.controller;
              final firstName = ctrl.provisionedFirstName;
              final fullName = ctrl.fullName.isEmpty
                  ? 'Center Point User'
                  : ctrl.fullName;

              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                width: 88,
                                height: 88,
                                decoration: const BoxDecoration(
                                  color: AppColors.successBg,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: const BoxDecoration(
                                    color: AppColors.success,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: const CpIcon(
                                    CpIconName.check,
                                    size: 32,
                                    color: AppColors.surface,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'You’re in, $firstName! 🎉',
                              style: AppTypography.headingLarge,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Your account is ready to receive money. We’re reviewing your details — full access usually within 24 hours.',
                              style: AppTypography.bodyLarge,
                            ),
                            const SizedBox(height: 20),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Your Center Point account number',
                                    style: AppTypography.captionMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            ctrl.provisionedAccountNumber,
                                            style: AppTypography.displayMedium,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: _copyAccountNumber,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.warmPeachTint,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              CpIcon(
                                                _copied
                                                    ? CpIconName.check
                                                    : CpIconName.copy,
                                                size: 16,
                                                color: AppColors.primaryOrange,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                _copied ? 'Copied' : 'Copy',
                                                style: AppTypography
                                                    .captionMedium
                                                    .copyWith(
                                                      color: AppColors
                                                          .primaryOrange,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '$fullName · ${ctrl.provisionedBankName}',
                                    style: AppTypography.bodyMedium.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            CpPndBanner(
                              onTap: () =>
                                  context.push(AppRoutes.pndVerificationStatus),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                    CpButton(
                      label: 'Go to home',
                      onPressed: () => context.go(AppRoutes.pndHomeRestricted),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
