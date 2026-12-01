import 'package:center_point_mobile/core/error/failures.dart';
import 'package:center_point_mobile/features/kyb_business/data/datasources/business_kyb_remote_data_source.dart';
import 'package:center_point_mobile/features/kyb_business/data/repositories/business_kyb_repository_impl.dart';
import 'package:center_point_mobile/features/kyb_business/domain/usecases/business_kyb_use_cases.dart';
import 'package:center_point_mobile/features/kyc_individual/data/datasources/individual_kyc_remote_data_source.dart';
import 'package:center_point_mobile/features/kyc_individual/data/repositories/individual_kyc_repository_impl.dart';
import 'package:center_point_mobile/features/kyc_individual/domain/entities/individual_kyc_submission.dart';
import 'package:center_point_mobile/features/kyc_individual/domain/usecases/complete_kyc_use_cases.dart';
import 'package:center_point_mobile/features/kyc_individual/domain/usecases/verify_identity_number_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('VerifyIdentityNumberUseCase rejects non-11-digit NIN', () async {
    final repo = IndividualKycRepositoryImpl(
      remoteDataSource: StubIndividualKycRemoteDataSource(
        simulatedLatency: Duration.zero,
      ),
    );
    final useCase = VerifyIdentityNumberUseCase(repo);

    final bad = await useCase(
      const VerifyIdentityParams(idType: IdentityIdType.nin, idNumber: '12345'),
    );
    expect(bad.isFailure, isTrue);
    bad.fold(
      onSuccess: (_) => fail('Expected ValidationFailure'),
      onFailure: (f) => expect(f, isA<ValidationFailure>()),
    );

    final ok = await useCase(
      const VerifyIdentityParams(
        idType: IdentityIdType.nin,
        idNumber: '1234 5678 901',
      ),
    );
    expect(ok.isSuccess, isTrue);
  });

  test('CreateTransactionPinUseCase provisions 9PSB PND account on 4-digit PIN',
      () async {
    final repo = IndividualKycRepositoryImpl(
      remoteDataSource: StubIndividualKycRemoteDataSource(
        simulatedLatency: Duration.zero,
      ),
    );
    final useCase = CreateTransactionPinUseCase(repo);

    final res = await useCase(const CreateTransactionPinParams(pin: '2580'));
    expect(res.isSuccess, isTrue);
    res.fold(
      onSuccess: (sub) {
        expect(sub.accountNumber, '9012 345 678');
        expect(sub.pndActive, isTrue);
      },
      onFailure: (_) => fail('Expected provisioned submission'),
    );
  });

  test('SubmitBusinessKybUseCase enforces authorization confirmation',
      () async {
    final repo = BusinessKybRepositoryImpl(
      remoteDataSource: const StubBusinessKybRemoteDataSource(
        simulatedLatency: Duration.zero,
      ),
    );
    final useCase = SubmitBusinessKybUseCase(repo);

    final denied = await useCase(
      const SubmitBusinessKybParams(
        businessName: 'Okafor Ventures Ltd',
        authorizedConfirmed: false,
      ),
    );
    expect(denied.isFailure, isTrue);

    final ok = await useCase(
      const SubmitBusinessKybParams(
        businessName: 'Okafor Ventures Ltd',
        authorizedConfirmed: true,
      ),
    );
    expect(ok.isSuccess, isTrue);
  });
}
