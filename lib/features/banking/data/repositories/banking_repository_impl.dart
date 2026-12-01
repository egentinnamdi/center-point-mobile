import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/banking_models.dart';
import '../../domain/repositories/banking_repository.dart';
import '../datasources/banking_remote_data_source.dart';

/// Concrete [BankingRepository] mapping remote stub/HTTP responses to [Result].
final class BankingRepositoryImpl implements BankingRepository {
  BankingRepositoryImpl({required this.remoteDataSource});

  final BankingRemoteDataSource remoteDataSource;

  @override
  Future<Result<BankingDashboardSnapshot>> getDashboard() async {
    try {
      return Success(await remoteDataSource.fetchDashboard());
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Could not load account dashboard.'));
    }
  }

  @override
  Future<Result<String>> resolveAccountName({
    required String bankName,
    required String accountNumber,
    required bool isCenterPointInternal,
  }) async {
    try {
      final name = await remoteDataSource.postNipNameEnquiry(
        bankName: bankName,
        accountNumber: accountNumber,
        isCenterPointInternal: isCenterPointInternal,
      );
      return Success(name);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Account lookup failed.'));
    }
  }

  @override
  Future<Result<TransferReceipt>> executeTransfer({
    required String recipientName,
    required String bankName,
    required String accountNumber,
    required int amountNaira,
    required String narration,
    required String pin,
  }) async {
    try {
      final receipt = await remoteDataSource.postTransfer(
        recipientName: recipientName,
        bankName: bankName,
        accountNumber: accountNumber,
        amountNaira: amountNaira,
        narration: narration,
        pin: pin,
      );
      return Success(receipt);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Transfer failed. Please try again.'));
    }
  }

  @override
  Future<Result<BankingTransaction>> purchaseAirtime({
    required String networkName,
    required String phoneNumber,
    required int amountNaira,
  }) async {
    try {
      final tx = await remoteDataSource.postAirtimePurchase(
        networkName: networkName,
        phoneNumber: phoneNumber,
        amountNaira: amountNaira,
      );
      return Success(tx);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Airtime purchase failed.'));
    }
  }

  @override
  Future<Result<BankingTransaction>> purchaseDataBundle({
    required String networkName,
    required String phoneNumber,
    required DataBundlePlan plan,
  }) async {
    try {
      final tx = await remoteDataSource.postDataPurchase(
        networkName: networkName,
        phoneNumber: phoneNumber,
        plan: plan,
      );
      return Success(tx);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Data bundle purchase failed.'));
    }
  }

  @override
  Future<Result<ElectricityMeterInfo>> verifyElectricityMeter({
    required String discoName,
    required bool isPrepaid,
    required String meterNumber,
  }) async {
    try {
      final info = await remoteDataSource.postVerifyMeter(
        discoName: discoName,
        isPrepaid: isPrepaid,
        meterNumber: meterNumber,
      );
      return Success(info);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Could not verify meter number.'));
    }
  }

  @override
  Future<Result<BankingTransaction>> payElectricity({
    required ElectricityMeterInfo meterInfo,
    required int amountNaira,
  }) async {
    try {
      final tx = await remoteDataSource.postPayElectricity(
        meterInfo: meterInfo,
        amountNaira: amountNaira,
      );
      return Success(tx);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Electricity payment failed.'));
    }
  }

  @override
  Future<Result<bool>> joinCardWaitlist() async {
    try {
      return Success(await remoteDataSource.postJoinCardWaitlist());
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Could not join card waitlist.'));
    }
  }
}
