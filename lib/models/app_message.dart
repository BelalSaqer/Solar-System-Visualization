/// Something to tell the user, as a code. The widgets put it into their language
/// (`messageText` in lib/l10n/l10n.dart).
class AppMessage {
  final MessageCode code;

  /// The HTTP status or the text that the message mentions.
  final String value;

  const AppMessage(this.code, {this.value = ''});

  @override
  String toString() => value.isEmpty ? code.name : '${code.name}: $value';
}

enum MessageCode {
  nasaBusy,
  nasaProblem,
  nasaRefused,
  nasaUnreachable,
  nasaTimeout,
  nasaUnreadable,
  nasaEmpty,
  savedPictureFailed,
  chatUnreachable,
  chatUnavailable,
  chatNoReply,
  chatVisitorLimit,
  chatVisitorDailyLimit,
  chatDailyLimit,
  chatTooLong,
  chatProblem,
  translationUnavailable,

  /// The chat Worker's own explanation, in English.
  fromWorker,
}
