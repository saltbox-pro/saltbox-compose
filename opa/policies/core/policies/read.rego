package core.policies.read

import data.core.tasks.resource
import data.core.tasks.read as task_permissions

default allow := false

allow if {
    resource.is_policy
    task_permissions.permitted
}
