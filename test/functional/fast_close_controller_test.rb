# frozen_string_literal: true

require File.expand_path("../../../../test/test_helper", __dir__)

class FastCloseControllerTest < Redmine::ControllerTest
  fixtures :projects, :users, :roles, :members, :member_roles, :enabled_modules,
    :trackers, :projects_trackers, :issue_statuses, :issue_categories, :issues,
    :workflows, :enumerations

  def setup
    super
    @issue = Issue.find(1)
    @request.session[:user_id] = 2
  end

  def test_close_closes_issue
    post :close, params: { id: @issue.id }

    assert_redirected_to "/issues/#{@issue.id}"
    assert_predicate @issue.reload, :closed?
  end

  def test_close_is_denied_when_issue_is_not_visible
    Role.find(1).update!(issues_visibility: "own")
    @issue.update_columns(author_id: 3, assigned_to_id: nil)

    post :close, params: { id: @issue.id }

    assert_not_predicate @issue.reload, :closed?
    assert_response :forbidden
  end

  def test_close_is_denied_in_closed_project
    @issue.project.update_column(:status, Project::STATUS_CLOSED)

    post :close, params: { id: @issue.id }

    assert_not_predicate @issue.reload, :closed?
    assert_response :forbidden
  end

  def test_close_is_denied_for_admin_in_archived_project
    @issue.project.update_column(:status, Project::STATUS_ARCHIVED)
    @request.session[:user_id] = 1

    post :close, params: { id: @issue.id }

    assert_not_predicate @issue.reload, :closed?
    assert_response :forbidden
  end

  def test_close_is_denied_when_issue_tracking_is_disabled
    project = @issue.project
    project.enabled_module_names = project.enabled_module_names - ["issue_tracking"]

    post :close, params: { id: @issue.id }

    assert_not_predicate @issue.reload, :closed?
    assert_response :forbidden
  end

  def test_close_is_denied_without_edit_issues_permission
    Role.find(1).remove_permission!(:edit_issues)

    post :close, params: { id: @issue.id }

    assert_not_predicate @issue.reload, :closed?
    assert_response :forbidden
  end

  def test_close_closes_own_issue_with_edit_own_issues_permission
    role = Role.find(1)
    role.remove_permission!(:edit_issues)
    role.add_permission!(:edit_own_issues)

    post :close, params: { id: @issue.id }

    assert_redirected_to "/issues/#{@issue.id}"
    assert_predicate @issue.reload, :closed?
  end

  def test_close_is_denied_for_other_issue_with_edit_own_issues_permission
    role = Role.find(1)
    role.remove_permission!(:edit_issues)
    role.add_permission!(:edit_own_issues)
    @issue.update_columns(author_id: 3)

    post :close, params: { id: @issue.id }

    assert_not_predicate @issue.reload, :closed?
    assert_response :forbidden
  end

  def test_close_is_denied_when_edit_issues_is_limited_to_other_tracker
    role = Role.find(1)
    role.permissions_all_trackers = { "edit_issues" => "0" }
    role.permissions_tracker_ids = { "edit_issues" => ["2"] }
    role.save!

    post :close, params: { id: @issue.id }

    assert_not_predicate @issue.reload, :closed?
    assert_response :forbidden
  end

  def test_close_shows_reason_when_issue_has_open_subtask
    Issue.generate!(project: @issue.project, parent_issue_id: @issue.id)

    post :close, params: { id: @issue.id }

    assert_redirected_to "/issues/#{@issue.id}"
    assert_not_predicate @issue.reload, :closed?
    assert_equal I18n.t(:notice_issue_not_closable_by_open_tasks), flash[:error]
  end

  def test_close_shows_reason_when_issue_is_blocked_by_open_issue
    blocker = Issue.generate!(project: @issue.project)
    IssueRelation.create!(issue_from: blocker, issue_to: @issue, relation_type: IssueRelation::TYPE_BLOCKS)

    post :close, params: { id: @issue.id }

    assert_redirected_to "/issues/#{@issue.id}"
    assert_not_predicate @issue.reload, :closed?
    assert_equal I18n.t(:notice_issue_not_closable_by_blocking_issue), flash[:error]
  end

  def test_close_shows_not_allowed_when_workflow_forbids_closed_status
    WorkflowTransition.where(role_id: 1, new_status_id: FastCloseStatusResolver.call.id).delete_all

    post :close, params: { id: @issue.id }

    assert_redirected_to "/issues/#{@issue.id}"
    assert_not_predicate @issue.reload, :closed?
    assert_equal I18n.t(:error_status_transition_not_allowed), flash[:error]
  end
end
