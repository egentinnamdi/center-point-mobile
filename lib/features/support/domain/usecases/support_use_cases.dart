import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/support_models.dart';
import '../repositories/support_repository.dart';

final class GetSupportThreadUseCase
    implements UseCase<SupportThreadSnapshot, NoParams> {
  const GetSupportThreadUseCase(this._repository);

  final SupportRepository _repository;

  @override
  Future<Result<SupportThreadSnapshot>> call(NoParams params) {
    return _repository.getActiveThread();
  }
}

final class SendSupportMessageParams {
  const SendSupportMessageParams({
    required this.body,
    this.conversationId,
    this.subject,
  });

  final String body;
  final String? conversationId;
  final String? subject;
}

final class SendSupportMessageUseCase
    implements
        UseCase<({SupportConversation conversation, SupportMessage message}),
            SendSupportMessageParams> {
  const SendSupportMessageUseCase(this._repository);

  final SupportRepository _repository;

  @override
  Future<Result<({SupportConversation conversation, SupportMessage message})>>
      call(SendSupportMessageParams params) async {
    final trimmed = params.body.trim();
    if (trimmed.isEmpty) {
      return const Err(ValidationFailure('Type a message before sending.'));
    }
    if (trimmed.length > 2000) {
      return const Err(
        ValidationFailure('Message must be 2,000 characters or fewer.'),
      );
    }
    return _repository.sendMessage(
      body: trimmed,
      conversationId: params.conversationId,
      subject: params.subject,
    );
  }
}

final class StartNewSupportConversationUseCase
    implements UseCase<SupportThreadSnapshot, String?> {
  const StartNewSupportConversationUseCase(this._repository);

  final SupportRepository _repository;

  @override
  Future<Result<SupportThreadSnapshot>> call(String? subject) {
    return _repository.startNewConversation(subject: subject);
  }
}
