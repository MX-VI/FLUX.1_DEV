# ComfyUI 工作流使用说明

本目录包含 3 个预设的 FLUX 工作流，可直接导入 ComfyUI 使用。

---

## 工作流列表

### 1. `flux_basic_txt2img.json` - 基础文生图
**适用场景：** 标准文生图生成

**参数配置：**
- Steps: 20
- CFG: 4.0
- Sampler: euler
- Scheduler: normal
- 分辨率: 1024x1024

**使用方法：**
1. 确保 `flux1-dev.safetensors` 已放入 `ComfyUI/models/checkpoints/`
2. ComfyUI 中右键 → Load Workflow → 选择此文件
3. 修改"正面提示词"节点中的文字
4. 点击 "Queue Prompt"

---

### 2. `flux_schnell_fast.json` - 极速生成 (Schnell)
**适用场景：** 快速出图、批量生成

**参数配置：**
- Steps: 4（仅4步！）
- CFG: 3.5
- Sampler: euler
- Scheduler: simple
- 分辨率: 1024x1024

**特点：**
- 速度比 dev 快 4-5 倍
- 质量略有下降但可用
- 适合快速迭代、测试提示词

**模型要求：**
需要使用 `flux1-schnell.safetensors` 替代 dev 版本

---

### 3. `flux_img2img.json` - 图生图
**适用场景：** 基于参考图进行风格转换或修改

**参数配置：**
- Steps: 25
- CFG: 4.5
- Denoise: 0.75（可调）
- Sampler: dpmpp_2m
- Scheduler: karras

**使用方法：**
1. 在 "Load Image" 节点上传参考图片
2. 调整 Denoise 值：
   - 0.3-0.5: 小幅修改，保留原图结构
   - 0.6-0.8: 中度重绘
   - 0.9+: 大幅变化，仅保留构图
3. 修改提示词描述目标风格

---

## 模型文件放置路径

```
ComfyUI/
├── models/
│   ├── checkpoints/
│   │   ├── flux1-dev.safetensors          # 主模型 (dev)
│   │   └── flux1-schnell.safetensors      # 主模型 (schnell)
│   ├── clip/
│   │   ├── clip_l.safetensors             # CLIP 编码器
│   │   └── t5xxl_fp8_e4m3fn.safetensors   # T5 编码器 (推荐fp8版)
│   └── vae/
│       └── ae.safetensors                 # FLUX VAE
```

---

## 提示词技巧

### FLUX 擅长理解的描述方式：

```
✅ 好的示例：
"A professional photograph of [主体], [场景描述], 
[光线描述], [相机参数], [质量描述]"

如：
"A professional photograph of a steaming latte on a wooden table, 
morning sunlight from window creating soft shadows, 
shallow depth of field, shot with Sony A7III, 50mm f/1.4 lens, 
8k quality, highly detailed"

❌ 避免的方式：
"coffee, table, morning, light, photo"（太零散，像标签）
```

### 常用质量增强词：
- `professional photograph` - 专业摄影
- `cinematic lighting` - 电影级灯光
- `8k quality, highly detailed` - 高质量细节
- `shot with [相机型号]` - 指定相机风格
- `shallow depth of field` - 浅景深

---

## 显存优化建议

### 如果显存不足（8GB）：

1. **使用 fp8 量化模型**
   - 下载 `flux1-dev-fp8.safetensors`（约 12GB）
   - 替换原版的 23GB 模型

2. **使用 Schnell 版本**
   - 速度快，显存占用稍低

3. **降低分辨率**
   - 从 1024x1024 降到 896x896 或 768x768

4. **启用 CPU offloading**
   - 启动参数加 `--lowvram`

---

## 故障排除

### 报错 "CUDA out of memory"
- 关闭其他占用显存的程序
- 使用 `--lowvram` 或 `--normalvram` 启动 ComfyUI
- 换用 fp8 量化模型

### 生成的图片是全黑或噪点
- 检查 VAE 模型是否正确加载
- 确认模型文件完整下载（检查文件大小）
- 重新下载 CLIP 和 VAE 模型

### 图片模糊或质量差
- 增加 Steps 到 30-50
- 检查 CFG 值（FLUX 推荐 3.5-5.0，不要太高）
- 使用更高质量的提示词

---

## 进阶玩法

### 添加 LoRA
1. 下载 FLUX 专用 LoRA 模型
2. 放入 `models/loras/`
3. 在工作流中添加 "Load LoRA" 节点

### 批量生成
- 在 "Empty Latent Image" 节点将 `batch_size` 改为 4
- 一次生成 4 张图

### 高清修复
- 使用 "Upscale Image" 节点
- 或使用 "Latent Upscale" 进行潜空间放大
