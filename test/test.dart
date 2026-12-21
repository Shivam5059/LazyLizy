import 'dart:convert';
import 'dart:ffi';

void main() {
  var map = {
    "name" : "Shiv",
    "roll" : 12
  };

  var mapStr = map.toString();

  var newMap = jsonEncode(map);
  Map xmap = jsonDecode(newMap);
  print(newMap);
  print(xmap);

  int tt = xmap["roll"];
  print(tt);
}