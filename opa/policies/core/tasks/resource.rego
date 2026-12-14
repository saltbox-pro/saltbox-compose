package core.tasks.resource

import data.utils.base

permission_name := input.resource.path[0] if is_task_or_policy

is_resource_admin if {
    base.is_tasks_resource
    base.is_tasks_admin
}

is_resource_admin if {
    is_policy
    base.is_policies_admin
}

is_policy if {
    input.resource.service_name == "core"
    input.resource.path[0] == "policies"
}

is_task_or_policy if {
    input.resource.service_name == "core"
    input.resource.path[0] in {"tasks", "policies"}
}

record := response.body if {
    is_task_or_policy
    resource_name := input.resource.path[0]
    id := input.resource.path[1]
    regex.match("^[0-9a-fA-F]{24}$", id)
    response := http.send({
        "method": "GET",
        "url": sprintf("http://saltbox-core:8000/%s/%s", [resource_name, id]),
    })
    response.status_code == 200
}
