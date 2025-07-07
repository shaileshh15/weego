import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

@Injectable()
class ExceptionMessageMapper with LogMixin {
  const ExceptionMessageMapper();

  String map(AppException appException) {
    return switch (appException.appExceptionType) {
      AppExceptionType.remote => switch (
            (appException as RemoteException).kind) {
          RemoteExceptionKind.badCertificate =>
            S.current.unknownException('UE-01'),
          RemoteExceptionKind.noInternet => S.current.noInternetException,
          RemoteExceptionKind.network => S.current.canNotConnectToHost,
          RemoteExceptionKind.serverDefined =>
            allErrorMessages(appException.serverError) ??
                appException.generalServerMessage ??
                S.current.unknownException('UE-02'),
          RemoteExceptionKind.serverUndefined =>
            appException.generalServerMessage ??
                S.current.unknownException('UE-03'),
          RemoteExceptionKind.timeout => S.current.timeoutException,
          RemoteExceptionKind.cancellation =>
            S.current.unknownException('UE-04'),
          RemoteExceptionKind.unknown => S.current.unknownException('UE-05'),
          RemoteExceptionKind.refreshTokenFailed => S.current.tokenExpired,
          RemoteExceptionKind.decodeError =>
            S.current.unknownException('UE-06'),
        },
      AppExceptionType.parse => S.current.unknownException('UE-10'),
      AppExceptionType.uncaught => S.current.unknownException('UE-00'),
      AppExceptionType.validation => switch (
            (appException as ValidationException).kind) {
          ValidationExceptionKind.emptyEmail => S.current.emptyEmail,
          ValidationExceptionKind.invalidEmail => S.current.invalidEmail,
          ValidationExceptionKind.invalidPassword => S.current.invalidPassword,
          ValidationExceptionKind.invalidUserName => S.current.invalidUserName,
          ValidationExceptionKind.invalidPhoneNumber =>
            S.current.invalidPhoneNumber,
          ValidationExceptionKind.invalidDateTime => S.current.invalidDateTime,
          ValidationExceptionKind.passwordsAreNotMatch =>
            S.current.passwordsAreNotMatch,
          // TODO: Handle this case.
          ValidationExceptionKind.emptyPassword => throw UnimplementedError(),
          // TODO: Handle this case.
          ValidationExceptionKind.emptyName => throw UnimplementedError(),
          // TODO: Handle this case.
          ValidationExceptionKind.invalidEmailOrPhone =>
            throw UnimplementedError(),
          // TODO: Handle this case.
          ValidationExceptionKind.invalidOtp => throw UnimplementedError(),
          // TODO: Handle this case.
          ValidationExceptionKind.invalidVerificationCode =>
            throw UnimplementedError(),
          // TODO: Handle this case.
          ValidationExceptionKind.invalidProfile => throw UnimplementedError(),
        },
      AppExceptionType.remoteConfig => S.current.unknownException('UE-100'),
      // TODO: Handle this case.
      AppExceptionType.firebase => throw UnimplementedError(),
      AppExceptionType.stream => throw UnimplementedError(),
    };
  }

  ServerError? getErrorMap(AppException appException) {
    switch (appException.appExceptionType) {
      case AppExceptionType.remote:
        final remoteException = appException as RemoteException;
        switch (remoteException.kind) {
          case RemoteExceptionKind.serverDefined:
            return remoteException.serverError;
          default:
            return null;
        }
      default:
        return null;
    }
  }

// Get all error messages as a single string
  String? allErrorMessages(ServerError? error) {
    if (error?.errorArray == null || error?.errorArray?.isEmpty == true) {
      return null;
    }

    final errorData = error?.errorArray;
    if (errorData is Map) {
      final buffer = StringBuffer();
      errorData?.forEach((field, messages) {
        if (messages is List) {
          buffer.writeln('$field:');
          for (var message in messages) {
            buffer.writeln('  - $message');
          }
        } else if (messages is String) {
          buffer.writeln(messages);
        } else if (messages is Map) {
          messages.forEach((subField, subMessages) {
            buffer.writeln('  $subField:');
            if (subMessages is List) {
              for (var message in subMessages) {
                buffer.writeln('    - $message');
              }
            } else {
              buffer.writeln('    - $subMessages');
            }
          });
        }
      });

      return buffer.toString().isNotEmpty
          ? buffer.toString()
          : error?.generalMessage ?? "";
    }

    return error?.generalMessage ?? "";
  }
}

// Get all error messages as a single string
// String? allErrorMessages(ServerError? error) {
//   if (error?.errorArray == null || error?.errorArray?.isEmpty == true) {
//     return null;
//   }
//   if (error?.errorArray is Map<String, dynamic>) {
//     return error?.generalMessage ?? "";
//   }
//   if (error?.errorArray is Map<String, List<String>>) {
//     final buffer = StringBuffer();
//     error?.errorArray!.forEach((field, messages) {
//       buffer.writeln('$field:');
//       for (var message in messages) {
//         buffer.writeln('  - $message');
//       }
//     });
//     return buffer.toString();
//   }
//   return null;
// }
