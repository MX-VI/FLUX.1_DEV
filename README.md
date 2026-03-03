# FLUX.1 Dev 本地部署指南

> 在本地运行目前最强的开源文生图模型

<p align="center">
  <img src="https://huggingface.co/black-forest-labs/FLUX.1-dev/resolve/main/assets/flux_logo.svg" width="200">
</p>

---

## 目录

- [硬件要求](#硬件要求)
- [方案选择](#方案选择)
- [方案一：ComfyUI 部署（推荐）](#方案一comfyui-部署推荐)
- [方案二：Stable Diffusion WebUI Forge](#方案二stable-diffusion-webui-forge)
- [模型下载](#模型下载)
- [使用指南](#使用指南)
- [性能优化](#性能优化)
- [常见问题](#常见问题)

---

## 硬件要求

| 配置级别 | 显存要求 | 推荐显卡 | 性能预期 |
|---------|---------|---------|---------|
| **最低配置** | 8GB | RTX 3060 / 4060 | ~30-60秒/图 |
| **推荐配置** | 12GB | RTX 3060 12GB / 4070 | ~15-30秒/图 |
| **最佳配置** | 16GB+ | RTX 4080 / 4090 | ~5-15秒/图 |
| **Apple Silicon** | 统一内存 16GB+ | M1 Pro/Max, M2/3 Pro/Max | ~30-90秒/图 |

**注意：** FLUX 模型较大（~23GB），需要足够的磁盘空间。

---

## 方案选择

| 方案 | 优点 | 缺点 | 推荐人群 |
|------|------|------|---------|
| **ComfyUI** | 灵活、节点式工作流、社区生态好 | 学习曲线较陡 | 进阶用户 |
| **SD WebUI Forge** | 界面熟悉、插件丰富 | 相对重一些 | 有 SD 经验的用户 |

---

## 方案一：ComfyUI 部署（推荐）

### 1. 环境准备

```bash
# 检查 Python 版本（需要 3.10+）
python --version

# 创建虚拟环境（推荐）
python -m venv venv

# 激活虚拟环境
# Windows:
venv\Scripts\activate
# Linux/Mac:
source venv/bin/activate
```

### 2. 安装 ComfyUI

```bash
# 克隆仓库
git clone https://github.com/comfyanonymous/ComfyUI.git
cd ComfyUI

# 安装依赖
pip install -r requirements.txt

# 如果需要 GPU 加速（NVIDIA）
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121
```

### 3. 目录结构

```
ComfyUI/
├── models/
│   ├── checkpoints/        # 主模型放这里
│   ├── unet/              # FLUX UNET 模型
│   ├── vae/               # VAE 模型
│   ├── clip/              # CLIP 模型
│   └── loras/             # LoRA 模型
├── custom_nodes/          # 自定义节点
├── input/                 # 输入图片
├── output/                # 生成图片输出
└── ...
```

---

## 方案二：Stable Diffusion WebUI Forge

### 1. 安装 Forge

```bash
# 克隆仓库
git clone https://github.com/lllyasviel/stable-diffusion-webui-forge.git
cd stable-diffusion-webui-forge

# 启动（会自动安装依赖）
# Windows:
webui-user.bat
# Linux/Mac:
./webui.sh
```

### 2. 放置模型

将下载的 FLUX 模型放入 `models/Stable-diffusion/` 目录

---

## 模型下载

### 主模型（必选）

| 模型 | 大小 | 下载链接 | 说明 |
|------|------|---------|------|
| **FLUX.1 [dev]** | ~23GB | [HuggingFace](https://huggingface.co/black-forest-labs/FLUX.1-dev) | 开源可商用 |
| **FLUX.1 [schnell]** | ~23GB | [HuggingFace](https://huggingface.co/black-forest-labs/FLUX.1-schnell) | 本地最快，4步出图 |

**HuggingFace 下载方式：**

```bash
# 安装 huggingface-cli
pip install huggingface-hub

# 登录（需要 HuggingFace 账号并同意 FLUX 使用协议）
huggingface-cli login

# 下载 dev 版本
huggingface-cli download black-forest-labs/FLUX.1-dev --local-dir ./models/flux-dev

# 或下载 schnell 版本（更快）
huggingface-cli download black-forest-labs/FLUX.1-schnell --local-dir ./models/flux-schnell
```

### 辅助模型

| 模型 | 大小 | 用途 | 下载 |
|------|------|------|------|
| **clip_l** | ~246MB | 文本编码 | [link](https://huggingface.co/comfyanonymous/flux_text_encoders/resolve/main/clip_l.safetensors) |
| **t5xxl_fp16** | ~9.7GB | 文本编码（完整版） | [link](https://huggingface.co/comfyanonymous/flux_text_encoders/resolve/main/t5xxl_fp16.safetensors) |
| **t5xxl_fp8_e4m3fn** | ~5GB | 文本编码（显存优化版） | [link](https://huggingface.co/comfyanonymous/flux_text_encoders/resolve/main/t5xxl_fp8_e4m3fn.safetensors) |
| **ae.safetensors** | ~335MB | VAE 解码 | [link](https://huggingface.co/black-forest-labs/FLUX.1-schnell/resolve/main/ae.safetensors) |

**放置路径（ComfyUI）：**
- CLIP 模型 → `models/clip/`
- VAE 模型 → `models/vae/`

---

## 使用指南

### ComfyUI 工作流

1. 启动 ComfyUI：
```bash
cd ComfyUI
python main.py
```

2. 浏览器访问 `http://127.0.0.1:8188`

3. 加载 FLUX 工作流：
   - 右键 → `Load Workflow`
   - 选择 `flux_dev_example.json`（官方提供）

### 基础工作流节点

```
[Load Checkpoint] → [CLIP Text Encode] → [KSampler] → [VAE Decode] → [Save Image]
                     ↗ [Positive Prompt]
                     ↘ [Negative Prompt]
```

### 推荐参数

| 参数 | 推荐值 | 说明 |
|------|--------|------|
| **Steps** | 20-50 | 步数越多细节越丰富 |
| **CFG Scale** | 3.5-5.0 | FLUX 不需要太高 CFG |
| **Sampler** | euler / dpmpp_2m | 效果稳定 |
| **Scheduler** | normal / karras | 配合 sampler |
| **Resolution** | 1024x1024 / 1344x768 | FLUX 擅长方形图 |

### 提示词技巧

FLUX 对自然语言理解很好，用描述性语句：

```
✅ 好的提示词：
"A professional photograph of a steaming latte on a wooden table, 
morning sunlight from window creating soft shadows, 
shallow depth of field, shot with Sony A7III, 50mm f/1.4 lens"

❌ 避免的提示词：
"coffee, wood, morning, light, photo"（太零散）
```

---

## 性能优化

### 显存不足？

1. **使用 fp8 量化版本**（显存减半，质量几乎无损）
2. **使用 FLUX Schnell**（4步出图，速度快4-5倍）
3. **启用 CPU offloading**（慢但省显存）

```bash
# ComfyUI 启动参数优化
python main.py --normalvram  # 8GB 显存
python main.py --lowvram     # 6GB 显存
python main.py --novram      # 纯 CPU（极慢）
```

### 加速技巧

```bash
# 使用 xformers / flash attention
pip install xformers

# 启动时启用
python main.py --use-pytorch-cross-attention
```

---

## 常见问题

### Q: 启动时报错 CUDA out of memory？
A: 显存不足，尝试：
- 关闭其他程序
- 使用 `--lowvram` 启动参数
- 换用 fp8 量化模型

### Q: 生成的图片是黑色/噪点？
A: 检查：
- VAE 模型是否正确加载
- 工作流连接是否正确
- 模型文件是否完整下载

### Q: 文字渲染还是乱码？
A: FLUX 文字能力虽强但不是 100%，建议：
- 用英文提示词描述文字
- 给文字加引号 `"Coffee Shop"`
- 简单文字成功率更高

### Q: Mac 能跑吗？
A: 可以，但速度较慢：
```bash
# M1/M2/M3 Mac
pip install torch torchvision torchaudio
python main.py --cpu  # MPS 支持在开发中
```

---

## 资源链接

- **FLUX 官方**: https://blackforestlabs.ai/
- **HuggingFace**: https://huggingface.co/black-forest-labs
- **ComfyUI**: https://github.com/comfyanonymous/ComfyUI
- **ComfyUI 工作流示例**: https://comfyanonymous.github.io/ComfyUI_examples/flux/

---

## 许可证

FLUX.1 [dev] 采用 **Apache 2.0** 许可证，可商用。

---

*最后更新：2026年3月*
