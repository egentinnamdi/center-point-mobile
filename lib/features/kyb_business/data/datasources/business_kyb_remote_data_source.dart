import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/business_kyb_models.dart';

/// Remote data source boundary for Business KYB endpoints (`BUS-01..05`).
abstract interface class BusinessKybRemoteDataSource {
  Future<void> postBusinessDetails({
    required String businessName,
    required String businessType,
    required String rcNumber,
    required String industry,
    required String businessEmail,
  });

  Future<void> postAddressAndTax({
    required String registeredAddress,
    required String stateLga,
    required String tin,
    required String expectedMonthlyVolume,
  });

  Future<BusinessDirector> postInviteDirector({
    required String fullName,
    required int sharePercent,
    required String emailOrPhone,
  });

  Future<BusinessDocumentItem> postUploadDocument({
    required BusinessDocumentItem document,
  });

  Future<BusinessKybSubmission> postSubmitKyb({
    required String businessName,
  });
}

/// Frontend-only stub implementation of [BusinessKybRemoteDataSource].
final class StubBusinessKybRemoteDataSource
    implements BusinessKybRemoteDataSource {
  const StubBusinessKybRemoteDataSource({
    this.simulatedLatency = const Duration(milliseconds: 200),
  });

  final Duration simulatedLatency;

  @override
  Future<void> postBusinessDetails({
    required String businessName,
    required String businessType,
    required String rcNumber,
    required String industry,
    required String businessEmail,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.kybBusinessDetails}
    final _ = ApiEndpoints.kybBusinessDetails;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
  }

  @override
  Future<void> postAddressAndTax({
    required String registeredAddress,
    required String stateLga,
    required String tin,
    required String expectedMonthlyVolume,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.kybAddressTax}
    final _ = ApiEndpoints.kybAddressTax;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
  }

  @override
  Future<BusinessDirector> postInviteDirector({
    required String fullName,
    required int sharePercent,
    required String emailOrPhone,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.kybDirectors}
    final _ = ApiEndpoints.kybDirectors;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    final parts = fullName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final initials = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : fullName.substring(0, fullName.length >= 2 ? 2 : 1).toUpperCase();
    return BusinessDirector(
      id: 'dir_${DateTime.now().millisecondsSinceEpoch}',
      initials: initials,
      fullName: fullName,
      roleLabel: 'Director',
      sharePercent: sharePercent,
      isPrimaryApplicant: false,
      status: DirectorKycStatus.inviteSent,
    );
  }

  @override
  Future<BusinessDocumentItem> postUploadDocument({
    required BusinessDocumentItem document,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.kybUploadDocument} (multipart upload)
    final _ = ApiEndpoints.kybUploadDocument;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    final slug = document.id.replaceAll('doc_', '');
    return document.copyWith(
      status: DocumentUploadStatus.uploaded,
      fileName: document.fileName ?? '${slug}_okafor.pdf',
      fileSizeLabel: document.fileSizeLabel ?? '1.4 MB',
      uploadProgress: 100,
    );
  }

  @override
  Future<BusinessKybSubmission> postSubmitKyb({
    required String businessName,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.kybSubmitApplication}
    final _ = ApiEndpoints.kybSubmitApplication;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return BusinessKybSubmission(
      applicationRef: 'KYB-00412',
      businessName: businessName,
      accountNumber: '7012 884 106',
      pndActive: true,
    );
  }
}
