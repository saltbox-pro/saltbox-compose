package core.policies.update

import data.core.tasks.resource
import data.core.tasks.update as task_permissions

default allow := false

allow if {
    resource.is_policy
    task_permissions.permitted
}
