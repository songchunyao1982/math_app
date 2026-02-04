# 奥数练习 - 鸿蒙版移动应用

一个专业的针对中小学生练习奥数题目的鸿蒙版移动应用，支持鸿蒙5.0以上的系统，支持部署到手机和平板上面。

## 功能特性

### 核心功能
- ✅ **AI智能生成题目** - 通过AI大模型自动生成奥数题目
- ✅ **多种题型支持** - 支持判断题和选择题
- ✅ **图形描述** - 题目描述包含必要的图形描述和可视化展示
- ✅ **详细解析** - 答题后显示详细的解析过程
- ✅ **多难度级别** - 支持简单、中等、困难三个难度级别
- ✅ **历史记录** - 保存答题历史，支持回顾

### 技术特性
- ✅ **鸿蒙5.0+支持** - 支持鸿蒙5.0及以上系统
- ✅ **多端适配** - 支持手机和平板多端布局
- ✅ **多AI平台支持** - 支持华为云盘古、百度文心、阿里通义千问、OpenAI等
- ✅ **本地缓存** - 使用首选项存储历史记录和配置

## 项目结构

```
math_app/
├── AppScope/                          # 应用全局配置
│   ├── app.json5                      # 应用配置文件
│   └── resources/                     # 应用资源文件
├── entry/                             # 主模块
│   ├── src/main/
│   │   ├── ets/
│   │   │   ├── config/                # 配置文件
│   │   │   │   └── AIConfig.ets       # AI服务配置
│   │   │   ├── services/              # 服务层
│   │   │   │   ├── AIService.ets      # AI服务
│   │   │   │   └── QuestionManager.ets # 题目管理服务
│   │   │   ├── pages/                 # 页面
│   │   │   │   ├── Index.ets          # 主页面（基础版）
│   │   │   │   └── EnhancedIndex.ets  # 主页面（增强版）
│   │   │   └── entryability/          # 应用入口
│   │   │       └── EntryAbility.ets   # 应用能力
│   │   ├── module.json5               # 模块配置
│   │   └── resources/                 # 模块资源
│   ├── build-profile.json5            # 构建配置
│   └── oh-package.json5               # 依赖配置
├── build-profile.json5                # 项目构建配置
├── hvigorfile.ts                      # 构建脚本
└── oh-package.json5                   # 项目依赖配置
```

## 快速开始

### 环境要求
- DevEco Studio 5.0+
- HarmonyOS SDK API 12+
- Node.js 16+

### 安装步骤

1. **克隆项目**
```bash
git clone <repository-url>
cd math_app
```

2. **安装依赖**
```bash
npm install
```

3. **配置AI服务**

在 `entry/src/main/ets/config/AIConfig.ets` 中配置AI服务的API密钥：

```typescript
public static apiConfigs: Map<string, APIConfig> = new Map([
  [AIConfig.PROVIDER_HUAWEI, {
    apiUrl: "https://api.pangu.huawei.com/v1/chat/completions",
    apiKey: "your-huawei-api-key",  // 替换为你的API密钥
    modelName: "pangu-chat"
  }],
  // ... 其他提供商配置
]);
```

4. **运行项目**

在DevEco Studio中打开项目，选择目标设备（模拟器或真机），点击运行按钮。

### 使用说明

#### 1. 选择题型和难度
- 点击右上角的设置按钮（⚙）
- 选择题型：选择题或判断题
- 选择难度：简单、中等、困难
- 选择AI服务提供商

#### 2. 答题
- 查看题目内容和图形（如果有）
- 选择答案（选择题点击选项，判断题点击正确/错误）
- 点击"提交答案"

#### 3. 查看解析
- 提交答案后会自动显示详细解析
- 解析包含解题步骤和思路

#### 4. 下一题
- 点击"下一题"按钮生成新的题目

## AI服务配置

### 支持的AI平台

1. **华为云盘古**
   - API地址：`https://api.pangu.huawei.com/v1/chat/completions`
   - 模型：`pangu-chat`
   - 获取API密钥：[华为云控制台](https://console.huaweicloud.com/)

2. **百度文心**
   - API地址：`https://aip.baidubce.com/rpc/2.0/ai_custom/v1/wenxinworkshop/chat/completions`
   - 模型：`ernie-bot`
   - 获取API密钥：[百度智能云控制台](https://cloud.baidu.com/)

3. **阿里通义千问**
   - API地址：`https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions`
   - 模型：`qwen-plus`
   - 获取API密钥：[阿里云控制台](https://dashscope.console.aliyun.com/)

4. **OpenAI**
   - API地址：`https://api.openai.com/v1/chat/completions`
   - 模型：`gpt-4`
   - 获取API密钥：[OpenAI官网](https://platform.openai.com/)

### 配置示例

```typescript
import { AIConfig } from '../config/AIConfig';

// 设置API密钥
AIConfig.setAPIKey(AIConfig.PROVIDER_HUAWEI, "your-api-key-here");

// 切换AI提供商
AIConfig.setCurrentProvider(AIConfig.PROVIDER_HUAWEI);
```

## 数据模型

### MathQuestion（题目）
```typescript
interface MathQuestion {
  id: number;                          // 题目ID
  type: "choice" | "judgment";         // 题目类型
  difficulty: "easy" | "medium" | "hard"; // 难度级别
  question: string;                    // 题目描述
  graph: Graph | null;                 // 图形数据
  options: string[] | null;            // 选项（选择题）
  correctAnswer: number;               // 正确答案
  explanation: string;                 // 解析
}
```

### Graph（图形）
```typescript
interface Graph {
  type: string;                        // 图形类型
  points: Array<{x: number, y: number, label: string}>; // 点坐标
  lines: Array<{from: number, to: number}> | null;      // 线条连接
}
```

## 主要组件

### AIService
AI服务类，负责与AI大模型交互，生成奥数题目。

主要方法：
- `configure(apiUrl, apiKey)` - 配置AI服务
- `generateQuestion(difficulty, type)` - 生成题目
- `callAI(prompt)` - 调用AI接口
- `parseAIResponse(response, difficulty, type)` - 解析AI响应

### QuestionManager
题目管理服务，负责题目的生成、缓存和历史记录管理。

主要方法：
- `generateNewQuestion(difficulty, type)` - 生成新题目
- `getCurrentQuestion()` - 获取当前题目
- `getHistoryQuestions()` - 获取历史题目
- `clearHistory()` - 清空历史记录

### AIConfig
AI配置管理，负责配置和管理AI服务参数。

主要方法：
- `getCurrentAPIConfig()` - 获取当前API配置
- `setAPIKey(provider, apiKey)` - 设置API密钥
- `setCurrentProvider(provider)` - 设置当前提供商
- `getAvailableProviders()` - 获取可用的提供商列表

## 图形渲染

应用使用Canvas组件实现图形的动态渲染：

1. **支持的图形类型**
   - 正方形（square）
   - 三角形（triangle）
   - 圆形（circle）
   - 可扩展其他图形

2. **渲染配置**
   - Canvas尺寸：300x300
   - 线条样式：2px，蓝色
   - 点样式：半径4px，红色
   - 文字样式：16px，黑色

## 权限说明

应用需要以下权限：

```json5
{
  "requestPermissions": [
    {
      "name": "ohos.permission.INTERNET"
    }
  ]
}
```

- `INTERNET` - 用于调用AI服务API

## 构建和发布

### 构建Debug版本
```bash
hvigorw assembleHap --mode module -p module=entry@default -p product=default
```

### 构建Release版本
```bash
hvigorw assembleHap --mode module -p module=entry@default -p product=default -p buildMode=release
```

### 签名配置
在 `build-profile.json5` 中配置签名信息：

```json5
{
  "app": {
    "signingConfigs": [
      {
        "name": "default",
        "type": "HarmonyOS",
        "material": {
          "certpath": "/path/to/cert.cer",
          "storePassword": "your-password",
          "keyAlias": "your-key-alias",
          "keyPassword": "your-key-password",
          "profile": "/path/to/profile.p7b",
          "signAlg": "SHA256withECDSA",
          "storeFile": "/path/to/.p12"
        }
      }
    ]
  }
}
```

## 常见问题

### 1. AI服务调用失败
- 检查API密钥是否正确
- 检查网络连接
- 检查API地址是否正确

### 2. 题目生成慢
- 检查AI服务的响应时间
- 可以调整 `temperature` 和 `maxTokens` 参数

### 3. 图形不显示
- 检查图形数据格式是否正确
- 检查Canvas组件是否正确初始化

## 技术栈

- **开发框架**：HarmonyOS ArkTS
- **UI框架**：ArkUI
- **网络请求**：@ohos.net.http
- **数据存储**：@ohos.data.preferences
- **图形渲染**：CanvasRenderingContext2D

## 版本历史

### v1.0.0 (2024-02-04)
- ✅ 初始版本发布
- ✅ 支持AI生成题目
- ✅ 支持选择题和判断题
- ✅ 支持图形渲染
- ✅ 支持详细解析
- ✅ 支持多AI平台

## 贡献指南

欢迎提交Issue和Pull Request！

## 许可证

MIT License

## 联系方式

如有问题或建议，请通过以下方式联系：
- 提交Issue
- 发送邮件

## 致谢

感谢以下开源项目和AI服务提供商：
- 华为云盘古
- 百度文心
- 阿里通义千问
- OpenAI
