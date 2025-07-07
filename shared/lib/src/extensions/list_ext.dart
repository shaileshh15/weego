


// Extension for List to provide distinct operations
extension ListDistinctExtension<T> on List<T> {
  /// Returns a new list with distinct elements
  /// Works with primitive types and objects with proper equals/hashCode implementation
  List<T> distinct() {
    return toSet().toList();
  }

  /// Returns a new list with distinct elements based on a key selector
  /// The keySelector function extracts the comparison key from each element
  List<T> distinctBy<K>(K Function(T) keySelector) {
    final seen = <K>{};
    return where((element) => seen.add(keySelector(element))).toList();
  }

  /// Returns a new list with distinct elements based on multiple key selectors
  /// Useful when you need to check uniqueness across multiple fields
  List<T> distinctByMultiple(List<dynamic> Function(T) keySelector) {
    final seen = <String>{};
    return where((element) {
      final keys = keySelector(element);
      final keyString = keys.join('|'); // Create composite key
      return seen.add(keyString);
    }).toList();
  }

  /// Returns a new list with distinct elements using a custom comparison function
  /// The comparison function should return true if two elements are considered equal
  List<T> distinctByComparison(bool Function(T, T) isEqual) {
    final result = <T>[];
    for (final element in this) {
      if (!result.any((existing) => isEqual(existing, element))) {
        result.add(element);
      }
    }
    return result;
  }

  /// Returns a new list with distinct elements, keeping the last occurrence instead of first
  List<T> distinctByLast<K>(K Function(T) keySelector) {
    final map = <K, T>{};
    for (final element in this) {
      map[keySelector(element)] = element;
    }
    return map.values.toList();
  }
}