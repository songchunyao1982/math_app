import http from '@ohos.net.http';
import hilog from '@ohos.hilog';

/**
 * AI服务类 - 用于生成奥数题目
 * 支持集成多种AI大模型API（如华为云盘古、百度文心等）
 */
export class AIService {
  private static instance: AIService;
  private apiUrl: string = "";
  private apiKey: string = "";

  private constructor() {}

  public static getInstance(): AIService {
    if (!AIService.instance) {
      AIService.instance = new AIService();
    }
    return AIService.instance;
  }

  /**
   * 配置AI服务
   * @param apiUrl AI服务的API地址
   * @param apiKey API密钥
   */
  public configure(apiUrl: string, apiKey: string): void {
    this.apiUrl = apiUrl;
    this.apiKey = apiKey;
  }

  /**
   * 生成奥数题目
   * @param difficulty 难度级别
   * @param type 题目类型
   * @returns 生成的题目
   */
  public async generateQuestion(difficulty: string = "medium", type: string = "choice"): Promise<MathQuestion> {
    const prompt = this.buildPrompt(difficulty, type);

    try {
      const response = await this.callAI(prompt);
      return this.parseAIResponse(response, difficulty, type);
    } catch (error) {
      hilog.error(0x0000, 'AIService', '生成题目失败: %{public}s', JSON.stringify(error));
      // 返回一个默认题目
      return this.getDefaultQuestion(difficulty, type);
    }
  }

  /**
   * 构建AI提示词
   */
  private buildPrompt(difficulty: string, type: string): string {
    const difficultyMap = {
      "easy": "简单",
      "medium": "中等",
      "hard": "困难"
    };

    const typeMap = {
      "choice": "选择题",
      "judgment": "判断题"
    };

    return `请生成一道${difficultyMap[difficulty]}难度的${typeMap[type]}，要求：
1. 题目适合中小学生练习
2. 包含详细的解析过程
3. ${type === "choice" ? "提供4个选项（A、B、C、D），其中只有一个是正确的" : "判断题需要明确说明答案是对还是错"}
4. 如果题目需要图形辅助理解，请用文字描述图形的绘制方式
5. 解析要详细，包含解题步骤和思路

请以JSON格式返回，格式如下：
{
  "question": "题目描述",
  "options": ["选项A", "选项B", "选项C", "选项D"]（判断题此项为null）,
  "correctAnswer": 0（选择题：0-3表示选项索引，判断题：0表示错误，1表示正确）,
  "explanation": "详细解析过程",
  "graph": {
    "type": "图形类型（triangle/square/circle等）",
    "description": "图形描述"
  }（不需要图形时此项为null）
}`;
  }

  /**
   * 调用AI接口
   */
  private async callAI(prompt: string): Promise<string> {
    // 这里演示如何调用AI接口
    // 实际使用时需要根据具体的AI服务提供商调整

    let httpRequest = http.createHttp();
    const maxRetries = 3;
    let lastError: Error | null = null;

    for (let attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        const response = await httpRequest.request(this.apiUrl, {
          method: http.RequestMethod.POST,
          header: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${this.apiKey}`
          },
          extraData: JSON.stringify({
            model: "your-model-name",
            messages: [
              {
                role: "user",
                content: prompt
              }
            ],
            temperature: 0.7,
            max_tokens: 2000
          }),
          expectDataType: http.HttpDataType.STRING,
          connectTimeout: 60000,
          readTimeout: 60000
        });

        if (response.responseCode === 200) {
          const result = JSON.parse(response.result as string);
          return result.choices[0].message.content;
        } else {
          throw new Error(`AI接口返回错误: ${response.responseCode}`);
        }
      } catch (error) {
        lastError = error as Error;
        hilog.error(0x0000, 'AIService', '调用AI接口失败(尝试 %{public}d/%{public}d): %{public}s',
          attempt.toString(), maxRetries.toString(), JSON.stringify(error));

        // 如果是最后一次尝试，抛出错误
        if (attempt === maxRetries) {
          throw lastError;
        }

        // 等待一段时间后重试
        await new Promise(resolve => setTimeout(resolve, 1000 * attempt));
      } finally {
        httpRequest.destroy();
        // 每次重试都创建新的请求对象
        httpRequest = http.createHttp();
      }
    }

    throw lastError || new Error("调用AI接口失败");
  }

  /**
   * 解析AI返回的响应
   */
  private parseAIResponse(response: string, difficulty: string, type: string): MathQuestion {
    try {
      // 尝试从响应中提取JSON
      const jsonMatch = response.match(/\{[\s\S]*\}/);
      if (!jsonMatch) {
        throw new Error("无法从AI响应中提取JSON");
      }

      const data = JSON.parse(jsonMatch[0]);

      // 处理图形数据
      let graph: Graph | null = null;
      if (data.graph) {
        graph = this.parseGraphData(data.graph);
      }

      return {
        id: Date.now(),
        type: type as "choice" | "judgment",
        difficulty: difficulty as "easy" | "medium" | "hard",
        question: data.question,
        graph: graph,
        options: data.options,
        correctAnswer: data.correctAnswer,
        explanation: data.explanation
      };
    } catch (error) {
      hilog.error(0x0000, 'AIService', '解析AI响应失败: %{public}s', JSON.stringify(error));
      throw error;
    }
  }

  /**
   * 解析图形数据
   * 将AI描述的图形转换为可渲染的数据结构
   */
  private parseGraphData(graphData: any): Graph | null {
    // 这里可以根据AI返回的图形描述生成具体的图形数据
    // 目前提供一个简单的示例

    if (graphData.type === "square") {
      return {
        type: "square",
        points: [
          {x: 50, y: 50, label: "A"},
          {x: 250, y: 50, label: "B"},
          {x: 250, y: 250, label: "C"},
          {x: 50, y: 250, label: "D"}
        ],
        lines: [
          {from: 0, to: 1},
          {from: 1, to: 2},
          {from: 2, to: 3},
          {from: 3, to: 0}
        ]
      };
    } else if (graphData.type === "triangle") {
      return {
        type: "triangle",
        points: [
          {x: 150, y: 50, label: "A"},
          {x: 50, y: 250, label: "B"},
          {x: 250, y: 250, label: "C"}
        ],
        lines: [
          {from: 0, to: 1},
          {from: 1, to: 2},
          {from: 2, to: 0}
        ]
      };
    }

    return null;
  }

  /**
   * 获取默认题目（当AI服务不可用时）
   */
  private getDefaultQuestion(difficulty: string, type: string): MathQuestion {
    const questions: MathQuestion[] = [
      {
        id: Date.now(),
        type: "choice",
        difficulty: "easy",
        question: "计算：25 × 4 + 25 × 6 = ?",
        graph: null,
        options: ["250", "260", "240", "270"],
        correctAnswer: 0,
        explanation: "运用分配律：\n25 × 4 + 25 × 6\n= 25 × (4 + 6)\n= 25 × 10\n= 250"
      },
      {
        id: Date.now() + 1,
        type: "judgment",
        difficulty: "medium",
        question: "判断：如果一个数能被3整除，那么它一定能被9整除。",
        graph: null,
        options: null,
        correctAnswer: 0,
        explanation: "这个判断是错误的。\n\n反例：6能被3整除，但6 ÷ 9 = 0.666...，不能整除。\n\n实际上，如果一个数能被9整除，它一定能被3整除；但反过来不成立。"
      },
      {
        id: Date.now() + 2,
        type: "choice",
        difficulty: "hard",
        question: "如图所示，三角形ABC中，AB=AC，∠A=40°，BD是角平分线，求∠DBC的度数。",
        graph: {
          type: "triangle",
          points: [
            {x: 150, y: 50, label: "A"},
            {x: 50, y: 250, label: "B"},
            {x: 250, y: 250, label: "C"},
            {x: 100, y: 250, label: "D"}
          ],
          lines: [
            {from: 0, to: 1},
            {from: 1, to: 2},
            {from: 2, to: 0},
            {from: 1, to: 3}
          ]
        },
        options: ["20°", "25°", "30°", "35°"],
        correctAnswer: 3,
        explanation: "解题步骤：\n1. 因为AB=AC，所以三角形ABC是等腰三角形\n2. ∠B = ∠C = (180° - ∠A) ÷ 2 = (180° - 40°) ÷ 2 = 70°\n3. BD是角平分线，所以∠ABD = ∠DBC\n4. ∠ABD + ∠DBC = ∠B = 70°\n5. 所以∠DBC = 70° ÷ 2 = 35°\n\n答案：35°，对应选项D。"
      }
    ];

    // 根据难度和类型筛选题目
    const filtered = questions.filter(q =>
      q.difficulty === difficulty && q.type === type
    );

    return filtered.length > 0 ? filtered[0] : questions[0];
  }
}

// 导出数据模型
export interface MathQuestion {
  id: number;
  type: "choice" | "judgment";
  difficulty: "easy" | "medium" | "hard";
  question: string;
  graph: Graph | null;
  options: string[] | null;
  correctAnswer: number;
  explanation: string;
}

export interface Graph {
  type: string;
  points: Array<{x: number, y: number, label: string}>;
  lines: Array<{from: number, to: number}> | null;
}
