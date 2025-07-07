import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'grade_drop_down_event.dart';
part 'grade_drop_down_state.dart';
part 'grade_drop_down_bloc.freezed.dart';

class GradeDropDownBloc extends Bloc<GradeDropDownEvent, GradeDropDownState> {
  GradeDropDownBloc() : super(const GradeDropDownState.initial()) {
    on<GradeDropDownEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
