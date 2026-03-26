require 'xcodeproj'

project_path = 'PsiManager.xcodeproj'
project = Xcodeproj::Project.open(project_path)

project.build_configurations.each do |config|
  config.build_settings['SDKROOT'] = 'iphoneos'
  config.build_settings['SUPPORTED_PLATFORMS'] = 'iphoneos iphonesimulator'
  config.build_settings['TARGETED_DEVICE_FAMILY'] = '1'
end

project.targets.each do |target|
  target.build_configurations.each do |config|
    config.build_settings['SDKROOT'] = 'iphoneos'
    config.build_settings['SUPPORTED_PLATFORMS'] = 'iphoneos iphonesimulator'
    config.build_settings['TARGETED_DEVICE_FAMILY'] = '1'
  end
end

project.save
puts "Project target updated to iOS successfully!"
