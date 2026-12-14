package core.tasks.create

import data.core.tasks.resource
import data.utils

default allow := false
default can_create_task := false
default can_read_collection := false
default is_collection_owner := false
# default can_read_task_template := false

allow if {
    utils.base.is_tasks_resource
    permitted
}

permitted if is_admin
permitted if resource.is_resource_admin
permitted if {
    can_create_task
    can_read_collection
    # can_read_task_template
}
permitted if {
    can_create_task
    is_collection_owner
    # can_read_task_template
}


# Variables
is_admin := utils.base.is_admin

collection := col if {
    slug := input.resource.body.collection_slug
    resp := http.send({
        "method": "GET",
        "headers": {"X-User-Id": input.subject.sub, "X-User-Email": input.subject.email},
        "url": sprintf("http://saltbox-core:8000/collections/%s", [slug]),
    })
    resp.status_code == 200
    col := resp.body
}

# TODO: перейти на GET /collections/{id}, когда основная ручка получения коллекции переедет со slug на id
collection := col if {
    not input.resource.body.collection_slug
    collection_id := input.resource.body.collection_id
    resp := http.send({
        "method": "POST",
        "headers": {"X-User-Id": input.subject.sub, "X-User-Email": input.subject.email},
        "url": "http://saltbox-core:8000/collections/list",
        "body": {"query": {"_id": collection_id}, "limit": 1},
    })
    resp.status_code == 200
    resp.body.total == 1
    col := resp.body.data[0]
}

# 1) Имеет ли доступ к коллекции по которой создается таска (получаем коллекцию по api) или является ее овнером
can_read_collection if {
    collection_object := collection
    # check_user_permissions(permissions, service_name, resource, action, subject, object) -> bool
    utils.conditions.check_user_permissions(
        data.permissions,
        input.resource.service_name,
        "collections",
        "read",
        input.subject,
        collection_object
    )
}

# 1.1) Является ли пользователь овнером коллекции
is_collection_owner if {
    collection_object := collection
    collection_object.owner_id == input.subject.sub
}

# 2) Имеет ли доступ к шаблону таски (получаем шаблон таски по api)
# can_read_task_template if {
#     tpl_id := input.resource.body.task_template_id
#     source_id := input.resource.body.task_template_source_id
#     task_template_response := http.send({
#         "method": "GET",
#         "headers": {"X-User-Id": input.subject.sub, "X-User-Email": input.subject.email},
#         "url": sprintf("http://saltbox-core:8000/task-template-sources/%s/templates/%s", [source_id, tpl_id]),
#     })
#     task_template_response.status_code == 200
#     task_template_object := task_template_response.body
#     # check_user_permissions(permissions, service_name, resource, action, subject, object) -> bool
#     utils.conditions.check_user_permissions(
#         data.permissions,
#         input.resource.service_name,
#         # TODO: Change resource to match the actual API endpoint for task templates
#         "tasks/template",
#         "read",
#         input.subject,
#         task_template_object
#     )
# }

# 3) Имеет ли доступ к созданию тасок
# Пользователь может создавать таски, если у него есть разрешение на создание в data.permissions
can_create_task if {
    is_action_create
    # check_user_permissions(permissions, service_name, resource, action, subject, object) -> bool
    utils.conditions.check_user_permissions(
        data.permissions,
        input.resource.service_name,
        resource.permission_name,
        input.action.name,
        input.subject,
        input.resource.body
    )
}

is_action_create if {
    resource.is_task_or_policy
    input.action.name == "create"
    count(input.resource.path) == 1
}
