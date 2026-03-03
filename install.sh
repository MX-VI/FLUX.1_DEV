#!/bin/bash
# FLUX.1 Dev 一键安装脚本 (Linux/Mac)

set -e

echo "===================================="
echo " FLUX.1 Dev 本地部署安装脚本"
echo "===================================="

# 检查 Python
if ! command -v python3 &> /dev/null; then
    echo "错误: 未安装 Python3"
    exit 1
fi

PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
echo "✓ Python 版本: $PYTHON_VERSION"

# 检查 CUDA
if command -v nvidia-smi &> /dev/null; then
    echo "✓ 检测到 NVIDIA GPU:"
    nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
else
    echo "⚠ 未检测到 NVIDIA GPU，将使用 CPU 模式（较慢）"
fi

# 创建项目目录
echo ""
echo "[1/5] 创建项目目录..."
mkdir -p ~/FLUX-Local
cd ~/FLUX-Local

# 克隆 ComfyUI
echo ""
echo "[2/5] 下载 ComfyUI..."
if [ ! -d "ComfyUI" ]; then
    git clone https://github.com/comfyanonymous/ComfyUI.git
else
    echo "ComfyUI 已存在，跳过下载"
fi
cd ComfyUI

# 创建虚拟环境
echo ""
echo "[3/5] 创建虚拟环境..."
if [ ! -d "venv" ]; then
    python3 -m venv venv
fi
source venv/bin/activate

# 安装依赖
echo ""
echo "[4/5] 安装依赖..."
pip install --upgrade pip

# 检测是否有 CUDA
if command -v nvidia-smi &> /dev/null; then
    pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121
else
    pip install torch torchvision torchaudio
fi

pip install -r requirements.txt
pip install huggingface-hub

echo ""
echo "[5/5] 创建模型目录..."
mkdir -p models/{checkpoints,unet,vae,clip,loras}

echo ""
echo "===================================="
echo " 安装完成！"
echo "===================================="
echo ""
echo "下一步："
echo "1. 下载模型文件（见 README.md）"
echo "2. 运行: cd ~/FLUX-Local/ComfyUI && python main.py"
echo ""
echo "注意：使用前需要同意 HuggingFace 上的 FLUX 使用协议"
