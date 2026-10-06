import '../../core/base/json_source.dart';

class EmployeeDocument {
  final String name;
  final String type;
  final String? url;

  const EmployeeDocument({required this.name, required this.type, this.url});

  factory EmployeeDocument.fromJson(JsonSource json) => EmployeeDocument(
    name: json.string('name'),
    type: json.string('type'),
    url: json.stringOrNull('url'),
  );

  Map<String, dynamic> toJson() => {'name': name, 'type': type, 'url': url};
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
  final String assignedShiftName;
  final String assignedBranchName;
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
    required this.assignedShiftName,
    required this.assignedBranchName,
  });

  factory UserProfileModel.fromJson(JsonSource json) => UserProfileModel(
    name: json.string('name', json.string('firstName', 'User')),
    employeeId: json.string('employeeId', json.string('customId', '')),
    role: json.string('role', json.string('userType', 'Employee')),
    location: json.string(
      'location',
      json.string('address', 'Sambhajinagar Chowk'),
    ),
    joiningDate: json.string(
      'joiningDate',
      json.string('createdAt', '22 Oct 2021'),
    ),
    isActive: json.boolean('isActive', json.boolean('active', true)),
    dob: json.string('dob', '15 Mar 1992'),
    gender: json.string('gender', 'Male'),
    bloodGroup: json.string('bloodGroup', 'B-'),
    aadhaar: json.string('aadhaar', '234 456 678'),
    mobileNumber: json.string('mobileNumber', json.string('mobile', '')),
    alternateMobile: json.string('alternateMobile', '-'),
    emergencyContact: json.string(
      'emergencyContact',
      json.string('mobile', ''),
    ),
    photoUrl:
        json.stringOrNull('profileImageUrl') ?? json.stringOrNull('photoUrl'),
    documents: json.list('documents').map(EmployeeDocument.fromJson).toList(),
    assignedShiftName: json.string(
      'assignedShiftName',
      json.string(
        'shiftName',
        json.object('assignedShift')?.string('name', '') ??
            json.object('shift')?.string('name', '') ??
            '',
      ),
    ),
    assignedBranchName: json.string(
      'assignedBranchName',
      json.string(
        'branchName',
        json.object('assignedBranch')?.string('name', '') ??
            json.object('branch')?.string('name', '') ??
            json.string('location', ''),
      ),
    ),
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
    'assignedShiftName': assignedShiftName,
    'assignedBranchName': assignedBranchName,
  };

  String get initials {
    if (name.isEmpty) return 'US';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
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
    String? assignedShiftName,
    String? assignedBranchName,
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
      assignedShiftName: assignedShiftName ?? this.assignedShiftName,
      assignedBranchName: assignedBranchName ?? this.assignedBranchName,
    );
  }
}
