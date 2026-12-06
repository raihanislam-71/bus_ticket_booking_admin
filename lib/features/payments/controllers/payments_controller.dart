// ignore_for_file: deprecated_member_use
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/services/admin_config_firestore_service.dart';
import '../models/payment_models.dart';

class PaymentsController extends GetxController {
  final AdminConfigFirestoreService _service = AdminConfigFirestoreService();
  String? syncMessage;

  final List<MfsWalletModel> wallets = [
    MfsWalletModel(name: 'bKash', number: '', enabled: false),
    MfsWalletModel(name: 'Nagad', number: '', enabled: false),
    MfsWalletModel(name: 'Rocket', number: '', enabled: false),
    MfsWalletModel(name: 'Upay', number: '', enabled: false),
  ];

  final List<CardGatewayModel> gateways = [];

  Future<void> loadFromFirestore() async {
    try {
      final data = await _service.fetchPaymentSettings();
      if (data == null) return;
      final rawWallets = data['wallets'];
      if (rawWallets is List && rawWallets.isNotEmpty) {
        wallets
          ..clear()
          ..addAll(
            rawWallets.whereType<Map<String, dynamic>>().map(
              (w) => MfsWalletModel(
                name: (w['name'] as String?) ?? '',
                number: (w['number'] as String?) ?? '',
                accountType: (w['accountType'] as String?) ?? 'Merchant',
                enabled: (w['enabled'] as bool?) ?? true,
              ),
            ),
          );
      }
      final rawGateways = data['gateways'];
      if (rawGateways is List) {
        gateways
          ..clear()
          ..addAll(
            rawGateways.whereType<Map<String, dynamic>>().map(
              (g) => CardGatewayModel(
                name: (g['name'] as String?) ?? '',
                provider: (g['provider'] as String?) ?? '',
                mid: (g['mid'] as String?) ?? '',
                feePercent: (g['feePercent'] as String?) ?? '1.5',
                enabled: (g['enabled'] as bool?) ?? true,
              ),
            ),
          );
      }
      update();
    } catch (e) {
      debugPrint('Failed to load payment settings: $e');
    }
  }

  Future<void> _persist() async {
    await _service.savePaymentSettings({
      'wallets': wallets
          .map(
            (w) => {
              'name': w.name,
              'number': w.number,
              'accountType': w.accountType,
              'enabled': w.enabled,
            },
          )
          .toList(),
      'gateways': gateways
          .map(
            (g) => {
              'name': g.name,
              'provider': g.provider,
              'mid': g.mid,
              'feePercent': g.feePercent,
              'enabled': g.enabled,
            },
          )
          .toList(),
    });
  }

  Future<void> toggleWallet(MfsWalletModel wallet) async {
    wallet.enabled = !wallet.enabled;
    syncMessage =
        '${wallet.name} ${wallet.enabled ? 'enabled' : 'paused'} and synced to passenger checkout.';
    update();
    await _persist();
  }

  Future<void> saveWallet(
    MfsWalletModel wallet,
    String number,
    String type,
  ) async {
    wallet.number = number.trim();
    wallet.accountType = type;
    syncMessage =
        '${wallet.name} receiving number (${wallet.number}) saved and synced.';
    update();
    await _persist();
  }

  Future<void> toggleGateway(CardGatewayModel gw) async {
    gw.enabled = !gw.enabled;
    syncMessage =
        '${gw.name} ${gw.enabled ? 'enabled' : 'paused'} and synced to passenger checkout.';
    update();
    await _persist();
  }

  Future<void> deleteGateway(CardGatewayModel gw) async {
    gateways.remove(gw);
    syncMessage = '${gw.name} removed from payment options.';
    update();
    await _persist();
  }

  Future<void> addGateway({
    required String name,
    required String provider,
    required String mid,
    required String fee,
  }) async {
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
    await _persist();
  }
}
