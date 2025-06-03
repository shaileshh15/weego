import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../domain.dart';

part 'load_initial_resource_with_string_use_case.freezed.dart';

@Injectable()
class LoadInitialResourceWithStringUseCase
    extends BaseSyncUseCase<LoadInitialResourceWithStringInput, LoadInitialResourceWithStringOutput> {
  const LoadInitialResourceWithStringUseCase();

  @protected
  @override
  LoadInitialResourceWithStringOutput buildUseCase(LoadInitialResourceWithStringInput input) {
    //const String initialRoutes = AppGetXRoute.dashboard;
    const String initialRoutes = "/";//AppRoute.dashboard;
    return const LoadInitialResourceWithStringOutput(initialRoutes: initialRoutes);
  }
}

@freezed
abstract class LoadInitialResourceWithStringInput extends BaseInput with _$LoadInitialResourceWithStringInput {
  const LoadInitialResourceWithStringInput._();
  const factory LoadInitialResourceWithStringInput() = _LoadInitialResourceWithStringInput;
}

@freezed
abstract class LoadInitialResourceWithStringOutput extends BaseOutput with _$LoadInitialResourceWithStringOutput {
  const LoadInitialResourceWithStringOutput._();

  const factory LoadInitialResourceWithStringOutput({
    @Default("/") String initialRoutes,
  }) = _LoadInitialResourceWithStringOutput;
}