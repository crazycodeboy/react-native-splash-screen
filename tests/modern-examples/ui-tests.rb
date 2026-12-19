# Appended to the disposable Podfile only. Reuse CocoaPods' Xcodeproj.
post_integrate do
  project = Xcodeproj::Project.open('HelloWorld.xcodeproj')
  app = project.targets.find { |target| target.name == 'HelloWorld' }
  %w[Repeat.storyboard Dual.storyboard Dual.xib].each do |resource|
    app.resources_build_phase.add_file_reference(project.main_group.new_file(resource))
  end
  app.source_build_phase.add_file_reference(project.main_group.new_file('OverlayChecks.m'))
  tests = project.new_target(:ui_test_bundle, 'LaunchTests', :ios, '15.1')
  tests.add_dependency(app)
  tests.add_file_references([project.main_group.new_file('LaunchTests.swift')])
  tests.build_configurations.each do |config|
    config.build_settings.update(
      'TEST_TARGET_NAME' => app.name,
      'PRODUCT_NAME' => '$(TARGET_NAME)',
      'PRODUCT_BUNDLE_IDENTIFIER' => 'org.devio.rnss.LaunchTests',
      'SWIFT_VERSION' => '5.0',
      'GENERATE_INFOPLIST_FILE' => 'YES'
    )
  end
  project.save
  scheme = Xcodeproj::XCScheme.new
  scheme.configure_with_targets(app, tests, launch_target: true)
  scheme.save_as(project.path, 'LaunchTests')
end
