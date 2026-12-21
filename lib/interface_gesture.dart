abstract interface class Gesture{
  /// contains the must use method that is called when ever any child or instance of Gesture is to be dispatched on the OS
  String name;
  Gesture(this.name);
  Future<bool> execute();
  Map<String,dynamic> toMap();
}