# Adds the Live Activity widget extension to the generated Xcode project. Run on
# CI after `pod install`; safe to run twice.
require "xcodeproj"

project = Xcodeproj::Project.open("ios/Runner.xcodeproj")
exit 0 if project.targets.any? { |t| t.name == "LiveActivity" }

app = project.targets.find { |t| t.name == "Runner" }
ext = project.new_target(:app_extension, "LiveActivity", :ios, "16.2")

group = project.main_group.new_group("LiveActivity", "LiveActivity")
shared = group.new_reference("TimerAttributes.swift")
ext.add_file_references([shared, group.new_reference("LiveActivityWidget.swift")])
group.new_reference("Info.plist")

channel = project.main_group["Runner"].new_reference("LiveActivityChannel.swift")
app.add_file_references([shared, channel])

ext.build_configurations.each do |c|
  c.build_settings.merge!(
    "PRODUCT_NAME" => "LiveActivity",
    "PRODUCT_BUNDLE_IDENTIFIER" => "#{ENV.fetch('BUNDLE_ID')}.LiveActivity",
    "INFOPLIST_FILE" => "LiveActivity/Info.plist",
    "IPHONEOS_DEPLOYMENT_TARGET" => "16.2",
    "SWIFT_VERSION" => "5.0",
    "TARGETED_DEVICE_FAMILY" => "1,2",
    "SKIP_INSTALL" => "YES",
    # An extension must carry the same version and build number as its app.
    "MARKETING_VERSION" => ENV.fetch("APP_VERSION"),
    "CURRENT_PROJECT_VERSION" => ENV.fetch("GITHUB_RUN_NUMBER"),
  )
end

app.add_dependency(ext)
embed = app.new_copy_files_build_phase("Embed Foundation Extensions")
embed.symbol_dst_subfolder_spec = :plug_ins
file = embed.add_file_reference(ext.product_reference)
file.settings = { "ATTRIBUTES" => ["RemoveHeadersOnCopy"] }
# Before Flutter's "Thin Binary" script, or Xcode reports a dependency cycle.
thin = app.build_phases.index { |p| p.respond_to?(:name) && p.name == "Thin Binary" }
if thin
  app.build_phases.delete(embed)
  app.build_phases.insert(thin, embed)
end
project.save
