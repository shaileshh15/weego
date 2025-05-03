import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'rides_event.dart';
part 'rides_state.dart';
part 'rides_bloc.freezed.dart';

@Injectable()
class RidesBloc extends Bloc<RidesEvent, RidesState> {
  RidesBloc() : super(const RidesState.initial()) {
    on<RidesEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
