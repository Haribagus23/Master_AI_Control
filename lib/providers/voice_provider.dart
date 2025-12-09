import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceProvider extends ChangeNotifier {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  bool _isListening = false;
  String _lastWords = '';
  bool _isInitialized = false;
  bool _isAutoRead = false;
  bool _isSpeaking = false;

  bool get isListening => _isListening;
  String get lastWords => _lastWords;
  bool get isAutoRead => _isAutoRead;
  bool get isSpeaking => _isSpeaking;

  Future<bool> initialize() async {
    if (_isInitialized) return true;

    // Request permission first
    var status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      return false;
    }

    // Initialize TTS
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    _flutterTts.setStartHandler(() {
      _isSpeaking = true;
      notifyListeners();
    });

    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
      notifyListeners();
    });

    _flutterTts.setCancelHandler(() {
      _isSpeaking = false;
      notifyListeners();
    });

    // Initialize SpeechToText
    bool available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          _isListening = false;
          notifyListeners();
        }
      },
      onError: (errorNotification) {
        _isListening = false;
        notifyListeners();
        debugPrint('Voice Error: $errorNotification');
      },
    );

    _isInitialized = available;
    return available;
  }

  void toggleAutoRead() {
    _isAutoRead = !_isAutoRead;
    notifyListeners();
  }

  Future<void> speak(String text) async {
    if (text.isNotEmpty) {
      // Create a local variable or use a listener to confirm init
      // We assume initialize() has been called or we call it lazily?
      // Safest is to just call speak, flutter_tts handles un-init gracefully usually, but let's be safe.
      await _flutterTts.speak(text);
    }
  }

  Future<void> stopSpeaking() async {
    await _flutterTts.stop();
  }

  void startListening(Function(String) onTextUpdate) async {
    // Stop speaking if listening starts
    if (_isSpeaking) {
      await stopSpeaking();
    }

    if (!_isInitialized) {
      bool allowed = await initialize();
      if (!allowed) return;
    }

    if (!_isListening) {
      _isListening = true;
      _lastWords = '';
      notifyListeners();

      _speech.listen(
        onResult: (result) {
          _lastWords = result.recognizedWords;
          onTextUpdate(_lastWords);

          if (result.finalResult) {
            _isListening = false;
            notifyListeners();
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: stt.ListenMode.dictation,
        ),
        localeId: "en_US", // Default to English, can be made configurable
      );
    }
  }

  void stopListening() {
    if (_isListening) {
      _speech.stop();
      _isListening = false;
      notifyListeners();
    }
  }
}
