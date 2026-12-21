import 'package:flutter/material.dart';
import 'package:lazylizy/custom%20widgets/progressive_input_fields.dart';
import 'package:lazylizy/screens/add_new_gesture.dart';
import 'package:lazylizy/screens/test_coordinates.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {



    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: AddGestureScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
