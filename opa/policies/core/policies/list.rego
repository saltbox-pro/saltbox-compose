package core.policies.list

import data.core.tasks.resource
import data.core.tasks.list as task_permissions

default allow := false

allow if {
    resource.is_policy
    task_permissions.permitted
}

default query := null

query := task_permissions.query if allow
