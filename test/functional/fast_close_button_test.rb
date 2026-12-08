# frozen_string_literal: true

require File.expand_path("../../../../test/test_helper", __dir__)

class FastCloseButtonTest < Redmine::ControllerTest
  tests IssuesController

  def setup
    super
    @request.session[:user_id] = 2
  end

  def test_button_is_shown_to_user_allowed_to_edit_issue
    get :show, params: { id: 1 }

    assert_response :success
    assert_select "#fast-close-hook", 1
  end

  def test_button_is_hidden_without_edit_issues_permission
    Role.find(1).remove_permission!(:edit_issues)

    get :show, params: { id: 1 }

    assert_response :success
    assert_select "#fast-close-hook", 0
  end
end
