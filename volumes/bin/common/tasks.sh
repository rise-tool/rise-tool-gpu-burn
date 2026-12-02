#!/usr/bin/env sh

#
# 加载工具
#
. "/workspace/bin/common/utils.sh"

#
# 任务函数 - 启动应用服务
#
task_start_app() {
  # 启动 node 服务
  exec "/workspace/run/gpu-burn" "$@"
}
