import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/features/ai_assistant/data/ai_api.dart';
import 'package:afri_smart/features/ai_assistant/data/ai_dto.dart';
import 'package:afri_smart/features/ai_assistant/data/ai_repository.dart';
import 'package:afri_smart/features/ai_assistant/presentation/chat_page.dart';
import 'package:afri_smart/features/ai_assistant/providers/ai_providers.dart';

class _FakeAiRepository extends AiRepository {
  _FakeAiRepository() : super(AiApi(Dio()));

  final List<String?> sentConversationIds = [];

  @override
  Future<List<DomainInfo>> listDomains() async => const [
        DomainInfo(code: 'agriculture', label: 'Agriculture', scope: 'corpus agricole'),
        DomainInfo(code: 'health', label: 'Santé', scope: 'corpus santé'),
        DomainInfo(code: 'botanique', label: 'Botanique', scope: 'corpus botanique'),
        DomainInfo(code: 'general', label: 'Général', scope: 'plateforme'),
      ];

  @override
  Future<List<ConversationDto>> listConversations() async => [];

  @override
  Future<ConversationDetail> getConversation(String id) async =>
      ConversationDetail(
        conversation: ConversationDto(
          id: id,
          domain: 'agriculture',
          title: 'Comment faire le compost ?',
          createdAt: '2026-11-22T10:00:00Z',
          updatedAt: '2026-11-22T10:00:01Z',
        ),
        messages: const [
          ChatMessageDto(
            id: 'm1',
            role: 'user',
            content: 'Comment faire le compost ?',
            createdAt: '2026-11-22T10:00:00Z',
          ),
          ChatMessageDto(
            id: 'm2',
            role: 'assistant',
            content: 'Le compost améliore la réserve en eau du sol.',
            citations: [
              Citation(
                chunkId: 'c1',
                title: 'Fertilité des sols',
                section: 'Fertilisation et compost',
                sourceTitle: 'Gestion durable',
                sourcePublisher: 'ISRA',
              ),
            ],
            createdAt: '2026-11-22T10:00:01Z',
          ),
        ],
      );

  @override
  Stream<ChatEvent> sendChat({
    required String content,
    String? domain,
    String? conversationId,
  }) {
    sentConversationIds.add(conversationId);
    if (content.contains('convulsions')) {
      return Stream.fromIterable(const [
        ChatMetaEvent(
            conversationId: 'c-emergency', domain: 'health', outcome: 'escalated'),
        ChatSafetyEvent(kind: 'health_emergency'),
        ChatTokenEvent(
            text: 'Signes graves détectés. Appelez immédiatement le SAMU au 15 15.'),
        ChatDoneEvent(
            conversationId: 'c-emergency',
            logId: 'log-1',
            outcome: 'escalated',
            domain: 'health'),
      ]);
    }
    if (content.contains('prix du zebu')) {
      return Stream.fromIterable(const [
        ChatMetaEvent(
            conversationId: 'c-abstain', domain: 'agriculture', outcome: 'abstained'),
        ChatAbstainEvent(reason: 'references_insuffisantes'),
        ChatTokenEvent(
            text: "Je n'ai pas suffisamment d'éléments validés pour répondre de façon fiable."),
        ChatDoneEvent(
            conversationId: 'c-abstain',
            logId: 'log-2',
            outcome: 'abstained',
            domain: 'agriculture'),
      ]);
    }
    return Stream.fromIterable(const [
      ChatMetaEvent(conversationId: 'c-1', domain: 'health', outcome: 'answered'),
      ChatCitationEvent(
        citation: Citation(
          chunkId: 'k1',
          title: 'Paludisme IA',
          section: 'Symptômes',
          sourceTitle: 'Fiche santé validée',
          sourcePublisher: 'OMS',
        ),
      ),
      ChatTokenEvent(text: 'Voici ce que nos sources validées indiquent : '),
      ChatTokenEvent(text: 'la fièvre élevée et les frissons sont des symptômes du paludisme.'),
      ChatDoneEvent(
          conversationId: 'c-1', logId: 'log-3', outcome: 'answered', domain: 'health'),
    ]);
  }
}

class _SeededHistoryRepository extends _FakeAiRepository {
  @override
  Future<List<ConversationDto>> listConversations() async => const [
        ConversationDto(
          id: 'conv-1',
          domain: 'agriculture',
          title: 'Comment faire le compost ?',
          createdAt: '2026-11-22T10:00:00Z',
          updatedAt: '2026-11-22T10:00:01Z',
        ),
      ];
}

Widget _wrap({required Widget child, List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    ),
  );
}

Finder get _sendButton => find.byIcon(Icons.send_outlined);

Future<void> _ask(WidgetTester tester, String question) async {
  await tester.enterText(find.byType(TextField), question);
  await tester.tap(_sendButton);
  await tester.pump();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("l'écran Assistant affiche domaines, bandeaux et état vide",
      (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [aiRepositoryProvider.overrideWithValue(_FakeAiRepository())],
      child: const AiChatPage(),
    ));
    await tester.pumpAndSettle();

    expect(find.textContaining('Détection auto'), findsOneWidget);
    expect(find.text('Agriculture'), findsOneWidget);
    expect(find.text('Santé'), findsOneWidget);
    expect(find.text('Botanique'), findsOneWidget);
    expect(find.text('Général'), findsOneWidget);
    expect(find.textContaining('Choisissez un domaine'), findsOneWidget);
    expect(find.textContaining('Réponses basées sur des sources fiables'), findsOneWidget);
    expect(find.textContaining('ne remplace pas un avis médical'), findsOneWidget);
  });

  testWidgets('la réponse streamée affiche les citations sous la bulle',
      (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [aiRepositoryProvider.overrideWithValue(_FakeAiRepository())],
      child: const AiChatPage(),
    ));
    await tester.pumpAndSettle();

    await _ask(tester, 'Quels sont les symptômes du paludisme ?');

    expect(find.text('Quels sont les symptômes du paludisme ?'), findsOneWidget);
    expect(find.textContaining('Voici ce que nos sources validées indiquent'),
        findsOneWidget);
    expect(find.text('Paludisme IA — Symptômes'), findsOneWidget);
  });

  testWidgets("l'urgence santé déclenche le bandeau rouge d'orientation",
      (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [aiRepositoryProvider.overrideWithValue(_FakeAiRepository())],
      child: const AiChatPage(),
    ));
    await tester.pumpAndSettle();

    await _ask(tester, 'Mon enfant a des convulsions');

    expect(find.textContaining('— appelez le SAMU'), findsOneWidget); // bandeau
    expect(find.textContaining('15 15'), findsNWidgets(2)); // bandeau + bulle
    expect(find.byType(TextField), findsOneWidget); // le chat reste utilisable
  });

  testWidgets("l'abstention affiche le bandeau de références insuffisantes",
      (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [aiRepositoryProvider.overrideWithValue(_FakeAiRepository())],
      child: const AiChatPage(),
    ));
    await tester.pumpAndSettle();

    await _ask(tester, 'Quel est le prix du zebu ?');

    expect(find.textContaining('Références insuffisantes'), findsOneWidget);
    expect(find.textContaining("pas suffisamment d'éléments validés"), findsOneWidget);
  });

  testWidgets("l'historique vide affiche son message", (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [aiRepositoryProvider.overrideWithValue(_FakeAiRepository())],
      child: const AiChatPage(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.history));
    await tester.pumpAndSettle();
    expect(find.textContaining('Aucune conversation enregistrée'), findsOneWidget);
  });

  testWidgets("l'historique recharge une conversation précédente", (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [
        aiRepositoryProvider.overrideWithValue(_SeededHistoryRepository()),
      ],
      child: const AiChatPage(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.history));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comment faire le compost ?'));
    await tester.pumpAndSettle();

    expect(find.text('Comment faire le compost ?'), findsOneWidget);
    expect(find.text('Le compost améliore la réserve en eau du sol.'), findsOneWidget);
    expect(find.text('Fertilité des sols — Fertilisation et compost'), findsOneWidget);
  });

  testWidgets('la relance passe le conversation_id du tour précédent',
      (tester) async {
    final repository = _FakeAiRepository();
    await tester.pumpWidget(_wrap(
      overrides: [aiRepositoryProvider.overrideWithValue(repository)],
      child: const AiChatPage(),
    ));
    await tester.pumpAndSettle();

    await _ask(tester, 'Comment semer le mil ?');
    await _ask(tester, 'Et quel engrais organique utiliser ?');

    expect(repository.sentConversationIds, [null, 'c-1']);
  });

  testWidgets('la relance après reprise d\'historique conserve la conversation',
      (tester) async {
    final repository = _SeededHistoryRepository();
    await tester.pumpWidget(_wrap(
      overrides: [aiRepositoryProvider.overrideWithValue(repository)],
      child: const AiChatPage(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.history));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comment faire le compost ?'));
    await tester.pumpAndSettle();
    await _ask(tester, 'Et quel engrais organique utiliser ?');

    expect(repository.sentConversationIds, ['conv-1']);
  });
}
