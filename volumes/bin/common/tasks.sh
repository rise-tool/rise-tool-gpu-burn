#!/usr/bin/env sh

#
# 加载工具
#
. "/workspace/bin/common/utils.sh"

#
# 任务函数 - 启动应用
#
task_start_app() {
  exec /workspace/run/gpu_burn "$@"
}
