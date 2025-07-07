import 'package:shared/shared.dart';

import '../../../../domain.dart';

abstract class BaseLoadMoreUseCase<Input extends BaseInput, Output>
    extends BaseUseCase<Input, Future<PagedList<Output>>> {
  BaseLoadMoreUseCase(this.initPage)  : _output = LoadMoreOutput<Output>(data: <Output>[]),
        _oldOutput = LoadMoreOutput<Output>(data: <Output>[]);

  // final int initSkip;
  final int initPage;
  // final int initOffset;

  LoadMoreOutput<Output> _output;
  LoadMoreOutput<Output> _oldOutput;

  // int get skip => _output.skip;

  int get page => _output.currentPage;

  // int get offset => _output.offset;

  Future<LoadMoreOutput<Output>> execute(
      Input input, bool isInitialLoad) async {
    try {
      if (isInitialLoad) {
        _output = LoadMoreOutput<Output>(data: <Output>[]);
      }
      if (LogConfig.enableLogUseCaseInput) {
        logD(
          'LoadMoreUseCase Input: $input, skip: $page',
        );
      }
      final pagedList = await buildUseCase(input);

      final newOutput = _oldOutput.copyWith(
        data: pagedList.data,
        otherData: pagedList.otherData,
        currentPage: isInitialLoad
            ? initPage + (pagedList.data.isNotEmpty ? 1 : 0)
            : _oldOutput.currentPage + (pagedList.data.isNotEmpty ? 1 : 0),
        // offset: isInitialLoad
        //     ? (initOffset + pagedList.data.length)
        //     : _oldOutput.offset + pagedList.data.length,
        // skip: isInitialLoad
        //     ? initSkip + PagingConstants.itemsPerPage
        //     : _oldOutput.skip +
        //         (pagedList.data.isNotEmpty ? PagingConstants.itemsPerPage : 0),
        isLastPage: pagedList.isLastPage,
        isRefreshSuccess: isInitialLoad,
      );

      _output = newOutput;
      _oldOutput = newOutput;
      if (LogConfig.enableLogUseCaseOutput) {
        // logD(
        //   'LoadMoreUseCase Output:  inputPage: $skip', //pagedList: $pagedList, newOutput: $newOutput
        // );
      }

      return newOutput;
    } catch (e) {
      if (LogConfig.enableLogUseCaseError) {
        logE('FutureUseCase Error: $e');
      }
      _output = _oldOutput;

      throw e is AppException ? e : AppUncaughtException(e);
    }
  }
}
