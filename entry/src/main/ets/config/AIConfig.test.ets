import { describe, it, expect, beforeEach, afterEach } from '@ohos/hypium';
import { AIConfig } from './AIConfig';
import hilog from '@ohos.hilog';

/**
 * AIConfig单元测试
 * 测试AI配置管理的核心功能
 */
export default function AIConfigTest() {
  describe('AIConfig', () => {
    beforeEach(() => {
      // 重置配置
      AIConfig.currentProvider = AIConfig.PROVIDER_HUAWEI;
    });

    afterEach(() => {
      // 清理
    });

    /**
     * 测试提供商常量定义
     */
    it('should have correct provider constants', () => {
      expect(AIConfig.PROVIDER_HUAWEI).assertEqual("huawei");
      expect(AIConfig.PROVIDER_BAIDU).assertEqual("baidu");
      expect(AIConfig.PROVIDER_ALIBABA).assertEqual("alibaba");
      expect(AIConfig.PROVIDER_OPENAI).assertEqual("openai");
    });

    /**
     * 测试获取当前API配置
     */
    it('should get current API config', () => {
      const config = AIConfig.getCurrentAPIConfig();
      expect(config).not.toBeNull();
      expect(config.apiUrl).not.toBeNull();
      expect(config.apiKey).not.toBeNull();
      expect(config.modelName).not.toBeNull();
    });

    /**
     * 测试设置API密钥
     */
    it('should set API key for provider', () => {
      const testKey = "test-api-key-12345";
      AIConfig.setAPIKey(AIConfig.PROVIDER_HUAWEI, testKey);

      const config = AIConfig.apiConfigs.get(AIConfig.PROVIDER_HUAWEI);
      expect(config).not.toBeNull();
      expect(config!.apiKey).assertEqual(testKey);
    });

    /**
     * 测试设置当前提供商
     */
    it('should set current provider', () => {
      AIConfig.setCurrentProvider(AIConfig.PROVIDER_BAIDU);
      expect(AIConfig.currentProvider).assertEqual(AIConfig.PROVIDER_BAIDU);

      AIConfig.setCurrentProvider(AIConfig.PROVIDER_OPENAI);
      expect(AIConfig.currentProvider).assertEqual(AIConfig.PROVIDER_OPENAI);
    });

    /**
     * 测试设置无效提供商
     */
    it('should not set invalid provider', () => {
      const originalProvider = AIConfig.currentProvider;
      AIConfig.setCurrentProvider("invalid-provider");
      expect(AIConfig.currentProvider).assertEqual(originalProvider);
    });

    /**
     * 测试获取华为云配置
     */
    it('should get Huawei config', () => {
      AIConfig.setCurrentProvider(AIConfig.PROVIDER_HUAWEI);
      const config = AIConfig.getCurrentAPIConfig();
      expect(config.apiUrl).toContain("pangu.huawei.com");
      expect(config.modelName).assertEqual("pangu-chat");
    });

    /**
     * 测试获取百度配置
     */
    it('should get Baidu config', () => {
      AIConfig.setCurrentProvider(AIConfig.PROVIDER_BAIDU);
      const config = AIConfig.getCurrentAPIConfig();
      expect(config.apiUrl).toContain("baidubce.com");
      expect(config.modelName).assertEqual("ernie-bot");
    });

    /**
     * 测试获取阿里配置
     */
    it('should get Alibaba config', () => {
      AIConfig.setCurrentProvider(AIConfig.PROVIDER_ALIBABA);
      const config = AIConfig.getCurrentAPIConfig();
      expect(config.apiUrl).toContain("aliyuncs.com");
      expect(config.modelName).assertEqual("qwen-plus");
    });

    /**
     * 测试获取OpenAI配置
     */
    it('should get OpenAI config', () => {
      AIConfig.setCurrentProvider(AIConfig.PROVIDER_OPENAI);
      const config = AIConfig.getCurrentAPIConfig();
      expect(config.apiUrl).toContain("openai.com");
      expect(config.modelName).assertEqual("gpt-4");
    });

    /**
     * 测试题目配置常量
     */
    it('should have correct question config', () => {
      const questionConfig = AIConfig.QUESTION_CONFIG;

      // 验证难度级别
      expect(questionConfig.difficulties.length).assertEqual(3);
      expect(questionConfig.difficulties).toContain("easy");
      expect(questionConfig.difficulties).toContain("medium");
      expect(questionConfig.difficulties).toContain("hard");

      // 验证题目类型
      expect(questionConfig.types.length).assertEqual(2);
      expect(questionConfig.types).toContain("choice");
      expect(questionConfig.types).toContain("judgment");

      // 验证生成参数
      expect(questionConfig.temperature).assertLarger(0);
      expect(questionConfig.temperature).assertLessEqual(1);
      expect(questionConfig.maxTokens).assertLarger(0);
      expect(questionConfig.timeout).assertLarger(0);
    });

    /**
     * 测试图形配置常量
     */
    it('should have correct graph config', () => {
      const graphConfig = AIConfig.GRAPH_CONFIG;

      // 验证Canvas尺寸
      expect(graphConfig.canvasWidth).assertLarger(0);
      expect(graphConfig.canvasHeight).assertLarger(0);

      // 验证线条样式
      expect(graphConfig.lineWidth).assertLarger(0);
      expect(graphConfig.lineColor).not.toBeNull();

      // 验证点的样式
      expect(graphConfig.pointRadius).assertLarger(0);
      expect(graphConfig.pointColor).not.toBeNull();

      // 验证文字样式
      expect(graphConfig.fontSize).assertLarger(0);
      expect(graphConfig.fontColor).not.toBeNull();

      // 验证背景色
      expect(graphConfig.backgroundColor).not.toBeNull();
    });

    /**
     * 测试获取可用的提供商列表
     */
    it('should get available providers', () => {
      const providers = AIConfig.getAvailableProviders();
      expect(providers.length).assertEqual(4);

      // 验证每个提供商都有key和name
      for (const provider of providers) {
        expect(provider.key).not.toBeNull();
        expect(provider.name).not.toBeNull();
      }

      // 验证提供商名称
      const providerNames = providers.map(p => p.name);
      expect(providerNames).toContain("华为云盘古");
      expect(providerNames).toContain("百度文心");
      expect(providerNames).toContain("阿里通义千问");
      expect(providerNames).toContain("OpenAI");
    });

    /**
     * 测试API配置数据结构
     */
    it('should have correct API config structure', () => {
      const config = AIConfig.getCurrentAPIConfig();

      expect(config.apiUrl).not.toBeNull();
      expect(config.apiUrl.length).assertLarger(0);

      expect(config.apiKey).not.toBeNull();
      expect(config.apiKey.length).assertLarger(0);

      expect(config.modelName).not.toBeNull();
      expect(config.modelName.length).assertLarger(0);
    });

    /**
     * 测试多个提供商的API密钥设置
     */
    it('should set API keys for multiple providers', () => {
      const huaweiKey = "huawei-key-123";
      const baiduKey = "baidu-key-456";
      const openaiKey = "openai-key-789";

      AIConfig.setAPIKey(AIConfig.PROVIDER_HUAWEI, huaweiKey);
      AIConfig.setAPIKey(AIConfig.PROVIDER_BAIDU, baiduKey);
      AIConfig.setAPIKey(AIConfig.PROVIDER_OPENAI, openaiKey);

      const huaweiConfig = AIConfig.apiConfigs.get(AIConfig.PROVIDER_HUAWEI);
      const baiduConfig = AIConfig.apiConfigs.get(AIConfig.PROVIDER_BAIDU);
      const openaiConfig = AIConfig.apiConfigs.get(AIConfig.PROVIDER_OPENAI);

      expect(huaweiConfig!.apiKey).assertEqual(huaweiKey);
      expect(baiduConfig!.apiKey).assertEqual(baiduKey);
      expect(openaiConfig!.apiKey).assertEqual(openaiKey);
    });

    /**
     * 测试切换提供商后获取正确配置
     */
    it('should get correct config after switching providers', () => {
      AIConfig.setCurrentProvider(AIConfig.PROVIDER_HUAWEI);
      const huaweiConfig = AIConfig.getCurrentAPIConfig();
      expect(huaweiConfig.modelName).assertEqual("pangu-chat");

      AIConfig.setCurrentProvider(AIConfig.PROVIDER_BAIDU);
      const baiduConfig = AIConfig.getCurrentAPIConfig();
      expect(baiduConfig.modelName).assertEqual("ernie-bot");

      AIConfig.setCurrentProvider(AIConfig.PROVIDER_OPENAI);
      const openaiConfig = AIConfig.getCurrentAPIConfig();
      expect(openaiConfig.modelName).assertEqual("gpt-4");
    });

    /**
     * 测试配置值的有效性
     */
    it('should have valid config values', () => {
      const questionConfig = AIConfig.QUESTION_CONFIG;
      const graphConfig = AIConfig.GRAPH_CONFIG;

      // 验证温度值在有效范围内
      expect(questionConfig.temperature).assertLessEqual(1);
      expect(questionConfig.temperature).assertLarger(0);

      // 验证token数为正整数
      expect(questionConfig.maxTokens).assertLarger(0);

      // 验证超时时间为正整数
      expect(questionConfig.timeout).assertLarger(0);

      // 验证Canvas尺寸为正整数
      expect(graphConfig.canvasWidth).assertLarger(0);
      expect(graphConfig.canvasHeight).assertLarger(0);

      // 验证线条宽度为正整数
      expect(graphConfig.lineWidth).assertLarger(0);

      // 验证点半径为正整数
      expect(graphConfig.pointRadius).assertLarger(0);

      // 验证字体大小为正整数
      expect(graphConfig.fontSize).assertLarger(0);
    });
  });
}
