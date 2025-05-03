import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:domain/domain.dart';
import "package:freezed_annotation/freezed_annotation.dart";
import 'package:injectable/injectable.dart';
import 'package:phone_form_field/phone_form_field.dart';

part 'parent_event.dart';

part 'parent_state.dart';

part 'parent_bloc.freezed.dart';

@Injectable()
class ParentBloc extends Bloc<ParentEvent, ParentState> {
  ParentBloc({required Parents parent}) : super(ParentState.initial(parent)) {
    on<_FirstNameChanged>(_onFirstNameChanged);
    on<_LastNameChanged>(_onLastNameChanged);
    on<_PhoneNumberChanged>(_onPhoneNumberChanged);
    on<_EmailChanged>(_onEmailChanged);
    on<_RelationshipChanged>(_onRelationshipChanged);
  }

  void _onFirstNameChanged(
      _FirstNameChanged event,
    Emitter<ParentState> emit,
  ) {
    emit(state.copyWith(
      parentInfo: state.parentInfo.copyWith(firstName: event.value),
    ));
  }
  void _onLastNameChanged(
      _LastNameChanged event,
      Emitter<ParentState> emit,
      ) {
    emit(state.copyWith(
      parentInfo: state.parentInfo.copyWith(lastName: event.value),
    ));
  }

  void _onPhoneNumberChanged(
    _PhoneNumberChanged event,
    Emitter<ParentState> emit,
  ) {
    emit(state.copyWith(
      parentInfo:
          state.parentInfo.copyWith(phoneNumber: event.value?.nsn ?? ""),
    ));
  }

  void _onEmailChanged(
    _EmailChanged event,
    Emitter<ParentState> emit,
  ) {
    emit(state.copyWith(
      parentInfo: state.parentInfo.copyWith(email: event.value),
    ));
  }

  _onRelationshipChanged(
      _RelationshipChanged event, Emitter<ParentState> emit) {
    emit(state.copyWith(
      parentInfo: state.parentInfo.copyWith(relationship: event.value),
    ));
  }
}
