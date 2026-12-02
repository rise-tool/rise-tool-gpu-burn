#!/usr/bin/env bash

#
# 工具函数 - 打印错误信息并以状态码 1 退出脚本
#
util_throw_error() {
  # 定义内部变量
  local error_message="${1:-}"
  # 打印错误信息
  printf "错误：%s\n" "$error_message" >&2
  # 以状态码 1 退出脚本
  exit 1
}

#
# 工具函数 - 要求路径指向普通文件，否则打印错误并退出脚本
#
util_require_file() {
  # 定义内部变量
  local file_path="${1:-}"
  # 校验文件
  [[ -f "$file_path" ]] || util_throw_error "文件 $file_path 不存在！"
}

#
# 工具函数 - 要求参数值非空，否则打印参数名并退出脚本
#
util_require_nonempty() {
  # 定义内部变量
  local key="${1:-}"
  local val="${2:-}"
  # 校验参数
  [[ -n "$val" ]] || util_throw_error "参数 $key 不能为空！"
}
