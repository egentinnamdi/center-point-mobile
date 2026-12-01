import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/pnd_compliance_snapshot.dart';

/// Remote data source boundary for PND compliance status ([ApiEndpoints.pndStatus]).
abstract interface class PndComplianceRemoteDataSource {
  Future<PndComplianceSnapshot> fetchComplianceSnapshot();
}

/// Frontend-only stub implementation of [PndComplianceRemoteDataSource].
final class StubPndComplianceRemoteDataSource
    implements PndComplianceRemoteDataSource {
  const StubPndComplianceRemoteDataSource({
    this.simulatedLatency = const Duration(milliseconds: 150),
  });

  final Duration simulatedLatency;

  @override
  Future<PndComplianceSnapshot> fetchComplianceSnapshot() async {
    // TODO(backend-api): GET ${ApiEndpoints.pndVerificationStatus}
    final _ = ApiEndpoints.pndVerificationStatus;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return const PndComplianceSnapshot(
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
  }
}
