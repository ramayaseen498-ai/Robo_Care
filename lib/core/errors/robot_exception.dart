/// Error types raised by the networking / robot layers.
///
/// The UI layer catches these to show clear, parent-friendly messages
/// instead of raw exception text.
sealed class RobotException implements Exception {
  const RobotException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The robot could not be reached (network failure, no connection).
class RobotNetworkException extends RobotException {
  const RobotNetworkException(super.message);
}

/// The Raspberry Pi returned an error status.
class RobotApiException extends RobotException {
  const RobotApiException(this.statusCode, super.message);

  final int statusCode;
}

/// A command was attempted while the robot is known to be offline.
class RobotOfflineException extends RobotException {
  const RobotOfflineException()
      : super('Robot is offline. Please check the connection.');
}

/// A request did not complete within the allowed time.
class RobotTimeoutException extends RobotException {
  const RobotTimeoutException()
      : super('The robot did not respond in time. Please try again.');
}

/// A request could not be parsed (bad response shape).
class RobotParseException extends RobotException {
  const RobotParseException(super.message);
}
