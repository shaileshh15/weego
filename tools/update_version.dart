import 'dart:io';

void main(List<String> arguments) {
  if (arguments.isEmpty) {
    print('Please provide an app name (driver or parent)');
    exit(1);
  }

  final appName = arguments[0];
  if (appName != 'driver' && appName != 'parent') {
    print('App name must be either "driver" or "parent"');
    exit(1);
  }

  final pubspecPath = '$appName/pubspec.yaml';
  final pubspec = File(pubspecPath);

  if (!pubspec.existsSync()) {
    print('Cannot find pubspec.yaml for $appName app');
    exit(1);
  }

  // Read the current pubspec content
  final content = pubspec.readAsStringSync();

  // Parse the version
  final versionRegex = RegExp(r'version: (\d+)\.(\d+)\.(\d+)\+(\d+)');
  final match = versionRegex.firstMatch(content);

  if (match == null) {
    print('Cannot find version in pubspec.yaml');
    exit(1);
  }

  // Extract version components
  final major = int.parse(match.group(1)!);
  final minor = int.parse(match.group(2)!);
  final patch = int.parse(match.group(3)!);
  final build = int.parse(match.group(4)!);

  // Show current version
  print('Current version: $major.$minor.$patch+$build');

  String? option;

  // Check if version type is provided as second argument
  if (arguments.length >= 2) {
    switch (arguments[1].toLowerCase()) {
      case 'major':
        option = '1';
        break;
      case 'minor':
        option = '2';
        break;
      case 'patch':
        option = '3';
        break;
      case 'build':
        option = '4';
        break;
    }
  }

  // If no valid option from arguments, try to get from stdin
  if (option == null) {
    print('What type of update?');
    print('1. Major (${major + 1}.0.0+${build + 1})');
    print('2. Minor ($major.${minor + 1}.0+${build + 1})');
    print('3. Patch ($major.$minor.${patch + 1}+${build + 1})');
    print('4. Build only ($major.$minor.$patch+${build + 1})');

    try {
      option = stdin.readLineSync();
      if (option == null || option.isEmpty) {
        print('No input received, defaulting to patch version update.');
        option = '3';  // Default to patch update
      }
    } catch (e) {
      print('Error reading input: $e');
      print('Defaulting to patch version update.');
      option = '3';  // Default to patch update
    }
  }

  String newVersion;
  switch (option) {
    case '1':
      newVersion = '${major + 1}.0.0+${build + 1}';
      print('Selected: Major update');
      break;
    case '2':
      newVersion = '$major.${minor + 1}.0+${build + 1}';
      print('Selected: Minor update');
      break;
    case '3':
      newVersion = '$major.$minor.${patch + 1}+${build + 1}';
      print('Selected: Patch update');
      break;
    case '4':
    default:
      newVersion = '$major.$minor.$patch+${build + 1}';
      print('Selected: Build update');
      break;
  }

  // Update the pubspec
  final newContent = content.replaceFirst(
      versionRegex,
      'version: $newVersion'
  );

  try {
    pubspec.writeAsStringSync(newContent);
    print('Updated $appName version to $newVersion');
  } catch (e) {
    print('Error writing to pubspec.yaml: $e');
    exit(1);
  }
}