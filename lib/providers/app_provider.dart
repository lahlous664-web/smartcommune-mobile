import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/service_model.dart';
import '../models/actualite_model.dart';
import '../models/reclamation_model.dart';

class AppProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<ServiceModel> _services = [];
  List<ActualiteModel> _actualites = [];
  List<ReclamationModel> _reclamations = [];
  Map<String, dynamic> _settings = {};

  bool _isLoadingServices = false;
  bool _isLoadingActualites = false;
  bool _isLoadingReclamations = false;
  bool _isLoadingSettings = false;

  String? _error;

  List<ServiceModel> get services => _services;
  List<ActualiteModel> get actualites => _actualites;
  List<ReclamationModel> get reclamations => _reclamations;
  Map<String, dynamic> get settings => _settings;

  bool get isLoadingServices => _isLoadingServices;
  bool get isLoadingActualites => _isLoadingActualites;
  bool get isLoadingReclamations => _isLoadingReclamations;
  bool get isLoadingSettings => _isLoadingSettings;

  String? get error => _error;

  Future<void> loadServices() async {
    debugPrint('[PROVIDER] loadServices() - START');
    _isLoadingServices = true;
    _error = null;
    notifyListeners();

    try {
      _services = await _api.getServices();
      debugPrint('[PROVIDER] loadServices() - SUCCESS: ${_services.length} services loaded');
    } catch (e, stack) {
      debugPrint('[PROVIDER] loadServices() - ERROR: $e');
      debugPrint('[PROVIDER] loadServices() - STACK: $stack');
      _error = e.toString();
    }

    _isLoadingServices = false;
    notifyListeners();
    debugPrint('[PROVIDER] loadServices() - END: isLoading=$_isLoadingServices, services=${_services.length}, error=$_error');
  }

  Future<void> loadActualites({int page = 1, int perPage = 15}) async {
    debugPrint('[PROVIDER] loadActualites() - START (page=$page, perPage=$perPage)');
    _isLoadingActualites = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _api.getActualites(page: page, perPage: perPage);
      debugPrint('[PROVIDER] loadActualites() - API result: success=${result['success']}, message=${result['message']}, dataType=${result['data']?.runtimeType}');
      if (result['success'] == true) {
        final parsed = _api.parseActualites(result['data']);
        debugPrint('[PROVIDER] loadActualites() - parsed ${parsed.length} actualités');
        if (page == 1) {
          _actualites = parsed;
        } else {
          _actualites.addAll(parsed);
        }
      } else {
        _error = result['message'] ?? 'Erreur chargement actualités';
        debugPrint('[PROVIDER] loadActualites() - API returned success=false: $_error');
      }
    } catch (e, stack) {
      debugPrint('[PROVIDER] loadActualites() - ERROR: $e');
      debugPrint('[PROVIDER] loadActualites() - STACK: $stack');
      _error = e.toString();
    }

    _isLoadingActualites = false;
    notifyListeners();
    debugPrint('[PROVIDER] loadActualites() - END: isLoading=$_isLoadingActualites, actualites=${_actualites.length}, error=$_error');
  }

  Future<void> loadReclamations() async {
    _isLoadingReclamations = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _api.getReclamations();
      if (result['success'] == true) {
        _reclamations = _api.parseReclamations(result['data']);
      } else {
        _error = result['message'] ?? 'Erreur chargement réclamations';
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoadingReclamations = false;
    notifyListeners();
  }

  Future<void> loadSettings() async {
    _isLoadingSettings = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _api.getSettings();
      if (result['success'] == true) {
        _settings = Map<String, dynamic>.from(result['data'] ?? {});
      } else {
        _error = result['message'] ?? 'Erreur chargement paramètres';
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoadingSettings = false;
    notifyListeners();
  }

  String? getSetting(String key) {
    return _settings[key]?.toString();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
