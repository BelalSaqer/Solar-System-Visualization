import 'package:flutter/services.dart' show MaxLengthEnforcement;
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/chat_turn.dart';
import '../state/chat_controller.dart';
import '../theme/app_theme.dart';
import '../utils/text_direction.dart';
import 'chat_messages.dart';
import 'panel_parts.dart';

class ChatPanel extends StatefulWidget {
  final ChatController controller;

  /// As in `Planet.name`.
  final String selectedPlanet;

  const ChatPanel({super.key, required this.controller, required this.selectedPlanet});

  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  final _input = TextEditingController();

  ChatController get _chat => widget.controller;

  @override
  void initState() {
    super.initState();
    _chat.addListener(_scrollToEnd);
    if (_chat.turns.isNotEmpty) _scrollToEnd();
  }

  /// Opening the keyboard leaves less room: keep the last message in view.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.viewInsetsOf(context).bottom > 0 && _chat.turns.isNotEmpty) _scrollToEnd();
  }

  @override
  void dispose() {
    _chat.removeListener(_scrollToEnd);
    _input.dispose();
    super.dispose();
  }

  /// A message that can't be sent now stays in the field.
  void _send() {
    final language = context.l10n.localeName;
    if (_chat.send(_input.text, selectedPlanet: widget.selectedPlanet, language: language)) _input.clear();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final scroll = PrimaryScrollController.maybeOf(context);
      if (scroll == null || !scroll.hasClients) return;
      scroll.animateTo(
        scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _chat,
      builder: (context, _) => Column(
        children: [
          Expanded(child: _buildConversation()),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildConversation() {
    final l10n = context.l10n;
    final turns = _chat.turns;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      children: [
        PanelTitle(l10n.chatTitle),
        const SizedBox(height: 8),
        if (turns.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.chatIntro(l10n.content.planetName(widget.selectedPlanet)),
              style: const TextStyle(color: AppColors.bodyText, fontSize: 16),
            ),
          ),
        Text(l10n.chatDisclaimer, style: const TextStyle(color: AppColors.mutedText, fontSize: 14)),
        const SizedBox(height: 16),
        for (final (index, turn) in turns.indexed)
          ChatBubble(turn, isNewReply: index == turns.length - 1 && turn.role == ChatRole.assistant),
        if (_chat.sending) const TypingIndicator(),
        if (_chat.error case final error?)
          ChatFailure(
            message: l10n.messageText(error),
            onRetry: () => _chat.retry(selectedPlanet: widget.selectedPlanet, language: l10n.localeName),
          ),
      ],
    );
  }

  Widget _buildInput() {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListenableBuilder(
              listenable: _input,
              builder: (context, _) => TextField(
                controller: _input,
                textDirection: directionOf(_input.text),
                // Grows with a long question, up to four lines.
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: context.l10n.chatHint,
                  hintStyle: const TextStyle(color: AppColors.mutedText),
                  filled: true,
                  fillColor: AppColors.raisedSurface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                ),
                maxLength: maxChatMessageLength,
                // Cutting off a long paste would lose text without a word.
                maxLengthEnforcement: MaxLengthEnforcement.none,
                buildCounter: _buildCounter,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                // The default takes the focus away, so nobody could type on.
                onEditingComplete: () {},
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton.filled(
            onPressed: _chat.sending ? null : _send,
            tooltip: context.l10n.send,
            style: IconButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: AppColors.text),
            icon: const Icon(Icons.send, size: 20),
          ),
        ],
      ),
    );
  }

  /// Shown only near the limit. Counts like [ChatController.send] does.
  Widget? _buildCounter(
    BuildContext context, {
    required int currentLength,
    required int? maxLength,
    required bool isFocused,
  }) {
    final length = _input.text.trim().length;
    if (length < maxChatMessageLength - 50) return null;
    final tooLong = length > maxChatMessageLength;
    return Semantics(
      liveRegion: tooLong,
      child: Text(
        tooLong
            ? context.l10n.chatTooLong(length, maxChatMessageLength)
            : context.l10n.chatLength(length, maxChatMessageLength),
        style: TextStyle(color: tooLong ? AppColors.errorText : AppColors.mutedText, fontSize: 12),
      ),
    );
  }
}
