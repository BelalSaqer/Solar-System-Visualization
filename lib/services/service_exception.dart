import '../models/app_message.dart';

/// A service call failed. [message] is what to tell the user.
class ServiceException implements Exception {
  final AppMessage message;

  const ServiceException(this.message);

  @override
  String toString() => '$message';
}
