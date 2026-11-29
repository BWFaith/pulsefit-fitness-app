import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock/misc_data.dart';
import '../data/models/subscription_plan.dart';
import 'auth_provider.dart';

final selectedPlanIdProvider = StateProvider<String>((ref) => 'yearly');

final selectedPlanProvider = Provider<SubscriptionPlan>((ref) {
  final id = ref.watch(selectedPlanIdProvider);
  return MiscData.subscriptionPlans.firstWhere((p) => p.id == id);
});

class PurchaseNotifier extends Notifier<bool> {
  @override
  bool build() => false; // true while a purchase is in flight

  /// MOCK purchase. Replace with in_app_purchase / RevenueCat (see README).
  Future<bool> purchase(SubscriptionPlan plan) async {
    state = true;
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    await ref.read(authProvider.notifier).setPremium(true);
    state = false;
    return true;
  }

  Future<void> cancel() => ref.read(authProvider.notifier).setPremium(false);
}

final purchaseProvider = NotifierProvider<PurchaseNotifier, bool>(PurchaseNotifier.new);
