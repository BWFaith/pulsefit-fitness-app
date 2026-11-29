class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.title,
    required this.price,
    required this.period,
    required this.perMonthLabel,
    this.badge,
    this.saveLabel,
  });

  final String id;
  final String title;
  final double price;
  final String period; // 'month' | 'year'
  final String perMonthLabel;
  final String? badge;
  final String? saveLabel;

  bool get isYearly => period == 'year';
  String get priceLabel => '\$${price.toStringAsFixed(2)}';
}
