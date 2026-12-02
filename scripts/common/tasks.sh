#!/usr/bin/env bash

#
# 公共路径
#
# PROJECT_ROOT_PATH  项目 root 路径
# PROJECT_ENVS_PATH  项目 envs 目录路径
# COMPOSE_YAML_PATH  Docker Compose 实例运行配置文件路径
#
PROJECT_ROOT_PATH="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
PROJECT_ENVS_PATH="${PROJECT_ROOT_PATH}/envs"
COMPOSE_YAML_PATH="${PROJECT_ROOT_PATH}/compose.yaml"

#
# 公共变量
#
# COMPOSE_INSTANCE_NAME  Docker Compose 实例名称（项目名称）
# COMPOSE_ENV_FILE_PATH  Docker Compose 环境变量文件路径
# COMPOSE_SERVICE_NAME   Docker Compose 服务名称
# CUDA_VERSION           CUDA 版本
# COMPUTE                GPU 架构计算能力
# GPU_BURN_ARGUMENTS     GPU Burn 启动参数
#
COMPOSE_INSTANCE_NAME="rise-tool-gpu-burn"
COMPOSE_ENV_FILE_PATH="${PROJECT_ENVS_PATH}/.env"
COMPOSE_SERVICE_NAME="rise-tool-gpu-burn"
CUDA_VERSION="12.8"
COMPUTE="75"
GPU_BURN_ARGUMENTS=()

#
# 加载工具
#
source "${PROJECT_ROOT_PATH}/scripts/common/utils.sh"

#
# 任务函数 - 解析构建参数
#
task_parse_build_args() {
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
# 任务函数 - 解析启动参数
#
task_parse_start_args() {
  # 定义局部变量
  local duration=60
  local has_list=false
  # 循环读取参数
  while (($#)); do
    # 定义局部变量
    local arg_key="${1:-}"
    local arg_val="${2:-}"
    # 解析参数
    case "$arg_key" in
      --memory)
        [[ $arg_val =~ ^([1-9][0-9]*|[1-9][0-9]?%|100%)$ ]] || util_throw_error "参数 $arg_key 不合法！"
        GPU_BURN_ARGUMENTS+=(-m "$arg_val")
        shift 2
        ;;
      --double)
        GPU_BURN_ARGUMENTS+=(-d)
        shift
        ;;
      --tensor-cores)
        GPU_BURN_ARGUMENTS+=(-tc)
        shift
        ;;
      --list)
        has_list=true
        shift
        ;;
      --gpu-index)
        [[ $arg_val =~ ^(0|[1-9][0-9]*)$ ]] || util_throw_error "参数 $arg_key 不合法！"
        GPU_BURN_ARGUMENTS+=(-i "$arg_val")
        shift 2
        ;;
      --duration)
        [[ $arg_val =~ ^[1-9][0-9]*$ ]] || util_throw_error "参数 $arg_key 不合法！"
        duration="$arg_val"
        shift 2
        ;;
      *)
        util_throw_error "参数 $arg_key 不支持！"
        ;;
    esac
  done
  # 如果存在 --list 参数，则忽略其他参数
  if [[ $has_list == true ]]; then
    GPU_BURN_ARGUMENTS=(-l)
  else
    GPU_BURN_ARGUMENTS+=("$duration")
  fi
}

#
# 任务函数 - 执行项目构建
#
task_exec_compose_build() {
  # 解析命令行参数
  task_parse_build_args "$@"
  # 导出环境变量
  export CUDA_VERSION COMPUTE
  # 执行项目构建
  docker compose \
    -f "$COMPOSE_YAML_PATH" \
    -p "$COMPOSE_INSTANCE_NAME" \
    build \
      --build-arg "CUDA_VERSION=$CUDA_VERSION" \
      --build-arg "COMPUTE=$COMPUTE"
  # 写入环境变量文件
  umask 077
  mkdir -p "$PROJECT_ENVS_PATH"
  printf 'CUDA_VERSION=%s\nCOMPUTE=%s\n' "$CUDA_VERSION" "$COMPUTE" > "$COMPOSE_ENV_FILE_PATH"
}

#
# 任务函数 - 执行项目启动
#
task_exec_compose_start() {
  # 解析命令行参数
  task_parse_start_args "$@"
  # 清理环境变量（以配置文件为准）
  unset CUDA_VERSION COMPUTE
  # 校验环境变量文件
  util_require_file "$COMPOSE_ENV_FILE_PATH"
  # 执行项目启动
  docker compose \
    -f "$COMPOSE_YAML_PATH" \
    -p "$COMPOSE_INSTANCE_NAME" \
    --env-file "$COMPOSE_ENV_FILE_PATH" \
    run --rm --pull never \
    --name "$COMPOSE_SERVICE_NAME" \
    "$COMPOSE_SERVICE_NAME" "${GPU_BURN_ARGUMENTS[@]}"
}

#
# 任务函数 - 执行项目清理
#
task_exec_compose_clean() {
  # 清理环境变量（以配置文件为准）
  unset CUDA_VERSION COMPUTE
  # 校验环境变量文件
  util_require_file "$COMPOSE_ENV_FILE_PATH"
  # 执行项目清理
  docker compose \
    -f "$COMPOSE_YAML_PATH" \
    -p "$COMPOSE_INSTANCE_NAME" \
    --env-file "$COMPOSE_ENV_FILE_PATH" \
    down --rmi all
}
