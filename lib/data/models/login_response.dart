import '../../core/base/base_response.dart';
import '../../core/base/json_source.dart';

/// Employee's live location as reported by the backend.
class UserLiveLocation {
  final double lat;
  final double lng;
  final String address;
  final String lastUpdated;

  const UserLiveLocation({
    this.lat = 0,
    this.lng = 0,
    this.address = '',
    this.lastUpdated = '',
  });

  factory UserLiveLocation.fromJson(JsonSource json) => UserLiveLocation(
        lat: json.decimal('lat'),
        lng: json.decimal('lng'),
        address: json.string('address'),
        lastUpdated: json.string('lastUpdated'),
      );

  Map<String, dynamic> toJson() => {
        'lat': lat,
        'lng': lng,
        'address': address,
        'lastUpdated': lastUpdated,
      };
}

/// Employee user object returned by the auth APIs. Mirrors the real
/// `/auth/employee/verify-otp` payload; every field falls back to a typed
/// default so a missing/renamed backend key never throws.
class UserData {
  final String id;
  final String username;
  final String firstName;
  final String middleName;
  final String lastName;
  final String mobileNumber;
  final String alternateMobile;
  final String emergencyContact;
  final String aadhaarNumber;
  final String dob;
  final String gender;
  final String bloodGroup;
  final String joiningDate;
  final String employmentStatus;
  final String assignedBranchId;
  final String assignedBranchName;
  final String assignedShiftId;
  final String assignedShiftName;
  final String roleName;
  final String userType;
  final String organizationId;
  final int monthlySalary;
  final int monthlyAllowance;
  final int daAllowance;
  final int totalSalary;
  final int overtimeHourlyRate;
  final bool active;
  final bool isPinSet;
  final bool hasPin;
  final String? deletedAt;
  final String createdAt;
  final String updatedAt;
  final String deviceId;
  final UserLiveLocation liveLocation;
  final List<Map<String, dynamic>> documents;
  final List<Map<String, dynamic>> salarySlips;
  final List<Map<String, dynamic>> payouts;

  const UserData({
    this.id = '',
    this.username = '',
    this.firstName = '',
    this.middleName = '',
    this.lastName = '',
    this.mobileNumber = '',
    this.alternateMobile = '',
    this.emergencyContact = '',
    this.aadhaarNumber = '',
    this.dob = '',
    this.gender = '',
    this.bloodGroup = '',
    this.joiningDate = '',
    this.employmentStatus = '',
    this.assignedBranchId = '',
    this.assignedBranchName = '',
    this.assignedShiftId = '',
    this.assignedShiftName = '',
    this.roleName = '',
    this.userType = '',
    this.organizationId = '',
    this.monthlySalary = 0,
    this.monthlyAllowance = 0,
    this.daAllowance = 0,
    this.totalSalary = 0,
    this.overtimeHourlyRate = 0,
    this.active = false,
    this.isPinSet = false,
    this.hasPin = false,
    this.deletedAt,
    this.createdAt = '',
    this.updatedAt = '',
    this.deviceId = '',
    this.liveLocation = const UserLiveLocation(),
    this.documents = const [],
    this.salarySlips = const [],
    this.payouts = const [],
  });

  /// firstName + middleName + lastName, falling back to [username].
  String get fullName {
    final parts = [firstName, middleName, lastName]
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    return parts.isNotEmpty ? parts.join(' ') : username;
  }

  /// True when the employee has a PIN configured, across either backend
  /// flag (`isPinSet` primary, `hasPin` alias).
  bool get pinConfigured => isPinSet || hasPin;

  factory UserData.fromJson(JsonSource json) => UserData(
        id: json.string('_id', json.string('id')),
        username: json.string('username'),
        firstName: json.string('firstName'),
        middleName: json.string('middleName'),
        lastName: json.string('lastName'),
        mobileNumber: json.string('mobileNumber'),
        alternateMobile: json.string('alternateMobile'),
        emergencyContact: json.string('emergencyContact'),
        aadhaarNumber: json.string('aadhaarNumber'),
        dob: json.string('dob'),
        gender: json.string('gender'),
        bloodGroup: json.string('bloodGroup'),
        joiningDate: json.string('joiningDate'),
        employmentStatus: json.string('employmentStatus'),
        assignedBranchId: json.string('assignedBranchId'),
        assignedBranchName: json.string('assignedBranchName'),
        assignedShiftId: json.string('assignedShiftId'),
        assignedShiftName: json.string('assignedShiftName'),
        roleName: json.string('roleName'),
        userType: json.string('userType'),
        organizationId: json.string('organizationId'),
        monthlySalary: json.integer('monthlySalary'),
        monthlyAllowance: json.integer('monthlyAllowance'),
        daAllowance: json.integer('daAllowance'),
        totalSalary: json.integer('totalSalary'),
        overtimeHourlyRate: json.integer('overtimeHourlyRate'),
        active: json.boolean('active'),
        isPinSet: json.boolean('isPinSet'),
        hasPin: json.boolean('hasPin'),
        deletedAt: json.stringOrNull('deletedAt'),
        createdAt: json.string('createdAt'),
        updatedAt: json.string('updatedAt'),
        deviceId: json.string('deviceId'),
        liveLocation: json.objectOf('liveLocation', UserLiveLocation.fromJson) ??
            const UserLiveLocation(),
        documents: json.list('documents').map((e) => e.map).toList(),
        salarySlips: json.list('salarySlips').map((e) => e.map).toList(),
        payouts: json.list('payouts').map((e) => e.map).toList(),
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'username': username,
        'firstName': firstName,
        'middleName': middleName,
        'lastName': lastName,
        'mobileNumber': mobileNumber,
        'alternateMobile': alternateMobile,
        'emergencyContact': emergencyContact,
        'aadhaarNumber': aadhaarNumber,
        'dob': dob,
        'gender': gender,
        'bloodGroup': bloodGroup,
        'joiningDate': joiningDate,
        'employmentStatus': employmentStatus,
        'assignedBranchId': assignedBranchId,
        'assignedBranchName': assignedBranchName,
        'assignedShiftId': assignedShiftId,
        'assignedShiftName': assignedShiftName,
        'roleName': roleName,
        'userType': userType,
        'organizationId': organizationId,
        'monthlySalary': monthlySalary,
        'monthlyAllowance': monthlyAllowance,
        'daAllowance': daAllowance,
        'totalSalary': totalSalary,
        'overtimeHourlyRate': overtimeHourlyRate,
        'active': active,
        'isPinSet': isPinSet,
        'hasPin': hasPin,
        'deletedAt': deletedAt,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'deviceId': deviceId,
        'liveLocation': liveLocation.toJson(),
        'documents': documents,
        'salarySlips': salarySlips,
        'payouts': payouts,
      };
}

class LoginResponse extends BaseResponse {
  final UserData? data;

  const LoginResponse({
    required super.success,
    required super.status,
    required super.message,
    this.data,
    super.timestamp,
    super.path,
  });

  factory LoginResponse.fromJson(JsonSource json) => LoginResponse(
        success: json.boolean('success'),
        status: json.integer('status'),
        message: json.string('message'),
        timestamp: json.stringOrNull('timestamp'),
        path: json.stringOrNull('path'),
        data: json.objectOf('data', UserData.fromJson),
      );

  Map<String, dynamic> toJson() => {
        'success': success,
        'status': status,
        'message': message,
        'timestamp': timestamp,
        'path': path,
        'data': data?.toJson(),
      };
}