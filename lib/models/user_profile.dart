class Profile {
  String profileId;
  String name;
  int age;
  int weightKg;
  String bloodGroup;
  String emergencyContact;
  String vehicleRegNumber;
  String allergies;
  String conditions;
  String implantedDevices;
  bool isDriver;
  bool isSelectedForTrip;

  Profile({
    required this.profileId,
    required this.name,
    required this.age,
    this.weightKg = 70,
    required this.bloodGroup,
    required this.emergencyContact,
    this.vehicleRegNumber = '',
    this.allergies = '',
    this.conditions = '',
    this.implantedDevices = '',
    this.isDriver = false,
    this.isSelectedForTrip = true,
  });

  Map<String, dynamic> toJson() => {
        'profile_id': profileId,
        'name': name,
        'age': age,
        'weight_kg': weightKg,
        'blood_group': bloodGroup,
        'emergency_contact': emergencyContact,
        'vehicle_reg_number': vehicleRegNumber,
        'medical_flags': {
          'allergies': allergies,
          'conditions': conditions,
          'implanted_devices': implantedDevices,
        },
        'is_driver': isDriver,
        'is_selected_for_trip': isSelectedForTrip,
      };

  factory Profile.fromJson(Map<String, dynamic> json) {
    final medical = json['medical_flags'] as Map<String, dynamic>? ?? {};
    return Profile(
      profileId: json['profile_id'] ?? '',
      name: json['name'] ?? '',
      age: json['age'] ?? 0,
      weightKg: json['weight_kg'] ?? 70,
      bloodGroup: json['blood_group'] ?? '',
      emergencyContact: json['emergency_contact'] ?? '',
      vehicleRegNumber: json['vehicle_reg_number'] ?? '',
      allergies: medical['allergies'] ?? '',
      conditions: medical['conditions'] ?? '',
      implantedDevices: medical['implanted_devices'] ?? '',
      isDriver: json['is_driver'] ?? false,
      isSelectedForTrip: json['is_selected_for_trip'] ?? true,
    );
  }
}
