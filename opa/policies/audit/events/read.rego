package audit.events.read

default allow := false

allow if data.utils.base.is_admin
