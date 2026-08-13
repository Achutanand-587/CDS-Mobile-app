import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import 'secure_db_service.dart';

class ApiSyncService {
  final SecureDbService _dbService;
  
  // Base API URL for local development
  final String _baseUrl = 'http://10.0.2.2:3000/api'; 
  // In production, keep this very secure!
  final String _hmacSecret = 'super_secure_secret_key_123';

  ApiSyncService(this._dbService);

  String _generateHmac(String payload) {
    final key = utf8.encode(_hmacSecret);
    final bytes = utf8.encode(payload);
    final hmacSha256 = Hmac(sha256, key);
    final digest = hmacSha256.convert(bytes);
    return digest.toString();
  }

  Future<void> syncProfiles(String userId, String authProvider) async {
    try {
      final profiles = await _dbService.getProfiles();
      
      final payload = {
        'user_id': userId,
        'auth_provider': authProvider,
        'profiles_bank': profiles.map((p) => p.toJson()).toList(),
      };
      
      final payloadString = jsonEncode(payload);
      final signature = _generateHmac(payloadString);

      final response = await http.post(
        Uri.parse('$_baseUrl/sync'),
        headers: {
          'Content-Type': 'application/json',
          'x-hmac-signature': signature,
        },
        body: payloadString,
      );

      if (response.statusCode == 200) {
        print('Profiles synced successfully.');
      } else {
        print('Failed to sync profiles: ${response.body}');
      }
    } catch (e) {
      print('Sync error (queued for offline later): $e');
      // Here we would push to a local queue to retry when online
    }
  }

  Future<void> reportCrash(String userId, String incidentHash, double lat, double lon) async {
     try {
      final payload = {
        'user_id': userId,
        'incident_hash': incidentHash,
        'coordinates': {'lat': lat, 'lon': lon},
        'network_mode_used': '4G' // Mocked based on current network state
      };
      
      final payloadString = jsonEncode(payload);
      final signature = _generateHmac(payloadString);

      final response = await http.post(
        Uri.parse('$_baseUrl/crash'),
        headers: {
          'Content-Type': 'application/json',
          'x-hmac-signature': signature,
        },
        body: payloadString,
      );

      if (response.statusCode == 200) {
        print('Crash reported successfully.');
      } else {
        print('Failed to report crash: ${response.body}');
      }
    } catch (e) {
      print('Crash report error: $e');
    }
  }
}
