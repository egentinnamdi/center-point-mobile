import 'package:intl/intl.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/cp_api_client.dart';
import '../../domain/entities/pnd_compliance_snapshot.dart';

/// Remote data source boundary for PND compliance status ([ApiEndpoints.kycIndividualStatus]).
abstract interface class PndComplianceRemoteDataSource {
  Future<PndComplianceSnapshot> fetchComplianceSnapshot();
}

/// Live HTTP implementation backed by `GET /v1/kyc/individual/status`.
final class HttpPndComplianceRemoteDataSource
    implements PndComplianceRemoteDataSource {
  HttpPndComplianceRemoteDataSource({required this.apiClient});

  final CpApiClient apiClient;

  static final NumberFormat _nairaFormat = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 2,
  );

  @override
  Future<PndComplianceSnapshot> fetchComplianceSnapshot() async {
    final data = await apiClient.getJson(
      ApiEndpoints.kycIndividualStatus,
      authMode: ApiAuthMode.session,
    );

    final user = data['user'] is Map<String, dynamic>
        ? data['user'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final kyc = data['kyc'] is Map<String, dynamic>
        ? data['kyc'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final account = data['account'] is Map<String, dynamic>
        ? data['account'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final firstName = (user['firstName'] as String? ?? '').trim();
    final lastName = (user['lastName'] as String? ?? '').trim();
    final fullName = '$firstName $lastName'.trim().isEmpty
        ? (account['accountName'] as String? ?? 'Center Point User')
        : '$firstName $lastName'.trim();

    final initials = _extractInitials(firstName, lastName, fullName);
    final accountNumber = (account['formattedAccountNumber'] ??
        account['accountNumber'] ??
        'Pending') as String;
    final bankName = (account['bankName'] as String?) ?? '9PSB';

    final rawBalance = account['balanceKobo'] ?? account['availableBalanceKobo'];
    final availableKobo = (rawBalance as num?)?.toInt() ?? 0;
    final balanceFormatted = _nairaFormat.format(availableKobo / 100.0);

    final accountType = (user['accountType'] as String?) ?? 'individual';
    final isBusiness = accountType == 'business';
    final kyb = data['kyb'] is Map<String, dynamic>
        ? data['kyb'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final idType = ((kyc['idType'] as String?) ?? (isBusiness ? 'cac' : 'nin'))
        .toUpperCase();
    final idVerified = kyc['idVerified'] as bool? ?? false;
    final faceVerified = kyc['faceVerified'] as bool? ?? false;
    final matchScore = (kyc['faceMatchScore'] as num?)?.round();
    final reviewStatus = (kyc['reviewStatus'] as String?) ?? 'pending_review';
    final reviewNote = (kyc['reviewNote'] as String?)?.trim();
    final kycStatus = (user['kycStatus'] as String?) ?? '';
    final pndActive = account['pndActive'] as bool? ?? (kycStatus != 'verified');

    final statusBadgeLabel = switch (reviewStatus) {
      'approved' => 'Verified',
      'action_needed' || 'action_required' => 'Action needed',
      'rejected' => 'Declined',
      _ => pndActive ? 'In review' : 'Verified',
    };

    final rcNumber = (kyb['rcNumber'] as String? ?? '').trim();

    return PndComplianceSnapshot(
      accountHolderName: fullName,
      initials: initials,
      accountNumber: accountNumber,
      bankName: bankName,
      balanceFormatted: balanceFormatted,
      statusBadgeLabel: statusBadgeLabel,
      actionReason: (reviewNote != null && reviewNote.isNotEmpty)
          ? reviewNote
          : (isBusiness
              ? 'One or more business documents need review before we can lift Post-No-Debit.'
              : 'Your selfie needs another look before we can lift Post-No-Debit.'),
      actionTip: isBusiness
          ? 'Tip: Make sure your CAC certificate and utility bill are clear and legible.'
          : 'Tip: Face a window or bright light and hold your phone at eye level.',
      actionBadgeLabel: reviewStatus == 'action_needed'
          ? 'Resubmission requested'
          : (isBusiness ? 'Document check needed' : 'Selfie check needed'),
      pndActive: pndActive,
      reviewStatus: reviewStatus,
      reviewNote: reviewNote,
      timelineSteps: [
        const VerificationTimelineStep(
          title: 'Phone number',
          subtitle: 'Verified via SMS OTP',
          state: VerificationStepState.completed,
        ),
        VerificationTimelineStep(
          title: isBusiness ? 'Business details & CAC' : 'Personal details',
          subtitle: isBusiness
              ? (rcNumber.isNotEmpty ? 'Submitted ($rcNumber)' : 'Submitted')
              : (firstName.isNotEmpty ? 'Submitted ($fullName)' : 'Submitted'),
          state: VerificationStepState.completed,
        ),
        VerificationTimelineStep(
          title: isBusiness ? 'Directors & documents' : '$idType + selfie match',
          subtitle: isBusiness
              ? 'Submitted for compliance review'
              : (faceVerified
                  ? 'Match score ${matchScore ?? 98}%'
                  : (idVerified ? 'Awaiting selfie' : 'Pending')),
          state: (isBusiness || faceVerified)
              ? VerificationStepState.completed
              : VerificationStepState.inProgress,
        ),
        VerificationTimelineStep(
          title: 'Compliance review',
          subtitle: pndActive
              ? (isBusiness
                  ? 'In progress · 1–2 working days'
                  : 'In progress · usually within 24 hrs')
              : 'Approved',
          state: pndActive
              ? VerificationStepState.inProgress
              : VerificationStepState.completed,
        ),
        VerificationTimelineStep(
          title: 'Full account access',
          subtitle: 'Transfers, bills & cards',
          state: pndActive
              ? VerificationStepState.locked
              : VerificationStepState.completed,
        ),
      ],
      recentActivities: const [],
    );
  }

  String _extractInitials(String first, String last, String fallback) {
    if (first.isNotEmpty && last.isNotEmpty) {
      return '${first[0]}${last[0]}'.toUpperCase();
    }
    final parts = fallback.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (parts.isNotEmpty) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'CP';
  }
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
