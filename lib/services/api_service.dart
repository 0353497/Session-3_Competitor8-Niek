import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:3000';

  static Future<List> getTrainers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/trainers'));

      if (response.statusCode == 200) {
        final data = await jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Failed to load trainers: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching trainers: $e');
      rethrow;
    }
  }

  static Future getTrainerAppointments(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/trainers/$id/appointments'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Failed to load appointments: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching trainer appointments: $e');
      rethrow;
    }
  }

  static Future putWorkouts(
    String type,
    int duration,
    int distance, {
    double? weight,
  }) async {
    try {
      final headers = <String, String>{'Content-Type': 'application/json'};
      final Map<String, dynamic> bodyData = {
        "sport": type,
        "duration": duration,
      };

      // Add distance or weight based on what's provided
      if (distance > 0) {
        bodyData["distance"] = distance;
      }
      if (weight != null && weight > 0) {
        bodyData["weight"] = weight;
      }

      final body = jsonEncode(bodyData);

      final response = await http.post(
        Uri.parse('$baseUrl/workouts'),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = await jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Failed to create workout: ${response.statusCode}');
      }
    } catch (e) {
      print('Error creating workout: $e');
      rethrow;
    }
  }

  static Future getWorkouts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/workouts'));

      if (response.statusCode == 200) {
        final data = await jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Failed to load workouts: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching workouts: $e');
      rethrow;
    }
  }

  static Future<String> postAppointmentWithTrainer(
    int trainerId,
    int appointmentID,
    String message,
  ) async {
    final body = jsonEncode({"message": message});
    final headers = <String, String>{'Content-Type': 'application/json'};

    final response = await http.post(
      headers: headers,
      Uri.parse(
        'http://localhost:3000/trainers/$trainerId/appointments/$appointmentID',
      ),
      body: body,
    );
    return response.body;
  }
}
