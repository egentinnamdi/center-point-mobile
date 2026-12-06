import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/support_models.dart';
import '../../domain/repositories/support_repository.dart';
import '../datasources/support_remote_data_source.dart';

final class SupportRepositoryImpl implements SupportRepository {
  const SupportRepositoryImpl({required this.remoteDataSource});

  final SupportRemoteDataSource remoteDataSource;

  @override
  Future<Result<SupportThreadSnapshot>> getActiveThread() async {
    try {
      final snapshot = await remoteDataSource.fetchActiveThread();
      return Success(snapshot);
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (_) {
      return const Err(
        ServerFailure('Could not load support chat. Please try again.'),
      );
    }
  }

  @override
  Future<Result<({SupportConversation conversation, SupportMessage message})>>
      sendMessage({
    required String body,
    String? conversationId,
    String? subject,
  }) async {
    try {
      final res = await remoteDataSource.postMessage(
        body: body,
        conversationId: conversationId,
        subject: subject,
      );
      return Success(res);
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (_) {
      return const Err(
        ServerFailure('Could not send your message. Please try again.'),
      );
    }
  }

  @override
  Future<Result<SupportThreadSnapshot>> startNewConversation({
    String? subject,
  }) async {
    try {
      final snapshot = await remoteDataSource.postNewConversation(
        subject: subject,
      );
      return Success(snapshot);
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (_) {
      return const Err(
        ServerFailure('Could not start a new conversation. Please try again.'),
      );
    }
  }
}
