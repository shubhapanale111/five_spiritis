import '../../core/base/json_source.dart';

class EmployeeDocument {
  final String name;
  final String type;

  const EmployeeDocument({required this.name, required this.type});

  factory EmployeeDocument.fromJson(JsonSource json) =>
      EmployeeDocument(name: json.string('name'), type: json.string('type'));

  Map<String, dynamic> toJson() => {'name': name, 'type': type};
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
  final String mobileNumber;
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
    required this.mobileNumber,
    this.alternateMobile = '-',
    required this.emergencyContact,
    this.photoUrl,
    this.documents = const [],
  });

  factory UserProfileModel.fromJson(JsonSource json) => UserProfileModel(
    name: json.string('name'),
    employeeId: json.string('employeeId'),
    role: json.string('role'),
    location: json.string('location'),
    joiningDate: json.string('joiningDate'),
    isActive: json.boolean('isActive'),
    dob: json.string('dob'),
    gender: json.string('gender'),
    bloodGroup: json.string('bloodGroup'),
    aadhaar: json.string('aadhaar'),
    mobileNumber: json.string('mobileNumber'),
    alternateMobile: json.string('alternateMobile', '-'),
    emergencyContact: json.string('emergencyContact'),
    photoUrl: json.stringOrNull('photoUrl'),
    documents: json.list('documents').map(EmployeeDocument.fromJson).toList(),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'employeeId': employeeId,
    'role': role,
    'location': location,
    'joiningDate': joiningDate,
    'isActive': isActive,
    'dob': dob,
    'gender': gender,
    'bloodGroup': bloodGroup,
    'aadhaar': aadhaar,
    'mobileNumber': mobileNumber,
    'alternateMobile': alternateMobile,
    'emergencyContact': emergencyContact,
    'photoUrl': photoUrl,
    'documents': documents.map((d) => d.toJson()).toList(),
  };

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
      mobileNumber: mobile ?? this.mobileNumber,
      alternateMobile: alternateMobile ?? this.alternateMobile,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      photoUrl: photoUrl ?? this.photoUrl,
      documents: documents,
    );
  }
}
