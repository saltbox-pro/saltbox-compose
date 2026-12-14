package core.tasks.update

import data.core.tasks.resource
import data.utils

default allow := false
default is_admin := false
default can_update_task := false
default is_action_update := false
default is_owner := false

# List of conditions for allowing task updates
allow if {
    utils.base.is_tasks_resource
    permitted
}

permitted if is_admin
permitted if resource.is_resource_admin
permitted if can_update_task
permitted if is_owner

# Variables
is_admin := utils.base.is_admin

task_from_api := resource.record if is_action_update

can_update_task if {
    task_object := task_from_api
    # check_user_permissions(permissions, service_name, resource, action, subject, object) -> bool
    utils.conditions.check_user_permissions(
        data.permissions,
        input.resource.service_name,
        resource.permission_name,
        "update",
        input.subject,
        task_object
    )
}

is_action_update if {
    resource.is_task_or_policy
    input.action.name == "update"
    count(input.resource.path) == 2
}

is_owner if {
    task_object := task_from_api
    task_object.user.sub == input.subject.sub
}
