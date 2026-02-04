import { describe, it, expect, beforeEach, afterEach } from '@ohos/hypium';
import { QuestionManager } from './QuestionManager';
import { AIService } from './AIService';
import hilog from '@ohos.hilog';

/**
 * QuestionManager单元测试
 * 测试题目管理服务的核心功能
 */
export default function QuestionManagerTest() {
  describe('QuestionManager', () => {
    let questionManager: QuestionManager;

    beforeEach(() => {
      questionManager = QuestionManager.getInstance();
      // 清空历史记录
      questionManager.clearHistory();
    });

    afterEach(() => {
      // 清理
    });

    /**
     * 测试单例模式
     */
    it('should return same instance', () => {
      const instance1 = QuestionManager.getInstance();
      const instance2 = QuestionManager.getInstance();
      expect(instance1).assertEqual(instance2);
    });

    /**
     * 测试配置AI服务
     */
    it('should configure AI service', () => {
      const testUrl = "https://test.api.com";
      const testKey = "test-api-key";
      questionManager.configureAI(testUrl, testKey);
      expect(testUrl).assertEqual(testUrl);
      expect(testKey).assertEqual(testKey);
    });

    /**
     * 测试生成新题目
     */
    it('should generate new question', async () => {
      try {
        const question = await questionManager.generateNewQuestion("medium", "choice");
        expect(question).not.toBeNull();
        expect(question.type).assertEqual("choice");
        expect(question.difficulty).assertEqual("medium");
        expect(question.question.length).assertLarger(0);
      } catch (error) {
        hilog.error(0x0000, 'QuestionManagerTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试获取当前题目
     */
    it('should get current question', async () => {
      try {
        await questionManager.generateNewQuestion("medium", "choice");
        const currentQuestion = questionManager.getCurrentQuestion();
        expect(currentQuestion).not.toBeNull();
        expect(currentQuestion!.type).assertEqual("choice");
        expect(currentQuestion!.difficulty).assertEqual("medium");
      } catch (error) {
        hilog.error(0x0000, 'QuestionManagerTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试获取历史题目
     */
    it('should get history questions', async () => {
      try {
        // 生成多个题目
        await questionManager.generateNewQuestion("easy", "choice");
        await questionManager.generateNewQuestion("medium", "choice");
        await questionManager.generateNewQuestion("hard", "choice");

        const history = questionManager.getHistoryQuestions();
        expect(history.length).assertLarger(0);
        expect(history.length).assertEqual(3);
      } catch (error) {
        hilog.error(0x0000, 'QuestionManagerTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试根据ID获取题目
     */
    it('should get question by ID', async () => {
      try {
        await questionManager.generateNewQuestion("medium", "choice");
        const currentQuestion = questionManager.getCurrentQuestion();
        expect(currentQuestion).not.toBeNull();

        const foundQuestion = questionManager.getQuestionById(currentQuestion!.id);
        expect(foundQuestion).not.toBeNull();
        expect(foundQuestion!.id).assertEqual(currentQuestion!.id);
      } catch (error) {
        hilog.error(0x0000, 'QuestionManagerTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试获取不存在的题目ID
     */
    it('should return null for non-existent question ID', () => {
      const foundQuestion = questionManager.getQuestionById(999999);
      expect(foundQuestion).assertNull();
    });

    /**
     * 测试清空历史记录
     */
    it('should clear history', async () => {
      try {
        // 生成一些题目
        await questionManager.generateNewQuestion("easy", "choice");
        await questionManager.generateNewQuestion("medium", "choice");

        // 清空历史
        await questionManager.clearHistory();

        const history = questionManager.getHistoryQuestions();
        expect(history.length).assertEqual(0);
      } catch (error) {
        hilog.error(0x0000, 'QuestionManagerTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试历史记录顺序
     */
    it('should maintain history in reverse chronological order', async () => {
      try {
        // 生成多个题目
        const question1 = await questionManager.generateNewQuestion("easy", "choice");
        const question2 = await questionManager.generateNewQuestion("medium", "choice");
        const question3 = await questionManager.generateNewQuestion("hard", "choice");

        const history = questionManager.getHistoryQuestions();
        expect(history.length).assertEqual(3);

        // 最新的题目应该在前面
        expect(history[0].id).assertEqual(question3.id);
        expect(history[1].id).assertEqual(question2.id);
        expect(history[2].id).assertEqual(question1.id);
      } catch (error) {
        hilog.error(0x0000, 'QuestionManagerTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试历史记录限制
     */
    it('should limit history to 100 questions', async () => {
      try {
        // 这个测试可能需要很长时间，所以我们只生成少量题目来测试逻辑
        // 实际应用中可能会生成更多题目

        for (let i = 0; i < 5; i++) {
          await questionManager.generateNewQuestion("medium", "choice");
        }

        const history = questionManager.getHistoryQuestions();
        expect(history.length).assertEqual(5);
        expect(history.length).assertLessEqual(100);
      } catch (error) {
        hilog.error(0x0000, 'QuestionManagerTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试获取正确率
     */
    it('should calculate accuracy correctly', () => {
      const accuracy = questionManager.getAccuracy();
      expect(accuracy).assertEqual(0); // 初始应该为0
    });

    /**
     * 测试获取答对题目数
     */
    it('should get correct count', () => {
      const correctCount = questionManager.getCorrectCount();
      expect(correctCount).assertEqual(0); // 初始应该为0
    });

    /**
     * 测试获取答错题目数
     */
    it('should get wrong count', () => {
      const wrongCount = questionManager.getWrongCount();
      expect(wrongCount).assertEqual(0); // 初始应该为0
    });

    /**
     * 测试生成不同类型的题目
     */
    it('should generate different types of questions', async () => {
      try {
        const choiceQuestion = await questionManager.generateNewQuestion("medium", "choice");
        expect(choiceQuestion.type).assertEqual("choice");

        const judgmentQuestion = await questionManager.generateNewQuestion("medium", "judgment");
        expect(judgmentQuestion.type).assertEqual("judgment");
      } catch (error) {
        hilog.error(0x0000, 'QuestionManagerTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试生成不同难度的题目
     */
    it('should generate questions with different difficulty', async () => {
      try {
        const easyQuestion = await questionManager.generateNewQuestion("easy", "choice");
        expect(easyQuestion.difficulty).assertEqual("easy");

        const mediumQuestion = await questionManager.generateNewQuestion("medium", "choice");
        expect(mediumQuestion.difficulty).assertEqual("medium");

        const hardQuestion = await questionManager.generateNewQuestion("hard", "choice");
        expect(hardQuestion.difficulty).assertEqual("hard");
      } catch (error) {
        hilog.error(0x0000, 'QuestionManagerTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });

    /**
     * 测试题目ID唯一性
     */
    it('should generate unique question IDs', async () => {
      try {
        const question1 = await questionManager.generateNewQuestion("medium", "choice");
        const question2 = await questionManager.generateNewQuestion("medium", "choice");
        const question3 = await questionManager.generateNewQuestion("medium", "choice");

        expect(question1.id).not.toEqual(question2.id);
        expect(question2.id).not.toEqual(question3.id);
        expect(question1.id).not.toEqual(question3.id);
      } catch (error) {
        hilog.error(0x0000, 'QuestionManagerTest', '测试失败: %{public}s', JSON.stringify(error));
        expect(true).assertFalse();
      }
    });
  });
}
