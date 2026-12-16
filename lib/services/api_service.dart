import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/api_config.dart';
import '../models/service_model.dart';
import '../models/actualite_model.dart';
import '../models/reclamation_model.dart';
import '../models/user_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final http.Client _client = http.Client();
  String? _token;

  Future<String?> get token async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Future<Map<String, String>> _headers({bool auth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await this.token;
      if (token != null) {
        headers.addAll({'Authorization': 'Bearer $token'});
      }
    }
    return headers;
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: await _headers(),
      body: jsonEncode({'username': username, 'password': password}),
    ).timeout(ApiConfig.connectionTimeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/register'),
      headers: await _headers(),
      body: jsonEncode({
        'name': name,
        'username': username,
        'email': email,
        'password': password,
        'password_confirmation': password,
      }),
    ).timeout(ApiConfig.connectionTimeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> logout() async {
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/logout'),
      headers: await _headers(auth: true),
    ).timeout(ApiConfig.connectionTimeout);

    await clearToken();
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getMe() async {
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/user'),
      headers: await _headers(auth: true),
    ).timeout(ApiConfig.connectionTimeout);

    return _handleResponse(response);
  }

  Future<List<ServiceModel>> getServices() async {
    try {
      debugPrint('[API] getServices() - starting request to ${ApiConfig.baseUrl}/services');

      final response = await _client.get(
        Uri.parse('${ApiConfig.baseUrl}/services'),
        headers: await _headers(),
      ).timeout(ApiConfig.connectionTimeout);

      debugPrint('[API] getServices() - response status: ${response.statusCode}');
      debugPrint('[API] getServices() - response body: ${response.body}');

      final result = _handleResponse(response);

      debugPrint('[API] getServices() - parsed result: success=${result['success']}, message=${result['message']}, dataType=${result['data']?.runtimeType}');

      if (result['success'] != true) {
        throw Exception(result['message'] ?? 'Erreur chargement services');
      }

      final data = result['data'];
      if (data == null) {
        debugPrint('[API] getServices() - data is null, returning empty list');
        return [];
      }

      debugPrint('[API] getServices() - calling parseServices() with ${data is List ? data.length : 'non-list'} items');
      final parsed = parseServices(data);
      debugPrint('[API] getServices() - parsed ${parsed.length} ServiceModel items');

      return parsed;
    } on SocketException {
      debugPrint('[API] getServices() - SocketException: cannot connect to server');
      throw Exception('Impossible de se connecter au serveur. Vérifiez que Laravel est démarré.');
    } on TimeoutException {
      debugPrint('[API] getServices() - TimeoutException: server did not respond');
      throw Exception('Délai d\'attente dépassé. Le serveur ne répond pas.');
    } catch (e, stack) {
      debugPrint('[API] getServices() - ERROR: $e');
      debugPrint('[API] getServices() - STACK: $stack');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getService(int id) async {
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/services/$id'),
      headers: await _headers(),
    ).timeout(ApiConfig.connectionTimeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getActualites({int page = 1, int perPage = 15}) async {
    try {
      debugPrint('[API] getActualites() - starting request to ${ApiConfig.baseUrl}/actualites?page=$page&per_page=$perPage');

      final response = await _client.get(
        Uri.parse(
          '${ApiConfig.baseUrl}/actualites?page=$page&per_page=$perPage',
        ),
        headers: await _headers(),
      ).timeout(ApiConfig.connectionTimeout);

      debugPrint('[API] getActualites() - response status: ${response.statusCode}');
      debugPrint('[API] getActualites() - response body: ${response.body}');

      final result = _handleResponse(response);

      debugPrint('[API] getActualites() - parsed result: success=${result['success']}, message=${result['message']}, dataType=${result['data']?.runtimeType}');

      if (result['data'] is List) {
        debugPrint('[API] getActualites() - ${(result['data'] as List).length} actualités reçues');
      }

      return result;
    } on SocketException {
      debugPrint('[API] getActualites() - SocketException: cannot connect to server');
      throw Exception('Impossible de se connecter au serveur. Vérifiez que Laravel est démarré.');
    } on TimeoutException {
      debugPrint('[API] getActualites() - TimeoutException: server did not respond');
      throw Exception('Délai d\'attente dépassé. Le serveur ne répond pas.');
    } catch (e, stack) {
      debugPrint('[API] getActualites() - ERROR: $e');
      debugPrint('[API] getActualites() - STACK: $stack');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getActualite(int id) async {
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/actualites/$id'),
      headers: await _headers(),
    ).timeout(ApiConfig.connectionTimeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getReclamations({int page = 1, int perPage = 15}) async {
    final response = await _client.get(
      Uri.parse(
        '${ApiConfig.baseUrl}/reclamations?page=$page&per_page=$perPage',
      ),
      headers: await _headers(auth: true),
    ).timeout(ApiConfig.connectionTimeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getReclamation(int id) async {
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/reclamations/$id'),
      headers: await _headers(auth: true),
    ).timeout(ApiConfig.connectionTimeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> submitReclamation({
    required String citizenName,
    required String citizenPhone,
    String? citizenEmail,
    required String quartier,
    required String categorie,
    required String objet,
    required String description,
    File? attachment,
  }) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}/reclamations'),
    );

    request.headers.addAll(await _headers()..remove('Content-Type'));

    request.fields['citizen_name'] = citizenName;
    request.fields['citizen_phone'] = citizenPhone;
    if (citizenEmail != null) request.fields['citizen_email'] = citizenEmail;
    request.fields['quartier'] = quartier;
    request.fields['categorie'] = categorie;
    request.fields['objet'] = objet;
    request.fields['description'] = description;

    if (attachment != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'attachment',
        attachment.path,
      ));
    }

    try {
      final streamedResponse = await request.send().timeout(ApiConfig.connectionTimeout);
      final response = await http.Response.fromStream(streamedResponse);
      return _handleResponse(response);
    } on SocketException {
      throw Exception('Impossible de se connecter au serveur.');
    } on TimeoutException {
      throw Exception('Délai d\'attente dépassé lors de l\'envoi.');
    } catch (e) {
      throw Exception('Erreur lors de l\'envoi: $e');
    }
  }

  Future<Map<String, dynamic>> submitContact({
    required String name,
    required String email,
    String? phone,
    required String subject,
    required String message,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('${ApiConfig.baseUrl}/contact'),
        headers: await _headers(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'phone': phone,
          'subject': subject,
          'message': message,
        }),
      ).timeout(ApiConfig.connectionTimeout);

      return _handleResponse(response);
    } on SocketException {
      throw Exception('Impossible de se connecter au serveur.');
    } on TimeoutException {
      throw Exception('Délai d\'attente dépassé lors de l\'envoi.');
    } catch (e) {
      throw Exception('Erreur lors de l\'envoi: $e');
    }
  }

  Future<Map<String, dynamic>> getSettings() async {
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/settings'),
      headers: await _headers(),
    ).timeout(ApiConfig.connectionTimeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getSetting(String key) async {
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/settings/$key'),
      headers: await _headers(),
    ).timeout(ApiConfig.connectionTimeout);

    return _handleResponse(response);
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return {
        'statusCode': response.statusCode,
        'success': body['success'] ?? false,
        'message': body['message'] ?? '',
        'data': body['data'],
      };
    } catch (e) {
      return {
        'statusCode': response.statusCode,
        'success': false,
        'message': 'Erreur de réponse serveur: $e',
        'data': null,
      };
    }
  }

  List<ServiceModel> parseServices(dynamic data) {
    if (data == null) {
      debugPrint('[API] parseServices() - data is null');
      return [];
    }
    if (data is! List) {
      debugPrint('[API] parseServices() - data is not a List, type: ${data.runtimeType}');
      return [];
    }
    debugPrint('[API] parseServices() - data type: ${data.runtimeType}, length: ${data.length}');
    final List<dynamic> list = data;
    final result = list.map((json) {
      debugPrint('[API] parseServices() - parsing item: ${json is Map ? (json['title'] ?? json['title_ar'] ?? 'unknown') : 'non-map item'}');
      return json is Map<String, dynamic> ? ServiceModel.fromJson(json) : ServiceModel.fromJson({});
    }).toList();
    debugPrint('[API] parseServices() - successfully parsed ${result.length} items');
    return result;
  }

  List<ActualiteModel> parseActualites(dynamic data) {
    if (data == null) {
      debugPrint('[API] parseActualites() - data is null');
      return [];
    }
    if (data is! List) {
      debugPrint('[API] parseActualites() - data is not a List, type: ${data.runtimeType}');
      return [];
    }
    debugPrint('[API] parseActualites() - data type: ${data.runtimeType}, length: ${data.length}');
    final List<dynamic> list = data;
    return list.map((json) {
      return json is Map<String, dynamic> ? ActualiteModel.fromJson(json) : ActualiteModel.fromJson({});
    }).toList();
  }

  List<ReclamationModel> parseReclamations(dynamic data) {
    if (data == null) {
      debugPrint('[API] parseReclamations() - data is null');
      return [];
    }
    if (data is! List) {
      debugPrint('[API] parseReclamations() - data is not a List, type: ${data.runtimeType}');
      return [];
    }
    debugPrint('[API] parseReclamations() - data type: ${data.runtimeType}, length: ${data.length}');
    final List<dynamic> list = data;
    return list.map((json) {
      return json is Map<String, dynamic> ? ReclamationModel.fromJson(json) : ReclamationModel.fromJson({});
    }).toList();
  }

  UserModel? parseUser(dynamic data) {
    if (data == null) return null;
    return UserModel.fromJson(data);
  }

  void dispose() {
    _client.close();
  }
}
