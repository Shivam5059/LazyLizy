
import 'package:flutter/material.dart';
import 'package:lazylizy/custom widgets/progressive_input_fields.dart';

// ----------------------------------------------------
// ADD GESTURE SCREEN
// ----------------------------------------------------

class AddGestureScreen extends StatefulWidget {
  const AddGestureScreen({super.key});

  @override
  State<AddGestureScreen> createState() =>
      _AddGestureScreenState();
}

class _AddGestureScreenState extends State<AddGestureScreen> {

  // Approved gestures.
  final List<LoadedGestures> gestures = [];

  // Currently edited gesture configuration.
  Map<String, dynamic>? currentGesture;

  // Used to reset the editor after adding a gesture.
  int editorVersion = 0;

  void updateCurrentGesture(
      List<Map<String, dynamic>> output,
      ) {
    setState(() {
      if (output.isEmpty) {
        currentGesture = null;
      } else {
        currentGesture = {};
        for (final map in output) {
          currentGesture!.addAll(map);
        }
      }
    });
  }

  bool isGestureValid(Map<String, dynamic> gesture) {
    if (gesture['type'] == 'Tap') {
      return gesture['x'] != null &&
          gesture['y'] != null;
    }

    if (gesture['type'] == 'Swipe') {
      return gesture['startX'] != null &&
          gesture['startY'] != null &&
          gesture['endX'] != null &&
          gesture['endY'] != null;
    }

    return false;
  }

  void addTask() {
    if (currentGesture == null) {
      print('Configure a gesture first!');
      return;
    }

    if (!isGestureValid(currentGesture!)) {
      print('Please fill in all coordinate fields!');
      return;
    }

    setState(() {
      gestures.add(
        LoadedGestures(
          gesName: currentGesture!['type'],
          configuration: Map<String, dynamic>.from(currentGesture!),
        ),
      );

      currentGesture = null;
      editorVersion++;
    });

    print('Gesture added successfully!');
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(5),
        color: const Color.fromARGB(255, 0, 0, 0),

        child: Column(
          spacing: 3,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
              style: ButtonStyle(
                shape: WidgetStatePropertyAll(
                  CircleBorder(
                    side: const BorderSide(color: Colors.grey),
                  ),
                ),
                backgroundColor:
                const WidgetStatePropertyAll(Colors.green),
              ),
              onPressed: () {
                print('Done button Clicked!!');
                print(gestures.map((g) => g.configuration).toList());
              },
              icon: const Icon(
                Icons.check,
                color: Colors.white,
              ),
            ),

            Expanded(
              flex: 2,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // LEFT SIDE: Gesture editor.
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: ProgressiveInputFields(
                              key: ValueKey(editorVersion),
                              children: [
                                ProgressiveNode(
                                  id: 'gesture_type',
                                  builder: (onChanged) {
                                    return GestureTypeSelector(
                                      onChanged: onChanged,
                                    );
                                  },
                                ),
                                if (currentGesture?['type'] == 'Tap')
                                  ProgressiveNode(
                                    id: 'tap_coords',
                                    builder: (onChanged) {
                                      return TapCoordinatesEditor(
                                        onChanged: onChanged,
                                      );
                                    },
                                  ),
                                if (currentGesture?['type'] == 'Swipe') ...[
                                  ProgressiveNode(
                                    id: 'swipe_start',
                                    builder: (onChanged) {
                                      return SwipeCoordinatesEditor(
                                        labelX: 'Start X',
                                        labelY: 'Start Y',
                                        keyX: 'startX',
                                        keyY: 'startY',
                                        onChanged: onChanged,
                                      );
                                    },
                                  ),
                                  ProgressiveNode(
                                    id: 'swipe_end',
                                    builder: (onChanged) {
                                      return SwipeCoordinatesEditor(
                                        labelX: 'End X',
                                        labelY: 'End Y',
                                        keyX: 'endX',
                                        keyY: 'endY',
                                        onChanged: onChanged,
                                      );
                                    },
                                  ),
                                ]
                              ],
                              onChanged: updateCurrentGesture,
                            ),
                          ),
                        ),

                        AddNewTaskButton(
                          onTap: addTask,
                        ),
                      ],
                    ),
                  ),

                  // RIGHT SIDE: Approved gestures.
                  if (gestures.isNotEmpty)
                    Expanded(
                      flex: 1,
                      child: ListOfApprovedGestures(
                        list: gestures,
                      ),
                    ),
                ],
              ),
            ),

            // BOTTOM SECTION.
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.orange),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// APPROVED GESTURE TILE
// ----------------------------------------------------

class LoadedGestures extends StatelessWidget {
  final String gesName;
  final Map<String, dynamic> configuration;

  const LoadedGestures({
    super.key,
    required this.gesName,
    required this.configuration,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          print('Performed $gesName');
          print('Configuration: $configuration');
        },
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.orange,
            boxShadow: const [
              BoxShadow(
                color: Colors.orange,
                blurRadius: 10,
              ),
            ],
          ),
          child: Center(
            child: Text(
              gesName[0],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// ADD NEW TASK BUTTON
// ----------------------------------------------------

class AddNewTaskButton extends StatelessWidget {
  final VoidCallback onTap;

  const AddNewTaskButton({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: MaterialButton(
        padding: EdgeInsets.zero,
        onPressed: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Text(
            'Add new Task!',
            style: TextStyle(
              fontSize: 20,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// LIST OF APPROVED GESTURES
// ----------------------------------------------------

class ListOfApprovedGestures extends StatelessWidget {
  final List<LoadedGestures> list;

  const ListOfApprovedGestures({
    super.key,
    required this.list,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        decoration: const BoxDecoration(
          border: Border(
            left: BorderSide(color: Colors.orange),
          ),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 10,
          children: list,
        ),
      ),
    );
  }
}
