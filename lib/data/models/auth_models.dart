/// Auth module models — barrel file only.
///
/// Each request and each main response model lives in its own file under
/// `auth/`; main response models extend [BaseResponse]. Shared user POJOs
/// live in `login_response.dart`. New auth models are added as a new file
/// here plus one export line — never inline into another model file.
library;

export 'auth/change_pin_response.dart';
//pin-create
export 'auth/create_pin_response.dart';
//pin-change
export 'auth/pin_change_request.dart';
export 'auth/pin_create_request.dart';
//pin-verify
export 'auth/pin_verify_request.dart';
//otp-request
export 'auth/send_otp_request.dart';
export 'auth/send_otp_response.dart';
//verify-otp
export 'auth/verify_otp_request.dart';
export 'auth/verify_otp_response.dart';
export 'auth/verify_pin_response.dart';
export 'login_response.dart';
