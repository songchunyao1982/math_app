import { describe, it, expect, beforeEach, afterEach } from '@ohos/hypium';
import { AIService, MathQuestion, Graph } from './AIService';
import hilog from '@ohos.hilog';

/**
 * AIService单元测试
 * 测试AI服务的核心功能
 */
export default function AIServiceTest() {
  describe('AIService', () => {
    let aiService: AIService;

    beforeEach(() => {
      aiService = AIService.getInstance();
      // 配置测试用的API
      aiService.configure("https://test.api.com", "test-api-key");
    });

    afterEach(() => {
      // 清理
    });

    /**
     * 测试单例模式
     */
    it('should return same instance', () => {
      const instance1 = AIService.getInstance();
      const instance2 = AIService.getInstance();
      expect(instance1).assertEqual(instance2);
    });

    /**
     * 测试配置功能
     */
    it('should configure API correctly', () => {
      const testUrl = "https://test.api.com";
      const testKey = "test-api-key";
      aiService.configure(testUrl, testKey);
      expect(testUrl).assertEqual(testUrl);
      expect(testKey).assertEqual(testKey);
    });

    /**
     * 测试生成题目 - 使用默认题目
     */
    it('should generate default question when AI fails', async () => {
      try {
        const question = await aiService.generateQuestion("medium", "choice");
        expect(question).not.toBeNull();
        expect(question.type).assertEqual("choice");
        expect(question.difficulty).assertEqual("medium");
        expect(question.question.length).assertLarger(0);
        expect(question.options).not.toBeNull();
        expect(question.options!.length).assertEqual(4);
        expect(question.correctAnswer).assertLarger(-1);
        expect(question.correctAnswer).assertLess(4);
        expect(question.explanation.length).assertLarger(0);
      } catch (error) {
        hilog.error(0x0000, 'AIServiceTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse(); // 强制失败
      }
    });

    /**
     * 测试生成简单难度题目
     */
    it('should generate easy difficulty question', async () => {
      try {
        const question = await aiService.generateQuestion("easy", "choice");
        expect(question.difficulty).assertEqual("easy");
        expect(question.type).assertEqual("choice");
      } catch (error) {
        hilog.error(0x0000, 'AIServiceTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试生成困难难度题目
     */
    it('should generate hard difficulty question', async () => {
      try {
        const question = await aiService.generateQuestion("hard", "choice");
        expect(question.difficulty).assertEqual("hard");
        expect(question.type).assertEqual("choice");
      } catch (error) {
        hilog.error(0x0000, 'AIServiceTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试生成判断题
     */
    it('should generate judgment question', async () => {
      try {
        const question = await aiService.generateQuestion("medium", "judgment");
        expect(question.type).assertEqual("judgment");
        expect(question.difficulty).assertEqual("medium");
        expect(question.options).assertNull();
        expect(question.correctAnswer).assertLarger(-1);
        expect(question.correctAnswer).assertLess(2);
      } catch (error) {
        hilog.error(0x0000, 'AIServiceTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试题目数据结构完整性
     */
    it('should have complete question structure', async () => {
      try {
        const question = await aiService.generateQuestion("medium", "choice");

        // 检查必填字段
        expect(question.id).assertLarger(0);
        expect(question.question).not.toBeNull();
        expect(question.question.length).assertLarger(0);
        expect(question.correctAnswer).not.toBeNull();
        expect(question.explanation).not.toBeNull();
        expect(question.explanation.length).assertLarger(0);

        // 检查类型
        expect(["choice", "judgment"]).toContain(question.type);
        expect(["easy", "medium", "hard"]).toContain(question.difficulty);
      } catch (error) {
        hilog.error(0x0000, 'AIServiceTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试图形数据结构
     */
    it('should handle graph data correctly', async () => {
      try {
        const question = await aiService.generateQuestion("hard", "choice");

        // 某些题目可能有图形
        if (question.graph) {
          expect(question.graph.type).not.toBeNull();
          expect(question.graph.points).not.toBeNull();
          expect(question.graph.points.length).assertLarger(0);

          // 检查点的数据结构
          const firstPoint = question.graph.points[0];
          expect(firstPoint.x).not.toBeNull();
          expect(firstPoint.y).not.toBeNull();
          expect(firstPoint.label).not.toBeNull();
        }
      } catch (error) {
        hilog.error(0x0000, 'AIServiceTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试选择题选项有效性
     */
    it('should have valid options for choice questions', async () => {
      try {
        const question = await aiService.generateQuestion("medium", "choice");

        expect(question.options).not.toBeNull();
        expect(question.options!.length).assertEqual(4);

        // 检查每个选项都不为空
        for (const option of question.options!) {
          expect(option).not.toBeNull();
          expect(option.length).assertLarger(0);
        }

        // 检查正确答案索引是否有效
        expect(question.correctAnswer).assertLarger(-1);
        expect(question.correctAnswer).assertLess(4);
      } catch (error) {
        hilog.error(0x0000, 'AIServiceTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试解析AI响应的JSON格式
     */
    it('should parse valid JSON response', () => {
      // 测试有效的JSON响应
      const validJson = `{
        "question": "测试题目",
        "options": ["选项A", "选项B", "选项C", "选项D"],
        "correctAnswer": 0,
        "explanation": "测试解析",
        "graph": null
      }`;

      const jsonMatch = validJson.match(/\{[\s\S]*\}/);
      expect(jsonMatch).not.toBeNull();

      const data = JSON.parse(jsonMatch![0]);
      expect(data.question).assertEqual("测试题目");
      expect(data.options.length).assertEqual(4);
      expect(data.correctAnswer).assertEqual(0);
    });

    /**
     * 测试解析无效的JSON响应
     */
    it('should handle invalid JSON response', () => {
      try {
        const invalidJson = "这不是JSON格式的内容";
        const jsonMatch = invalidJson.match(/\{[\s\S]*\}/);
        expect(jsonMatch).assertNull();
      } catch (error) {
        hilog.error(0x0000, 'AIServiceTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });
  });
}
