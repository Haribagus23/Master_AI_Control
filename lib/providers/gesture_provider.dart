import 'dart:async';
import 'package:flutter/material.dart';
import 'package:chatgpt_app_ui/services/native_channel.dart';
import 'package:permission_handler/permission_handler.dart';

enum GestureState {
  init,
  cameraReady,
  listening,
  actionExecuting,
  paused,
  error
}

class GestureProvider extends ChangeNotifier {
  GestureState _state = GestureState.init;
  String _lastDetectedGesture = "";
  String _errorMsg = "";
  Map<String, String> _mapping = {
    "open_palm": "scroll_down",
    "fist": "pause",
    "swipe_up": "next_video",
    "swipe_down": "prev_video",
    "thumb_up": "like"
  };

  StreamSubscription? _eventSub;

  // Debounce logic
  DateTime? _lastActionTime;
  static const int _debounceMs = 600;

  GestureState get state => _state;
  String get lastDetectedGesture => _lastDetectedGesture;
  String get errorMsg => _errorMsg;

  /// Starts the entire pipeline: Camera -> Listener -> Detection
  Future<void> initialize() async {
    try {
      _state = GestureState.init;
      notifyListeners();

      // 0. Request Permissions
      var status = await Permission.camera.request();
      if (!status.isGranted) {
        _setError("Camera permission denied");
        return;
      }

      // 1. Start Camera
      final res = await NativeChannel.startCamera();
      if (res['success'] == true) {
        _state = GestureState.cameraReady;
        notifyListeners();

        // 2. Start Listening to Events
        _startEventLoop();

        // 3. Start Detection
        await NativeChannel.startDetection();
        _state = GestureState.listening;
        notifyListeners();
      }
    } catch (e) {
      if (e.toString().contains("MissingPluginException")) {
        // --- NATIVE MOCK MODE (SIMULATION) ---
        // Native side is not ready yet, so we simulate successful init
        print("Native not ready, switching to SIMULATION MODE");
        _state = GestureState.listening;
        notifyListeners();
        return;
      }
      _setError("Failed to init: $e");
    }
  }

  void _startEventLoop() {
    _eventSub = NativeChannel.events.listen((event) {
      final type = event['type'];

      switch (type) {
        case 'gesture_detected':
          _handleGesture(event);
          break;
        case 'error':
          _setError(event['message'] ?? "Unknown Error");
          break;
        case 'accessibility_result':
          // Optionally notify UI of success action
          _state = GestureState.listening; // Back to listening
          notifyListeners();
          break;
      }
    }, onError: (e) {
      _setError("Stream Error: $e");
    });
  }

  Future<void> _handleGesture(Map<String, dynamic> event) async {
    if (_state == GestureState.paused || _state == GestureState.error) return;

    final gesture = event['gesture'];
    final confidence = (event['confidence'] as num?)?.toDouble() ?? 0.0;

    // Filter weak confidence
    if (confidence < 0.75) return;

    // Debounce
    if (_lastActionTime != null &&
        DateTime.now().difference(_lastActionTime!).inMilliseconds <
            _debounceMs) {
      return;
    }

    _lastDetectedGesture = gesture;
    notifyListeners();

    // Mapping check
    if (_mapping.containsKey(gesture)) {
      final actionKey = _mapping[gesture];
      if (actionKey != null) {
        _state = GestureState.actionExecuting;
        notifyListeners();

        await _executeAction(actionKey);

        _lastActionTime = DateTime.now();
      }
    }
  }

  Future<void> _executeAction(String actionKey) async {
    // Basic mapping logic
    String nativeAction = "scroll";
    String? direction;

    if (actionKey == "scroll_down")
      direction = "down";
    else if (actionKey == "scroll_up")
      direction = "up";
    else if (actionKey == "prev_video")
      direction = "down"; // TikTok often swipes down for prev
    else if (actionKey == "next_video")
      direction = "up"; // TikTok swipes up for next

    // Call Native
    await NativeChannel.performAction(
        action: nativeAction, direction: direction, durationMs: 350);
  }

  void stop() {
    _eventSub?.cancel();
    NativeChannel.stopDetection();
    NativeChannel.stopCamera();
    _state = GestureState.paused;
    notifyListeners();
  }

  void _setError(String msg) {
    _errorMsg = msg;
    _state = GestureState.error;
    notifyListeners();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
