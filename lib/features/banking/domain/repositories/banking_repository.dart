import '../../../../core/result/result.dart';
import '../entities/banking_models.dart';

/// Pure-Dart domain repository contract for Core Personal Banking (`APP-01..15`).
abstract interface class BankingRepository {
  Future<Result<BankingDashboardSnapshot>> getDashboard();

  Future<Result<String>> resolveAccountName({
    required String bankName,
    required String accountNumber,
    required bool isCenterPointInternal,
  });

  Future<Result<TransferReceipt>> executeTransfer({
    required String recipientName,
    required String bankName,
    required String accountNumber,
    required int amountNaira,
    required String narration,
    required String pin,
  });

  Future<Result<BankingTransaction>> purchaseAirtime({
    required String networkName,
    required String phoneNumber,
    required int amountNaira,
  });

  Future<Result<BankingTransaction>> purchaseDataBundle({
    required String networkName,
    required String phoneNumber,
    required DataBundlePlan plan,
  });

  Future<Result<ElectricityMeterInfo>> verifyElectricityMeter({
    required String discoName,
    required bool isPrepaid,
    required String meterNumber,
  });

  Future<Result<BankingTransaction>> payElectricity({
    required ElectricityMeterInfo meterInfo,
    required int amountNaira,
  });

  Future<Result<bool>> joinCardWaitlist();
}
