import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/pnd_compliance_snapshot.dart';
import '../../domain/repositories/pnd_compliance_repository.dart';
import '../datasources/pnd_compliance_remote_data_source.dart';

/// Concrete [PndComplianceRepository] mapping DataSource responses to [Result].
final class PndComplianceRepositoryImpl implements PndComplianceRepository {
  PndComplianceRepositoryImpl({required this.remoteDataSource});

  final PndComplianceRemoteDataSource remoteDataSource;

  @override
  Future<Result<PndComplianceSnapshot>> getComplianceSnapshot() async {
    try {
      final snapshot = await remoteDataSource.fetchComplianceSnapshot();
      return Success(snapshot);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Could not load verification status.'));
    }
  }
}
