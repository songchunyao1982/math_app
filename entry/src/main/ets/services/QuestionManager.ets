import { AIService, MathQuestion } from './AIService';
import { AIConfig } from '../config/AIConfig';
import preferences from '@ohos.data.preferences';
import hilog from '@ohos.hilog';

/**
 * 题目管理服务
 * 负责题目的生成、缓存、历史记录等功能
 */
export class QuestionManager {
  private static instance: QuestionManager;
  private aiService: AIService;
  private currentQuestion: MathQuestion | null = null;
  private questionHistory: MathQuestion[] = [];
  private preferences: preferences.Preferences | null = null;

  private constructor() {
    this.aiService = AIService.getInstance();
    this.initPreferences();
  }

  public static getInstance(): QuestionManager {
    if (!QuestionManager.instance) {
      QuestionManager.instance = new QuestionManager();
    }
    return QuestionManager.instance;
  }

  /**
   * 初始化首选项存储
   */
  private async initPreferences() {
    try {
      const context = getContext(this);
      this.preferences = await preferences.getPreferences(context, 'question_preferences');
      await this.loadHistory();
    } catch (error) {
      hilog.error(0x0000, 'QuestionManager', '初始化首选项失败: %{public}s', JSON.stringify(error));
    }
  }

  /**
   * 加载历史题目
   */
  private async loadHistory() {
    try {
      if (this.preferences) {
        const historyJson = await this.preferences.get('question_history', '[]') as string;
        this.questionHistory = JSON.parse(historyJson);
      }
    } catch (error) {
      hilog.error(0x0000, 'QuestionManager', '加载历史题目失败: %{public}s', JSON.stringify(error));
    }
  }

  /**
   * 保存历史题目
   */
  private async saveHistory() {
    try {
      if (this.preferences) {
        await this.preferences.put('question_history', JSON.stringify(this.questionHistory));
        await this.preferences.flush();
      }
    } catch (error) {
      hilog.error(0x0000, 'QuestionManager', '保存历史题目失败: %{public}s', JSON.stringify(error));
    }
  }

  /**
   * 配置AI服务
   */
  public configureAI(apiUrl: string, apiKey: string): void {
    this.aiService.configure(apiUrl, apiKey);
  }

  /**
   * 生成新题目
   */
  public async generateNewQuestion(difficulty: string = "medium", type: string = "choice"): Promise<MathQuestion> {
    try {
      // 配置AI服务
      const apiConfig = AIConfig.getCurrentAPIConfig();
      this.aiService.configure(apiConfig.apiUrl, apiConfig.apiKey);

      // 生成题目
      const question = await this.aiService.generateQuestion(difficulty, type);
      this.currentQuestion = question;

      // 添加到历史记录
      this.addToHistory(question);

      return question;
    } catch (error) {
      hilog.error(0x0000, 'QuestionManager', '生成题目失败: %{public}s', JSON.stringify(error));
      throw error;
    }
  }

  /**
   * 添加题目到历史记录
   */
  private addToHistory(question: MathQuestion): void {
    this.questionHistory.unshift(question);

    // 最多保存100条历史记录
    if (this.questionHistory.length > 100) {
      this.questionHistory = this.questionHistory.slice(0, 100);
    }

    // 异步保存
    this.saveHistory();
  }

  /**
   * 获取当前题目
   */
  public getCurrentQuestion(): MathQuestion | null {
    return this.currentQuestion;
  }

  /**
   * 获取历史题目
   */
  public getHistoryQuestions(): MathQuestion[] {
    return this.questionHistory;
  }

  /**
   * 根据ID获取题目
   */
  public getQuestionById(id: number): MathQuestion | null {
    return this.questionHistory.find(q => q.id === id) || null;
  }

  /**
   * 清空历史记录
   */
  public async clearHistory(): Promise<void> {
    this.questionHistory = [];
    await this.saveHistory();
  }

  /**
   * 统计答对题目数
   */
  public getCorrectCount(): number {
    // 这里需要记录用户的答题情况
    // 可以扩展为存储答题记录
    return 0;
  }

  /**
   * 统计答错题目数
   */
  public getWrongCount(): number {
    return 0;
  }

  /**
   * 获取正确率
   */
  public getAccuracy(): number {
    const correct = this.getCorrectCount();
    const total = this.getCorrectCount() + this.getWrongCount();
    return total > 0 ? Math.round((correct / total) * 100) : 0;
  }
}

// 答题记录接口
export interface AnswerRecord {
  questionId: number;
  userAnswer: string;
  isCorrect: boolean;
  timestamp: number;
  timeSpent: number; // 答题用时（毫秒）
}
