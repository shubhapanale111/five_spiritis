class EmployeeDocument {
  final String name;
  final String type;
  const EmployeeDocument({required this.name, required this.type});
}

class UserProfileModel {
  final String name;
  final String employeeId;
  final String role;
  final String location;
  final String joiningDate;
  final bool isActive;
  final String dob;
  final String gender;
  final String bloodGroup;
  final String aadhaar;
  final String mobile;
  final String alternateMobile;
  final String emergencyContact;
  final String? photoUrl;
  final List<EmployeeDocument> documents;

  const UserProfileModel({
    required this.name,
    required this.employeeId,
    required this.role,
    required this.location,
    required this.joiningDate,
    this.isActive = true,
    required this.dob,
    required this.gender,
    required this.bloodGroup,
    required this.aadhaar,
    required this.mobile,
    this.alternateMobile = '-',
    required this.emergencyContact,
    this.photoUrl,
    this.documents = const [],
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfileModel copyWith({
    String? name,
    String? role,
    String? location,
    String? dob,
    String? gender,
    String? bloodGroup,
    String? aadhaar,
    String? mobile,
    String? alternateMobile,
    String? emergencyContact,
    String? photoUrl,
  }) {
    return UserProfileModel(
      name: name ?? this.name,
      employeeId: employeeId,
      role: role ?? this.role,
      location: location ?? this.location,
      joiningDate: joiningDate,
      isActive: isActive,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      aadhaar: aadhaar ?? this.aadhaar,
      mobile: mobile ?? this.mobile,
      alternateMobile: alternateMobile ?? this.alternateMobile,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      photoUrl: photoUrl ?? this.photoUrl,
      documents: documents,
    );
  }
}
