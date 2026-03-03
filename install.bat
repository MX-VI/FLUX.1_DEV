@echo off
REM FLUX.1 Dev 一键安装脚本 (Windows)

echo ====================================
echo  FLUX.1 Dev 本地部署安装脚本
echo ====================================

REM 检查 Python
python --version >nul 2>&1
if errorlevel 1 (
    echo 错误: 未安装 Python，请先安装 Python 3.10+
    pause
    exit /b 1
)

echo [1/5] 创建项目目录...
if not exist %USERPROFILE%\FLUX-Local mkdir %USERPROFILE%\FLUX-Local
cd /d %USERPROFILE%\FLUX-Local

echo [2/5] 下载 ComfyUI...
if not exist ComfyUI (
    git clone https://github.com/comfyanonymous/ComfyUI.git
) else (
    echo ComfyUI 已存在，跳过下载
)
cd ComfyUI

echo [3/5] 创建虚拟环境...
if not exist venv (
    python -m venv venv
)

REM 激活虚拟环境
call venv\Scripts\activate.bat

echo [4/5] 安装依赖...
python -m pip install --upgrade pip

REM 检测是否有 CUDA
nvidia-smi >nul 2>&1
if errorlevel 1 (
    echo 未检测到 NVIDIA GPU，将安装 CPU 版本
    pip install torch torchvision torchaudio
) else (
    echo 检测到 NVIDIA GPU
    pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121
)

pip install -r requirements.txt
pip install huggingface-hub

echo [5/5] 创建模型目录...
if not exist models\checkpoints mkdir models\checkpoints
if not exist models\unet mkdir models\unet
if not exist models\vae mkdir models\vae
if not exist models\clip mkdir models\clip
if not exist models\loras mkdir models\loras

echo.
echo ====================================
echo  安装完成！
echo ====================================
echo.
echo 下一步：
echo 1. 下载模型文件（见 README.md）
echo 2. 运行: cd %USERPROFILE%\FLUX-Local\ComfyUI ^&^& python main.py
echo.
echo 注意：使用前需要同意 HuggingFace 上的 FLUX 使用协议
echo.
pause
