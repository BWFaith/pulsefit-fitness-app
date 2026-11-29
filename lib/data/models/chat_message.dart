class PlanCardData {
  const PlanCardData({required this.title, required this.items, this.footer});
  final String title;
  final List<String> items;
  final String? footer;
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.time,
    this.card,
  });

  final String id;
  final String text;
  final bool isUser;
  final DateTime time;
  final PlanCardData? card;
}
