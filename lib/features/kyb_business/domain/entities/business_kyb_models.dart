/// Upload lifecycle for each required KYB document (`BUS-04`).
enum DocumentUploadStatus {
  pending,
  uploading,
  uploaded,
}

/// Director or 25%+ UBO verification state (`BUS-03`).
enum DirectorKycStatus {
  verified,
  inviteSent,
}

/// Pure-Dart domain entity for a Business Director / UBO (`BUS-03`).
final class BusinessDirector {
  const BusinessDirector({
    required this.id,
    required this.initials,
    required this.fullName,
    required this.roleLabel,
    required this.sharePercent,
    required this.isPrimaryApplicant,
    required this.status,
  });

  final String id;
  final String initials;
  final String fullName;
  final String roleLabel;
  final int sharePercent;
  final bool isPrimaryApplicant;
  final DirectorKycStatus status;

  String get subtitle => isPrimaryApplicant
      ? '$roleLabel · $sharePercent% · You'
      : '$roleLabel · $sharePercent%';
}

/// Pure-Dart domain entity for a required KYB document (`BUS-04`).
final class BusinessDocumentItem {
  const BusinessDocumentItem({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    this.fileName,
    this.fileSizeLabel,
    this.uploadProgress = 0,
    this.fileBytes,
    this.mimeType,
  });

  final String id;
  final String title;
  final String description;
  final DocumentUploadStatus status;
  final String? fileName;
  final String? fileSizeLabel;
  final int uploadProgress;
  final List<int>? fileBytes;
  final String? mimeType;

  String get subtitle {
    if (fileName != null && fileSizeLabel != null) {
      return '$fileName · $fileSizeLabel';
    }
    return description;
  }

  BusinessDocumentItem copyWith({
    DocumentUploadStatus? status,
    String? fileName,
    String? fileSizeLabel,
    int? uploadProgress,
    List<int>? fileBytes,
    String? mimeType,
  }) {
    return BusinessDocumentItem(
      id: id,
      title: title,
      description: description,
      status: status ?? this.status,
      fileName: fileName ?? this.fileName,
      fileSizeLabel: fileSizeLabel ?? this.fileSizeLabel,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      fileBytes: fileBytes ?? this.fileBytes,
      mimeType: mimeType ?? this.mimeType,
    );
  }
}

/// Pure-Dart aggregate representing a Business KYB submission (`BUS-01..05`).
final class BusinessKybSubmission {
  const BusinessKybSubmission({
    required this.applicationRef,
    required this.businessName,
    required this.accountNumber,
    required this.pndActive,
  });

  final String applicationRef;
  final String businessName;
  final String accountNumber;
  final bool pndActive;
}
