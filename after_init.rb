require_relative 'lib/simple_maintenance'
require_relative 'lib/simple_maintenance_hooks'

# Apply the functionality to the controller after Redmine is initialized
ApplicationController.send(:include, SimpleMaintenance)


