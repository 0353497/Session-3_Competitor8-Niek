import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_training/services/api_service.dart';

class CompleteWorkoutPage extends StatefulWidget {
  const CompleteWorkoutPage({
    super.key,
    required this.workoutdur,
    required this.sport,
  });
  final Duration workoutdur;
  final String sport;
  @override
  State<CompleteWorkoutPage> createState() => _CompleteWorkoutPageState();
}

class _CompleteWorkoutPageState extends State<CompleteWorkoutPage> {
  final TextEditingController controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? errorMessage;
  bool isLoading = false;

  final List<String> distanceSports = ["running", "cycling", "swimming"];
  final List<String> weightSports = ["weightlifting"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Save your Workout",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  spacing: 32,
                  children: [Icon(_getIcon(widget.sport)), Text(widget.sport)],
                ),
                Text(
                  "${widget.workoutdur.inMinutes}:${widget.workoutdur.inSeconds % 60}",
                ),
                if (_requiresInput())
                  TextFormField(
                    controller: controller,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      hintText: _getInputPlaceholder(),
                      errorText: errorMessage,
                    ),
                    validator: _validateInput,
                  ),
                if (isLoading)
                  CircularProgressIndicator()
                else
                  TextButton(onPressed: _saveWorkout, child: Text("Save")),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _requiresInput() {
    return distanceSports.contains(widget.sport) ||
        weightSports.contains(widget.sport);
  }

  String _getInputPlaceholder() {
    if (distanceSports.contains(widget.sport)) {
      return "Distance in km";
    } else if (weightSports.contains(widget.sport)) {
      return "Weight in kg";
    }
    return "";
  }

  String? _validateInput(String? value) {
    if (!_requiresInput()) return null;

    if (value == null || value.trim().isEmpty) {
      return "This field is required";
    }

    final double? numValue = double.tryParse(value.trim());
    if (numValue == null || numValue <= 0) {
      return "Must be a positive number";
    }

    if (distanceSports.contains(widget.sport)) {
      final RegExp distanceRegex = RegExp(r'^\d+(\.\d{1,2})?$');
      if (!distanceRegex.hasMatch(value.trim())) {
        return "Distance must have up to 2 decimal places";
      }
    } else if (weightSports.contains(widget.sport)) {
      final RegExp weightRegex = RegExp(r'^\d+(\.\d{1})?$');
      if (!weightRegex.hasMatch(value.trim())) {
        return "Weight must have up to 1 decimal place";
      }
    }

    return null;
  }

  Future<void> _saveWorkout() async {
    setState(() {
      errorMessage = null;
    });

    if (_requiresInput() && !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final double? inputValue = _requiresInput()
          ? double.tryParse(controller.text.trim())
          : null;

      int distance = 0;
      double? weight;

      if (distanceSports.contains(widget.sport)) {
        distance = inputValue?.round() ?? 0;
      } else if (weightSports.contains(widget.sport)) {
        weight = inputValue;
      }

      await ApiService.putWorkouts(
        widget.sport,
        widget.workoutdur.inSeconds,
        distance,
        weight: weight,
      );

      Get.back();
      Get.back();
    } catch (e) {
      setState(() {
        errorMessage = "Failed to save workout. Please try again.";
        isLoading = false;
      });
    }
  }

  IconData _getIcon(String sport) {
    switch (sport) {
      case "running":
        return Icons.directions_run;
      case "cycling":
        return Icons.directions_bike;
      case "swimming":
        return Icons.pool;
      case "weightlifting":
        return Icons.fitness_center;
      case "basketball":
        return Icons.sports_basketball;
      case "tennis":
        return Icons.sports_tennis;
      case "volleyball":
        return Icons.sports_volleyball;
      default:
        return Icons.directions_run;
    }
  }
}
