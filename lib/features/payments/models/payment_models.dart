// ignore_for_file: deprecated_member_use
class MfsWalletModel {
  MfsWalletModel({
    required this.name,
    required this.shareSummary,
    required this.number,
    this.accountType = 'Merchant',
    this.enabled = true,
  });

  final String name;
  final String shareSummary;
  String number;
  String accountType;
  bool enabled;
}

class CardGatewayModel {
  CardGatewayModel({
    required this.name,
    required this.provider,
    required this.mid,
    required this.feePercent,
    this.enabled = true,
  });

  final String name;
  final String provider;
  final String mid;
  final String feePercent;
  bool enabled;
}
