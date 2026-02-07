import 'package:flutter/material.dart';
import '../../models/admin/analytics_model.dart';
import '../../services/admin/admin_api_service.dart';

class AnalyticsProvider extends ChangeNotifier {
  bool _loading = false;
  AnalyticsModel? _analytics;
  String _errorMessage = '';

  bool get loading => _loading;
  AnalyticsModel? get analytics => _analytics;
  String get errorMessage => _errorMessage;

  Future<void> fetchAnalytics({String? token}) async {
    _loading = true;
    notifyListeners();

    try {
      final res = await AdminApiService.get('admin/analytics', token: token);

      if (res['status'] == 200) {
        final data = res['body'];
        _analytics = AnalyticsModel.fromJson(data);
      } else {
        _errorMessage = (res['body'] is Map ? res['body']['error'] : null) ?? 'Failed to fetch analytics';
      }

      _loading = false;
      notifyListeners();
    } catch (e) {
      debugPrint("Fetch Analytics Error: $e");
      _errorMessage = "Error: $e";
      _loading = false;
      notifyListeners();
    }
  }
}
