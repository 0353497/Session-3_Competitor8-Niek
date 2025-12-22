import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_training/pages/complete_workout_page.dart';

class TrackWorkoutPage extends StatefulWidget {
  const TrackWorkoutPage({super.key});

  @override
  State<TrackWorkoutPage> createState() => _TrackWorkoutPageState();
}

enum WorkoutState { running, idle, paused }

class _TrackWorkoutPageState extends State<TrackWorkoutPage> {
  final List<String> sports = [
    "running",
    "cycling",
    "swimming",
    "weightlifting",
    "basketball",
    "volleyball",
  ];
  WorkoutState currentstate = WorkoutState.idle;

  String selectedSport = "";
  final Stopwatch stopwatch = Stopwatch();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Track Workout",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          DropdownButton(
            items: sports
                .map(
                  (sport) => DropdownMenuItem(
                    child: Row(
                      spacing: 16,
                      children: [Icon(_getIcon(sport)), Text(sport)],
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                selectedSport = value;
              });
            },
          ),
          if (currentstate == WorkoutState.idle)
            Center(
              child: TextButton(
                onPressed: () {
                  Timer.periodic(Duration(seconds: 1), (_) => setState(() {}));
                  stopwatch.start();
                  setState(() {
                    currentstate = WorkoutState.running;
                  });
                },
                child: Text("start"),
              ),
            ),

          if (currentstate == WorkoutState.running)
            Center(
              child: Column(
                children: [
                  Text(
                    "${stopwatch.elapsed.inMinutes}:${stopwatch.elapsed.inSeconds % 60}",
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        stopwatch.stop();
                        currentstate = WorkoutState.paused;
                      });
                    },
                    icon: Icon(Icons.pause),
                  ),
                ],
              ),
            ),
          if (currentstate == WorkoutState.paused)
            Center(
              child: Column(
                children: [
                  Text(
                    "${stopwatch.elapsed.inMinutes}:${stopwatch.elapsed.inSeconds % 60}",
                  ),
                  TextButton(
                    onPressed: () {
                      stopwatch.start();
                      Timer.periodic(
                        Duration(seconds: 1),
                        (_) => setState(() {}),
                      );
                      setState(() {
                        currentstate = WorkoutState.running;
                      });
                    },
                    child: Text("resume"),
                  ),
                  TextButton(
                    onPressed: () {
                      stopwatch.stop();
                      Get.to(
                        () => CompleteWorkoutPage(
                          workoutdur: stopwatch.elapsed,
                          sport: selectedSport,
                        ),
                      );
                    },
                    child: Text("save"),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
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
