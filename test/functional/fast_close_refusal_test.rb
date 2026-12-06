# frozen_string_literal: true

require File.expand_path("../../../../test/test_helper", __dir__)

class FastCloseRefusalTest < Redmine::ControllerTest
  tests FastCloseController

  def setup
    super
    @issue = Issue.find(1)
    @request.session[:user_id] = 2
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
