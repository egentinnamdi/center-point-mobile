import 'account_type.dart';

/// Pure-Dart domain entity representing the user's active session state (`ONB-01`).
final class SessionStatus {
  const SessionStatus({
    required this.hasActiveSession,
    this.accountType,
    this.pndActive = false,
    this.onboardingStep,
    this.accountHolderName,
    this.accountNumber,
  });

  final bool hasActiveSession;
  final AccountType? accountType;
  final bool pndActive;
  final String? onboardingStep;
  final String? accountHolderName;
  final String? accountNumber;
}
