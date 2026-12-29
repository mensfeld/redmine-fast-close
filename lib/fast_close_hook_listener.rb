# frozen_string_literal: true

# Hook listener that injects the fast-close button partial into the issue detail view.
# Renders the button inside the issue details, at the bottom of the attributes;
# JavaScript then relocates it into the Previous/Next box.
class FastCloseHookListener < Redmine::Hook::ViewListener
  render_on :view_issues_show_details_bottom,
    partial: "hooks/fast_close_button"
end
