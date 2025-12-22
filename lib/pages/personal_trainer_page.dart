import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:my_training/pages/book_personal_training_page.dart';
import 'package:my_training/services/api_service.dart';

class PersonalTrainerPage extends StatefulWidget {
  const PersonalTrainerPage({super.key});

  @override
  State<PersonalTrainerPage> createState() => _PersonalTrainerPageState();
}

class _PersonalTrainerPageState extends State<PersonalTrainerPage> {
  List trainers = [];
  bool isSortedAlphabetically = true;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTrainers();
  }

  Future<void> _loadTrainers() async {
    try {
      final data = await ApiService.getTrainers();
      setState(() {
        trainers = data;
        isLoading = false;
      });
      _sortTrainers();
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _sortTrainers() {
    if (isSortedAlphabetically) {
      trainers.sort(
        (a, b) => (a["name"] as String).compareTo(b["name"] as String),
      );
    } else {
      trainers.sort(
        (a, b) => (b["name"] as String).compareTo(a["name"] as String),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Discover Personal Trainers"),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                isSortedAlphabetically = !isSortedAlphabetically;
                _sortTrainers();
              });
            },
            icon: Icon(Icons.sort_by_alpha),
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : trainers.isEmpty
          ? Center(child: Text("No data"))
          : ListView.builder(
              itemCount: trainers.length,
              itemBuilder: (context, index) {
                final trainer = trainers[index];
                return ListTile(
                  onTap: () =>
                      Get.to(() => BookPersonalTrainingPage(trainer: trainer)),
                  title: Text(trainer["name"]),
                  subtitle: Text(trainer["description"]),
                  trailing: Text(trainer["rating"].toString()),
                );
              },
            ),
    );
  }
}
