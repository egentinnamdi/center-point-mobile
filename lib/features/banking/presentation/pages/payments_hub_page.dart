import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../controllers/banking_controller.dart';

/// `APP-11` — Payments Hub (Tab 1 inside [MainBankingShellPage]).
class PaymentsHubPage extends StatefulWidget {
  const PaymentsHubPage({
    super.key,
    required this.controller,
  });

  final BankingController controller;

  @override
  State<PaymentsHubPage> createState() => _PaymentsHubPageState();
}

class _PaymentsHubPageState extends State<PaymentsHubPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showComingSoon(String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label biller integration coming in the next release'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = [
      _HubSection(
        title: 'SEND MONEY',
        tiles: [
          _HubTileData(
            key: const Key('hub_to_bank'),
            label: 'To bank',
            icon: CpIconName.building,
            bgColor: AppColors.warmPeachTint,
            iconColor: AppColors.primaryOrange,
            onTap: () {
              widget.controller.setTransferMode(isCenterPointInternal: false);
              context.push(AppRoutes.sendRecipient);
            },
          ),
          _HubTileData(
            key: const Key('hub_to_cp'),
            label: 'To Center Point',
            icon: CpIconName.user,
            bgColor: AppColors.warmPeachTint,
            iconColor: AppColors.primaryOrange,
            onTap: () {
              widget.controller.setTransferMode(isCenterPointInternal: true);
              context.push(AppRoutes.sendRecipient);
            },
          ),
          _HubTileData(
            key: const Key('hub_scan_qr'),
            label: 'Scan to pay',
            icon: CpIconName.qr,
            bgColor: AppColors.warmPeachTint,
            iconColor: AppColors.primaryOrange,
            onTap: () => _showComingSoon('QR Scan to pay'),
          ),
        ],
      ),
      _HubSection(
        title: 'AIRTIME & DATA',
        tiles: [
          _HubTileData(
            key: const Key('hub_airtime'),
            label: 'Airtime',
            icon: CpIconName.phone,
            bgColor: AppColors.warningBg,
            iconColor: AppColors.warning,
            onTap: () => context.push(AppRoutes.buyAirtime),
          ),
          _HubTileData(
            key: const Key('hub_data'),
            label: 'Data',
            icon: CpIconName.wifi,
            bgColor: AppColors.infoBg,
            iconColor: AppColors.info,
            onTap: () => context.push(AppRoutes.buyData),
          ),
          _HubTileData(
            key: const Key('hub_internet'),
            label: 'Internet',
            icon: CpIconName.globe,
            bgColor: AppColors.infoBg,
            iconColor: AppColors.info,
            onTap: () => context.push(AppRoutes.buyData),
          ),
        ],
      ),
      _HubSection(
        title: 'PAY BILLS',
        tiles: [
          _HubTileData(
            key: const Key('hub_electricity'),
            label: 'Electricity',
            icon: CpIconName.bolt,
            bgColor: AppColors.warningBg,
            iconColor: AppColors.warning,
            onTap: () => context.push(AppRoutes.payElectricity),
          ),
          _HubTileData(
            key: const Key('hub_cable'),
            label: 'DStv / GOtv',
            icon: CpIconName.tv,
            bgColor: AppColors.successBg,
            iconColor: AppColors.success,
            onTap: () => _showComingSoon('DStv / GOtv'),
          ),
          _HubTileData(
            key: const Key('hub_betting'),
            label: 'Betting',
            icon: CpIconName.ball,
            bgColor: AppColors.successBg,
            iconColor: AppColors.success,
            onTap: () => _showComingSoon('Betting wallets'),
          ),
        ],
      ),
    ];

    final q = _query.trim().toLowerCase();
    final visibleSections = sections
        .map(
          (s) => _HubSection(
            title: s.title,
            tiles: q.isEmpty
                ? s.tiles
                : s.tiles
                    .where((t) => t.label.toLowerCase().contains(q))
                    .toList(growable: false),
          ),
        )
        .where((s) => s.tiles.isNotEmpty)
        .toList(growable: false);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Payments', style: AppTypography.headingLarge),
            const SizedBox(height: 12),

            // Search Billers Bar (`9:785`)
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
                      key: const Key('payments_hub_search'),
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v),
                      style: AppTypography.bodyMedium,
                      cursorColor: AppColors.primaryOrange,
                      decoration: InputDecoration(
                        hintText: 'Search billers',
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
                ],
              ),
            ),
            const SizedBox(height: 16),

            for (int s = 0; s < visibleSections.length; s++) ...[
              if (s > 0) const SizedBox(height: 16),
              Text(
                visibleSections[s].title,
                style: AppTypography.captionMedium.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (int i = 0; i < 3; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: i < visibleSections[s].tiles.length
                          ? _HubTile(data: visibleSections[s].tiles[i])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _HubSection {
  const _HubSection({required this.title, required this.tiles});
  final String title;
  final List<_HubTileData> tiles;
}

final class _HubTileData {
  const _HubTileData({
    required this.key,
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.onTap,
  });

  final Key key;
  final String label;
  final CpIconName icon;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;
}

class _HubTile extends StatelessWidget {
  const _HubTile({required this.data});

  final _HubTileData data;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: data.key,
        onTap: data.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: data.bgColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: CpIcon(
                    data.icon,
                    size: 22,
                    color: data.iconColor,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  data.label,
                  maxLines: 1,
                  style: AppTypography.captionMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
