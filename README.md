# rise-tool-gpu-burn

基于 [gpu-burn](https://github.com/wilicc/gpu-burn) 的 NVIDIA GPU 压力测试工具

## Usage

### 项目构建

#### 构建参数

|参数名称|参数含义|是否必须|默认值|可选值|
|---|---|:-:|:-:|:-:|
|--cuda|CUDA 版本号|否|12.8|——|
|--compute|GPU 架构计算能力|否|75|——|

#### 设置参考

|GPU|CUDA|COMPUTE|
|---|:-:|:-:|
|NVIDIA Tesla V100|12.8|70|
|NVIDIA RTX 3090 Ti|12.8|86|
|NVIDIA RTX 3090|12.8|86|
|NVIDIA RTX 4080 Super|12.8|89|
|NVIDIA RTX 5090|12.8|120|

#### 构建示例

```bash
#
# 执行项目构建（CUDA 12.8, COMPUTE 75）
#
sudo bash scripts/build.sh

#
# 执行项目构建（CUDA 11.8, COMPUTE 70）
#
sudo bash scripts/build.sh --cuda 11.8 --compute 70
```

### 运行测试

#### 支持参数

|参数名称|参数含义|是否必须|默认值|可选值|
|---|---|:-:|:-:|:-:|
|--memory|使用指定 MB 数，或指定比例的可用显存|否|——|——|
|--double|使用双精度计算|否|——|——|
|--tensor-cores|尝试使用 Tensor Core|否|——|——|
|--list|列出系统所有 GPU 列表|否|——|——|
|--gpu-index|单独测试 GPU 的序号|否|——|——|
|--time|压测时长（单位为秒）|否|60|——|

#### 测试实例

```bash
#
# 列出系统所有 GPU
#
sudo bash scripts/start.sh --list

#
# 在 0 号卡上使用 80% 可用显存，尝试使用 Tensor Core，压测 30 秒
#
sudo bash scripts/start.sh \
  --gpu-index 0 \
  --memory 80% \
  --tensor-cores \
  --time 30

#
# 双精度压测 1 小时
#
sudo bash scripts/start.sh --double --time 3600
```

### 项目清理

```bash
#
# 执行项目清理
#
sudo bash scripts/clean.sh
```

## Development

### 版本管理

```bash
#
# 创建版本分支
#
git checkout main
git pull
git checkout -b version/v1.0.0
git push origin version/v1.0.0

#
# 创建版本标签
#
git tag -a v1.0.0 -m "首个正式版本"

#
# 查看当前版本（可选）
#
git show v1.0.0

#
# 推送版本标签
#
git push origin v1.0.0
```
