#!/usr/bin/env bash

#
# 公共路径
#
# PROJECT_ROOT_PATH  项目 root 路径
# COMPOSE_YAML_PATH  Docker Compose 实例运行配置文件路径
#
PROJECT_ROOT_PATH="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
COMPOSE_YAML_PATH="${PROJECT_ROOT_PATH}/compose.yaml"

#
# 公共变量
#
# COMPOSE_PROJECT_NAME  Docker Compose 项目名称
# COMPOSE_SERVICE_NAME  Docker Compose 服务名称
# CUDA_VERSION          CUDA 版本
# COMPUTE               GPU 架构计算能力
#
COMPOSE_PROJECT_NAME="rise-tool-gpu-burn"
COMPOSE_SERVICE_NAME="rise-tool-gpu-burn"
CUDA_VERSION="12.8"
COMPUTE="75"

#
# 加载工具
#
source "${PROJECT_ROOT_PATH}/scripts/common/utils.sh"

#
# 任务函数 - 解析命令参数
#
task_parse_command_args() {
  # 循环读取参数
  while (($#)); do
    # 定义局部变量
    local arg_key="${1:-}"
    local arg_val="${2:-}"
    # 解析参数
    case "$arg_key" in
      --cuda)
        [[ $arg_val =~ ^[0-9]+\.[0-9]+$ ]] || util_throw_error "参数 $arg_key 不合法！"
        CUDA_VERSION="$arg_val"
        shift 2
        ;;
      --compute)
        [[ $arg_val =~ ^[0-9]+$ ]] || util_throw_error "参数 $arg_key 不合法！"
        COMPUTE="$arg_val"
        shift 2
        ;;
      *)
        util_throw_error "参数 $arg_key 不支持！"
        ;;
    esac
  done
}

#
# 任务函数 - 执行项目构建
#
task_exec_compose_build() {
  # 解析命令行参数
  task_parse_command_args "$@"
  # 执行项目构建
  docker compose \
    -f "$COMPOSE_YAML_PATH" \
    -p "$COMPOSE_PROJECT_NAME" \
    build \
      --build-arg "CUDA_VERSION=$CUDA_VERSION" \
      --build-arg "COMPUTE=$COMPUTE"
}

#
# 任务函数 - 执行服务启动
#
task_exec_compose_start() {
  docker compose \
    -f "$COMPOSE_YAML_PATH" \
    -p "$COMPOSE_PROJECT_NAME" \
    run \
      --rm \
      --pull never \
      "$COMPOSE_SERVICE_NAME" \
    "$@"
}

#
# 任务函数 - 执行项目清理
#
task_exec_compose_clean() {
  docker compose \
    -f "$COMPOSE_YAML_PATH" \
    -p "$COMPOSE_PROJECT_NAME" \
    down --rmi all
}
