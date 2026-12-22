package core.masters.configuration

import data.utils

default allow := false

allow if utils.base.is_admin
