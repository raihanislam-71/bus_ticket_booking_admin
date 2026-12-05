// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'reviews_bus_list.dart';
import 'reviews_widgets.dart';
import 'support_info_dialog.dart';

class ReviewsView extends StatefulWidget {
  const ReviewsView({super.key});
  @override
  State<ReviewsView> createState() => _ReviewsViewState();
}

class _ReviewsViewState extends State<ReviewsView> {
  final _hotline = TextEditingController(text: '+880 1812 345678');
  final _email = TextEditingController(text: 'support@raibus.com');
  int _selectedBus = 0;

  final List<Map<String, dynamic>> _buses = [
    {
      'name': 'Rai Bus Premier AC',
      'route': 'Dhaka → Chittagong',
      'rating': '4.9',
      'reviews': <Map<String, String>>[
        {
          'name': 'Raihan Islam · Seat 1',
          'rating': '5.0',
          'message': 'On-time departure from Dhaka, smooth AC and clean seats.',
          'date': 'Dec 04, 2026',
        },
        {
          'name': 'Tanvir Ahmed · Seat 12',
          'rating': '4.8',
          'message': 'Clean cabin and polite supervisor at Gabtoli counter.',
          'date': 'Dec 03, 2026',
        },
      ],
    },
    {
      'name': 'Rai Bus Sleeper',
      'route': "Dhaka → Cox's Bazar",
      'rating': '4.8',
      'reviews': <Map<String, String>>[
        {
          'name': 'Nusrat Jahan · Berth 4',
          'rating': '4.8',
          'message':
              "Comfortable sleeper berth on the Cox's Bazar night coach.",
          'date': 'Dec 03, 2026',
        },
      ],
    },
    {
      'name': 'Rai Bus Royal AC',
      'route': "Dhaka → Cox's Bazar",
      'rating': '4.6',
      'reviews': <Map<String, String>>[
        {
          'name': 'Farhana Karim · Seat 8',
          'rating': '4.6',
          'message':
              'Good legroom and smooth highway ride, slight delay at Feni.',
          'date': 'Dec 02, 2026',
        },
      ],
    },
  ];

  @override
  void dispose() {
    _hotline.dispose();
    _email.dispose();
    super.dispose();
  }

  void _openSupport() => showDialog<void>(
    context: context,
    builder: (_) => SupportInfoDialog(
      hotline: _hotline,
      email: _email,
      onSave: _saveSupport,
    ),
  );

  void _saveSupport() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Support details updated.')));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _pageHeader(),
      const SizedBox(height: 24),
      LayoutBuilder(
        builder: (context, constraints) {
          final list = ReviewsBusList(
            buses: _buses,
            selectedIndex: _selectedBus,
            onSelect: (index) => setState(() => _selectedBus = index),
          );
          final panel = ReviewPanel(bus: _buses[_selectedBus]);
          if (constraints.maxWidth < 850) {
            return Column(children: [list, const SizedBox(height: 16), panel]);
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: list),
              const SizedBox(width: 18),
              Expanded(flex: 7, child: panel),
            ],
          );
        },
      ),
    ],
  );

  Widget _pageHeader() => LayoutBuilder(
    builder: (context, constraints) {
      final button = OutlinedButton.icon(
        onPressed: _openSupport,
        icon: const Icon(Icons.support_agent, size: 19, color: AppColors.amber),
        label: const Text('App Support Info'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          side: const BorderSide(color: AppColors.outlineVariant),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      );
      final text = const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reviews by Bus & Support Control',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
              letterSpacing: -0.2,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Select a bus to inspect its passenger reviews, or update 24/7 app support details.',
            style: TextStyle(fontSize: 14, color: AppColors.muted),
          ),
        ],
      );
      if (constraints.maxWidth < 680) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [text, const SizedBox(height: 14), button],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: text),
          const SizedBox(width: 16),
          button,
        ],
      );
    },
  );
}
