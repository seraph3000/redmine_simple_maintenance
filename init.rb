# frozen_string_literal: true

Redmine::Plugin.register :redmine_simple_maintenance do
  name 'Simple Maintenance'
  author 'seraph3000'
  url 'https://github.com/seraph3000/redmine_simple_maintenance'
  description 'A simple, Deface-free maintenance mode plugin for Redmine 6.x.'
  version '0.1.2'
  
  menu :admin_menu, :redmine_simple_maintenance,
       { :controller => 'settings', :action => 'plugin', :id => 'redmine_simple_maintenance' },
       :caption => 'Maintenance Mode',
       :param => :id,
       :html => { :class => 'icon icon-maintenance-mode' }
       

  settings :default => {
    'maintenance_active' => false,
    'maintenance_message' => 'Currently under system maintenance.',
    'banner_message' => 'Under Maintenance',
    'maintenance_schedule' => false,
    'schedule_start' => (Time.now + 3600).strftime('%Y-%m-%d %H:%M'),
    'schedule_end' => (Time.now + 7200).strftime('%Y-%m-%d %H:%M'),
    'allowed_login_users' => 'admin'
  }, :partial => 'settings/maintenance_settings'

end

# Load the plugin logic file
require_relative 'after_init.rb'
