const workspaceSkeleton = '''<?xml version="1.0" encoding="UTF-8"?>
<project>
  $runManagerSkeleton
</project>''';

const runManagerSkeleton = '''<component name="RunManager"/>''';

const runAdminConfigSkeletonXml =
'''<configuration name="Debug develop" type="FlutterRunConfigurationType" factoryName="Flutter">
  <option name="additionalArgs" value="" />
  <option name="buildFlavor" value="develop" />
  <option name="filePath" value="\$PROJECT_DIR\$/admin/lib/main.dart" />
  <method v="2" />
</configuration>''';

const runDriverConfigSkeletonXml =
'''<configuration name="Debug develop" type="FlutterRunConfigurationType" factoryName="Flutter">
  <option name="additionalArgs" value="" />
  <option name="buildFlavor" value="develop" />
  <option name="filePath" value="\$PROJECT_DIR\$/driver/lib/main.dart" />
  <method v="2" />
</configuration>''';
const runParentConfigSkeletonXml =
'''<configuration name="Debug develop" type="FlutterRunConfigurationType" factoryName="Flutter">
  <option name="additionalArgs" value="" />
  <option name="buildFlavor" value="develop" />
  <option name="filePath" value="\$PROJECT_DIR\$/parent/lib/main.dart" />
  <method v="2" />
</configuration>''';

const makeConfigSkeletonXml =
'''<configuration name="Make Sync" type="MAKEFILE_TARGET_RUN_CONFIGURATION" factoryName="Makefile">
  <makefile filename="\$PROJECT_DIR\$/makefile" target="sync" workingDirectory="" arguments="">
  <envs />
  </makefile>
  <method v="2" />
</configuration>''';
