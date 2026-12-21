import 'package:flutter/material.dart';
import 'package:lazylizy/classes_gestures.dart';
import 'package:lazylizy/gesture_engine.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  final TextEditingController _xController =
  TextEditingController(text: '300');

  final TextEditingController _yController =
  TextEditingController(text: '200');

  double _x = 300;
  double _y = 200;

  int _targetTapCount = 0;


  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final dpr = media.devicePixelRatio;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coordinate Test'),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              left: _x,
              top: _y,
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _targetTapCount++;
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'SUCCESS: Target button activated!',
                      ),
                    ),
                  );

                  // try to get the maximum dimensions of the device screen...
                  var max_width = media.size.width;
                  var max_height = media.size.height;

                  var aspect_ratio = media.size.aspectRatio;

                  print("Max Width: $max_width");
                  print("Max hegiht: $max_height");
                  print("Aspect Ratio: $aspect_ratio");
                },
                child: const Text('Target Button'),
              ),
            ),

            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _xController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'X',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (value) {
                                final n = double.tryParse(value);
                                if (n != null && n >= 0) {
                                  setState(() => _x = n);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _yController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Y',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (value) {
                                final n = double.tryParse(value);
                                if (n != null && n >= 0) {
                                  setState(() => _y = n);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.touch_app),
                          label: const Text('Tap at these coordinates'),
                          onPressed: () async {
                            final x = double.tryParse(
                              _xController.text,
                            );
                            final y = double.tryParse(
                              _yController.text,
                            );

                            if (x == null || y == null ||
                                x < 0 || y < 0) {
                              return;
                            }

                            // The target's position is relative to
                            // the app content, in logical pixels.
                            // Convert to Android screen pixels.
                            final screenX =
                                (x + media.viewPadding.left) * dpr;
                            final screenY =
                                (y + kToolbarHeight +
                                    media.viewPadding.top) * dpr;

                            await Future.delayed(Duration(seconds: 10));

                            // actual use of GESTURE ENGINE, is here ....
                            final success = await GuestureEngine.executeGestures([
                              // Tap(screenX, screenY),
                              // // Gesture("wait", [10]),
                              // Wait(seconds: 5),
                              // Tap((40 + media.viewPadding.left) * dpr,(600 + kToolbarHeight + media.viewPadding.top) * dpr),
                              // Wait(seconds: 5),
                              // Tap((200 + media.viewPadding.left) * dpr,(200 + kToolbarHeight + media.viewPadding.top) * dpr),

                              // trial swipe functionality...
                              // Wait(seconds: 5),
                              Swipe(
                                  startX: ((40 + media.viewPadding.left) * dpr),
                                  startY: (300 + kToolbarHeight + media.viewPadding.top) * dpr,
                                  endX: ((40 + media.viewPadding.left) * dpr),
                                  endY: (100 + kToolbarHeight + media.viewPadding.top) * dpr,
                                  duration: Duration(milliseconds: 1)
                              ),
                              Swipe(
                                  startX: ((40 + media.viewPadding.left) * dpr),
                                  startY: (105 + kToolbarHeight + media.viewPadding.top) * dpr,
                                  endX: ((40 + media.viewPadding.left) * dpr),
                                  endY: (100 + kToolbarHeight + media.viewPadding.top) * dpr,
                                  duration: Duration(milliseconds: 10000)
                              ),
                            ]);
                            // final success = await tapAt(screenX, screenY);
                            if (!context.mounted) return;

                            if (!success) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Gesture could not be dispatched.',
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                      Text(
                        'Target activations: $_targetTapCount',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}