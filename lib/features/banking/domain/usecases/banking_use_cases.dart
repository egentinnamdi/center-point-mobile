import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/banking_models.dart';
import '../repositories/banking_repository.dart';

final class GetBankingDashboardUseCase
    implements UseCase<BankingDashboardSnapshot, NoParams> {
  const GetBankingDashboardUseCase(this.repository);
  final BankingRepository repository;

  @override
  Future<Result<BankingDashboardSnapshot>> call(NoParams params) {
    return repository.getDashboard();
  }
}

final class ResolveRecipientParams {
  const ResolveRecipientParams({
    required this.bankName,
    required this.accountNumber,
    required this.isCenterPointInternal,
  });

  final String bankName;
  final String accountNumber;
  final bool isCenterPointInternal;
}

final class ResolveNipRecipientUseCase
    implements UseCase<String, ResolveRecipientParams> {
  const ResolveNipRecipientUseCase(this.repository);
  final BankingRepository repository;

  @override
  Future<Result<String>> call(ResolveRecipientParams params) async {
    final digits = params.accountNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      return const Err(ValidationFailure('Enter a 10-digit account number.'));
    }
    return repository.resolveAccountName(
      bankName: params.bankName,
      accountNumber: digits,
      isCenterPointInternal: params.isCenterPointInternal,
    );
  }
}

final class ExecuteTransferParams {
  const ExecuteTransferParams({
    required this.recipientName,
    required this.bankName,
    required this.accountNumber,
    required this.amountNaira,
    required this.availableBalanceKobo,
    required this.narration,
    required this.pin,
  });

  final String recipientName;
  final String bankName;
  final String accountNumber;
  final int amountNaira;
  final int availableBalanceKobo;
  final String narration;
  final String pin;
}

final class ExecuteTransferUseCase
    implements UseCase<TransferReceipt, ExecuteTransferParams> {
  const ExecuteTransferUseCase(this.repository);
  final BankingRepository repository;

  static const int standardNipFeeNaira = 10;

  @override
  Future<Result<TransferReceipt>> call(ExecuteTransferParams params) async {
    if (params.amountNaira < 100) {
      return const Err(ValidationFailure('Minimum transfer amount is ₦100.'));
    }
    final totalKobo = (params.amountNaira + standardNipFeeNaira) * 100;
    if (totalKobo > params.availableBalanceKobo) {
      return const Err(ValidationFailure('Insufficient available balance.'));
    }
    if (!RegExp(r'^\d{4}$').hasMatch(params.pin)) {
      return const Err(ValidationFailure('Enter your 4-digit transaction PIN.'));
    }
    return repository.executeTransfer(
      recipientName: params.recipientName,
      bankName: params.bankName,
      accountNumber: params.accountNumber,
      amountNaira: params.amountNaira,
      narration: params.narration,
      pin: params.pin,
    );
  }
}

final class PurchaseAirtimeParams {
  const PurchaseAirtimeParams({
    required this.networkName,
    required this.phoneNumber,
    required this.amountNaira,
  });

  final String networkName;
  final String phoneNumber;
  final int amountNaira;
}

final class PurchaseAirtimeUseCase
    implements UseCase<BankingTransaction, PurchaseAirtimeParams> {
  const PurchaseAirtimeUseCase(this.repository);
  final BankingRepository repository;

  @override
  Future<Result<BankingTransaction>> call(PurchaseAirtimeParams params) async {
    final digits = params.phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) {
      return const Err(ValidationFailure('Enter a valid Nigerian phone number.'));
    }
    if (params.amountNaira < 50) {
      return const Err(ValidationFailure('Minimum airtime purchase is ₦50.'));
    }
    return repository.purchaseAirtime(
      networkName: params.networkName,
      phoneNumber: params.phoneNumber.trim(),
      amountNaira: params.amountNaira,
    );
  }
}

final class PurchaseDataBundleParams {
  const PurchaseDataBundleParams({
    required this.networkName,
    required this.phoneNumber,
    required this.plan,
  });

  final String networkName;
  final String phoneNumber;
  final DataBundlePlan plan;
}

final class PurchaseDataBundleUseCase
    implements UseCase<BankingTransaction, PurchaseDataBundleParams> {
  const PurchaseDataBundleUseCase(this.repository);
  final BankingRepository repository;

  @override
  Future<Result<BankingTransaction>> call(
    PurchaseDataBundleParams params,
  ) async {
    final digits = params.phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) {
      return const Err(ValidationFailure('Enter a valid Nigerian phone number.'));
    }
    return repository.purchaseDataBundle(
      networkName: params.networkName,
      phoneNumber: params.phoneNumber.trim(),
      plan: params.plan,
    );
  }
}

final class VerifyMeterParams {
  const VerifyMeterParams({
    required this.discoName,
    required this.isPrepaid,
    required this.meterNumber,
  });

  final String discoName;
  final bool isPrepaid;
  final String meterNumber;
}

final class VerifyElectricityMeterUseCase
    implements UseCase<ElectricityMeterInfo, VerifyMeterParams> {
  const VerifyElectricityMeterUseCase(this.repository);
  final BankingRepository repository;

  @override
  Future<Result<ElectricityMeterInfo>> call(VerifyMeterParams params) async {
    final digits = params.meterNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 11) {
      return const Err(ValidationFailure('Enter a valid meter number.'));
    }
    return repository.verifyElectricityMeter(
      discoName: params.discoName,
      isPrepaid: params.isPrepaid,
      meterNumber: params.meterNumber.trim(),
    );
  }
}

final class PayElectricityParams {
  const PayElectricityParams({
    required this.meterInfo,
    required this.amountNaira,
  });

  final ElectricityMeterInfo meterInfo;
  final int amountNaira;
}

final class PayElectricityUseCase
    implements UseCase<BankingTransaction, PayElectricityParams> {
  const PayElectricityUseCase(this.repository);
  final BankingRepository repository;

  @override
  Future<Result<BankingTransaction>> call(PayElectricityParams params) async {
    if (params.amountNaira < 500) {
      return const Err(ValidationFailure('Minimum electricity purchase is ₦500.'));
    }
    return repository.payElectricity(
      meterInfo: params.meterInfo,
      amountNaira: params.amountNaira,
    );
  }
}

final class JoinCardWaitlistUseCase implements UseCase<bool, NoParams> {
  const JoinCardWaitlistUseCase(this.repository);
  final BankingRepository repository;

  @override
  Future<Result<bool>> call(NoParams params) {
    return repository.joinCardWaitlist();
  }
}
