# frozen_string_literal: true

module SimpleMaintenance
  def self.included(base)
    base.class_eval do
      before_action :check_simple_maintenance
    end
  end

  private

  def check_simple_maintenance
    if controller_name == 'settings' && params[:id] == 'redmine_simple_maintenance'
        return true
    end
    # Skip for login screen and similar actions
    actions_to_skip = ['login', 'logout', 'lost_password']
    if controller_name == 'account' && actions_to_skip.include?(action_name)
        return true
    end
    # Load settings from the database
    settings = Setting.plugin_redmine_simple_maintenance
    # Consider maintenance mode to be ON if manually enabled or during the scheduled period
    is_maintenance_on = (settings['maintenance_active'] == '1') || is_now_scheduled_maintenance?(settings)

    # If maintenance mode is active, display the dedicated maintenance screen
    if is_maintenance_on && !User.current.admin?
        render 'maintenance/index', :layout => false, :status => 503, :locals => { :message => settings['maintenance_message'] }
    end
  end

  def is_now_scheduled_maintenance?(settings)
    # Return false if the schedule is disabled
    return false unless settings['maintenance_schedule'] == '1'
    
    start_str = settings['schedule_start']
    end_str = settings['schedule_end']

    # Check if the date/time format is correct
    datetime_regex = /^\d{4}-\d{2}-\d{2} \d{2}:\d{2}$/
    return false unless start_str.to_s.match?(datetime_regex) && end_str.to_s.match?(datetime_regex)

    # Check if the current time is within the specified period
    now = Time.zone.now
    start_time = Time.zone.parse(start_str)
    end_time = Time.zone.parse(end_str)
    
    now.between?(start_time, end_time)
  rescue
    # Return false if an error occurs during date/time conversion
    false
  end
end