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
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AfColors.accentAiSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.smart_toy_outlined,
                      color: AfColors.accentAi,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      l10n.navAssistant,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AfColors.textPrimary,
                      ),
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                l10n.aiSubtitle,
                style: const TextStyle(
                  fontSize: 15,
                  color: AfColors.textSecondary,
                ),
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
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => _MessageBubble(
                        message: state.messages[index],
                        sending: state.sending && index == state.messages.length - 1,
                      ),
                    ),
            ),
            Container(
              width: double.infinity,
              color: AfColors.brandPrimarySoft,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                l10n.aiSourcesBanner,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AfColors.brandPrimary,
                ),
              ),
            ),
            Container(
              width: double.infinity,
              color: AfColors.surface,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.aiHealthDisclaimer,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AfColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (state.error != null) ...[
                    Text(
                      state.error!,
                      style: const TextStyle(fontSize: 12, color: AfColors.error),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          decoration: InputDecoration(
                            hintText: l10n.aiInputHint,
                            filled: true,
                            fillColor: AfColors.page,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AfRadii.field),
                              borderSide: const BorderSide(color: AfColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AfRadii.field),
                              borderSide: const BorderSide(color: AfColors.border),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                          ),
                          minLines: 1,
                          maxLines: 3,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: state.sending ? null : _send,
                        style: IconButton.styleFrom(
                          backgroundColor: AfColors.accentAi,
                          disabledBackgroundColor: AfColors.accentAiSoft,
                        ),
                        icon: state.sending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AfColors.accentAi,
                                ),
                              )
                            : const Icon(Icons.send, color: Colors.white),
                      ),
                    ],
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
          constraints: const BoxConstraints(maxWidth: 320),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AfColors.brandPrimary,
            borderRadius: BorderRadius.circular(AfRadii.card),
          ),
          child: Text(
            message.text,
            style: const TextStyle(fontSize: 14, color: Colors.white),
          ),
        ),
      );
    }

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
          Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AfColors.surface,
              borderRadius: BorderRadius.circular(AfRadii.card),
              boxShadow: const [
                BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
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
                else
                  Text(
                    message.text,
                    style: const TextStyle(
                        fontSize: 14, color: AfColors.textPrimary, height: 1.4),
                  ),
              ],
            ),
          ),
          if (message.citations.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final citation in message.citations)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AfColors.brandPrimarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${citation.title} — ${citation.section}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AfColors.brandPrimary,
                      ),
                    ),
                  ),
              ],
            ),
          ],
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
