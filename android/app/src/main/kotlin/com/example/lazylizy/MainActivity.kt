package com.example.lazylizy

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "voice_tap"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                "tap" -> {

                    val x = call.argument<Double>("x")
                    val y = call.argument<Double>("y")

                    if (x == null || y == null) {
                        result.error(
                            "INVALID_ARGUMENTS",
                            "x and y coordinates are required",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    val service = TapAccessibilityService.instance

                    if (service == null) {

                        result.error(
                            "SERVICE_NOT_ENABLED",
                            "Accessibility Service is not enabled",
                            null
                        )

                        return@setMethodCallHandler
                    }

                    val success = service.tap(
                        x.toFloat(),
                        y.toFloat()
                    )

                    result.success(success)
                }

                "swipe" -> {
                    val startX = call.argument<Double>("startX")
                    val startY = call.argument<Double>("startY")
                    val endX = call.argument<Double>("endX")
                    val endY = call.argument<Double>("endY")
                    val duration = call.argument<Int>("duration")

                    if (
                        startX == null ||
                        startY == null ||
                        endX == null ||
                        endY == null ||
                        duration == null
                    ) {
                        result.error(
                            "INVALID_ARGUMENTS",
                            "Start coordinates, end coordinates, " +
                                    "and duration are required",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    if (
                        !startX.isFinite() ||
                        !startY.isFinite() ||
                        !endX.isFinite() ||
                        !endY.isFinite() ||
                        startX < 0 ||
                        startY < 0 ||
                        endX < 0 ||
                        endY < 0 ||
                        duration <= 0
                    ) {
                        result.error(
                            "INVALID_ARGUMENTS",
                            "Coordinates must be finite and non-negative; " +
                                    "duration must be positive",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    val service = TapAccessibilityService.instance

                    if (service == null) {
                        result.error(
                            "SERVICE_NOT_ENABLED",
                            "Accessibility Service is not enabled",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    service.swipe(
                        startX.toFloat(),
                        startY.toFloat(),
                        endX.toFloat(),
                        endY.toFloat(),
                        duration.toLong()
                    ) { success ->
                        result.success(success)
                    }
                }

                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}