package core.policies.create

import data.core.tasks.resource
import data.core.tasks.create as task_permissions

default allow := false

allow if {
    resource.is_policy
    task_permissions.permitted
}
