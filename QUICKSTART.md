# 快速开始指南

本指南将帮助您快速搭建和运行奥数练习鸿蒙应用。

## 前置条件

在开始之前，请确保您的开发环境满足以下要求：

### 必需软件

1. **DevEco Studio 5.0+**
   - 下载地址：https://developer.harmonyos.com/cn/develop/deveco-studio
   - 选择 HarmonyOS SDK API 12+

2. **Node.js 16+**
   - 下载地址：https://nodejs.org/
   - 推荐使用 LTS 版本

3. **Git**（可选，用于版本控制）
   - 下载地址：https://git-scm.com/

### 开发设备

- **模拟器**：DevEco Studio 自带模拟器
- **真机**：HarmonyOS 5.0+ 的手机或平板
  - 需要在开发者模式中启用 USB 调试

## 安装步骤

### 1. 安装 DevEco Studio

1. 下载并安装 DevEco Studio
2. 首次启动时，会提示安装 HarmonyOS SDK
3. 选择 API Level 12 进行安装

### 2. 克隆或下载项目

```bash
# 如果使用 Git
git clone <repository-url>
cd math_app

# 或者直接下载 ZIP 文件并解压
```

### 3. 打开项目

1. 启动 DevEco Studio
2. 选择 `File` → `Open`
3. 选择项目文件夹 `math_app`
4. 等待项目索引和依赖下载完成

### 4. 安装依赖

在 DevEco Studio 的终端中运行：

```bash
npm install
```

或者使用项目根目录下的 `oh-package.json5` 配置：

```bash
hvigorw install
```

## 配置 AI 服务

### 方式一：使用配置文件（推荐）

1. 打开 `entry/src/main/ets/config/AIConfig.ets`
2. 找到 `apiConfigs` 配置项
3. 将您的 API 密钥填入对应的提供商配置中

```typescript
public static apiConfigs: Map<string, APIConfig> = new Map([
  [AIConfig.PROVIDER_HUAWEI, {
    apiUrl: "https://api.pangu.huawei.com/v1/chat/completions",
    apiKey: "your-api-key-here",  // 替换为您的API密钥
    modelName: "pangu-chat"
  }],
  // ... 其他提供商
]);
```

### 方式二：使用环境变量（更安全）

创建 `.env` 文件（已添加到 .gitignore）：

```
HUAWEI_API_KEY=your-huawei-api-key
BAIDU_API_KEY=your-baidu-api-key
ALIBABA_API_KEY=your-alibaba-api-key
OPENAI_API_KEY=your-openai-api-key
```

然后在 `AIConfig.ets` 中读取环境变量：

```typescript
import process from '@ohos.process';

// 在配置中使用
apiKey: process.env.HUAWEI_API_KEY || "default-key"
```

### 获取 API 密钥

#### 华为云盘古
1. 访问：https://console.huaweicloud.com/
2. 开通盘古大模型服务
3. 在 API 管理中创建 API 密钥

#### 百度文心
1. 访问：https://cloud.baidu.com/
2. 开通文心一言服务
3. 创建应用并获取 API Key 和 Secret Key

#### 阿里通义千问
1. 访问：https://dashscope.console.aliyun.com/
2. 开通通义千问服务
3. 创建 API Key

#### OpenAI
1. 访问：https://platform.openai.com/
2. 注册账号并创建 API Key

## 运行项目

### 1. 连接设备

**使用模拟器**：
1. 在 DevEco Studio 中点击 `Tools` → `Device Manager`
2. 创建新的模拟器（选择 Phone 或 Tablet）
3. 启动模拟器

**使用真机**：
1. 启用开发者模式和 USB 调试
2. 使用 USB 连接设备
3. 在设备上允许 USB 调试

### 2. 选择运行配置

1. 在工具栏中选择目标设备
2. 选择运行配置（通常为 `entry`）

### 3. 运行应用

点击工具栏的绿色运行按钮（▶）或按 `Shift + F10`

应用将在选定的设备上启动。

## 使用应用

### 首次使用

1. 应用启动后会自动生成一道题目
2. 如果未配置 AI 服务，会显示默认题目

### 答题流程

1. **查看题目**
   - 阅读题目描述
   - 查看图形（如果有）

2. **选择答案**
   - 选择题：点击选项
   - 判断题：点击"正确"或"错误"

3. **提交答案**
   - 点击"提交答案"按钮
   - 查看详细解析

4. **下一题**
   - 点击"下一题"按钮
   - 生成新的题目

### 设置功能

点击右上角的设置按钮（⚙）可以：

1. **选择难度**
   - 简单
   - 中等
   - 困难

2. **选择题型**
   - 选择题
   - 判断题

3. **选择 AI 提供商**
   - 华为云盘古
   - 百度文心
   - 阿里通义千问
   - OpenAI

## 常见问题

### Q1: 应用无法启动

**可能原因**：
- SDK 版本不匹配
- 依赖未正确安装

**解决方案**：
```bash
# 清理并重新安装
npm run clean
npm install
```

### Q2: AI 服务调用失败

**可能原因**：
- API 密钥未配置或错误
- 网络连接问题
- API 地址错误

**解决方案**：
1. 检查 API 密钥配置
2. 检查网络连接
3. 查看日志确认错误信息

### Q3: 题目生成很慢

**可能原因**：
- AI 服务响应慢
- 网络延迟

**解决方案**：
1. 切换到更快的 AI 提供商
2. 调整 `temperature` 参数
3. 减少 `maxTokens` 值

### Q4: 图形不显示

**可能原因**：
- 图形数据格式错误
- Canvas 未正确初始化

**解决方案**：
1. 检查图形数据格式
2. 查看浏览器控制台日志
3. 确认 Canvas 组件配置正确

### Q5: 权限错误

**可能原因**：
- 未申请网络权限

**解决方案**：
确保 `entry/src/main/module.json5` 中包含：
```json5
"requestPermissions": [
  {
    "name": "ohos.permission.INTERNET"
  }
]
```

## 调试技巧

### 1. 查看日志

在 DevEco Studio 的 `HiLog` 面板中查看应用日志：

```
# 过滤特定标签
testTag
```

### 2. 使用断点调试

1. 在代码行号左侧点击设置断点
2. 以调试模式运行（Shift + F9）
3. 应用会在断点处暂停

### 3. 检查网络请求

在 `AIService.ets` 的 `callAI` 方法中添加日志：

```typescript
hilog.info(0x0000, 'AIService', '请求URL: %{public}s', this.apiUrl);
hilog.info(0x0000, 'AIService', '请求体: %{public}s', JSON.stringify(extraData));
hilog.info(0x0000, 'AIService', '响应状态: %{public}d', response.responseCode);
```

### 4. 模拟 AI 响应

在开发阶段，可以使用模拟数据：

```typescript
// 在 AIService.ets 中
private async callAI(prompt: string): Promise<string> {
  // 模拟响应
  return JSON.stringify({
    question: "模拟题目",
    options: ["A", "B", "C", "D"],
    correctAnswer: 0,
    explanation: "模拟解析"
  });
}
```

## 构建发布版

### 1. 配置签名

1. 在 `build-profile.json5` 中配置签名信息
2. 或使用 DevEco Studio 的签名工具

### 2. 构建 HAP 包

```bash
# 构建 Release 版本
hvigorw assembleHap --mode module -p module=entry@default -p product=default -p buildMode=release
```

### 3. 安装 HAP 包

```bash
# 使用 hdc 工具安装
hdc install entry/build/default/outputs/default/entry-default-signed.hap
```

## 下一步

- 阅读 [README.md](./README.md) 了解更多功能
- 查看 [PROJECT_STRUCTURE.md](./PROJECT_STRUCTURE.md) 了解项目结构
- 查看 [config.example.json](./config.example.json) 了解配置选项

## 获取帮助

如果您遇到问题：

1. 查看上述常见问题部分
2. 查看 HarmonyOS 官方文档：https://developer.harmonyos.com/
3. 提交 Issue 到项目仓库

## 技术支持

- HarmonyOS 开发者社区：https://developer.huawei.com/consumer/cn/forum/home
- DevEco Studio 文档：https://developer.harmonyos.com/cn/docs/documentation/doc-references-V3/ide-overview-0000001053582387-V3

## 许可证

MIT License
