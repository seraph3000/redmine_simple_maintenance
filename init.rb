# frozen_string_literal: true

Redmine::Plugin.register :redmine_simple_maintenance do
  name 'Simple Maintenance'
  author 'seraph3000'
  description 'A simple, Deface-free maintenance mode plugin.'
  version '0.1.0'
  
  menu :admin_menu, :redmine_simple_maintenance,
       { :controller => 'settings', :action => 'plugin', :id => 'redmine_simple_maintenance' },
       :caption => 'Maintenance Mode',
       :param => :id,
       :html => { :class => 'icon icon-maintenance-mode' }
       

  settings :default => {
    'maintenance_active' => false,
    'maintenance_message' => 'Currently under system maintenance.',
    'banner_message' => 'Under Maintenance',
    'maintenance_schedule' => false, # ← スケジュール有効/無効
    'schedule_start' => (Time.now + 3600).strftime('%Y-%m-%d %H:%M'), # ← 開始時刻
    'schedule_end' => (Time.now + 7200).strftime('%Y-%m-%d %H:%M')   # ← 終了時刻
  }, :partial => 'settings/maintenance_settings'

end

# Load the plugin logic file
require_relative 'after_init.rb'
