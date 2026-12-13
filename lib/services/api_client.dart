import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/sample_data.dart';
import '../models/announcement.dart';
import '../models/assignment.dart';
import '../models/subject_attendance.dart';
import '../models/timetable_slot.dart';

class ApiClient {
  final String baseUrl;
  final String? authToken;
  final http.Client _client;

  ApiClient({required this.baseUrl, this.authToken, http.Client? client})
    : _client = client ?? http.Client();

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (authToken != null && authToken!.isNotEmpty)
      'Authorization': 'Bearer $authToken',
  };

  Future<List<TimetableSlot>> fetchTimetable() async {
    try {
      final uri = Uri.parse('$baseUrl/api/timetable');
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 8));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Timetable request failed (${response.statusCode})');
      }

      final decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded
          .map((item) => TimetableSlot.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Fallback to sample data while developing before backend is live
      return SampleData.timetableSlots();
    }
  }

  Future<List<SubjectAttendance>> fetchAttendance() async {
    try {
      final uri = Uri.parse('$baseUrl/api/attendance');
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 8));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Attendance request failed (${response.statusCode})');
      }

      final decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded
          .map(
            (item) => SubjectAttendance.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      return SampleData.attendanceList();
    }
  }

  Future<List<Assignment>> fetchAssignments() async {
    try {
      final uri = Uri.parse('$baseUrl/api/assignments');
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 8));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Assignments request failed (${response.statusCode})');
      }

      final decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded
          .map((item) => Assignment.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return SampleData.assignments();
    }
  }

  Future<List<Announcement>> fetchAnnouncements() async {
    try {
      final uri = Uri.parse('$baseUrl/api/announcements');
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 8));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Announcements request failed (${response.statusCode})',
        );
      }

      final decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded
          .map((item) => Announcement.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return SampleData.announcements();
    }
  }

  Future<void> publishAnnouncement(Announcement announcement) async {
    final uri = Uri.parse('$baseUrl/api/announcements');
    final response = await _client
        .post(uri, headers: _headers, body: jsonEncode(announcement.toJson()))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Failed to publish announcement (${response.statusCode})',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
