import 'package:cloud_firestore/cloud_firestore.dart';

class CouponModel {
  CouponModel({
    required this.code,
    required this.campaign,
    required this.discountLabel,
    required this.usageLabel,
    required this.conditionsLabel,
    this.status = 'Active',
    this.isAmberBadge = true,
    this.startDateTime,
    this.endDateTime,
    this.discountType = 'fixed',
    this.discountValue = 0,
    this.minSpend = 0,
    this.minSeats = 0,
    this.route = 'All Routes',
    this.coachClass = 'All Coaches',
    this.userRule = 'All Users',
    this.totalLimit = 500,
    this.usedCount = 0,
    this.userLimit = 1,
  });

  factory CouponModel.fromFirestore(Map<String, dynamic> data) {
    final code =
        (data['code'] as String?) ?? (data['docId'] as String?) ?? '';
    final discountType = (data['discountType'] as String?) ?? 'fixed';
    final discountValue = (data['discountValue'] as num?)?.toInt() ?? 0;
    final usedCount = (data['usedCount'] as num?)?.toInt() ?? 0;
    final totalLimit = (data['totalLimit'] as num?)?.toInt() ?? 500;
    final startRaw = data['startDateTime'];
    final endRaw = data['endDateTime'] ?? data['expiresAt'];
    final startDateTime = startRaw is Timestamp ? startRaw.toDate() : null;
    final endDateTime = endRaw is Timestamp ? endRaw.toDate() : null;
    final currency = (data['currency'] as String?) ?? '৳';

    return CouponModel(
      code: code,
      campaign: (data['campaign'] as String?) ?? 'Campaign',
      discountLabel: discountType == 'percent'
          ? '$discountValue% Off'
          : '$currency$discountValue Flat Discount',
      usageLabel: '$usedCount / $totalLimit used',
      conditionsLabel: (data['conditionsLabel'] as String?) ?? 'All Routes',
      status:
          (data['status'] as String?) ??
          ((data['isActive'] as bool?) == false ? 'Paused' : 'Active'),
      isAmberBadge: (data['isAmberBadge'] as bool?) ?? true,
      startDateTime: startDateTime,
      endDateTime: endDateTime,
      discountType: discountType,
      discountValue: discountValue,
      minSpend: (data['minSpend'] as num?)?.toInt() ?? 0,
      minSeats: (data['minSeats'] as num?)?.toInt() ?? 0,
      route: (data['route'] as String?) ?? 'All Routes',
      coachClass: (data['coachClass'] as String?) ?? 'All Coaches',
      userRule: (data['userRule'] as String?) ?? 'All Users',
      totalLimit: totalLimit,
      usedCount: usedCount,
      userLimit: (data['userLimit'] as num?)?.toInt() ?? 1,
    );
  }

  final String code;
  final String campaign;
  final String discountLabel;
  final String usageLabel;
  final String conditionsLabel;
  String status;
  final bool isAmberBadge;
  final DateTime? startDateTime;
  final DateTime? endDateTime;
  final String discountType;
  final int discountValue;
  final int minSpend;
  final int minSeats;
  final String route;
  final String coachClass;
  final String userRule;
  final int totalLimit;
  final int usedCount;
  final int userLimit;

  double get usageProgress =>
      totalLimit > 0 ? (usedCount / totalLimit).clamp(0, 1).toDouble() : 0;

  CouponModel withUsedCount(int nextUsed) => CouponModel(
    code: code,
    campaign: campaign,
    discountLabel: discountLabel,
    usageLabel: '$nextUsed / $totalLimit used',
    conditionsLabel: conditionsLabel,
    status: status,
    isAmberBadge: isAmberBadge,
    startDateTime: startDateTime,
    endDateTime: endDateTime,
    discountType: discountType,
    discountValue: discountValue,
    minSpend: minSpend,
    minSeats: minSeats,
    route: route,
    coachClass: coachClass,
    userRule: userRule,
    totalLimit: totalLimit,
    usedCount: nextUsed,
    userLimit: userLimit,
  );
}
