import 'package:shared/shared.dart';

class CustomFirebaseException extends AppException {
  CustomFirebaseException(
      {required this.kind, this.rootException, this.errorMessage})
      : super(AppExceptionType.firebase);

  final CustomFirebaseExceptionKind kind;
  final String? errorMessage;

  //final FirebaseAuthException kind;
  final Object? rootException;
}

enum CustomFirebaseExceptionKind {
  emailAlreadyExists,
  wrongPassword,
  invalidEmail,
  userNotFound,
  userDisabled,
  operationNotAllowed,
  tooManyRequests,
  undefined,
}
