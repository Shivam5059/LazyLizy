package com.example.lazylizy

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.graphics.Path
import android.view.accessibility.AccessibilityEvent
import kotlin.time.Duration

class TapAccessibilityService : AccessibilityService() {

    companion object {
        var instance: TapAccessibilityService? = null
    }

    override fun onServiceConnected() {
        super.onServiceConnected()

        instance = this
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // We don't need accessibility events for now.
    }

    override fun onInterrupt() {
        // Called when the accessibility service is interrupted.
    }

    override fun onDestroy() {
        instance = null
        super.onDestroy()
    }

    fun tap(x: Float, y: Float): Boolean {

        val path = Path()

        path.moveTo(x, y)

        val stroke = GestureDescription.StrokeDescription(
            path,
            0,
            100
        )

        val gesture = GestureDescription.Builder()
            .addStroke(stroke)
            .build()

        return dispatchGesture(
            gesture,
            null,
            null
        )
    }

    fun swipe (startX: Float, startY: Float, endX: Float, endY: Float, duration: Long, onResult: (Boolean) -> Unit) {
        val path = Path().apply {
            moveTo(startX,startY)
            lineTo(endX,endY)
        }

        val stroke = GestureDescription.StrokeDescription(
            path,
            0L,
            100
        )

        val gesture = GestureDescription.Builder()
            .addStroke(stroke)
            .build()

        val accepted = dispatchGesture(
            gesture,
            object : AccessibilityService.GestureResultCallback() {

                override fun onCompleted(
                    gestureDescription: GestureDescription
                ) {
                    onResult(true)
                }

                override fun onCancelled(
                    gestureDescription: GestureDescription
                ) {
                    onResult(false)
                }
            },
            null
        )

        // If Android rejects the request immediately,
        // no completion callback should be expected.
        if (!accepted) {
            onResult(false)
        }
    }
}