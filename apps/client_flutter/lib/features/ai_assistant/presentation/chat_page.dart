import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../providers/ai_providers.dart';

class AiChatPage extends ConsumerStatefulWidget {
  const AiChatPage({super.key});

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _inputController.text;
    _inputController.clear();
    await ref.read(chatControllerProvider.notifier).send(text);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _openHistory() async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AfRadii.card)),
      ),
      builder: (context) => const _ConversationsSheet(),
    );
    ref.invalidate(conversationsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(chatControllerProvider);
    final domainsAsync = ref.watch(aiDomainsProvider);

    return Scaffold(
      backgroundColor: AfColors.page,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.aiPageTitle,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AfColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.aiSubtitle,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AfColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.aiHistory,
                    onPressed: _openHistory,
                    icon: const Icon(Icons.history, color: AfColors.textSecondary),
                  ),
                  IconButton(
                    tooltip: l10n.aiNewChat,
                    onPressed: () =>
                        ref.read(chatControllerProvider.notifier).newConversation(),
                    icon: const Icon(Icons.add_comment_outlined,
                        color: AfColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  _DomainChip(
                    label: l10n.aiDomainAuto,
                    selected: state.activeDomain == null,
                    onTap: () => ref
                        .read(chatControllerProvider.notifier)
                        .selectDomain(null),
                  ),
                  const SizedBox(width: 8),
                  ...?domainsAsync.value?.expand(
                    (domain) => [
                      _DomainChip(
                        label: domain.label,
                        selected: state.activeDomain == domain.code,
                        onTap: () => ref
                            .read(chatControllerProvider.notifier)
                            .selectDomain(domain.code),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: state.messages.isEmpty
                  ? AfEmptyState(
                      icon: Icons.smart_toy_outlined,
                      message: l10n.aiEmpty,
                    )
                  : ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                      itemCount: state.messages.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) => _MessageBubble(
                        message: state.messages[index],
                        sending: state.sending && index == state.messages.length - 1,
                      ),
                    ),
            ),
            Container(
              width: double.infinity,
              color: AfColors.surface,
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (state.error != null) ...[
                    Text(
                      state.error!,
                      style: const TextStyle(fontSize: 12, color: AfColors.error),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Container(
                    decoration: BoxDecoration(
                      color: AfColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AfColors.border),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 20),
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            decoration: InputDecoration(
                              hintText: l10n.aiInputHint,
                              border: InputBorder.none,
                            ),
                            style: const TextStyle(fontSize: 15),
                            minLines: 1,
                            maxLines: 3,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: AfColors.brandPrimary,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: state.sending ? null : _send,
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Center(
                                child: state.sending
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.send_outlined,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.aiSourcesFooter,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AfColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.aiHealthDisclaimer,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AfColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DomainChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DomainChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? Colors.white : AfColors.textSecondary,
      ),
      selectedColor: AfColors.accentAi,
      backgroundColor: AfColors.surface,
      side: const BorderSide(color: AfColors.border),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 12),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool sending;

  const _MessageBubble({required this.message, required this.sending});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isUser = message.role == 'user';

    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: AfColors.brandPrimary,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            message.text,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.white,
              height: 1.4,
            ),
          ),
        ),
      );
    }

    final lines = message.text.split('\n');
    final hasBullets = lines.any(
      (line) => line.trimLeft().startsWith('- ') ||
          line.trimLeft().startsWith('• '),
    );

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message.isSafety) ...[
            _Banner(
              color: AfColors.error,
              background: AfColors.accentHealthSoft,
              icon: Icons.emergency_outlined,
              text: l10n.aiSafetyTitle,
            ),
            const SizedBox(height: 8),
          ],
          if (message.isAbstain) ...[
            _Banner(
              color: AfColors.accentWarning,
              background: AfColors.accentWarningSoft,
              icon: Icons.info_outline,
              text: l10n.aiAbstainTitle,
            ),
            const SizedBox(height: 8),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AfColors.accentAiSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.smart_toy_outlined,
                  size: 24,
                  color: AfColors.accentAi,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 520),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AfColors.surface,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(6),
                      topRight: Radius.circular(24),
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0F000000),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (message.text.isEmpty && sending)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AfColors.accentAi,
                          ),
                        )
                      else if (hasBullets)
                        ...[
                          for (final line in lines)
                            if (line.trimLeft().startsWith('- ') ||
                                line.trimLeft().startsWith('• '))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(top: 8),
                                      child: Icon(
                                        Icons.circle,
                                        size: 6,
                                        color: AfColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        line.trimLeft().substring(2),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          height: 1.45,
                                          color: AfColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else if (line.trim().isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text(
                                  line,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    height: 1.45,
                                    color: AfColors.textPrimary,
                                  ),
                                ),
                              ),
                        ]
                      else
                        Text(
                          message.text,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.45,
                            color: AfColors.textPrimary,
                          ),
                        ),
                      if (message.citations.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCF2E1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.menu_book_outlined,
                                size: 17,
                                color: AfColors.brandPrimary,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  message.citations
                                      .map((c) => '${c.title} — ${c.section}')
                                      .join(' · '),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AfColors.brandPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  final Color color;
  final Color background;
  final IconData icon;
  final String text;

  const _Banner({
    required this.color,
    required this.background,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConversationsSheet extends ConsumerWidget {
  const _ConversationsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final conversationsAsync = ref.watch(conversationsProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.aiHistory,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AfColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            conversationsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AfColors.accentAi),
              ),
              error: (error, stackTrace) => Text(
                l10n.errorNetwork,
                style: const TextStyle(fontSize: 13, color: AfColors.error),
              ),
              data: (conversations) {
                if (conversations.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      l10n.aiConversationsEmpty,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AfColors.textSecondary,
                      ),
                    ),
                  );
                }
                return Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: conversations.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final conversation = conversations[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.chat_bubble_outline,
                            color: AfColors.accentAi),
                        title: Text(
                          conversation.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AfColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          conversation.domain,
                          style: const TextStyle(
                              fontSize: 12, color: AfColors.textSecondary),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          ref
                              .read(chatControllerProvider.notifier)
                              .loadConversation(conversation);
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
