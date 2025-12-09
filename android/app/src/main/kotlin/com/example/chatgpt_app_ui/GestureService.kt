package com.example.chatgpt_app_ui

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Matrix
import android.os.SystemClock
import android.util.Log
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.core.content.ContextCompat
import androidx.lifecycle.LifecycleOwner
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.framework.image.MPImage
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.vision.core.RunningMode
import com.google.mediapipe.tasks.vision.gesturerecognizer.GestureRecognizer
import com.google.mediapipe.tasks.vision.gesturerecognizer.GestureRecognizerResult
import io.flutter.plugin.common.EventChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

class GestureService(
    private val context: Context,
    private val lifecycleOwner: LifecycleOwner,
    private val eventSink: EventChannel.EventSink?
) : ImageAnalysis.Analyzer {

    private var gestureRecognizer: GestureRecognizer? = null
    private var backgroundExecutor: ExecutorService = Executors.newSingleThreadExecutor()
    private var cameraProvider: ProcessCameraProvider? = null

    init {
        setupGestureRecognizer()
    }

    private fun setupGestureRecognizer() {
        Log.d("GestureService", "Setting up MediaPipe...")
        // NOTE: The model file 'gesture_recognizer.task' MUST be in assets folder.
        val baseOptions = BaseOptions.builder()
            .setModelAssetPath("gesture_recognizer.task")
            .build()

        val options = GestureRecognizer.GestureRecognizerOptions.builder()
            .setBaseOptions(baseOptions)
            .setMinHandDetectionConfidence(0.5f)
            .setMinHandPresenceConfidence(0.5f)
            .setMinTrackingConfidence(0.5f)
            .setRunningMode(RunningMode.LIVE_STREAM)
            .setResultListener(this::returnLivestreamResult)
            .setErrorListener(this::returnLivestreamError)
            .build()

        try {
            gestureRecognizer = GestureRecognizer.createFromOptions(context, options)
            Log.d("GestureService", "MediaPipe Initialized Successfully")
            // Notify Flutter we are ready
            ContextCompat.getMainExecutor(context).execute {
                eventSink?.success(mapOf("status" to "initialized"))
            }

        } catch (e: Exception) {
            Log.e("GestureService", "MediaPipe Init Failed: ${e.message}")
            ContextCompat.getMainExecutor(context).execute {
                 eventSink?.error("INIT_ERROR", e.message, null)
            }
        }
    }

    fun startCamera() {
        Log.d("GestureService", "Starting Camera...")
        val cameraProviderFuture = ProcessCameraProvider.getInstance(context)
        cameraProviderFuture.addListener({
            cameraProvider = cameraProviderFuture.get()
            bindCameraUseCases()
        }, ContextCompat.getMainExecutor(context))
    }

    private fun bindCameraUseCases() {
        val cameraProvider = cameraProvider ?: return
        val cameraSelector = CameraSelector.DEFAULT_FRONT_CAMERA

        // RGBA 8888 ensures we can easily convert to Bitmap
        val imageAnalysis = ImageAnalysis.Builder()
            .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
            .setOutputImageFormat(ImageAnalysis.OUTPUT_IMAGE_FORMAT_RGBA_8888) 
            .build()
        
        imageAnalysis.setAnalyzer(backgroundExecutor, this)

        try {
            cameraProvider.unbindAll()
            // Bind to lifecycle
            cameraProvider.bindToLifecycle(lifecycleOwner, cameraSelector, imageAnalysis)
            Log.d("GestureService", "Camera Bound to Lifecycle")
            
            ContextCompat.getMainExecutor(context).execute {
                eventSink?.success(mapOf("status" to "camera_started"))
            }

        } catch (exc: Exception) {
            Log.e("GestureService", "Use case binding failed", exc)
        }
    }

    override fun analyze(imageProxy: ImageProxy) {
        val bitmapBuffer = imageProxy.toBitmap()
        if (bitmapBuffer != null) {
            
            // Fix rotation if needed. Front camera usually needs mirroring and rotation.
            // Simplified: Just pass the bitmap. MediaPipe is robust. 
            // Better: Apply rotation matrix.
            val matrix = Matrix()
            matrix.postRotate(imageProxy.imageInfo.rotationDegrees.toFloat())
            // Mirror front camera
            matrix.postScale(-1f, 1f, bitmapBuffer.width / 2f, bitmapBuffer.height / 2f)

            val rotatedBitmap = Bitmap.createBitmap(
                bitmapBuffer, 0, 0, bitmapBuffer.width, bitmapBuffer.height, matrix, true
            )

            val mpImage = BitmapImageBuilder(rotatedBitmap).build()
            val frameTime = SystemClock.uptimeMillis()
            gestureRecognizer?.recognizeAsync(mpImage, frameTime)
        }
        imageProxy.close()
    }

    private fun returnLivestreamResult(result: GestureRecognizerResult, input: MPImage) {
        if (result.gestures().isNotEmpty()) {
            val topGesture = result.gestures().first().firstOrNull() 
            if (topGesture != null) {
                val category = topGesture.categoryName()
                val score = topGesture.score()

                Log.d("GestureService", "Gesture Detected: $category ($score)")

                // Send to Flutter
                val data = mapOf(
                    "gesture" to category,
                    "confidence" to score
                )
                // Need Main Thread for EventSink
                ContextCompat.getMainExecutor(context).execute {
                    eventSink?.success(data)
                }
            }
        }
    }

    private fun returnLivestreamError(error: RuntimeException) {
        Log.e("GestureService", error.message ?: "Unknown MediaPipe Error")
    }

    fun stop() {
        try {
            backgroundExecutor.shutdown()
            cameraProvider?.unbindAll()
            gestureRecognizer?.close()
             Log.d("GestureService", "Service Stopped")
        } catch (e: Exception) {
            Log.e("GestureService", "Error stopping service", e)
        }
    }
}
