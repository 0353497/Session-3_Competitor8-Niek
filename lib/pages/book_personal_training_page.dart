import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_training/services/api_service.dart';

class BookPersonalTrainingPage extends StatefulWidget {
  const BookPersonalTrainingPage({super.key, this.trainer});
  final dynamic trainer;

  @override
  State<BookPersonalTrainingPage> createState() =>
      _BookPersonalTrainingPageState();
}

class _BookPersonalTrainingPageState extends State<BookPersonalTrainingPage> {
  bool isLoading = false;
  @override
  void initState() {
    super.initState();
    _fetchAppointments(widget.trainer["id"]);
  }

  bool get canBook =>
      messageController.value.text.isNotEmpty && selectedAppointment >= 0;

  final TextEditingController messageController = TextEditingController();

  late List appointments = [];
  int selectedAppointment = -1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Book Training with ${widget.trainer["name"]}"),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                final appointment = appointments[index];
                return ListTile(
                  selectedColor: Colors.green,
                  selectedTileColor: Colors.green,
                  selected:
                      appointment["id"] == selectedAppointment &&
                      appointment["isAvailable"],
                  onTap: () {
                    if (appointment["isAvailable"]) {
                      setState(() {
                        selectedAppointment = appointment["id"];
                      });
                    }
                  },
                  title: Text(
                    appointment["date"],
                    style: TextStyle(color: Colors.black45),
                  ),
                  trailing: Text(
                    appointment["isAvailable"] ? "available" : "booked",
                    style: TextStyle(
                      color: appointment["isAvailable"]
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                  tileColor: appointment["isAvailable"]
                      ? null
                      : Colors.grey.shade400,
                );
              },
            ),
          ),
          Container(
            color: Colors.white,
            height: 300,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TextField(
                    controller: messageController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Message to the trainer",
                    ),
                    onChanged: (value) {
                      setState(() {});
                    },
                  ),
                  TextButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(
                        canBook ? Colors.green : Colors.grey.withAlpha(100),
                      ),
                      foregroundColor: WidgetStatePropertyAll(
                        canBook ? Colors.white : Colors.black54,
                      ),
                    ),
                    onPressed: () async {
                      final data = await ApiService.postAppointmentWithTrainer(
                        widget.trainer["id"],
                        selectedAppointment,
                        messageController.value.text,
                      );

                      Get.back();

                      Get.showSnackbar(GetSnackBar(title: data, message: data));
                    },
                    child: Text("Book"),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _fetchAppointments(int trainerId) async {
    setState(() {
      isLoading = true;
    });
    appointments = await ApiService.getTrainerAppointments(trainerId);
    appointments.sort(
      (a, b) => DateTime.parse(b["date"]).compareTo(DateTime.parse(a["date"])),
    );
    setState(() {
      isLoading = false;
    });
  }
}
