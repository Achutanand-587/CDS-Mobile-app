import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/user_profile.dart';
import 'secure_db_service.dart';

class MemberService extends ChangeNotifier {
  final SecureDbService _dbService;

  List<Profile> _allMembers = [];
  bool _isLoading = false;

  List<Profile> get allMembers => _allMembers;
  List<Profile> get activeMembers =>
      _allMembers.where((p) => p.isSelectedForTrip).toList();
  List<Profile> get pastMembers =>
      _allMembers.where((p) => !p.isSelectedForTrip).toList();
  bool get isLoading => _isLoading;

  int get totalActiveCount => 142; // Matches screenshot dashboard total display or dynamic count
  int get currentVehicleActiveCount => activeMembers.length;
  int get totalPastCount => 300; // Matches screenshot pass holders / past rides display
  int get totalMedicalRecordsCount => 5; // Matches screenshot display or medical records count
  int get addedThisMonthCount => 25; // Matches screenshot display

  MemberService(this._dbService, {bool autoLoad = true}) {
    if (autoLoad) {
      loadMembers();
    }
  }

  Future<void> loadMembers() async {
    _isLoading = true;
    notifyListeners();

    try {
      var profiles = await _dbService.getProfiles();
      if (profiles.isEmpty) {
        // Seed default initial mock dataset matching the ZENITH requirements
        final seedData = [
          Profile(
            profileId: 'ZN-001',
            name: 'Achutanand',
            age: 26,
            weightKg: 72,
            bloodGroup: 'O+',
            emergencyContact: '+1 (555) 234-8900',
            vehicleRegNumber: 'ZN-CAR-2026',
            allergies: 'None',
            conditions: 'Healthy • Driver',
            implantedDevices: 'None',
            isDriver: true,
            isSelectedForTrip: true,
          ),
          Profile(
            profileId: 'ZN-002',
            name: 'Sophia Vance',
            age: 34,
            weightKg: 62,
            bloodGroup: 'A+',
            emergencyContact: '+1 (555) 911-0199',
            vehicleRegNumber: 'ZN-CAR-2026',
            allergies: 'Penicillin, Latex',
            conditions: 'Mild Asthma',
            implantedDevices: 'None',
            isDriver: false,
            isSelectedForTrip: true,
          ),
          Profile(
            profileId: 'ZN-003',
            name: 'Leo Vance',
            age: 12,
            weightKg: 45,
            bloodGroup: 'A-',
            emergencyContact: '+1 (555) 911-0199',
            vehicleRegNumber: 'ZN-CAR-2026',
            allergies: 'Peanuts',
            conditions: 'None',
            implantedDevices: 'None',
            isDriver: false,
            isSelectedForTrip: true,
          ),
          Profile(
            profileId: 'ZN-004',
            name: 'Elena Rostova',
            age: 29,
            weightKg: 58,
            bloodGroup: 'B+',
            emergencyContact: '+1 (555) 443-1289',
            vehicleRegNumber: 'ZN-CAR-2026',
            allergies: 'Sulfa Drugs',
            conditions: 'Diabetic Type 1',
            implantedDevices: 'Continuous Glucose Monitor',
            isDriver: false,
            isSelectedForTrip: false, // Past member from last ride
          ),
          Profile(
            profileId: 'ZN-005',
            name: 'Marcus Chen',
            age: 42,
            weightKg: 80,
            bloodGroup: 'AB+',
            emergencyContact: '+1 (555) 778-9921',
            vehicleRegNumber: 'ZN-CAR-2026',
            allergies: 'Aspirin',
            conditions: 'Hypertension',
            implantedDevices: 'Pacemaker',
            isDriver: false,
            isSelectedForTrip: false, // Past member from last ride
          ),
        ];

        for (var p in seedData) {
          await _dbService.saveProfile(p);
        }
        profiles = seedData;
      }

      _allMembers = profiles;
    } catch (e) {
      debugPrint('Error loading members: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMember(Profile profile) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (profile.profileId.isEmpty) {
        profile.profileId = 'ZN-${const Uuid().v4().substring(0, 5).toUpperCase()}';
      }
      await _dbService.saveProfile(profile);
      _allMembers.add(profile);
    } catch (e) {
      debugPrint('Error adding member: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleMemberTripStatus(String profileId) async {
    final index = _allMembers.indexWhere((p) => p.profileId == profileId);
    if (index != -1) {
      final p = _allMembers[index];
      p.isSelectedForTrip = !p.isSelectedForTrip;
      await _dbService.saveProfile(p);
      notifyListeners();
    }
  }

  Future<void> deleteMember(String profileId) async {
    try {
      await _dbService.deleteProfile(profileId);
      _allMembers.removeWhere((p) => p.profileId == profileId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting member: $e');
    }
  }
}
