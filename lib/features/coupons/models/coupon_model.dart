// ignore_for_file: deprecated_member_use
class CouponModel {
  CouponModel({
    required this.code,
    required this.campaign,
    required this.discountLabel,
    required this.usageLabel,
    required this.conditionsLabel,
    this.status = 'Active',
    this.isAmberBadge = true,
  });

  final String code;
  final String campaign;
  final String discountLabel;
  final String usageLabel;
  final String conditionsLabel;
  String status;
  final bool isAmberBadge;
}
