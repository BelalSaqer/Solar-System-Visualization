/// The longest message the chat Worker accepts.
const int maxChatMessageLength = 500;

enum ChatRole { user, assistant }

class ChatTurn {
  final ChatRole role;
  final String content;

  const ChatTurn(this.role, this.content);
}
