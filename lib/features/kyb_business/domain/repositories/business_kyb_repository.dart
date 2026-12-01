import '../../../../core/result/result.dart';
import '../entities/business_kyb_models.dart';

/// Pure-Dart domain repository contract for Business KYB (`BUS-01..05`).
abstract interface class BusinessKybRepository {
  Future<Result<void>> saveBusinessDetails({
    required String businessName,
    required String businessType,
    required String rcNumber,
    required String industry,
    required String businessEmail,
  });

  Future<Result<void>> saveAddressAndTax({
    required String registeredAddress,
    required String stateLga,
    required String tin,
    required String expectedMonthlyVolume,
  });

  Future<Result<BusinessDirector>> inviteDirector({
    required String fullName,
    required int sharePercent,
    required String emailOrPhone,
  });

  Future<Result<BusinessDocumentItem>> uploadDocument({
    required BusinessDocumentItem document,
  });

  Future<Result<BusinessKybSubmission>> submitKybApplication({
    required String businessName,
    required bool authorizedConfirmed,
  });
}
