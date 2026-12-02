#!/usr/bin/env sh

#
# 开启严格模式
#
set -eu

#
# 加载任务函数
#
. "/workspace/bin/common/tasks.sh"

#
# 启动应用程序
#
task_start_app "$@"
