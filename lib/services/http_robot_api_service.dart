import 'package:dio/dio.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/robot_exception.dart';
import '../core/network/robot_config.dart';
import '../models/cry_detection_mode.dart';
import '../models/robot_event.dart';
import '../models/robot_status.dart';
import 'robot_api_service.dart';
import 'robot_websocket_service.dart';

/// Production implementation of [RobotApiService].
///
/// Sends commands to the Raspberry Pi over REST and receives live events
/// over WebSocket. The stream mechanism is isolated so it can be swapped
/// without touching the UI.
class HttpRobotApiService implements RobotApiService {
  HttpRobotApiService({required RobotConfig config, required RobotWebSocketService webSocket})
      : _webSocket = webSocket {
    _dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: AppConstants.requestTimeout,
        receiveTimeout: AppConstants.requestTimeout,
        sendTimeout: AppConstants.requestTimeout,
      ),
    );
  }

  final RobotWebSocketService _webSocket;
  late final Dio _dio;

  @override
  Stream<RobotEvent> get events => _webSocket.events;

  RobotException _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const RobotTimeoutException();
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        if (code == 503 || code == 404) {
          return const RobotOfflineException();
        }
        return RobotApiException(code ?? 0, e.message ?? 'Robot command failed.');
      default:
        return const RobotNetworkException(
          'Cannot reach the robot. Check that it is online and that the '
          'address is correct.',
        );
    }
  }

  Future<void> _guard(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      if (response.statusCode == null || response.statusCode! >= 400) {
        throw RobotApiException(
          response.statusCode ?? 0,
          'Robot command failed (${response.statusCode}).',
        );
      }
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  @override
  Future<RobotStatus> getStatus() async {
    try {
      final response = await _dio.get('/status');
      final data = response.data;
      if (data is! Map) {
        throw const RobotParseException('Robot returned an unexpected response.');
      }
      return RobotStatus.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw _mapDioError(e);
    } on RobotException {
      rethrow;
    } on TypeError {
      throw const RobotParseException('Robot returned an unexpected response.');
    }
  }


  @override
  Future startCleaning() =>
      _guard(() => _dio.get('/navigation/start'));


  @override
  Future startDeepCleaning() =>
      _guard(() => _dio.get('/deep-cleaning/start'));

  @override
  Future stop() =>
      _guard(() => _dio.get('/navigation/stop'));



  @override
  Future<void> manualMove(String command) =>
      _guard(
            () => _dio.post(
          '/movement',
          data: {
            'command': command,
          },
        ),
      );
  @override
  Future emergencyStop() =>
      _guard(() => _dio.get('/emergency-stop'));

  @override
  Future<void> resetEmergency() => _guard(() => _dio.post('/robot/reset-emergency'));

  @override
  Future<void> cameraOn() async {}

  @override
  Future<void> cameraOff() async {}

  @override
  Future<void> startTalk() => _guard(() => _dio.post('/audio/talk/start'));

  @override
  Future<void> stopTalk() => _guard(() => _dio.post('/audio/talk/stop'));

  @override
  Future<void> playLullaby() async {
    await _guard(
          () => _dio.get('/audio/lullaby/play'),
    );
  }
  @override
  Future<void> stopLullaby() => _guard(() => _dio.post('/audio/lullaby/stop'));

  @override
  Future<void> setCryDetectionMode(CryDetectionMode mode) =>
      _guard(() => _dio.post('/baby-monitor/mode', data: {'mode': mode.wireValue}));

  @override
  Future<void> setBabyMonitorActive(bool active) => _guard(
        () => _dio.post('/baby-monitor/mode', data: {'active': active}),
      );

  @override
  Future<void> simulateBabyCry() async {
    throw const RobotApiException(
      400,
      'Simulate Baby Cry is only available in Mock Mode.',
    );
  }

  @override
  Future connect() async {
    await getStatus();
  }

  @override
  Future<void> disconnect() => _webSocket.disconnect();
}
