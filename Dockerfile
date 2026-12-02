#
# ======================================== 执行准备阶段 ========================================
#
FROM rockylinux:9-minimal AS cuda-base

#
# 定义构建参数
#
# CUDA_VERSION  CUDA 版本
# COMPUTE       GPU 架构计算能力
#
ARG CUDA_VERSION=12.8
ARG COMPUTE=75

#
# 定义环境变量
#
# CUDA_HOME  CUDA             安装路径
# LD_LIBRARY_PATH             动态链接库搜索路径
# NVIDIA_DRIVER_CAPABILITIES  NVIDIA 驱动功能
#
ENV CUDA_HOME=/usr/local/cuda-${CUDA_VERSION}
ENV LD_LIBRARY_PATH=${CUDA_HOME}/lib64
ENV NVIDIA_DRIVER_CAPABILITIES=compute,utility

#
# 安装代码仓库（CUDA）
#
RUN microdnf install -y ca-certificates && \
    curl \
      -fsSL https://developer.download.nvidia.com/compute/cuda/repos/rhel9/x86_64/cuda-rhel9.repo \
      -o /etc/yum.repos.d/cuda-rhel9.repo && \
    microdnf clean all

#
# ======================================== 执行构建阶段 ========================================
#
FROM cuda-base AS builder

#
# 安装构建依赖（NVIDIA 的 RPM 用 12-8 表示版本，安装路径用 12.8）
#
# git-core              用于克隆 Git 仓库
# gcc-c++               用于编译 C++ 代码
# make                  用于构建项目
# cuda-nvcc-xx          CUDA 编译器
# cuda-cudart-devel-xx  CUDA 运行时开发库
# cuda-driver-devel-xx  CUDA 驱动开发库
# libcublas-devel-xx    CUDA BLAS 库开发文件
#
RUN series="$(echo "$CUDA_VERSION" | tr . -)" && \
    microdnf install -y \
      git-core gcc-c++ make \
      "cuda-nvcc-${series}" \
      "cuda-cudart-devel-${series}" \
      "cuda-driver-devel-${series}" \
      "libcublas-devel-${series}" && \
    microdnf clean all

#
# 设置构建目录
#
WORKDIR /workspace/build

#
# 执行项目构建
#
RUN git clone "https://github.com/wilicc/gpu-burn.git" . && \
    make CUDAPATH="$CUDA_HOME" COMPUTE="$COMPUTE"

#
# ======================================== 执行运行阶段 ========================================
#
FROM cuda-base AS runtime

#
# 安装运行时依赖（NVIDIA 的 RPM 用 12-8 表示版本，安装路径用 12.8）
#
# libstdc++       C++ 标准库
# cuda-cudart-xx  CUDA 运行时库
# libcublas-xx    CUDA BLAS 库
#
RUN series="$(echo "$CUDA_VERSION" | tr . -)" && \
    microdnf install -y \
      libstdc++ \
      "cuda-cudart-${series}" \
      "libcublas-${series}" && \
    microdnf clean all

#
# 设置运行时目录
#
WORKDIR /workspace/run

#
# 拷贝构建产物
#
COPY --from=builder /workspace/build/gpu_burn /workspace/build/compare.fatbin ./

#
# 设置启动脚本
#
ENTRYPOINT ["/bin/sh", "/workspace/bin/entrypoint.sh"]
