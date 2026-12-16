import "dart:convert";
import "package:http/http.dart" as http;
import "models/prevision.dart"; // Adjust this path if your models folder is nested differently (e.g., '../models/prevision.dart')

class ApiException implements Exception {
  final String message;

  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiClient {
  // localhost = alias localhost quand on utilise l'émulateur Android
  // Pour Chrome/web, localhost fonctionne directement
  static const String baseUrl = "http://localhost:8080/api";

  static Future<List<dynamic>> getList(String endpoint) async {
    final url = "$baseUrl/$endpoint";

    print("GET => $url");

    final response = await http.get(Uri.parse(url));

    print("STATUS => ${response.statusCode}");
    print("BODY => ${response.body}");

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception(
      "Erreur ${response.statusCode} sur $endpoint : ${response.body}",
    );
  }

  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse("$baseUrl/$endpoint"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw ApiException(apiErrorMessage(response));
  }

  static Future<Map<String, dynamic>> predict(int produitId) async {
    final response = await http.get(Uri.parse("$baseUrl/predict/$produitId"));
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception("Erreur prediction");
  }

  static String apiErrorMessage(http.Response r) {
    try {
      final body = jsonDecode(utf8.decode(r.bodyBytes));
      if (body is Map) {
        if (body["message"] is String &&
            (body["message"] as String).trim().isNotEmpty) {
          return body["message"] as String;
        }
        if (body["errors"] is Map) {
          final errors = (body["errors"] as Map).values
              .map((error) => error.toString())
              .where((error) => error.trim().isNotEmpty)
              .toList();
          if (errors.isNotEmpty) return errors.join(" · ");
        }
      }
    } catch (_) {}
    return "Erreur ${r.statusCode}";
  }

  // Fixed URL path and made static to match your other methods
  static Future<List<Prevision>> getPrevisions(String date) async {
    final response = await http.get(
      Uri.parse('$baseUrl/previsions?date=$date'),
    );

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Prevision.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load previsions: ${response.statusCode}');
    }
  }
}