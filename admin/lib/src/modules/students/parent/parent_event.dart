part of 'parent_bloc.dart';

@freezed
sealed class ParentEvent with _$ParentEvent {
  const factory ParentEvent.relationshipChanged(Relationship value) = _RelationshipChanged;
  const factory ParentEvent.firstNameChanged(String value) = _FirstNameChanged;
  const factory ParentEvent.lastNameChanged(String value) = _LastNameChanged;
  const factory ParentEvent.phoneNumberChanged(PhoneNumber? value) = _PhoneNumberChanged;
  const factory ParentEvent.emailChanged(String value) = _EmailChanged;
}
