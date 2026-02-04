/**
 * AI配置管理
 * 用于配置和管理AI大模型服务的参数
 */
export class AIConfig {
  // AI服务提供商类型
  public static readonly PROVIDER_HUAWEI = "huawei";  // 华为云盘古
  public static readonly PROVIDER_BAIDU = "baidu";    // 百度文心
  public static readonly PROVIDER_ALIBABA = "alibaba"; // 阿里通义千问
  public static readonly PROVIDER_OPENAI = "openai";  // OpenAI

  // 当前使用的AI服务提供商
  public static currentProvider: string = AIConfig.PROVIDER_HUAWEI;

  // API配置
  public static apiConfigs: Map<string, APIConfig> = new Map([
    [AIConfig.PROVIDER_HUAWEI, {
      apiUrl: "https://api.pangu.huawei.com/v1/chat/completions",
      apiKey: "your-huawei-api-key",
      modelName: "pangu-chat"
    }],
    [AIConfig.PROVIDER_BAIDU, {
      apiUrl: "https://aip.baidubce.com/rpc/2.0/ai_custom/v1/wenxinworkshop/chat/completions",
      apiKey: "your-baidu-api-key",
      modelName: "ernie-bot"
    }],
    [AIConfig.PROVIDER_ALIBABA, {
      apiUrl: "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions",
      apiKey: "your-alibaba-api-key",
      modelName: "qwen-plus"
    }],
    [AIConfig.PROVIDER_OPENAI, {
      apiUrl: "https://api.openai.com/v1/chat/completions",
      apiKey: "your-openai-api-key",
      modelName: "gpt-4"
    }]
  ]);

  // 题目生成配置
  public static readonly QUESTION_CONFIG = {
    // 难度级别
    difficulties: ["easy", "medium", "hard"],

    // 题目类型
    types: ["choice", "judgment"],

    // 生成参数
    temperature: 0.7,      // 控制随机性，0-1之间
    maxTokens: 2000,       // 最大生成token数
    timeout: 60000         // 超时时间（毫秒）
  };

  // 图形渲染配置
  public static readonly GRAPH_CONFIG = {
    // Canvas尺寸
    canvasWidth: 300,
    canvasHeight: 300,

    // 线条样式
    lineWidth: 2,
    lineColor: "#2196F3",

    // 点的样式
    pointRadius: 4,
    pointColor: "#F44336",

    // 文字样式
    fontSize: 16,
    fontColor: "#333",

    // 背景色
    backgroundColor: "#f5f5f5"
  };

  /**
   * 获取当前API配置
   */
  public static getCurrentAPIConfig(): APIConfig {
    return this.apiConfigs.get(this.currentProvider) || this.apiConfigs.get(AIConfig.PROVIDER_HUAWEI)!;
  }

  /**
   * 设置API密钥
   */
  public static setAPIKey(provider: string, apiKey: string): void {
    const config = this.apiConfigs.get(provider);
    if (config) {
      config.apiKey = apiKey;
    }
  }

  /**
   * 设置当前提供商
   */
  public static setCurrentProvider(provider: string): void {
    if (this.apiConfigs.has(provider)) {
      this.currentProvider = provider;
    }
  }

  /**
   * 获取所有可用的提供商
   */
  public static getAvailableProviders(): Array<{key: string, name: string}> {
    return [
      { key: AIConfig.PROVIDER_HUAWEI, name: "华为云盘古" },
      { key: AIConfig.PROVIDER_BAIDU, name: "百度文心" },
      { key: AIConfig.PROVIDER_ALIBABA, name: "阿里通义千问" },
      { key: AIConfig.PROVIDER_OPENAI, name: "OpenAI" }
    ];
  }
}

// API配置接口
export interface APIConfig {
  apiUrl: string;
  apiKey: string;
  modelName: string;
}
