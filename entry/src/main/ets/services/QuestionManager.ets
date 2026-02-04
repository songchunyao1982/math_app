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
  private answerRecords: AnswerRecord[] = [];
  private preferences: preferences.Preferences | null = null;
  private isInitialized: boolean = false;

  private constructor() {
    this.aiService = AIService.getInstance();
  }

  public static getInstance(): QuestionManager {
    if (!QuestionManager.instance) {
      QuestionManager.instance = new QuestionManager();
    }
    return QuestionManager.instance;
  }

  /**
   * 初始化首选项存储
   * @param context UI上下文，用于访问preferences
   */
  public async initPreferences(context?: Context): Promise<void> {
    if (this.isInitialized) {
      return;
    }

    try {
      // 如果提供了context，使用它；否则尝试获取
      const ctx = context || getContext(this);
      this.preferences = await preferences.getPreferences(ctx, 'question_preferences');
      await this.loadHistory();
      await this.loadAnswerRecords();
      this.isInitialized = true;
    } catch (error) {
      hilog.error(0x0000, 'QuestionManager', '初始化首选项失败: %{public}s', JSON.stringify(error));
      // 不抛出错误，允许在没有preferences的情况下继续运行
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
      // 验证参数
      if (!["easy", "medium", "hard"].includes(difficulty)) {
        hilog.warn(0x0000, 'QuestionManager', '无效的难度级别: %{public}s', difficulty);
        difficulty = "medium";
      }
      if (!["choice", "judgment"].includes(type)) {
        hilog.warn(0x0000, 'QuestionManager', '无效的题目类型: %{public}s', type);
        type = "choice";
      }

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
    this.saveHistory().catch(error => {
      hilog.error(0x0000, 'QuestionManager', '保存历史记录失败: %{public}s', JSON.stringify(error));
    });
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
    return this.answerRecords.filter(record => record.isCorrect).length;
  }

  /**
   * 统计答错题目数
   */
  public getWrongCount(): number {
    return this.answerRecords.filter(record => !record.isCorrect).length;
  }

  /**
   * 记录答题结果
   */
  public recordAnswer(questionId: number, userAnswer: string, isCorrect: boolean, timeSpent: number = 0): void {
    const record: AnswerRecord = {
      questionId,
      userAnswer,
      isCorrect,
      timestamp: Date.now(),
      timeSpent
    };
    this.answerRecords.push(record);

    // 最多保存1000条答题记录
    if (this.answerRecords.length > 1000) {
      this.answerRecords = this.answerRecords.slice(-1000);
    }

    // 异步保存答题记录
    this.saveAnswerRecords().catch(error => {
      hilog.error(0x0000, 'QuestionManager', '保存答题记录失败: %{public}s', JSON.stringify(error));
    });
  }

  /**
   * 保存答题记录
   */
  private async saveAnswerRecords(): Promise<void> {
    if (!this.preferences) {
      return;
    }

    try {
      await this.preferences.put('answer_records', JSON.stringify(this.answerRecords));
      await this.preferences.flush();
    } catch (error) {
      hilog.error(0x0000, 'QuestionManager', '保存答题记录失败: %{public}s', JSON.stringify(error));
    }
  }

  /**
   * 加载答题记录
   */
  private async loadAnswerRecords(): Promise<void> {
    if (!this.preferences) {
      return;
    }

    try {
      const recordsJson = await this.preferences.get('answer_records', '[]') as string;
      this.answerRecords = JSON.parse(recordsJson);
    } catch (error) {
      hilog.error(0x0000, 'QuestionManager', '加载答题记录失败: %{public}s', JSON.stringify(error));
    }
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
