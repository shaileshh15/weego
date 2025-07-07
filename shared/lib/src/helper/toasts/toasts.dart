

import 'package:flutter/material.dart';
import 'package:resources/resources.dart';
import 'package:toastification/toastification.dart';

void errorToast(BuildContext context, {String? errorTitle, String? errorDescription}) {
  toastification.show(
    context: context,
    type: ToastificationType.error,
    style: ToastificationStyle.flatColored,
    title: Text(errorTitle ?? S.current.unknownException(0)),
    description: Text(errorDescription ?? S.current.genericError),
    alignment: Alignment.topRight,
    autoCloseDuration: const Duration(seconds: 5),
    borderRadius: BorderRadius.circular(12.0),
    animationBuilder: (context, animation, alignment, child) {
      return ScaleTransition(scale: animation, child: child);
    },
  );
}

void successToast(BuildContext context, {String? title, String? description}) {
  toastification.show(
    context: context,
    type: ToastificationType.success,
    style: ToastificationStyle.flatColored,
    title: Text(title ?? ""),
    description: Text(description ?? ""),
    alignment: Alignment.topRight,
    autoCloseDuration: const Duration(seconds: 5),
    borderRadius: BorderRadius.circular(12.0),
  );
}


void infoToast(BuildContext context, {String? title, String? description}) {
  toastification.show(
    context: context,
    showProgressBar: false,
    type: ToastificationType.info,
    style: ToastificationStyle.simple,
    title: Text(title ?? ""),
    description: Text(description ?? ""),
    alignment: Alignment.topRight,
    autoCloseDuration: const Duration(seconds: 2),
    borderRadius: BorderRadius.circular(12.0),
  );
}