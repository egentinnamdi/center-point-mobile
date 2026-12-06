import '../../../../core/result/result.dart';
import '../entities/support_models.dart';

/// Pure-Dart repository boundary for Customer Support Chat.
abstract interface class SupportRepository {
  Future<Result<SupportThreadSnapshot>> getActiveThread();

  Future<Result<({SupportConversation conversation, SupportMessage message})>>
      sendMessage({
    required String body,
    String? conversationId,
    String? subject,
  });

  Future<Result<SupportThreadSnapshot>> startNewConversation({
    String? subject,
  });
}
