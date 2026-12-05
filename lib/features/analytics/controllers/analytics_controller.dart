import 'package:get/get.dart';

import '../models/analytics_data.dart';

class AnalyticsController extends GetxController {
  String selectedRange = '7d';
  int? hoveredIndex;

  AnalyticsDataset get current =>
      AnalyticsMockData.ranges[selectedRange] ??
      AnalyticsMockData.ranges['7d']!;

  void setRange(String range) {
    if (selectedRange == range) return;
    selectedRange = range;
    hoveredIndex = null;
    update();
  }

  void setHoveredIndex(int? index) {
    if (hoveredIndex == index) return;
    hoveredIndex = index;
    update();
  }
}
