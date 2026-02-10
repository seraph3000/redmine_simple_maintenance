# frozen_string_literal: true

class SimpleMaintenanceHooks < Redmine::Hook::ViewListener
# Hook to insert content at the top of <body> on all pages
  def view_layouts_base_body_top(context)
    settings = Setting.plugin_redmine_simple_maintenance
    # is_maintenance_on = settings['maintenance_active'] == '1'
    # 手動ON、またはスケジュール期間中であればメンテナンスモードと判断
    is_maintenance_on = (settings['maintenance_active'] == '1') || is_now_scheduled_maintenance?(settings)


    # Display the banner only when maintenance is ON
    if is_maintenance_on
      banner_text = settings['banner_message']
      javascript_tag("document.body.classList.add('maintenance-active');") +
      stylesheet_link_tag('maintenance_banner.css', :plugin => 'redmine_simple_maintenance') +
    # HTML for the banner
      content_tag(:div, textilizable(banner_text), :class => 'maintenance-banner')
    end
  end
  
  # 全ページで CSS を読み込む（管理メニューアイコン用）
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