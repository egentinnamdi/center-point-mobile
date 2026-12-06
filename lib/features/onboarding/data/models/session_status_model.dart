import '../../domain/entities/account_type.dart';
import '../../domain/entities/session_status.dart';

/// Data-layer DTO for `GET /v1/auth/session`.
final class SessionStatusModel {
  const SessionStatusModel({
    required this.hasActiveSession,
    this.accountType,
    this.pndActive = false,
    this.onboardingStep,
    this.accountHolderName,
    this.accountNumber,
  });

  factory SessionStatusModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : null;
    final account = json['account'] is Map<String, dynamic>
        ? json['account'] as Map<String, dynamic>
        : null;

    final rawType =
        (user?['accountType'] ?? json['accountType'] ?? json['account_type'])
            as String?;
    final hasSession =
        (json['hasActiveSession'] ?? json['has_active_session']) as bool? ??
            false;
    final kycStatus = user?['kycStatus'] as String?;
    final pndActive = account != null
        ? (account['pndActive'] as bool? ?? true)
        : (hasSession && kycStatus != 'verified');

    final firstName = (user?['firstName'] as String? ?? '').trim();
    final lastName = (user?['lastName'] as String? ?? '').trim();
    final fullName = '$firstName $lastName'.trim();

    return SessionStatusModel(
      hasActiveSession: hasSession,
      accountType: switch (rawType) {
        'individual' => AccountType.individual,
        'business' => AccountType.business,
        _ => null,
      },
      pndActive: pndActive,
      onboardingStep: user?['onboardingStep'] as String?,
      accountHolderName: fullName.isEmpty
          ? (account?['accountName'] as String?)
          : fullName,
      accountNumber: (account?['formattedAccountNumber'] ??
          account?['accountNumber']) as String?,
    );
  }

  final bool hasActiveSession;
  final AccountType? accountType;
  final bool pndActive;
  final String? onboardingStep;
  final String? accountHolderName;
  final String? accountNumber;

  Map<String, dynamic> toJson() => {
        'hasActiveSession': hasActiveSession,
        'accountType': accountType?.name,
        'pndActive': pndActive,
      };

  SessionStatus toEntity() => SessionStatus(
        hasActiveSession: hasActiveSession,
        accountType: accountType,
        pndActive: pndActive,
        onboardingStep: onboardingStep,
        accountHolderName: accountHolderName,
        accountNumber: accountNumber,
      );
}
