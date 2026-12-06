import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/auth_token_store.dart';
import '../../../../core/network/cp_api_client.dart';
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

/// Live HTTP implementation backed by `center_point_backend` (`/v1/kyb/business/*`).
final class HttpBusinessKybRemoteDataSource
    implements BusinessKybRemoteDataSource {
  HttpBusinessKybRemoteDataSource({
    required this.apiClient,
    required this.tokenStore,
  });

  final CpApiClient apiClient;
  final AuthTokenStore tokenStore;

  @override
  Future<void> postBusinessDetails({
    required String businessName,
    required String businessType,
    required String rcNumber,
    required String industry,
    required String businessEmail,
  }) async {
    await apiClient.postJson(
      ApiEndpoints.kybBusinessDetails,
      authMode: ApiAuthMode.onboardingOrSession,
      body: {
        'businessName': businessName.trim(),
        'businessType': businessType.trim(),
        'rcNumber': rcNumber.trim(),
        'industry': industry.trim(),
        'businessEmail': businessEmail.trim(),
      },
    );
  }

  @override
  Future<void> postAddressAndTax({
    required String registeredAddress,
    required String stateLga,
    required String tin,
    required String expectedMonthlyVolume,
  }) async {
    await apiClient.postJson(
      ApiEndpoints.kybAddressTax,
      authMode: ApiAuthMode.onboardingOrSession,
      body: {
        'registeredAddress': registeredAddress.trim(),
        'stateLga': stateLga.trim(),
        'tin': tin.trim(),
        'expectedMonthlyVolume': expectedMonthlyVolume.trim(),
      },
    );
  }

  @override
  Future<BusinessDirector> postInviteDirector({
    required String fullName,
    required int sharePercent,
    required String emailOrPhone,
  }) async {
    final data = await apiClient.postJson(
      ApiEndpoints.kybDirectors,
      authMode: ApiAuthMode.onboardingOrSession,
      body: {
        'fullName': fullName.trim(),
        'sharePercent': sharePercent,
        'emailOrPhone': emailOrPhone.trim(),
      },
    );

    final dir = data['director'] as Map<String, dynamic>? ?? const {};
    final statusRaw = (dir['status'] as String?) ?? 'invite_sent';
    return BusinessDirector(
      id: (dir['id'] as String?) ?? 'dir_${DateTime.now().millisecondsSinceEpoch}',
      initials: (dir['initials'] as String?) ?? _initialsOf(fullName),
      fullName: (dir['fullName'] as String?) ?? fullName.trim(),
      roleLabel: (dir['roleLabel'] as String?) ?? 'Director',
      sharePercent: (dir['sharePercent'] as num?)?.toInt() ?? sharePercent,
      isPrimaryApplicant: dir['isPrimaryApplicant'] as bool? ?? false,
      status: statusRaw == 'verified'
          ? DirectorKycStatus.verified
          : DirectorKycStatus.inviteSent,
    );
  }

  @override
  Future<BusinessDocumentItem> postUploadDocument({
    required BusinessDocumentItem document,
  }) async {
    final Map<String, dynamic> data;
    if (document.fileBytes != null && document.fileBytes!.isNotEmpty) {
      data = await apiClient.postMultipart(
        ApiEndpoints.kybUploadDocument,
        fileField: 'file',
        fileBytes: document.fileBytes!,
        filename: document.fileName ?? '${document.id}.jpg',
        mimeType: document.mimeType ?? 'image/jpeg',
        authMode: ApiAuthMode.onboardingOrSession,
        fields: {
          'docId': document.id,
          'title': document.title,
        },
      );
    } else {
      data = await apiClient.postJson(
        ApiEndpoints.kybUploadDocument,
        authMode: ApiAuthMode.onboardingOrSession,
        body: {
          'docId': document.id,
          'title': document.title,
          'fileName': document.fileName ?? '${document.id}.pdf',
          'mimeType': document.mimeType ?? 'application/pdf',
        },
      );
    }

    final doc = data['document'] as Map<String, dynamic>? ?? const {};
    return document.copyWith(
      status: DocumentUploadStatus.uploaded,
      fileName: (doc['fileName'] as String?) ?? document.fileName,
      fileSizeLabel: (doc['fileSizeLabel'] as String?) ?? document.fileSizeLabel,
      uploadProgress: 100,
    );
  }

  @override
  Future<BusinessKybSubmission> postSubmitKyb({
    required String businessName,
  }) async {
    final data = await apiClient.postJson(
      ApiEndpoints.kybSubmitApplication,
      authMode: ApiAuthMode.onboardingOrSession,
      body: {
        'businessName': businessName.trim(),
      },
    );

    final accessToken = data['accessToken'] as String?;
    final refreshToken = data['refreshToken'] as String?;
    if (accessToken != null &&
        accessToken.isNotEmpty &&
        refreshToken != null &&
        refreshToken.isNotEmpty) {
      await tokenStore.clearOnboardingToken();
      await tokenStore.saveSessionTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    }

    return BusinessKybSubmission(
      applicationRef: (data['applicationRef'] as String?) ?? '',
      businessName: (data['businessName'] as String?) ?? businessName.trim(),
      accountNumber: (data['accountNumber'] as String?) ?? '',
      pndActive: data['pndActive'] as bool? ?? true,
    );
  }

  static String _initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    return name.trim().substring(0, name.trim().length >= 2 ? 2 : 1).toUpperCase();
  }
}

/// Frontend-only stub implementation of [BusinessKybRemoteDataSource] (used in widget tests).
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
    final _ = ApiEndpoints.kybUploadDocument;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    final slug = document.id.replaceAll('doc_', '');
    return document.copyWith(
      status: DocumentUploadStatus.uploaded,
      fileName: document.fileName ?? '${slug}_document.pdf',
      fileSizeLabel: document.fileSizeLabel ?? '1.4 MB',
      uploadProgress: 100,
    );
  }

  @override
  Future<BusinessKybSubmission> postSubmitKyb({
    required String businessName,
  }) async {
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
