package com.example.chatgpt_app_ui

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val METHOD_CHANNEL = "com.haribagusdev.ai/gesture/methods"
    private val EVENT_CHANNEL = "com.haribagusdev.ai/gesture/events"

    private var gestureService: GestureService? = null
    private var eventSink: EventChannel.EventSink? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Setup Event Channel
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                    gestureService?.stop()
                    gestureService = null
                }
            }
        )

        // Setup Method Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startCamera" -> {
                    // Ensure we have a sink to send events to
                    if (eventSink == null) {
                         // Wait... connection might happen async. 
                         // Usually startCamera is called after listening.
                    }

                    if (gestureService == null) {
                       // Pass 'this' as Context and LifecycleOwner
                       gestureService = GestureService(this, this, eventSink) 
                    }
                    
                    gestureService?.startCamera()
                    result.success(true)
                }
                "stopCamera" -> {
                    gestureService?.stop()
                    result.success(true)
                }
                "startDetection" -> {
                     // Handled by default in startCamera for this simple impl
                     result.success(true)
                }
                "performAction" -> {
                    val action = call.argument<String>("action")
                    val direction = call.argument<String>("direction")
                    val duration = call.argument<Int>("durationMs")?.toLong() ?: 350L

                    if (action == "scroll" && direction != null) {
                        val service = GestureAccessibilityService.instance
                        if (service != null) {
                            service.performSwipe(direction, duration)
                            result.success(true)
                        } else {
                            // Service not enabled
                            result.error("SERVICE_OFF", "Accessibility Service not enabled", null)
                        }
                    } else {
                        result.success(false)
                    }
                }
                "checkAccessibility" -> {
                     val service = GestureAccessibilityService.instance
                     result.success(service != null)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}
