import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/business_kyb_models.dart';
import '../repositories/business_kyb_repository.dart';

final class SaveBusinessDetailsParams {
  const SaveBusinessDetailsParams({
    required this.businessName,
    required this.businessType,
    required this.rcNumber,
    required this.industry,
    required this.businessEmail,
  });

  final String businessName;
  final String businessType;
  final String rcNumber;
  final String industry;
  final String businessEmail;
}

final class SaveBusinessDetailsUseCase
    implements UseCase<void, SaveBusinessDetailsParams> {
  const SaveBusinessDetailsUseCase(this.repository);
  final BusinessKybRepository repository;

  @override
  Future<Result<void>> call(SaveBusinessDetailsParams params) async {
    if (params.businessName.trim().isEmpty || params.rcNumber.trim().isEmpty) {
      return const Err(
        ValidationFailure('Enter your registered business name and RC/BN number.'),
      );
    }
    if (!params.businessEmail.contains('@')) {
      return const Err(ValidationFailure('Enter a valid business email.'));
    }
    return repository.saveBusinessDetails(
      businessName: params.businessName.trim(),
      businessType: params.businessType.trim(),
      rcNumber: params.rcNumber.trim(),
      industry: params.industry.trim(),
      businessEmail: params.businessEmail.trim(),
    );
  }
}

final class SaveBusinessAddressTaxParams {
  const SaveBusinessAddressTaxParams({
    required this.registeredAddress,
    required this.stateLga,
    required this.tin,
    required this.expectedMonthlyVolume,
  });

  final String registeredAddress;
  final String stateLga;
  final String tin;
  final String expectedMonthlyVolume;
}

final class SaveBusinessAddressTaxUseCase
    implements UseCase<void, SaveBusinessAddressTaxParams> {
  const SaveBusinessAddressTaxUseCase(this.repository);
  final BusinessKybRepository repository;

  @override
  Future<Result<void>> call(SaveBusinessAddressTaxParams params) async {
    if (params.registeredAddress.trim().isEmpty || params.tin.trim().isEmpty) {
      return const Err(
        ValidationFailure('Enter your registered address and Tax ID (TIN).'),
      );
    }
    return repository.saveAddressAndTax(
      registeredAddress: params.registeredAddress.trim(),
      stateLga: params.stateLga.trim(),
      tin: params.tin.trim(),
      expectedMonthlyVolume: params.expectedMonthlyVolume,
    );
  }
}

final class InviteDirectorParams {
  const InviteDirectorParams({
    required this.fullName,
    required this.sharePercent,
    required this.emailOrPhone,
  });

  final String fullName;
  final int sharePercent;
  final String emailOrPhone;
}

final class InviteDirectorUseCase
    implements UseCase<BusinessDirector, InviteDirectorParams> {
  const InviteDirectorUseCase(this.repository);
  final BusinessKybRepository repository;

  @override
  Future<Result<BusinessDirector>> call(InviteDirectorParams params) async {
    if (params.fullName.trim().isEmpty) {
      return const Err(ValidationFailure('Enter the director’s full name.'));
    }
    if (params.sharePercent < 1 || params.sharePercent > 100) {
      return const Err(
        ValidationFailure('Shareholding percentage must be between 1% and 100%.'),
      );
    }
    return repository.inviteDirector(
      fullName: params.fullName.trim(),
      sharePercent: params.sharePercent,
      emailOrPhone: params.emailOrPhone.trim(),
    );
  }
}

final class UploadBusinessDocumentUseCase
    implements UseCase<BusinessDocumentItem, BusinessDocumentItem> {
  const UploadBusinessDocumentUseCase(this.repository);
  final BusinessKybRepository repository;

  @override
  Future<Result<BusinessDocumentItem>> call(BusinessDocumentItem params) {
    return repository.uploadDocument(document: params);
  }
}

final class SubmitBusinessKybParams {
  const SubmitBusinessKybParams({
    required this.businessName,
    required this.authorizedConfirmed,
  });

  final String businessName;
  final bool authorizedConfirmed;
}

final class SubmitBusinessKybUseCase
    implements UseCase<BusinessKybSubmission, SubmitBusinessKybParams> {
  const SubmitBusinessKybUseCase(this.repository);
  final BusinessKybRepository repository;

  @override
  Future<Result<BusinessKybSubmission>> call(
    SubmitBusinessKybParams params,
  ) async {
    if (!params.authorizedConfirmed) {
      return const Err(
        ValidationFailure(
          'Confirm you are authorised to open this business account.',
        ),
      );
    }
    return repository.submitKybApplication(
      businessName: params.businessName,
      authorizedConfirmed: params.authorizedConfirmed,
    );
  }
}
