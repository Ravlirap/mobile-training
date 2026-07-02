import "dart:convert";
import "package:http/http.dart" as http;

class UserService {
  static const String baseUrl = "https://silver-thoroughly-walter-pencil.trycloudflare.com";

  static const String _token = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6MSwiZW1haWwiOiJhZG1pbkBwb3J0Zm9saW8uZGV2Iiwicm9sZSI6ImFkbWluIiwiaWF0IjoxNzgyNzk1MDc4LCJleHAiOjE3ODMzOTk4Nzh9.9WvtY7NMZGHbBAu3venqYOXIkAMj7RP-HK5o82_ewlE";

  Future<Map<String, dynamic>> getUsers({
    int page = 1,
    int limit = 20,
    String? search,
    String? role,
    bool? isActive,
  }) async {
    final query = <String, String>{
      "page": page.toString(),
      "limit": limit.toString(),
    };
    if (search != null && search.isNotEmpty) query["search"] = search;
    if (role != null && role.isNotEmpty) query["role"] = role;
    if (isActive != null) query["is_active"] = isActive.toString();

    final uri = Uri.parse("$baseUrl/api/admin/users").replace(queryParameters: query);

    final response = await http.get(
      uri,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_token",
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Gagal mengambil data: ${response.body}");
    }
  }
}