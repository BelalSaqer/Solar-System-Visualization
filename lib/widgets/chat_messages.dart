import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/chat_turn.dart';
import '../theme/app_theme.dart';
import '../utils/text_direction.dart';

/// One message of the conversation. A screen reader announces a new reply.
class ChatBubble extends StatelessWidget {
  final ChatTurn turn;
  final bool isNewReply;

  const ChatBubble(this.turn, {super.key, required this.isNewReply});

  @override
  Widget build(BuildContext context) {
    final isUser = turn.role == ChatRole.user;
    return Align(
      alignment: isUser ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 480),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : AppColors.raisedSurface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Semantics(
          liveRegion: isNewReply,
          // Sight tells the two apart by side and colour.
          label: isUser ? context.l10n.chatYou : context.l10n.chatAssistant,
          child: Text(
            turn.content,
            textDirection: directionOf(turn.content),
            style: const TextStyle(color: AppColors.text, fontSize: 15, height: 1.4),
          ),
        ),
      ),
    );
  }
}

class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        spacing: 10,
        children: [
          const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
          Expanded(
            child: Text(context.l10n.chatTyping, style: const TextStyle(color: AppColors.mutedText)),
          ),
        ],
      ),
    );
  }
}

/// Why the message above it got no answer, and a way to send it again.
class ChatFailure extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ChatFailure({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        const Icon(Icons.error_outline, color: AppColors.errorText),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(message, style: const TextStyle(color: AppColors.errorText)),
          ),
        ),
        OutlinedButton(onPressed: onRetry, child: Text(context.l10n.retry)),
      ],
    );
  }
}
