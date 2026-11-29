import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../data/ai_api.dart';
import '../data/ai_dto.dart';
import '../data/ai_repository.dart';

final aiRepositoryProvider = Provider<AiRepository>((ref) {
  return AiRepository(AiApi(ref.watch(apiClientProvider)));
});

final aiDomainsProvider = FutureProvider.autoDispose<List<DomainInfo>>((ref) {
  return ref.watch(aiRepositoryProvider).listDomains();
});

final conversationsProvider =
    FutureProvider.autoDispose<List<ConversationDto>>((ref) {
  return ref.watch(aiRepositoryProvider).listConversations();
});

/// Message affiché dans la conversation en cours.
class ChatMessage {
  final String role;
  final String text;
  final List<Citation> citations;
  final bool isSafety;
  final bool isAbstain;

  const ChatMessage({
    required this.role,
    required this.text,
    this.citations = const [],
    this.isSafety = false,
    this.isAbstain = false,
  });

  ChatMessage copyWith({
    String? text,
    List<Citation>? citations,
    bool? isSafety,
    bool? isAbstain,
  }) {
    return ChatMessage(
      role: role,
      text: text ?? this.text,
      citations: citations ?? this.citations,
      isSafety: isSafety ?? this.isSafety,
      isAbstain: isAbstain ?? this.isAbstain,
    );
  }
}

const _unset = Object();

class ChatState {
  final List<ChatMessage> messages;
  final bool sending;
  final String? error;
  final String? activeDomain;
  final String? conversationId;

  const ChatState({
    required this.messages,
    required this.sending,
    this.error,
    this.activeDomain,
    this.conversationId,
  });

  const ChatState.initial()
      : messages = const [],
        sending = false,
        error = null,
        activeDomain = null,
        conversationId = null;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? sending,
    Object? error = _unset,
    String? activeDomain,
    String? conversationId,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      sending: sending ?? this.sending,
      error: identical(error, _unset) ? this.error : error as String?,
      activeDomain: activeDomain ?? this.activeDomain,
      conversationId: conversationId ?? this.conversationId,
    );
  }
}

class ChatController extends Notifier<ChatState> {
  @override
  ChatState build() => const ChatState.initial();

  void selectDomain(String? code) {
    state = state.copyWith(activeDomain: code, error: null);
  }

  void newConversation() {
    state = const ChatState.initial().copyWith(
      activeDomain: state.activeDomain,
    );
  }

  Future<void> send(String content) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty || state.sending) return;

    final userMessage = ChatMessage(role: 'user', text: trimmed);
    final pending = const ChatMessage(role: 'assistant', text: '');
    state = state.copyWith(
      messages: [...state.messages, userMessage, pending],
      sending: true,
      error: null,
    );

    try {
      final stream = ref.read(aiRepositoryProvider).sendChat(
            content: trimmed,
            domain: state.activeDomain,
            conversationId: state.conversationId,
          );
      await for (final event in stream) {
        switch (event) {
          case ChatMetaEvent():
            state = state.copyWith(
              conversationId: event.conversationId,
              activeDomain: event.domain,
            );
          case ChatSafetyEvent():
            _mutateLast((message) => message.copyWith(isSafety: true));
          case ChatAbstainEvent():
            _mutateLast((message) => message.copyWith(isAbstain: true));
          case ChatCitationEvent():
            _mutateLast((message) => message.copyWith(
                  citations: [...message.citations, event.citation],
                ));
          case ChatTokenEvent():
            _mutateLast(
                (message) => message.copyWith(text: message.text + event.text));
          case ChatDoneEvent():
            break;
        }
      }
    } on ApiException catch (e) {
      state = state.copyWith(error: e.message);
    } finally {
      state = state.copyWith(sending: false);
    }
  }

  Future<void> loadConversation(ConversationDto conversation) async {
    state = state.copyWith(sending: true, error: null);
    try {
      final detail =
          await ref.read(aiRepositoryProvider).getConversation(conversation.id);
      state = state.copyWith(
        conversationId: detail.conversation.id,
        activeDomain: detail.conversation.domain,
        messages: [
          for (final message in detail.messages)
            ChatMessage(
              role: message.role,
              text: message.content,
              citations: message.citations,
            ),
        ],
      );
    } on ApiException catch (e) {
      state = state.copyWith(error: e.message);
    } finally {
      state = state.copyWith(sending: false);
    }
  }

  void _mutateLast(ChatMessage Function(ChatMessage) transform) {
    if (state.messages.isEmpty) return;
    final messages = [...state.messages];
    messages[messages.length - 1] = transform(messages.last);
    state = state.copyWith(messages: messages);
  }
}

final chatControllerProvider =
    NotifierProvider<ChatController, ChatState>(ChatController.new);
