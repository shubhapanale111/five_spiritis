import '../models/user_profile_model.dart';

/// Read-only mock profile matching Figma data.
class MockUserRepository {
  static final MockUserRepository instance = MockUserRepository._();

  MockUserRepository._();

  static const _default = UserProfileModel(
    name: 'Rahul Sharma',
    employeeId: 'EMP-2024-0156',
    role: 'Store Keeper',
    location: 'Sambhajinagar Chowk',
    joiningDate: '22 Oct 2021',
    isActive: true,
    dob: '15 Mar 1992',
    gender: 'Male',
    bloodGroup: 'B-',
    aadhaar: '234 456 678',
    mobileNumber: '+91 98765 43210',
    alternateMobile: '-',
    emergencyContact: '+91 98765 43210',
    photoUrl: 'https://randomuser.me/api/portraits/men/75.jpg',
    assignedShiftName: 'General Shift',
    assignedBranchName: 'Sambhajinagar Chowk',
    documents: [
      EmployeeDocument(name: 'Aadhaar Card', type: 'aadhaar'),
      EmployeeDocument(name: 'PAN Card', type: 'pan'),
      EmployeeDocument(name: 'Driving License', type: 'license'),
    ],
  );

  UserProfileModel getProfile() => _default;
}
