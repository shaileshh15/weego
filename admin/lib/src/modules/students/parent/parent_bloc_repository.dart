



// Multi-Bloc Provider Repository
import 'package:admin/src/modules/students/parent/parent_bloc.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@Injectable()
class ParentBlocRepository {
  final Map<int, ParentBloc> _blocs = {};

  ParentBloc getOrCreate(Parents parent) {
    if (!_blocs.containsKey(parent.id)) {
      _blocs[parent.id] = ParentBloc(parent: parent.extractNamesFromFullName());
    }
    return _blocs[parent.id]!;
  }

  void dispose(String id) {
    if (_blocs.containsKey(id)) {
      _blocs[id]!.close();
      _blocs.remove(id);
    }
  }

  void disposeAll() {
    for (final bloc in _blocs.values) {
      bloc.close();
    }
    _blocs.clear();
  }
}