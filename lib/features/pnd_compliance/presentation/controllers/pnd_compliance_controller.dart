import 'package:flutter/foundation.dart';
import '../../../../core/usecase/use_case.dart';
import '../../domain/entities/pnd_compliance_snapshot.dart';
import '../../domain/usecases/get_pnd_compliance_snapshot_use_case.dart';

/// Presentation controller for PND Compliance states (`PND-01..05`).
/// Depends strictly inward on Domain UseCase & Entity—zero Data imports.
final class PndComplianceController extends ChangeNotifier {
  PndComplianceController({
    required this.getPndComplianceSnapshotUseCase,
    this.useLiveBackend = false,
  }) : _snapshot = useLiveBackend ? _liveInitialSnapshot : _demoStubSnapshot;

  final GetPndComplianceSnapshotUseCase getPndComplianceSnapshotUseCase;
  final bool useLiveBackend;

  /// Only enabled in local stub/widget-test mode (`useLiveBackend == false`).
  /// Live app users MUST NEVER be able to self-approve from inside the app.
  bool get allowPreviewControls => !useLiveBackend;

  static const PndComplianceSnapshot _liveInitialSnapshot =
      PndComplianceSnapshot(
    accountHolderName: 'Center Point Account',
    initials: 'CP',
    accountNumber: 'Loading…',
    bankName: '9PSB',
    balanceFormatted: '₦0.00',
    statusBadgeLabel: 'In review',
    actionReason:
        'Your verification needs another look before we can lift Post-No-Debit.',
    actionTip:
        'Tip: Face a window or bright light and hold your phone at eye level.',
    actionBadgeLabel: 'Resubmission requested',
    pndActive: true,
    reviewStatus: 'pending_review',
    timelineSteps: [
      VerificationTimelineStep(
        title: 'Phone number',
        subtitle: 'Verified via SMS OTP',
        state: VerificationStepState.completed,
      ),
      VerificationTimelineStep(
        title: 'Personal details',
        subtitle: 'Submitted',
        state: VerificationStepState.completed,
      ),
      VerificationTimelineStep(
        title: 'Identity & selfie check',
        subtitle: 'Submitted for review',
        state: VerificationStepState.completed,
      ),
      VerificationTimelineStep(
        title: 'Compliance review',
        subtitle: 'Pending admin approval · usually within 24 hrs',
        state: VerificationStepState.inProgress,
      ),
      VerificationTimelineStep(
        title: 'Full account access',
        subtitle: 'Transfers, bills & cards',
        state: VerificationStepState.locked,
      ),
    ],
    recentActivities: [],
  );

  static const PndComplianceSnapshot _demoStubSnapshot = PndComplianceSnapshot(
    accountHolderName: 'Adaeze Nwosu',
    initials: 'AN',
    accountNumber: '9012 345 678',
    bankName: '9PSB',
    balanceFormatted: '₦25,000.00',
    statusBadgeLabel: 'In review',
    actionReason:
        'Your selfie was blurry and we couldn’t match it to your NIN photo.',
    actionTip:
        'Tip: Face a window or bright light and hold your phone at eye level.',
    actionBadgeLabel: 'Selfie check failed',
    timelineSteps: [
      VerificationTimelineStep(
        title: 'Phone number',
        subtitle: 'Verified · 21 Oct, 9:01 AM',
        state: VerificationStepState.completed,
      ),
      VerificationTimelineStep(
        title: 'Personal details',
        subtitle: 'Submitted',
        state: VerificationStepState.completed,
      ),
      VerificationTimelineStep(
        title: 'NIN + selfie match',
        subtitle: 'Match score 98%',
        state: VerificationStepState.completed,
      ),
      VerificationTimelineStep(
        title: 'Compliance review',
        subtitle: 'Started 9:14 AM · usually within 24 hrs',
        state: VerificationStepState.inProgress,
      ),
      VerificationTimelineStep(
        title: 'Full account access',
        subtitle: 'Transfers, bills & cards',
        state: VerificationStepState.locked,
      ),
    ],
    recentActivities: [
      PndActivityItem(
        initials: 'CO',
        title: 'Chinedu Okafor',
        subtitle: 'Transfer in · Today, 9:12 AM',
        amountLabel: '+₦25,000',
        isCredit: true,
      ),
      PndActivityItem(
        title: 'Welcome to Center Point',
        subtitle: 'Account opened · Today',
      ),
    ],
  );

  PndComplianceSnapshot _snapshot;
  PndComplianceSnapshot get snapshot => _snapshot;

  bool _hideBalance = false;
  bool get hideBalance => _hideBalance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void toggleHideBalance() {
    _hideBalance = !_hideBalance;
    notifyListeners();
  }

  Future<void> refreshStatus() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    final result = await getPndComplianceSnapshotUseCase(const NoParams());
    _isLoading = false;
    result.fold(
      onSuccess: (data) => _snapshot = data,
      onFailure: (_) {},
    );
    notifyListeners();
  }
}
