import 'package:flutter/services.dart';

class NativeChannel {
  static const MethodChannel _methods =
      MethodChannel('com.haribagusdev.ai/gesture/methods');
  static const EventChannel _events =
      EventChannel('com.haribagusdev.ai/gesture/events');

  /// Starts the camera service native side.
  /// returns map: { "success": true, "fps": 15 }
  static Future<Map<String, dynamic>> startCamera({
    String cameraFacing = 'front',
    String resolution = 'low',
  }) async {
    final res = await _methods.invokeMethod('startCamera', {
      'cameraFacing': cameraFacing,
      'resolution': resolution,
    });
    return Map<String, dynamic>.from(res);
  }

  /// Stops camera and detection service.
  static Future<Map<String, dynamic>> stopCamera() async {
    final res = await _methods.invokeMethod('stopCamera');
    return Map<String, dynamic>.from(res);
  }

  /// Starts gesture recognition loop.
  static Future<Map<String, dynamic>> startDetection({
    bool singleHand = true,
    double sensitivity = 0.7,
  }) async {
    final res = await _methods.invokeMethod('startDetection', {
      'singleHand': singleHand,
      'sensitivity': sensitivity,
    });
    return Map<String, dynamic>.from(res);
  }

  /// Stops gesture recognition loop.
  static Future<Map<String, dynamic>> stopDetection() async {
    final res = await _methods.invokeMethod('stopDetection');
    return Map<String, dynamic>.from(res);
  }

  /// Triggers native calibration.
  static Future<Map<String, dynamic>> calibrate({int durationMs = 2000}) async {
    final res =
        await _methods.invokeMethod('calibrate', {'duration_ms': durationMs});
    return Map<String, dynamic>.from(res);
  }

  /// Requests the native side to perform an accessibility action.
  static Future<Map<String, dynamic>> performAction({
    required String action,
    String? direction,
    int durationMs = 300,
  }) async {
    final res = await _methods.invokeMethod('performAction', {
      'action': action,
      'direction': direction,
      'duration_ms': durationMs,
    });
    return Map<String, dynamic>.from(res);
  }

  /// Sends the current gesture->action mapping to native side if needed.
  static Future<Map<String, dynamic>> setMapping(
      List<Map<String, String>> mapping) async {
    final res = await _methods.invokeMethod('setMapping', {'mapping': mapping});
    return Map<String, dynamic>.from(res);
  }

  /// Gets current native status (camera active?, detection running?, permissions?)
  static Future<Map<String, dynamic>> getStatus() async {
    final res = await _methods.invokeMethod('getStatus');
    return Map<String, dynamic>.from(res);
  }

  /// Stream of events from Native (gestures, fps, errors, etc.)
  static Stream<Map<String, dynamic>> get events {
    return _events.receiveBroadcastStream().map((event) {
      return Map<String, dynamic>.from(event);
    });
  }
}
