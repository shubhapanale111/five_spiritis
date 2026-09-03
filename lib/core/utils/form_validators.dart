import '../constants/app_strings.dart';

String? requiredValidator(String? v, String field) {
  if (v == null || v.trim().isEmpty) return '$field is required';
  return null;
}

String? firstNameValidator(String? v) {
  if (v == null || v.trim().isEmpty) return AppStrings.firstNameRequired;
  if (v.trim().length < 2) return 'First name too short';
  if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(v.trim())) return 'Only letters allowed';
  return null;
}

String? lastNameValidator(String? v) {
  if (v == null || v.trim().isEmpty) return AppStrings.lastNameRequired;
  if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(v.trim())) return 'Only letters allowed';
  return null;
}

String? emailValidator(String? v) {
  if (v == null || v.trim().isEmpty) return AppStrings.emailRequired;
  final pattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  if (!pattern.hasMatch(v.trim())) return AppStrings.invalidEmail;
  return null;
}

String? passwordValidator(String? v) {
  if (v == null || v.isEmpty) return AppStrings.passwordRequired;
  if (v.length < 8) return AppStrings.passwordMinLength8;
  if (!RegExp(r'[A-Z]').hasMatch(v) || !RegExp(r'[a-z]').hasMatch(v) || !RegExp(r'[0-9]').hasMatch(v)) {
    return AppStrings.passwordCaseRequirement;
  }
  if (!RegExp(r'[^A-Za-z0-9]').hasMatch(v)) return AppStrings.passwordSymbolRequirement;
  return null;
}

String? phoneValidator(String? v) {
  if (v == null || v.trim().isEmpty) return 'Mobile number is required';
  if (!RegExp(r'^[0-9]{10}$').hasMatch(v.trim())) return 'Enter 10-digit mobile';
  return null;
}

String? pincodeValidator(String? v) {
  if (v == null || v.trim().isEmpty) return 'Pincode is required';
  if (!RegExp(r'^[0-9]{6}$').hasMatch(v.trim())) return 'Enter 6-digit pincode';
  return null;
}

String? aadharValidator(String? v) {
  if (v == null || v.trim().isEmpty) return 'Aadhar is required';
  if (!RegExp(r'^[0-9]{12}$').hasMatch(v.trim())) return 'Enter 12-digit Aadhar';
  return null;
}

String? pinValidator(String? v) {
  if (v == null || v.isEmpty) return 'PIN is required';
  if (!RegExp(r'^[0-9]{4}$').hasMatch(v)) return 'Enter 4-digit PIN';
  return null;
}

String? otpValidator(String? v) {
  if (v == null || v.isEmpty) return 'OTP is required';
  if (!RegExp(r'^[0-9]{4}$').hasMatch(v)) return 'Enter 4-digit OTP';
  return null;
}

String? percentageValidator(String? v) {
  if (v == null || v.trim().isEmpty) return 'Percentage is required';
  final val = double.tryParse(v.trim());
  if (val == null || val < 0 || val > 100) return 'Enter 0-100';
  return null;
}

String? requiredField(String? v) => (v == null || v.trim().isEmpty) ? 'This field is required' : null;
