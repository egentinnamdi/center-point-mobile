import 'package:center_point_mobile/core/error/failures.dart';
import 'package:center_point_mobile/core/result/result.dart';
import 'package:center_point_mobile/core/usecase/use_case.dart';
import 'package:center_point_mobile/features/banking/data/datasources/banking_remote_data_source.dart';
import 'package:center_point_mobile/features/banking/data/repositories/banking_repository_impl.dart';
import 'package:center_point_mobile/features/banking/domain/entities/banking_catalog.dart';
import 'package:center_point_mobile/features/banking/domain/entities/banking_models.dart';
import 'package:center_point_mobile/features/banking/domain/usecases/banking_use_cases.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late BankingRepositoryImpl repository;

  setUp(() {
    repository = BankingRepositoryImpl(
      remoteDataSource: StubBankingRemoteDataSource(
        simulatedLatency: Duration.zero,
      ),
    );
  });

  group('Phase 3 Core Personal Banking UseCases', () {
    test('GetBankingDashboardUseCase returns seeded Figma snapshot', () async {
      final useCase = GetBankingDashboardUseCase(repository);
      final result = await useCase(const NoParams());

      expect(result, isA<Success<BankingDashboardSnapshot>>());
      final snapshot = (result as Success<BankingDashboardSnapshot>).value;
      expect(snapshot.accountHolderName, 'Adaeze Nwosu');
      expect(snapshot.balanceKobo, 18425000);
      expect(snapshot.transactions.length, 6);
      expect(snapshot.beneficiaries.length, 4);
      expect(snapshot.notifications.length, 4);
    });

    test('ResolveNipRecipientUseCase rejects non-10-digit account numbers',
        () async {
      final useCase = ResolveNipRecipientUseCase(repository);
      final invalid = await useCase(
        const ResolveRecipientParams(
          bankName: 'GTBank (Guaranty Trust)',
          accountNumber: '12345',
          isCenterPointInternal: false,
        ),
      );
      expect(invalid, isA<Err<String>>());
      expect((invalid as Err<String>).failure, isA<ValidationFailure>());

      final valid = await useCase(
        const ResolveRecipientParams(
          bankName: 'GTBank (Guaranty Trust)',
          accountNumber: '0123456789',
          isCenterPointInternal: false,
        ),
      );
      expect(valid, isA<Success<String>>());
      expect((valid as Success<String>).value, 'CHINEDU EMEKA OKAFOR');
    });

    test('ExecuteTransferUseCase validates min amount, balance, fee, and PIN',
        () async {
      final useCase = ExecuteTransferUseCase(repository);

      // Too small
      final tooSmall = await useCase(
        const ExecuteTransferParams(
          recipientName: 'CHINEDU EMEKA OKAFOR',
          bankName: 'GTBank',
          accountNumber: '0123456789',
          amountNaira: 50,
          availableBalanceKobo: 18425000,
          narration: 'Test',
          pin: '1234',
        ),
      );
      expect(tooSmall, isA<Err<TransferReceipt>>());

      // Insufficient balance (amount + ₦10 fee > balance)
      final insufficient = await useCase(
        const ExecuteTransferParams(
          recipientName: 'CHINEDU EMEKA OKAFOR',
          bankName: 'GTBank',
          accountNumber: '0123456789',
          amountNaira: 184250,
          availableBalanceKobo: 18425000,
          narration: 'Overdraft',
          pin: '1234',
        ),
      );
      expect(insufficient, isA<Err<TransferReceipt>>());

      // Bad PIN
      final badPin = await useCase(
        const ExecuteTransferParams(
          recipientName: 'CHINEDU EMEKA OKAFOR',
          bankName: 'GTBank',
          accountNumber: '0123456789',
          amountNaira: 15000,
          availableBalanceKobo: 18425000,
          narration: 'Groceries',
          pin: '12',
        ),
      );
      expect(badPin, isA<Err<TransferReceipt>>());

      // Valid transfer
      final ok = await useCase(
        const ExecuteTransferParams(
          recipientName: 'CHINEDU EMEKA OKAFOR',
          bankName: 'GTBank (Guaranty Trust)',
          accountNumber: '0123456789',
          amountNaira: 15000,
          availableBalanceKobo: 18425000,
          narration: 'For Saturday groceries',
          pin: '1234',
        ),
      );
      expect(ok, isA<Success<TransferReceipt>>());
      final receipt = (ok as Success<TransferReceipt>).value;
      expect(receipt.totalNaira, 15010);
      expect(receipt.recipientFirstName, 'Chinedu');
    });

    test('PurchaseAirtimeUseCase & PurchaseDataBundleUseCase enforce validation',
        () async {
      final airtimeUseCase = PurchaseAirtimeUseCase(repository);
      final badAirtime = await airtimeUseCase(
        const PurchaseAirtimeParams(
          networkName: 'MTN',
          phoneNumber: '0803',
          amountNaira: 1000,
        ),
      );
      expect(badAirtime, isA<Err<BankingTransaction>>());

      final okAirtime = await airtimeUseCase(
        const PurchaseAirtimeParams(
          networkName: 'MTN',
          phoneNumber: '0803 456 7890',
          amountNaira: 1000,
        ),
      );
      expect(okAirtime, isA<Success<BankingTransaction>>());

      final dataUseCase = PurchaseDataBundleUseCase(repository);
      final plan = BankingCatalog.dataPlans.firstWhere((p) => p.id == 'm_6gb');
      final okData = await dataUseCase(
        PurchaseDataBundleParams(
          networkName: 'Airtel',
          phoneNumber: '0802 118 4490',
          plan: plan,
        ),
      );
      expect(okData, isA<Success<BankingTransaction>>());
      expect((okData as Success<BankingTransaction>).value.amountFormatted,
          '-₦2,500');
    });

    test('VerifyElectricityMeterUseCase & PayElectricityUseCase work end-to-end',
        () async {
      final verifyUseCase = VerifyElectricityMeterUseCase(repository);
      final verified = await verifyUseCase(
        const VerifyMeterParams(
          discoName: 'Ikeja Electric (IKEDC)',
          isPrepaid: true,
          meterNumber: '4521 8890 1234',
        ),
      );
      expect(verified, isA<Success<ElectricityMeterInfo>>());
      final meterInfo = (verified as Success<ElectricityMeterInfo>).value;
      expect(meterInfo.customerName, 'ADAEZE NWOSU');

      final payUseCase = PayElectricityUseCase(repository);
      final paid = await payUseCase(
        PayElectricityParams(meterInfo: meterInfo, amountNaira: 10000),
      );
      expect(paid, isA<Success<BankingTransaction>>());
      expect((paid as Success<BankingTransaction>).value.narration,
          contains('Token:'));
    });

    test('JoinCardWaitlistUseCase returns true', () async {
      final useCase = JoinCardWaitlistUseCase(repository);
      final res = await useCase(const NoParams());
      expect(res, isA<Success<bool>>());
      expect((res as Success<bool>).value, isTrue);
    });
  });
}
