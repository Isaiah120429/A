import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static const String _appId = "6eed93c0-d444-4990-9c6d-cc151a557578";
  
  // ⚠️ TESTING ONLY – Move this to Cloud Functions for production!
  static const String _apiKey = "os_v2_app_n3wzhqguirezbhdnzqkruvlvpd77tut6lspud35ein3wrbzcxksoxphtkikto5fbkonat3jdm3qk2k2yud4iymlmh42it3whsbxfpnq";

  /// Send push notification to all users (all installed devices)
  static Future<void> sendToAllUsers({
    required String title,
    required String message,
    Map<String, String>? data,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://onesignal.com/api/v1/notifications'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Basic $_apiKey',
        },
        body: jsonEncode({
          'app_id': _appId,
          'headings': {'en': title},
          'contents': {'en': message},
          'included_segments': ['All'],
          'data': data ?? {},
        }),
      );
      if (response.statusCode != 200) {
        print("OneSignal error: ${response.body}");
      }
    } catch (e) {
      print("Failed to send push: $e");
    }
  }

  /// Send push to a specific user by their Firestore user ID
  static Future<void> sendToUser({
    required String userId,
    required String title,
    required String message,
    Map<String, String>? data,
  }) async {
    try {
      // Get the user's OneSignal player ID from Firestore
      final doc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      final onesignalId = doc.data()?['onesignalId'];
      if (onesignalId == null || onesignalId.toString().isEmpty) {
        print("No OneSignal ID for user $userId");
        return;
      }

      final response = await http.post(
        Uri.parse('https://onesignal.com/api/v1/notifications'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Basic $_apiKey',
        },
        body: jsonEncode({
          'app_id': _appId,
          'headings': {'en': title},
          'contents': {'en': message},
          'include_player_ids': [onesignalId],
          'data': data ?? {},
        }),
      );
      if (response.statusCode != 200) {
        print("OneSignal error: ${response.body}");
      }
    } catch (e) {
      print("Failed to send push: $e");
    }
  }

  /// Send push to all users with a specific role tag (e.g., 'music_director', 'worship_leader', 'musician')
  static Future<void> sendToRole({
    required String role,
    required String title,
    required String message,
    Map<String, String>? data,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://onesignal.com/api/v1/notifications'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Basic $_apiKey',
        },
        body: jsonEncode({
          'app_id': _appId,
          'headings': {'en': title},
          'contents': {'en': message},
          'filters': [
            {"field": "tag", "key": "role", "relation": "=", "value": role}
          ],
          'data': data ?? {},
        }),
      );
      if (response.statusCode != 200) {
        print("OneSignal error: ${response.body}");
      }
    } catch (e) {
      print("Failed to send push: $e");
    }
  }
}