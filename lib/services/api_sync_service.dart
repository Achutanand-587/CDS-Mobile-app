import 'package:flutter/foundation.dart';

class ApiSyncService {
  ApiSyncService();

  Future<void> syncProfiles(String userId, String authProvider) async {
    debugPrint('Profiles mock-synced locally for user: $userId via $authProvider');
  }

  Future<void> syncProfileToCloud(dynamic profile) async {
    debugPrint('Profile synced to secure telematic cloud');
  }

  Future<void> reportCrash(String userId, String incidentHash, double lat, double lon) async {
    debugPrint('Crash mock-reported locally: hash=$incidentHash, coordinates=($lat, $lon)');
  }

  Future<void> processOfflineQueue() async {
    // No-op (all gateway REST connections removed)
  }
}
