// ignore_for_file: deprecated_member_use
import 'package:get/get.dart';

import '../models/payment_models.dart';

class PaymentsController extends GetxController {
  String? syncMessage;

  final List<MfsWalletModel> wallets = [
    MfsWalletModel(
      name: 'bKash',
      shareSummary: '\u09F32,60,550 \u00B7 54% share',
      number: '01711-004521',
      enabled: true,
    ),
    MfsWalletModel(
      name: 'Nagad',
      shareSummary: '\u09F31,15,800 \u00B7 24% share',
      number: '01819-332104',
      enabled: true,
    ),
    MfsWalletModel(
      name: 'Rocket',
      shareSummary: '\u09F338,600 \u00B7 8% share',
      number: '01912-8842107',
      enabled: true,
    ),
    MfsWalletModel(
      name: 'Upay',
      shareSummary: '\u09F314,200 \u00B7 3% share',
      number: '01610-445120',
      enabled: false,
    ),
  ];

  final List<CardGatewayModel> gateways = [
    CardGatewayModel(
      name: 'Visa / Mastercard',
      provider: 'SSLCommerz',
      mid: 'MID-88412',
      feePercent: '1.8',
    ),
    CardGatewayModel(
      name: 'DBBL Nexus',
      provider: 'Direct Bank',
      mid: 'DBBL-4420',
      feePercent: '1.2',
    ),
    CardGatewayModel(
      name: 'City Bank Amex',
      provider: 'CityTouch',
      mid: 'CBL-1094',
      feePercent: '2.0',
    ),
    CardGatewayModel(
      name: 'BRAC Bank Card',
      provider: 'PortWallet',
      mid: 'BBL-7731',
      feePercent: '1.5',
    ),
  ];

  void toggleWallet(MfsWalletModel wallet) {
    wallet.enabled = !wallet.enabled;
    syncMessage =
        '${wallet.name} ${wallet.enabled ? 'enabled' : 'paused'} and synced to passenger checkout.';
    update();
  }

  void saveWallet(MfsWalletModel wallet, String number, String type) {
    wallet.number = number.trim();
    wallet.accountType = type;
    syncMessage =
        '${wallet.name} receiving number (${wallet.number}) saved and synced.';
    update();
  }

  void toggleGateway(CardGatewayModel gw) {
    gw.enabled = !gw.enabled;
    syncMessage =
        '${gw.name} ${gw.enabled ? 'enabled' : 'paused'} and synced to passenger checkout.';
    update();
  }

  void addGateway({
    required String name,
    required String provider,
    required String mid,
    required String fee,
  }) {
    if (name.trim().isEmpty || mid.trim().isEmpty) return;
    gateways.add(
      CardGatewayModel(
        name: name.trim(),
        provider: provider,
        mid: mid.trim(),
        feePercent: fee.trim().isEmpty ? '1.5' : fee.trim(),
      ),
    );
    syncMessage = '${name.trim()} added and synced to passenger checkout.';
    update();
  }
}
