// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class AnalyticsDataset {
  const AnalyticsDataset({
    required this.revenue,
    required this.tickets,
    required this.occupancy,
    required this.activeCoaches,
    required this.labels,
    required this.dailyRevenue,
    required this.dailyTickets,
    this.revenueBadge = '0.0%',
    this.revenueBadgePositive = true,
    this.ticketsBadge = '0.0%',
    this.ticketsBadgePositive = true,
    this.occupancyBadge = '0.0%',
    this.occupancyBadgePositive = true,
    this.ratingBadge = '0.0',
    this.comparisonLabel = 'vs previous 7 days',
    this.activeIndex = 0,
  });

  final String revenue;
  final String tickets;
  final String occupancy;
  final String activeCoaches;
  final List<String> labels;
  final List<int> dailyRevenue;
  final List<int> dailyTickets;
  final String revenueBadge;
  final bool revenueBadgePositive;
  final String ticketsBadge;
  final bool ticketsBadgePositive;
  final String occupancyBadge;
  final bool occupancyBadgePositive;
  final String ratingBadge;
  final String comparisonLabel;
  final int activeIndex;
}

class PaymentChannelItem {
  const PaymentChannelItem(this.name, this.percent, this.color);

  final String name;
  final int percent;
  final Color color;
}

class CorridorVolumeItem {
  const CorridorVolumeItem({
    required this.code,
    required this.ac,
    required this.sleeper,
    required this.nonAc,
    required this.counter,
  });

  final String code;
  final int ac;
  final int sleeper;
  final int nonAc;
  final int counter;

  int get total => ac + sleeper + nonAc + counter;
}

class CoachUtilizationItem {
  const CoachUtilizationItem(
    this.name,
    this.percent,
    this.color, {
    this.route = '',
    this.duration = '',
    this.departure = '',
    this.remainingTime = '',
  });

  final String name;
  final int percent;
  final Color color;
  final String route;
  final String duration;
  final String departure;
  final String remainingTime;
}

abstract final class AnalyticsMockData {
  static const Map<String, AnalyticsDataset> ranges = {
    '7d': AnalyticsDataset(
      revenue: '\u09F34,82,500',
      tickets: '648',
      occupancy: '87.4%',
      activeCoaches: '28 / 32',
      labels: ['Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu'],
      dailyRevenue: [54000, 68200, 61500, 72800, 66400, 81200, 78400],
      dailyTickets: [72, 91, 82, 97, 88, 114, 104],
    ),
    '30d': AnalyticsDataset(
      revenue: '\u09F319,46,000',
      tickets: '2,590',
      occupancy: '89.1%',
      activeCoaches: '30 / 32',
      labels: ['W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7'],
      dailyRevenue: [48000, 59000, 74000, 69000, 86000, 91500, 95200],
      dailyTickets: [64, 79, 98, 92, 115, 122, 128],
    ),
    '90d': AnalyticsDataset(
      revenue: '\u09F356,12,800',
      tickets: '7,480',
      occupancy: '85.8%',
      activeCoaches: '31 / 32',
      labels: ['Sep', 'Oct-1', 'Oct-2', 'Nov-1', 'Nov-2', 'Dec-1', 'Dec-2'],
      dailyRevenue: [42000, 56000, 63500, 79000, 74500, 88000, 94000],
      dailyTickets: [55, 74, 85, 104, 98, 117, 125],
    ),
  };

  static const List<PaymentChannelItem> paymentChannels = [
    PaymentChannelItem('bKash', 46, AppColors.blue),
    PaymentChannelItem('Nagad', 21, AppColors.amber),
    PaymentChannelItem('Card', 14, AppColors.green),
    PaymentChannelItem('Cash', 9, AppColors.outline),
    PaymentChannelItem('Rocket', 7, AppColors.blueLight),
    PaymentChannelItem('Upay', 3, AppColors.burntOrange),
  ];

  static const List<CorridorVolumeItem> corridors = [
    CorridorVolumeItem(
      code: 'DHK \u2192 CTG',
      ac: 98,
      sleeper: 58,
      nonAc: 52,
      counter: 38,
    ),
    CorridorVolumeItem(
      code: 'DHK \u2192 CXB',
      ac: 88,
      sleeper: 54,
      nonAc: 44,
      counter: 32,
    ),
    CorridorVolumeItem(
      code: 'DHK \u2192 ZYL',
      ac: 74,
      sleeper: 46,
      nonAc: 38,
      counter: 26,
    ),
    CorridorVolumeItem(
      code: 'CTG \u2192 DHK',
      ac: 66,
      sleeper: 40,
      nonAc: 32,
      counter: 24,
    ),
    CorridorVolumeItem(
      code: 'DHK \u2192 RJH',
      ac: 54,
      sleeper: 36,
      nonAc: 28,
      counter: 20,
    ),
  ];

  static const List<CoachUtilizationItem> utilization = [
    CoachUtilizationItem('Rai Bus Premier AC (\u09F3750)', 92, AppColors.blue),
    CoachUtilizationItem('Rai Bus Sleeper (\u09F31,250)', 88, AppColors.amber),
    CoachUtilizationItem('Rai Bus Royal AC (\u09F3950)', 84, AppColors.green),
    CoachUtilizationItem('Executive Non-AC (\u09F3550)', 76, AppColors.blueLight),
  ];
}
