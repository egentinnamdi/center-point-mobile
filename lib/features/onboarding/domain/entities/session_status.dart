import 'account_type.dart';

/// Pure-Dart domain entity representing the user's active session state (`ONB-01`).
final class SessionStatus {
  const SessionStatus({
    required this.hasActiveSession,
    this.accountType,
  });

  final bool hasActiveSession;
  final AccountType? accountType;
}
