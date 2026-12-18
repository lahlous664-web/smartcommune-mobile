import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';
import '../models/service_model.dart';
import '../models/actualite_model.dart';
import '../models/reclamation_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final http.Client _client = http.Client();

  Future<Map<String, String>> _headers() async {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  Future<List<ServiceModel>> getServices() async {
    try {
      debugPrint('[API] getServices() - starting request');

      final response = await _client.get(
        Uri.parse('${ApiConfig.baseUrl}/services'),
        headers: await _headers(),
      ).timeout(ApiConfig.connectionTimeout);

      debugPrint('[API] getServices() - status: ${response.statusCode}');

      final result = _handleResponse(response);

      debugPrint('[API] getServices() - success=${result['success']}');

      if (result['success'] != true) {
        throw Exception(result['message'] ?? 'Erreur chargement services');
      }

      final data = result['data'];
      if (data == null) {
        return [];
      }

      return parseServices(data);
    } on SocketException {
      throw Exception('Impossible de se connecter au serveur. Vérifiez que Laravel est démarré.');
    } on TimeoutException {
      throw Exception('Délai d\'attente dépassé. Le serveur ne répond pas.');
    } catch (e) {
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
      debugPrint('[API] getActualites() - starting request page=$page');

      final response = await _client.get(
        Uri.parse(
          '${ApiConfig.baseUrl}/actualites?page=$page&per_page=$perPage',
        ),
        headers: await _headers(),
      ).timeout(ApiConfig.connectionTimeout);

      debugPrint('[API] getActualites() - status: ${response.statusCode}');

      final result = _handleResponse(response);

      debugPrint('[API] getActualites() - success=${result['success']}');

      if (result['data'] is List) {
        debugPrint('[API] getActualites() - ${(result['data'] as List).length} actualités');
      }

      return result;
    } on SocketException {
      throw Exception('Impossible de se connecter au serveur. Vérifiez que Laravel est démarré.');
    } on TimeoutException {
      throw Exception('Délai d\'attente dépassé. Le serveur ne répond pas.');
    } catch (e) {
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
      headers: await _headers(),
    ).timeout(ApiConfig.connectionTimeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getReclamation(int id) async {
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/reclamations/$id'),
      headers: await _headers(),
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
    if (data == null) return [];
    if (data is! List) return [];
    final List<dynamic> list = data;
    return list.map((json) {
      return json is Map<String, dynamic> ? ServiceModel.fromJson(json) : ServiceModel.fromJson({});
    }).toList();
  }

  List<ActualiteModel> parseActualites(dynamic data) {
    if (data == null) return [];
    if (data is! List) return [];
    final List<dynamic> list = data;
    return list.map((json) {
      return json is Map<String, dynamic> ? ActualiteModel.fromJson(json) : ActualiteModel.fromJson({});
    }).toList();
  }

  List<ReclamationModel> parseReclamations(dynamic data) {
    if (data == null) return [];
    if (data is! List) return [];
    final List<dynamic> list = data;
    return list.map((json) {
      return json is Map<String, dynamic> ? ReclamationModel.fromJson(json) : ReclamationModel.fromJson({});
    }).toList();
  }

  void dispose() {
    _client.close();
  }
}
