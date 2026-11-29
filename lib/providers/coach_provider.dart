import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/chat_message.dart';
import 'auth_provider.dart';
import 'core_providers.dart';

class CoachState {
  const CoachState({required this.messages, this.typing = false});
  final List<ChatMessage> messages;
  final bool typing;

  CoachState copyWith({List<ChatMessage>? messages, bool? typing}) =>
      CoachState(messages: messages ?? this.messages, typing: typing ?? this.typing);
}

class CoachNotifier extends Notifier<CoachState> {
  @override
  CoachState build() {
    final name = ref.read(authProvider).user?.firstName ?? 'there';
    return CoachState(messages: [
      ChatMessage(
        id: 'welcome',
        isUser: false,
        time: DateTime.now(),
        text:
            'Hi $name, I am your PulseFit AI coach. I can create workout plans, build meal plans and answer training questions. What would you like to work on?',
      ),
    ]);
  }

  Future<void> send(String text) async {
    final trimmed = text.trim();
    final user = ref.read(authProvider).user;
    if (trimmed.isEmpty || user == null || state.typing) return;

    final userMsg = ChatMessage(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      text: trimmed,
      isUser: true,
      time: DateTime.now(),
    );
    state = state.copyWith(messages: [...state.messages, userMsg], typing: true);

    try {
      final reply = await ref.read(aiCoachRepositoryProvider).reply(trimmed, user);
      state = state.copyWith(messages: [...state.messages, reply], typing: false);
    } catch (_) {
      state = state.copyWith(
        typing: false,
        messages: [
          ...state.messages,
          ChatMessage(
            id: 'err_${DateTime.now().microsecondsSinceEpoch}',
            isUser: false,
            time: DateTime.now(),
            text: 'I could not reach the coach right now. Please try again.',
          ),
        ],
      );
    }
  }
}

final coachProvider = NotifierProvider<CoachNotifier, CoachState>(CoachNotifier.new);
