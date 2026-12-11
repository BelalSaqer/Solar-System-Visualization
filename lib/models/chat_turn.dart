enum ChatRole { user, assistant }

class ChatTurn {
  final ChatRole role;
  final String content;

  const ChatTurn(this.role, this.content);
}
