# frozen_string_literal: true

class SimpleMaintenanceHooks < Redmine::Hook::ViewListener
  # Hook to insert content at the top of <body> on all pages
  def view_layouts_base_body_top(context)
    settings = Setting.plugin_redmine_simple_maintenance
    is_maintenance_on = (settings['maintenance_active'] == '1') || is_now_scheduled_maintenance?(settings)

    return unless is_maintenance_on

    output = ''
    banner_text = settings['banner_message']
    
    # Add maintenance-active class and banner
    output += javascript_tag("document.body.classList.add('maintenance-active');")
    output += content_tag(:div, textilizable(banner_text), :class => 'maintenance-banner')
    
    output.html_safe
  end
  
  # Load CSS on all pages (for admin menu icon + maintenance styles)
  def view_layouts_base_html_head(context = {})
    "\n<!-- [simple maintenance plugin] -->\n" +
    stylesheet_link_tag('redmine_simple_maintenance.css', plugin: 'redmine_simple_maintenance')
  end

  private

  def is_now_scheduled_maintenance?(settings)
    return false unless settings['maintenance_schedule'] == '1'
    
    start_str = settings['schedule_start']
    end_str = settings['schedule_end']

    datetime_regex = /^\d{4}-\d{2}-\d{2} \d{2}:\d{2}$/
    return false unless start_str.to_s.match?(datetime_regex) && end_str.to_s.match?(datetime_regex)

    now = Time.zone.now
    start_time = Time.zone.parse(start_str)
    end_time = Time.zone.parse(end_str)
    
    now.between?(start_time, end_time)
  rescue
    false
  end
end