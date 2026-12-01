import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/pnd_compliance_snapshot.dart';
import '../repositories/pnd_compliance_repository.dart';

/// Fetches the current PND compliance & verification tracker snapshot (`PND-01..05`).
final class GetPndComplianceSnapshotUseCase
    implements UseCase<PndComplianceSnapshot, NoParams> {
  const GetPndComplianceSnapshotUseCase(this.repository);

  final PndComplianceRepository repository;

  @override
  Future<Result<PndComplianceSnapshot>> call(NoParams params) {
    return repository.getComplianceSnapshot();
  }
}
