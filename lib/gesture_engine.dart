import 'package:lazylizy/interface_gesture.dart';

class GuestureEngine {
  /// Enables execution of gestures by talking directly to android natively via kotline file...
  static Future<bool> dispatch(Gesture gesture) async {
    // execute single gesture at a time...
    return await gesture.execute();
  }

  static Future<bool> executeGestures(List<Gesture> gestures) async {
    // executes multiple gestures at a time....
    for (var gesture in gestures) {
      var success = await gesture.execute();
      // await Future.delayed(Duration(seconds: 10));
      if(!success) {
        print("Gesture stopped on gesture: ${gesture.name}");
        return false;  // do-not execute any following gestures if the current gesture fails...
      }
    }
    return true;
  }
}