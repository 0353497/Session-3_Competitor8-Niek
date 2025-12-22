import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:my_training/pages/personal_trainer_page.dart';
import 'package:my_training/pages/track_workout_page.dart';
import 'package:my_training/services/api_service.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: FutureBuilder(
            future: ApiService.getTrainers(),
            builder: (context, trainerSnapshot) {
              if (trainerSnapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              if (!trainerSnapshot.hasData) {
                return Center(child: Text("no data"));
              }

              final trainers = trainerSnapshot.data;
              return Column(
                spacing: 16,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "My Training",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  InkWell(
                    onTap: () => Get.to(() => PersonalTrainerPage()),
                    child: Card(
                      child: SizedBox(
                        height: 70,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              Text("recommended personal trainer:"),
                              Text(trainers!.first["name"]),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("My Past Workouts"),
                      TextButton(
                        onPressed: () {
                          Get.to(() => TrackWorkoutPage());
                        },
                        child: Text("Track Workout"),
                      ),
                    ],
                  ),
                  Expanded(
                    child: FutureBuilder(
                      future: ApiService.getWorkouts(),
                      builder: (context, workoutSnapshot) {
                        if (workoutSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(child: CircularProgressIndicator());
                        }
                        if (!workoutSnapshot.hasData) {
                          return Center(child: Text("No workouts found"));
                        }

                        final workouts = workoutSnapshot.data as List;
                        workouts.sort(
                          (a, b) => DateTime.parse(
                            b["startedAt"],
                          ).compareTo(DateTime.parse(a["startedAt"])),
                        );
                        return ListView.builder(
                          itemCount: workouts.length,
                          itemBuilder: (context, index) {
                            final workout = workouts[index];
                            return ListTile(
                              leading: Icon(_getIcon(workout["sport"])),
                              title: Text(workout["sport"] ?? "Unknown"),
                              subtitle: Column(
                                children: [
                                  Text(workout["startedAt"]),
                                  Row(
                                    children: [
                                      Text(
                                        "Distance: ${workout["distance"]?.toString() ?? '-'}",
                                      ),
                                      Text(
                                        "Duration: ${workout["duration"]?.toString() ?? '-'}",
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: TextButton(
                                onPressed: () =>
                                    Get.to(() => PersonalTrainerPage()),
                                child: Text("track workout"),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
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
