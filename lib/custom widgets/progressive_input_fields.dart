
import 'package:flutter/material.dart';

class ProgressiveNode {
  final String id;
  final Widget Function(
      ValueChanged<Map<String, dynamic>> onChanged,
      ) builder;

  const ProgressiveNode({
    required this.id,
    required this.builder,
  });
}

class ProgressiveInputFields extends StatefulWidget {
  final List<ProgressiveNode> children;
  final ValueChanged<List<Map<String, dynamic>>> onChanged;

  const ProgressiveInputFields({
    super.key,
    this.children = const [],
    required this.onChanged,
  });

  @override
  State<ProgressiveInputFields> createState() =>
      _ProgressiveInputFieldsState();
}

class _ProgressiveInputFieldsState
    extends State<ProgressiveInputFields> {

  // Stores the latest output of every node.
  final Map<String, Map<String, dynamic>> outputs = {};

  void updateNode(String id, Map<String, dynamic> output) {
    outputs[id] = output;

    // Maintain the same order as the configured nodes.
    final result = widget.children
        .where((node) => outputs.containsKey(node.id))
        .map((node) => outputs[node.id]!)
        .toList();

    widget.onChanged(result);
  }

  @override
  void didUpdateWidget(covariant ProgressiveInputFields oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Remove output belonging to nodes that no longer exist.
    final validIds = widget.children.map((node) => node.id).toSet();
    outputs.removeWhere((id, _) => !validIds.contains(id));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      child: Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          spacing: 5,
          children: [
            for (int i = 0; i < widget.children.length; i++)
              ProgressiveNodeView(
                key: ValueKey(widget.children[i].id),
                nextNode: i != widget.children.length - 1,
                child: widget.children[i].builder(
                      (output) => updateNode(
                    widget.children[i].id,
                    output,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ProgressiveNodeView extends StatelessWidget {
  final Widget child;
  final bool nextNode;

  const ProgressiveNodeView({
    super.key,
    required this.child,
    this.nextNode = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Column(
            children: [
              Container(
                height: 20,
                width: 20,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.orange,
                ),
              ),
              if (nextNode)
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.orange,
                  ),
                ),
            ],
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// GESTURE TYPE SELECTOR
// ----------------------------------------------------

class GestureTypeSelector extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>> onChanged;

  const GestureTypeSelector({
    super.key,
    required this.onChanged,
  });

  @override
  State<GestureTypeSelector> createState() =>
      _GestureTypeSelectorState();
}

class _GestureTypeSelectorState extends State<GestureTypeSelector> {
  String selectedGesture = 'Tap';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onChanged({'type': selectedGesture});
    });
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: selectedGesture,
      dropdownColor: Colors.black,
      style: const TextStyle(color: Colors.white),
      decoration: const InputDecoration(
        labelText: 'Select Gesture',
        labelStyle: TextStyle(color: Colors.grey),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.orange),
        ),
      ),
      items: const [
        DropdownMenuItem(
          value: 'Tap',
          child: Text('Tap'),
        ),
        DropdownMenuItem(
          value: 'Swipe',
          child: Text('Swipe'),
        ),
      ],
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          selectedGesture = value;
        });

        widget.onChanged({'type': selectedGesture});
      },
    );
  }
}

// ----------------------------------------------------
// TAP COORDINATES EDITOR
// ----------------------------------------------------

class TapCoordinatesEditor extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>> onChanged;

  const TapCoordinatesEditor({
    super.key,
    required this.onChanged,
  });

  @override
  State<TapCoordinatesEditor> createState() =>
      _TapCoordinatesEditorState();
}

class _TapCoordinatesEditorState extends State<TapCoordinatesEditor> {
  final TextEditingController xController = TextEditingController();
  final TextEditingController yController = TextEditingController();

  @override
  void dispose() {
    xController.dispose();
    yController.dispose();
    super.dispose();
  }

  void sendOutput() {
    widget.onChanged({
      'x': int.tryParse(xController.text),
      'y': int.tryParse(yController.text),
    });
  }

  Widget coordinateField(
      String label,
      TextEditingController controller,
      ) {
    return Expanded(
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        onChanged: (_) => sendOutput(),
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.orange),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        coordinateField('X Coordinate', xController),
        coordinateField('Y Coordinate', yController),
      ],
    );
  }
}

// ----------------------------------------------------
// SWIPE COORDINATES EDITOR
// ----------------------------------------------------

class SwipeCoordinatesEditor extends StatefulWidget {
  final String labelX;
  final String labelY;
  final String keyX;
  final String keyY;
  final ValueChanged<Map<String, dynamic>> onChanged;

  const SwipeCoordinatesEditor({
    super.key,
    required this.labelX,
    required this.labelY,
    required this.keyX,
    required this.keyY,
    required this.onChanged,
  });

  @override
  State<SwipeCoordinatesEditor> createState() =>
      _SwipeCoordinatesEditorState();
}

class _SwipeCoordinatesEditorState extends State<SwipeCoordinatesEditor> {
  final TextEditingController xController = TextEditingController();
  final TextEditingController yController = TextEditingController();

  @override
  void dispose() {
    xController.dispose();
    yController.dispose();
    super.dispose();
  }

  void sendOutput() {
    widget.onChanged({
      widget.keyX: int.tryParse(xController.text),
      widget.keyY: int.tryParse(yController.text),
    });
  }

  Widget coordinateField(
      String label,
      TextEditingController controller,
      ) {
    return Expanded(
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        onChanged: (_) => sendOutput(),
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.orange),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        coordinateField(widget.labelX, xController),
        coordinateField(widget.labelY, yController),
      ],
    );
  }
}
