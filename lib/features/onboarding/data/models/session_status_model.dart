import '../../domain/entities/account_type.dart';
import '../../domain/entities/session_status.dart';

/// Data-layer DTO for `GET /v1/auth/session`.
final class SessionStatusModel {
  const SessionStatusModel({
    required this.hasActiveSession,
    this.accountType,
  });

  factory SessionStatusModel.fromJson(Map<String, dynamic> json) {
    final rawType = json['account_type'] as String?;
    return SessionStatusModel(
      hasActiveSession: json['has_active_session'] as bool? ?? false,
      accountType: switch (rawType) {
        'individual' => AccountType.individual,
        'business' => AccountType.business,
        _ => null,
      },
    );
  }

  final bool hasActiveSession;
  final AccountType? accountType;

  Map<String, dynamic> toJson() => {
        'has_active_session': hasActiveSession,
        'account_type': accountType?.name,
      };

  SessionStatus toEntity() => SessionStatus(
        hasActiveSession: hasActiveSession,
        accountType: accountType,
      );
}
