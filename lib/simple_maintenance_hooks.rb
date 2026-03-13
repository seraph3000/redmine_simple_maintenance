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
    
    # Login page: disable login button for non-admin users
    controller = context[:controller]
    if controller.controller_name == 'account' && controller.action_name == 'login'
      output += login_button_control_script(settings['allowed_login_users'])
    end
    
    output.html_safe
  end
  
  # Load CSS on all pages (for admin menu icon + maintenance styles)
  def view_layouts_base_html_head(context = {})
    "\n<!-- [simple maintenance plugin] -->\n" +
    stylesheet_link_tag('redmine_simple_maintenance.css', plugin: 'redmine_simple_maintenance')
  end

  private

  def login_button_control_script(allowed_users)
    # カンマ区切りでユーザー名リストを作成
    users_list = allowed_users.to_s.split(',').map { |u| u.strip.downcase }.reject(&:empty?)
    
    # 未設定または空の場合は 'admin' をデフォルトとする
    users_list = ['admin'] if users_list.empty?
    
    users_json = users_list.to_json
    
    javascript_tag(<<~JS)
      document.addEventListener('DOMContentLoaded', function() {
        var loginForm = document.getElementById('login-form');
        if (!loginForm) return;
        
        var loginIdField = document.getElementById('username');
        var submitBtn = loginForm.querySelector('input[type="submit"]');
        if (!loginIdField || !submitBtn) return;
        
        var allowedUsers = #{users_json};
        
        // Disable submit button initially
        submitBtn.disabled = true;
        
        // Monitor input and enable only for allowed users
        function checkUsername() {
          var username = loginIdField.value.toLowerCase().trim();
          submitBtn.disabled = (allowedUsers.indexOf(username) === -1);
        }
        
        loginIdField.addEventListener('input', checkUsername);
        loginIdField.addEventListener('change', checkUsername);
        
        // Also check on page load (in case of autofill)
        checkUsername();
      });
    JS
  end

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