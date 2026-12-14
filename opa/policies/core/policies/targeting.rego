package core.policies.targeting

import data.core.tasks.resource
import data.core.tasks.targeting as task_permissions

default allow := false

allow if {
    resource.is_policy
    task_permissions.permitted
}
