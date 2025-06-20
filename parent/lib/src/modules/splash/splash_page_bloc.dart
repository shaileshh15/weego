import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';

part 'splash_page_event.dart';
part 'splash_page_state.dart';

@injectable
class SplashPageBloc extends Bloc<SplashPageEvent, SplashPageState> {
  SplashPageBloc() : super(SplashPageInitial()) {
    on<SplashPageEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
