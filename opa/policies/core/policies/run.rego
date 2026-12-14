package core.policies.run

import data.core.tasks.resource
import data.core.tasks.run as task_permissions

default allow := false

allow if {
    resource.is_policy
    task_permissions.permitted
}
