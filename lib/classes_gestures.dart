import 'package:flutter/services.dart';
import 'package:lazylizy/interface_gesture.dart';

const platform = MethodChannel('voice_tap');

class Tap implements Gesture{
  /// Strictly for tapping onto a specific loaction....
  double x,y;
  String name = "tap";
  Tap(this.x,this.y);

  @override
  Future<bool> execute() async{
    try {
      final result = await platform.invokeMethod<bool>(
        'tap',
        {
          'x': x,
          'y': y,
        },
      );

      return result ?? false;
    } on PlatformException catch (e) {
      print('Tap failed: ${e.message}');
      return false;
    }
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'type' : name,
      'x' : x,
      'y' : y
    };
  }
}

class Swipe implements Gesture{
  @override
  String name = "swipe";
  double startX, startY, endX, endY;

  // duration to reach from start coordinates to end coordinates..
  Duration duration;  // ( temporarily has no significant impact on working...as last recorded )....

  Swipe({required this.startX,required this.startY, required this.endX, required this.endY, required this.duration});

  @override
  Future<bool> execute() async {
    try {
      final result = await platform.invokeMethod<bool>(
          "swipe",
        {
          "startX" : startX,
          "startY" : startY,
          "endX" : endX,
          "endY" : endY,
          "duration" : duration.inMilliseconds
        }
      );

      return result?? false;
    } on PlatformException catch (e) {
      print('Swipe failed: ${e.message}');
      return false;
    }
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "type" : name,
      "startX" : startX,
      "startY" : startY,
      "endX" : endX,
      "endY" : endY,
      "duration" : duration.inMilliseconds
    };
  }

}

class Wait extends Duration implements Gesture{
  /// strictly for waiting on to until a certain timer runs out
  String name = "wait";
  Wait({super.days,super.hours,super.microseconds,super.milliseconds,super.minutes,super.seconds});
  @override
  Future<bool> execute() async {
    try {
      await Future.delayed(this);
      return true;
    } catch (e) {
      print("Failed to wait for the timer to run out...");
      return false;
    }
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'type' : name,
      'days' : inDays,
      'hours' : inHours,
      'microseconds' : inMicroseconds,
      'milliseconds' : inMilliseconds,
      'minutes' : inMinutes,
      'seconds' : inSeconds
    };
  }

}
