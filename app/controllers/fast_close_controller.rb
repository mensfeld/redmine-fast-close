# frozen_string_literal: true

# Controller that handles one-click issue closing.
# Finds the target closed status and transitions the issue to it.
# Authorization matches Redmine's issue update: the issue must be visible, the project active
# with issue tracking enabled, and the user allowed to edit the issue. The workflow must also
# allow the transition to the closed status.
class FastCloseController < ApplicationController
  before_action :find_issue
  before_action :authorize_issue_edit

  # Closes the issue by transitioning it to the target closed status.
  # Validates that a closed status exists and that the current user is allowed to use it.
  # Redirects back to the issue with a flash message indicating success or failure.
  def close
    closed_status = FastCloseStatusResolver.call

    unless closed_status
      flash[:error] = l(:error_no_closed_status)
      redirect_to issue_path(@issue)
      return
    end

    unless @issue.new_statuses_allowed_to(User.current).include?(closed_status)
      flash[:error] = @issue.transition_warning || l(:error_status_transition_not_allowed)
      redirect_to issue_path(@issue)
      return
    end

    @issue.init_journal(User.current)
    @issue.status = closed_status

    if @issue.save
      flash[:notice] = l(:notice_issue_closed)
    else
      flash[:error] = @issue.errors.full_messages.join(", ")
    end

    redirect_to issue_path(@issue)
  end

  private

  # Applies the permission checks of Redmine's issue update action and then requires
  # the user to be allowed to edit the issue attributes (status included).
  def authorize_issue_edit
    return unless authorize("issues", "update")

    deny_access unless @issue.attributes_editable?
  end
end
