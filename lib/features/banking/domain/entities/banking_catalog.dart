import 'banking_models.dart';

/// Pure-Dart reference catalogs for Nigerian banks, telcos, data plans, and discos
/// rendered across `APP-02`, `APP-06`, `APP-07`, and `APP-08`.
abstract final class BankingCatalog {
  static const List<BankInfo> nigerianBanks = [
    BankInfo(
      code: '058',
      shortCode: 'GT',
      name: 'GTBank (Guaranty Trust)',
      badgeColorHex: 0xFFE05A00,
    ),
    BankInfo(
      code: '044',
      shortCode: 'AC',
      name: 'Access Bank',
      badgeColorHex: 0xFFFF6B00,
    ),
    BankInfo(
      code: '057',
      shortCode: 'ZB',
      name: 'Zenith Bank',
      badgeColorHex: 0xFFD92027,
    ),
    BankInfo(
      code: '011',
      shortCode: 'FB',
      name: 'First Bank of Nigeria',
      badgeColorHex: 0xFF003B70,
    ),
    BankInfo(
      code: '033',
      shortCode: 'UB',
      name: 'United Bank for Africa (UBA)',
      badgeColorHex: 0xFFC8102E,
    ),
    BankInfo(
      code: '999992',
      shortCode: 'OP',
      name: 'Opay',
      badgeColorHex: 0xFF1DCF9F,
    ),
    BankInfo(
      code: '50211',
      shortCode: 'KD',
      name: 'Kuda MFB',
      badgeColorHex: 0xFF40196D,
    ),
    BankInfo(
      code: '120001',
      shortCode: '9P',
      name: '9 Payment Service Bank (9PSB)',
      badgeColorHex: 0xFF15193B,
    ),
  ];

  static const List<TelecomNetwork> telecomNetworks = [
    TelecomNetwork(
      id: 'mtn',
      shortCode: 'M',
      name: 'MTN',
      colorHex: 0xFFFFCC00,
      darkText: true,
    ),
    TelecomNetwork(
      id: 'airtel',
      shortCode: 'A',
      name: 'Airtel',
      colorHex: 0xFFE40000,
    ),
    TelecomNetwork(
      id: 'glo',
      shortCode: 'G',
      name: 'Glo',
      colorHex: 0xFF50B848,
    ),
    TelecomNetwork(
      id: '9mobile',
      shortCode: '9m',
      name: '9mobile',
      colorHex: 0xFF006E53,
    ),
  ];

  static const List<int> airtimeAmounts = [
    100,
    200,
    500,
    1000,
    2000,
    5000,
  ];

  static const List<int> transferPresetAmounts = [
    1000,
    5000,
    10000,
    20000,
  ];

  static const List<String> dataCategories = [
    'Daily',
    'Weekly',
    'Monthly',
    'Social',
  ];

  static const List<DataBundlePlan> dataPlans = [
    // Daily
    DataBundlePlan(
      id: 'd_100mb',
      category: 'Daily',
      sizeLabel: '100MB',
      validityLabel: '1 day',
      priceNaira: 100,
    ),
    DataBundlePlan(
      id: 'd_300mb',
      category: 'Daily',
      sizeLabel: '300MB',
      validityLabel: '1 day',
      priceNaira: 200,
    ),
    DataBundlePlan(
      id: 'd_1gb',
      category: 'Daily',
      sizeLabel: '1GB',
      validityLabel: '1 day',
      priceNaira: 350,
    ),
    DataBundlePlan(
      id: 'd_2gb',
      category: 'Daily',
      sizeLabel: '2GB',
      validityLabel: '2 days',
      priceNaira: 500,
    ),
    DataBundlePlan(
      id: 'd_3gb',
      category: 'Daily',
      sizeLabel: '3.2GB',
      validityLabel: '2 days',
      priceNaira: 750,
    ),
    DataBundlePlan(
      id: 'd_5gb',
      category: 'Daily',
      sizeLabel: '5GB',
      validityLabel: '2 days',
      priceNaira: 1200,
    ),
    // Weekly
    DataBundlePlan(
      id: 'w_750mb',
      category: 'Weekly',
      sizeLabel: '750MB',
      validityLabel: '7 days',
      priceNaira: 500,
    ),
    DataBundlePlan(
      id: 'w_1_5gb',
      category: 'Weekly',
      sizeLabel: '1.5GB',
      validityLabel: '7 days',
      priceNaira: 800,
    ),
    DataBundlePlan(
      id: 'w_3gb',
      category: 'Weekly',
      sizeLabel: '3GB',
      validityLabel: '7 days',
      priceNaira: 1200,
    ),
    DataBundlePlan(
      id: 'w_6gb',
      category: 'Weekly',
      sizeLabel: '6GB',
      validityLabel: '7 days',
      priceNaira: 1500,
    ),
    DataBundlePlan(
      id: 'w_10gb',
      category: 'Weekly',
      sizeLabel: '10GB',
      validityLabel: '7 days',
      priceNaira: 2500,
    ),
    DataBundlePlan(
      id: 'w_15gb',
      category: 'Weekly',
      sizeLabel: '15GB',
      validityLabel: '7 days',
      priceNaira: 3500,
    ),
    // Monthly (exact Figma APP-07 bundles)
    DataBundlePlan(
      id: 'm_1_5gb',
      category: 'Monthly',
      sizeLabel: '1.5GB',
      validityLabel: '30 days',
      priceNaira: 1000,
    ),
    DataBundlePlan(
      id: 'm_3gb',
      category: 'Monthly',
      sizeLabel: '3GB',
      validityLabel: '30 days',
      priceNaira: 1500,
    ),
    DataBundlePlan(
      id: 'm_6gb',
      category: 'Monthly',
      sizeLabel: '6GB',
      validityLabel: '30 days',
      priceNaira: 2500,
    ),
    DataBundlePlan(
      id: 'm_10gb',
      category: 'Monthly',
      sizeLabel: '10GB',
      validityLabel: '30 days',
      priceNaira: 3500,
    ),
    DataBundlePlan(
      id: 'm_20gb',
      category: 'Monthly',
      sizeLabel: '20GB',
      validityLabel: '30 days',
      priceNaira: 5500,
    ),
    DataBundlePlan(
      id: 'm_40gb',
      category: 'Monthly',
      sizeLabel: '40GB',
      validityLabel: '30 days',
      priceNaira: 10000,
    ),
    // Social
    DataBundlePlan(
      id: 's_wa',
      category: 'Social',
      sizeLabel: '250MB',
      validityLabel: '7 days',
      priceNaira: 150,
    ),
    DataBundlePlan(
      id: 's_ig',
      category: 'Social',
      sizeLabel: '1GB',
      validityLabel: '14 days',
      priceNaira: 400,
    ),
    DataBundlePlan(
      id: 's_tt',
      category: 'Social',
      sizeLabel: '2GB',
      validityLabel: '14 days',
      priceNaira: 600,
    ),
    DataBundlePlan(
      id: 's_yt',
      category: 'Social',
      sizeLabel: '4GB',
      validityLabel: '30 days',
      priceNaira: 1200,
    ),
    DataBundlePlan(
      id: 's_all',
      category: 'Social',
      sizeLabel: '5GB',
      validityLabel: '30 days',
      priceNaira: 1500,
    ),
    DataBundlePlan(
      id: 's_stream',
      category: 'Social',
      sizeLabel: '10GB',
      validityLabel: '30 days',
      priceNaira: 2800,
    ),
  ];

  static const List<String> electricityDiscos = [
    'Ikeja Electric (IKEDC)',
    'Eko Electric (EKEDC)',
    'Abuja Electric (AEDC)',
    'Ibadan Electric (IBEDC)',
    'Enugu Electric (EEDC)',
    'Port Harcourt Electric (PHED)',
  ];
}
