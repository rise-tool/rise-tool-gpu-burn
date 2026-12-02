#!/usr/bin/env sh

#
# 工具函数 - 打印错误信息并以状态码 1 退出脚本
#
util_throw_error() {
  printf "错误：%s\n" "${1:-}" >&2
  exit 1
}

#
# 工具函数 - 要求路径指向普通文件，否则打印错误并退出脚本
#
util_require_file() {
  [ -f "${1:-}" ] || util_throw_error "文件 ${1:-} 不存在！"
}

#
# 工具函数 - 要求参数值非空，否则打印参数名并退出脚本
#
util_require_nonempty() {
  [ -n "${2:-}" ] || util_throw_error "参数 ${1:-} 不能为空！"
}
