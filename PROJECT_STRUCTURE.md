# 项目结构说明

本文档详细说明了奥数练习鸿蒙应用的项目结构和各文件的作用。

## 目录树

```
math_app/
├── AppScope/                          # 应用全局作用域
│   ├── app.json5                      # 应用配置文件
│   └── resources/                     # 应用资源文件
│       ├── base/                      # 基础资源
│       │   ├── element/
│       │   │   └── string.json        # 应用字符串资源
│       │   └── profile/
│       │       └── main_pages.json    # 应用页面配置
│       └── zh_CN/                     # 中文资源
│           └── element/
│               └── string.json        # 中文字符串资源
│
├── entry/                             # 主模块（应用入口）
│   ├── build-profile.json5            # 模块构建配置
│   ├── hvigorfile.ts                  # 模块构建脚本
│   └── src/main/
│       ├── ets/                       # TypeScript源代码
│       │   ├── config/                # 配置模块
│       │   │   └── AIConfig.ets       # AI服务配置管理
│       │   │
│       │   ├── services/              # 服务层
│       │   │   ├── AIService.ets      # AI大模型接口服务
│       │   │   └── QuestionManager.ets # 题目管理服务
│       │   │
│       │   ├── pages/                 # 页面层
│       │   │   ├── Index.ets          # 主页面（基础版）
│       │   │   └── EnhancedIndex.ets  # 主页面（增强版，推荐使用）
│       │   │
│       │   └── entryability/          # 应用能力层
│       │       └── EntryAbility.ets   # 应用入口能力
│       │
│       ├── module.json5               # 模块配置文件
│       │
│       └── resources/                 # 模块资源文件
│           ├── base/                  # 基础资源
│           │   ├── element/
│           │   │   ├── color.json     # 颜色资源
│           │   │   └── string.json    # 字符串资源
│           │   └── profile/
│           │       └── main_pages.json # 页面配置
│           └── zh_CN/                 # 中文资源
│               └── element/
│                   └── string.json    # 中文字符串资源
│
├── build-profile.json5                # 项目构建配置
├── config.example.json                # AI配置示例文件
├── hvigorfile.ts                      # 项目构建脚本
├── oh-package.json5                   # 项目依赖配置
├── .gitignore                         # Git忽略文件配置
├── README.md                          # 项目说明文档
└── PROJECT_STRUCTURE.md               # 本文件 - 项目结构说明
```

## 核心文件说明

### 1. 配置文件

#### build-profile.json5（项目级）
- **位置**：`/build-profile.json5`
- **作用**：定义项目的编译SDK版本、兼容SDK版本、构建模式等
- **关键配置**：
  - `compileSdkVersion`: 编译使用的SDK版本（12）
  - `compatibleSdkVersion`: 兼容的最低SDK版本（12）
  - `runtimeOS`: 运行时操作系统（HarmonyOS）

#### build-profile.json5（模块级）
- **位置**：`/entry/build-profile.json5`
- **作用**：定义entry模块的构建配置
- **关键配置**：
  - `apiType`: API类型（stageMode）
  - `targets`: 构建目标配置

#### module.json5
- **位置**：`/entry/src/main/module.json5`
- **作用**：定义模块的元数据和配置
- **关键配置**：
  - `name`: 模块名称（entry）
  - `deviceTypes`: 支持的设备类型（default, tablet）
  - `abilities`: 应用能力配置
  - `requestPermissions`: 权限申请（INTERNET）

#### oh-package.json5
- **位置**：`/oh-package.json5`
- **作用**：定义项目的依赖包和开发依赖
- **关键配置**：
  - `dependencies`: 运行时依赖
  - `devDependencies`: 开发依赖

### 2. 应用入口

#### EntryAbility.ets
- **位置**：`/entry/src/main/ets/entryability/EntryAbility.ets`
- **作用**：应用的入口类，管理应用的生命周期
- **主要方法**：
  - `onCreate()`: 应用创建时调用
  - `onDestroy()`: 应用销毁时调用
  - `onWindowStageCreate()`: 窗口阶段创建时调用
  - `onForeground()`: 应用进入前台时调用
  - `onBackground()`: 应用进入后台时调用

### 3. 配置模块

#### AIConfig.ets
- **位置**：`/entry/src/main/ets/config/AIConfig.ets`
- **作用**：管理AI服务的配置
- **主要功能**：
  - 定义支持的AI服务提供商
  - 管理API配置（URL、密钥、模型名称）
  - 提供配置切换和获取方法
  - 定义图形渲染配置
  - 定义题目生成参数

**支持的AI提供商**：
- 华为云盘古（huawei）
- 百度文心（baidu）
- 阿里通义千问（alibaba）
- OpenAI（openai）

### 4. 服务层

#### AIService.ets
- **位置**：`/entry/src/main/ets/services/AIService.ets`
- **作用**：与AI大模型交互，生成奥数题目
- **主要方法**：
  - `configure(apiUrl, apiKey)`: 配置AI服务
  - `generateQuestion(difficulty, type)`: 生成题目
  - `callAI(prompt)`: 调用AI接口
  - `parseAIResponse(response, difficulty, type)`: 解析AI响应
  - `parseGraphData(graphData)`: 解析图形数据
  - `getDefaultQuestion(difficulty, type)`: 获取默认题目

**数据模型**：
- `MathQuestion`: 题目数据结构
- `Graph`: 图形数据结构

#### QuestionManager.ets
- **位置**：`/entry/src/main/ets/services/QuestionManager.ets`
- **作用**：管理题目的生成、缓存和历史记录
- **主要方法**：
  - `generateNewQuestion(difficulty, type)`: 生成新题目
  - `getCurrentQuestion()`: 获取当前题目
  - `getHistoryQuestions()`: 获取历史题目
  - `getQuestionById(id)`: 根据ID获取题目
  - `clearHistory()`: 清空历史记录
  - `getCorrectCount()`: 统计答对题目数
  - `getWrongCount()`: 统计答错题目数
  - `getAccuracy()`: 获取正确率

**存储方式**：
- 使用 `@ohos.data.preferences` 进行本地存储
- 最多保存100条历史记录

### 5. 页面层

#### Index.ets
- **位置**：`/entry/src/main/ets/pages/Index.ets`
- **作用**：基础版主页面
- **特点**：
  - 简单的题目展示和答题功能
  - 支持选择题和判断题
  - 支持图形渲染
  - 显示题目解析
  - 使用模拟数据生成题目

#### EnhancedIndex.ets
- **位置**：`/entry/src/main/ets/pages/EnhancedIndex.ets`
- **作用**：增强版主页面（推荐使用）
- **特点**：
  - 集成AI服务和题目管理器
  - 支持设置界面（题型、难度、AI提供商）
  - 更好的用户体验
  - 实时AI生成题目
  - 显示当前使用的AI提供商

**主要组件**：
- `@Builder QuestionGraph()`: 图形渲染组件
- `@Builder SettingsDialog()`: 设置弹窗组件

### 6. 资源文件

#### color.json
- **位置**：`/entry/src/main/resources/base/element/color.json`
- **作用**：定义应用使用的颜色资源
- **主要颜色**：
  - `start_window_background`: 启动窗口背景色
  - `primary_color`: 主题色
  - `success_color`: 成功色
  - `error_color`: 错误色
  - `warning_color`: 警告色
  - `text_primary`: 主要文字颜色
  - `text_secondary`: 次要文字颜色
  - `background_light`: 浅色背景

#### string.json
- **位置**：多个位置
  - `/AppScope/resources/base/element/string.json`
  - `/AppScope/resources/zh_CN/element/string.json`
  - `/entry/src/main/resources/base/element/string.json`
  - `/entry/src/main/resources/zh_CN/element/string.json`
- **作用**：定义应用的字符串资源，支持国际化

#### main_pages.json
- **位置**：多个位置
  - `/AppScope/resources/base/profile/main_pages.json`
  - `/entry/src/main/resources/base/profile/main_pages.json`
- **作用**：定义应用的页面路由配置

## 数据流

### 1. 题目生成流程

```
用户点击"下一题"
    ↓
EnhancedIndex.generateNewQuestion()
    ↓
QuestionManager.generateNewQuestion()
    ↓
AIService.generateQuestion()
    ↓
AIService.buildPrompt() → 构建提示词
    ↓
AIService.callAI() → 调用AI接口
    ↓
AIService.parseAIResponse() → 解析响应
    ↓
QuestionManager.addToHistory() → 保存到历史
    ↓
UI更新显示题目
```

### 2. 答题流程

```
用户选择答案
    ↓
更新 userAnswer 状态
    ↓
点击"提交答案"
    ↓
checkAnswer()
    ↓
showAnswer = true
    ↓
显示解析和正确答案
```

### 3. 设置流程

```
用户点击设置按钮
    ↓
showSettings = true
    ↓
显示设置弹窗
    ↓
用户选择配置
    ↓
更新配置状态
    ↓
点击"确定"
    ↓
应用配置并生成新题目
```

## 技术架构

### 分层架构

```
┌─────────────────────────────────────┐
│         UI Layer (Pages)            │
│  - Index.ets                        │
│  - EnhancedIndex.ets                │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│      Service Layer (Services)       │
│  - AIService.ets                    │
│  - QuestionManager.ets              │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│      Config Layer (Config)          │
│  - AIConfig.ets                     │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│      Platform Layer (HarmonyOS)     │
│  - HTTP                             │
│  - Preferences                      │
│  - Canvas                           │
└─────────────────────────────────────┘
```

### 设计模式

1. **单例模式**
   - `AIService`: 确保只有一个AI服务实例
   - `QuestionManager`: 确保只有一个题目管理器实例

2. **工厂模式**
   - `getDefaultQuestion()`: 根据参数创建默认题目

3. **观察者模式**
   - 使用 `@State` 装饰器实现响应式UI更新

## 扩展建议

### 1. 添加新题型
- 在 `AIService.ets` 中扩展 `buildPrompt()` 方法
- 在 `EnhancedIndex.ets` 中添加对应的UI组件

### 2. 添加新的AI提供商
- 在 `AIConfig.ets` 中添加新的提供商配置
- 在 `AIService.ets` 中适配新的API格式

### 3. 增强图形功能
- 扩展 `Graph` 接口支持更多图形类型
- 在 `AIService.ets` 中添加新的图形解析逻辑
- 在页面中添加新的图形渲染方法

### 4. 添加用户统计
- 在 `QuestionManager.ets` 中添加答题记录
- 实现统计功能（正确率、答题速度等）

### 5. 添加题目标签
- 在 `MathQuestion` 接口中添加标签字段
- 实现按标签筛选题目功能

## 注意事项

1. **API密钥安全**
   - 不要将API密钥提交到版本控制系统
   - 建议使用环境变量或配置管理工具

2. **网络权限**
   - 确保在 `module.json5` 中声明了 `INTERNET` 权限

3. **兼容性**
   - 应用支持 HarmonyOS 5.0+
   - 使用 API Level 12

4. **性能优化**
   - 使用懒加载优化页面性能
   - 合理使用缓存减少AI调用次数

5. **错误处理**
   - 所有网络请求都需要错误处理
   - 提供友好的错误提示

## 相关文档

- [README.md](./README.md) - 项目说明文档
- [config.example.json](./config.example.json) - AI配置示例
- [.gitignore](./.gitignore) - Git忽略配置

## 更新日志

- 2024-02-04: 创建项目结构说明文档
