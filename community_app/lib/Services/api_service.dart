import 'dart:convert';
import 'dart:ffi';
import 'package:http/http.dart' as http;
import 'package:community_app/Models/Member.dart';

class ApiService {
  static const String baseUrl = "http://127.0.0.1:8000";

  static Future<List<Member>> getMembers() async {
    final response = await http.get(
      Uri.parse("$baseUrl/members"),
    );

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);

      List<Member> members = [];

      for (var item in data) {
        members.add(Member.fromJson(item));
      }

      return members;
    } else {
      throw Exception("Unable to retrieve members");
    }
  }

  static Future<Map<String, dynamic>> registerAdmin(String name, String email, String community, String password) async 
  {
    var response = await http.post( Uri.parse("$baseUrl/registerAdmin"),
      headers: {"Content-Type": "application/json",},
      body: jsonEncode({
      "full_name": name,
      "email": email,
      "community_name": community,
      "password": password,
    }),);

    var responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {
        "success": true,
        "message": "Registration successful",
      };
    } else {
      return {
        "success": false,
        "message": responseData["detail"].toString(),
      };
    }
  }
}