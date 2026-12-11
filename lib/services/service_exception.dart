/// A service call failed. [message] is written for the user.
class ServiceException implements Exception {
  final String message;

  const ServiceException(this.message);

  @override
  String toString() => message;
}
