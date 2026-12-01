import '../../../../core/result/result.dart';
import '../entities/pnd_compliance_snapshot.dart';

/// Pure-Dart domain repository contract for PND compliance (`PND-01..05`).
abstract interface class PndComplianceRepository {
  Future<Result<PndComplianceSnapshot>> getComplianceSnapshot();
}
