#!/usr/bin/env bash

#
# 开启严格模式
#
set -euo pipefail

#
# 加载任务函数
#
source "$(dirname -- "${BASH_SOURCE[0]}")/common/tasks.sh"

#
# 执行服务启动
#
task_exec_compose_start "$@"
