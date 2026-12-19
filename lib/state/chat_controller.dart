import '../models/app_message.dart';
import '../models/chat_turn.dart';
import '../services/chat_service.dart';
import '../services/service_exception.dart';
import 'controller.dart';

/// The conversation with the assistant. It lives as long as the app, so closing
/// the panel keeps it.
class ChatController extends Controller {
  final ChatService _service;

  ChatController(this._service);

  final List<ChatTurn> _turns = [];
  List<ChatTurn> get turns => List.unmodifiable(_turns);

  bool _sending = false;
  bool get sending => _sending;

  /// Why the last message got no answer. Cleared by the next attempt.
  AppMessage? _error;
  AppMessage? get error => _error;

  /// Sends [text]. Returns false, and does nothing, if it can't be sent now.
  bool send(String text, {String? selectedPlanet, String? language}) {
    final message = text.trim();
    if (message.isEmpty || message.length > maxChatMessageLength || _sending) return false;
    _turns.add(ChatTurn(ChatRole.user, message));
    _askAboutLastTurn(selectedPlanet, language);
    return true;
  }

  /// Sends the unanswered message again.
  void retry({String? selectedPlanet, String? language}) {
    if (_error == null || _sending) return;
    _askAboutLastTurn(selectedPlanet, language);
  }

  Future<void> _askAboutLastTurn(String? selectedPlanet, String? language) async {
    _sending = true;
    _error = null;
    notifyListeners();
    try {
      final reply = await _service.send(
        message: _turns.last.content,
        history: _turns.sublist(0, _turns.length - 1),
        selectedPlanet: selectedPlanet,
        language: language,
      );
      _turns.add(ChatTurn(ChatRole.assistant, reply));
    } on ServiceException catch (error) {
      _error = error.message;
    } finally {
      _sending = false;
      notifyListeners();
    }
  }
}
