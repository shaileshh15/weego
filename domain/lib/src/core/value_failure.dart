import 'package:freezed_annotation/freezed_annotation.dart';

part 'value_failure.freezed.dart';

@freezed
sealed class ValueFailure<T> with _$ValueFailure<T> {
  const factory ValueFailure.empty({
    required T failedValue,
  }) = _Empty<T>;
  const factory ValueFailure.invalid({
    required T failedValue,
  }) = _Invalid<T>;
  // Add these methods manually
  // R map<R>({
  //   required R Function(_Empty<T>) empty,
  //   required R Function(_Invalid<T>) invalid,
  // }) {
  //   final self = this;
  //   if (self is _Empty<T>) return empty(self);
  //   if (self is _Invalid<T>) return invalid(self);
  //   throw AssertionError('Unknown instance of ValueFailure: $this');
  // }
  //
  // R maybeMap<R>({
  //   R Function(_Empty<T>)? empty,
  //   R Function(_Invalid<T>)? invalid,
  //   required R Function() orElse,
  // }) {
  //   final self = this;
  //   if (self is _Empty<T> && empty != null) return empty(self);
  //   if (self is _Invalid<T> && invalid != null) return invalid(self);
  //   return orElse();
  // }
}
