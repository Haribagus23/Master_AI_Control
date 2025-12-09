package com.example.chatgpt_app_ui

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.content.Intent
import android.graphics.Path
import android.view.accessibility.AccessibilityEvent
import android.util.Log

class GestureAccessibilityService : AccessibilityService() {

    companion object {
        var instance: GestureAccessibilityService? = null
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        Log.d("GestureAccess", "Service Connected")
    }

    override fun onUnbind(intent: Intent?): Boolean {
        instance = null
        Log.d("GestureAccess", "Service Unbound")
        return super.onUnbind(intent)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // We don't need to listen to events for now, just perform actions
    }

    override fun onInterrupt() {}

    fun performSwipe(direction: String, duration: Long) {
        val path = Path()
        val displayMetrics = resources.displayMetrics
        val centerX = (displayMetrics.widthPixels / 2).toFloat()
        val centerY = (displayMetrics.heightPixels / 2).toFloat()
        // Shorter swipe for more control
        val delta = (displayMetrics.heightPixels * 0.3).toFloat() 

        Log.d("GestureAccess", "Performing Swipe: $direction")

        when (direction) {
            "up" -> { // Finger moves UP -> Content scrolls DOWN
                path.moveTo(centerX, centerY + (delta/2))
                path.lineTo(centerX, centerY - (delta/2))
            }
            "down" -> { // Finger moves DOWN -> Content scrolls UP
                path.moveTo(centerX, centerY - (delta/2))
                path.lineTo(centerX, centerY + (delta/2))
            }
        }

        val gestureBuilder = GestureDescription.Builder()
        val stroke = GestureDescription.StrokeDescription(path, 0, duration)
        gestureBuilder.addStroke(stroke)

        dispatchGesture(gestureBuilder.build(), object : GestureResultCallback() {
            override fun onCompleted(gestureDescription: GestureDescription?) {
                Log.d("GestureAccess", "Swipe Completed")
            }
            override fun onCancelled(gestureDescription: GestureDescription?) {
                 Log.d("GestureAccess", "Swipe Cancelled")
            }
        }, null)
    }
}
