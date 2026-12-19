import 'dart:convert';

import 'package:community_app/Models/AppSession.dart';
import 'package:community_app/Models/Member.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://127.0.0.1:8000";

  static Future<List<Member>> getMembers(int communityId) async {
    final uri = Uri.parse("$baseUrl/members").replace(
      queryParameters: {"community_id": communityId.toString()},
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 15));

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

  static int _memberRefresh = 0;

  static Future<void> refreshMembers() async {
    final community = AppSession.community;
    if (community == null) return;

    final refresh = ++_memberRefresh;
    final members = await getMembers(community.communityId);
    if (AppSession.community != community || refresh != _memberRefresh) return;

    // Keep existing member objects because local donations reference them.
    final existingMembers = {
      for (final member in Members) member.memberId: member,
    };
    Members.clear();
    for (final member in members) {
      final existing = existingMembers[member.memberId];
      if (existing == null) {
        Members.add(member);
      } else {
        existing.name = member.name;
        existing.phone = member.phone;
        existing.donationAmount = member.donationAmount;
        existing.isActive = member.isActive;
        Members.add(existing);
      }
    }
  }

  static Future<Map<String, dynamic>> addMember(
    String name,
    String phone,
    int monthlyDonation,
    int communityId,
  ) async {
    final response = await http.post(
      Uri.parse("$baseUrl/addMember"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "phone": phone,
        "monthly_donation": monthlyDonation,
        "community_id": communityId,
      }),
    ).timeout(const Duration(seconds: 15));

    final responseData = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return {"success": true, "message": responseData["message"]};
    }
    return {
      "success": false,
      "message": responseData["detail"]?.toString() ?? "Unable to add member.",
    };
  }

  static Future<Map<String, dynamic>> registerAdmin(String name, String email, String community, String password) async 
  {
    var response = await http.post(
      Uri.parse("$baseUrl/registerAdmin"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "full_name": name,
        "email": email,
        "community_name": community,
        "password": password,
      }),
    );

    var responseData = jsonDecode(response.body);

    if (response.statusCode == 200) 
    {
      return {"success": true, "message": "Registration successful"};
    } 
    else 
    {
      return {"success": false, "message": responseData["detail"].toString()};
    }
  }

  static Future<Map<String, dynamic>> loginAdmin(String email, String password) async 
  {
    var response = await http.post(
      Uri.parse("$baseUrl/loginAdmin"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    var responseData = jsonDecode(response.body);

    if (response.statusCode == 200) 
    {
      return {
        "success": true,
        "message": responseData["message"],
        "admin": responseData["admin"],
        "community": responseData["community"],
      };
    } 
    else 
    {
      return {
        "success": false,
        "message": responseData["detail"] is String
            ? responseData["detail"]
            : "Login failed",
      };
    }
  }
}
