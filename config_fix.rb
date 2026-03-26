require 'xcodeproj'

project_path = 'PsiManager.xcodeproj'
project = Xcodeproj::Project.open(project_path)

project.targets.each do |target|
  target.build_configurations.each do |config|
    config.build_settings['INFOPLIST_KEY_UILaunchScreen_Generation'] = 'YES'
    config.build_settings['INFOPLIST_KEY_NSCalendarsFullAccessUsageDescription'] = 'O PsiManager usará o calendário para agendar as sessões de seus pacientes automaticamente.'
    config.build_settings['INFOPLIST_KEY_NSCalendarsWriteOnlyAccessUsageDescription'] = 'O PsiManager precisa adicionar eventos no seu calendário.'
    config.build_settings['INFOPLIST_KEY_NSFaceIDUsageDescription'] = 'Usamos o FaceID para manter a privacidade dos prontuários clínicos dos seus pacientes.'
  end
end

project.save
puts "Project build settings configured correctly!"
