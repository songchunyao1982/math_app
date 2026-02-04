import router from '@ohos.router'

@Entry
@Component
struct Index {
  @State currentQuestion: MathQuestion | null = null;
  @State userAnswer: string = "";
  @State showAnswer: boolean = false;
  @State loading: boolean = false;

  aboutToAppear() {
    this.generateNewQuestion();
  }

  generateNewQuestion() {
    this.loading = true;
    this.showAnswer = false;
    this.userAnswer = "";

    // 模拟AI生成题目（实际项目中应调用AI大模型API）
    setTimeout(() => {
      this.currentQuestion = this.generateMockQuestion();
      this.loading = false;
    }, 1000);
  }

  generateMockQuestion(): MathQuestion {
    const questions: MathQuestion[] = [
      {
        id: 1,
        type: "choice",
        difficulty: "easy",
        question: "一个数列：1, 3, 7, 15, 31, ?，下一个数是多少？",
        graph: null,
        options: ["63", "61", "65", "59"],
        correctAnswer: 0,
        explanation: "观察数列规律：\n1 = 2^1 - 1\n3 = 2^2 - 1\n7 = 2^3 - 1\n15 = 2^4 - 1\n31 = 2^5 - 1\n所以下一个数是：2^6 - 1 = 63"
      },
      {
        id: 2,
        type: "judgment",
        difficulty: "medium",
        question: "判断：如果一个三角形的三边长分别为3、4、5，那么这个三角形是直角三角形。",
        graph: null,
        options: null,
        correctAnswer: 1, // 1表示正确
        explanation: "根据勾股定理：\n3² + 4² = 9 + 16 = 25\n5² = 25\n因为 3² + 4² = 5²，所以这个三角形是直角三角形。\n因此该判断是正确的。"
      },
      {
        id: 3,
        type: "choice",
        difficulty: "hard",
        question: "如图所示，正方形ABCD的边长为4，E是AB的中点，连接CE，求三角形CDE的面积。",
        graph: {
          type: "square",
          points: [
            {x: 50, y: 50, label: "A"},
            {x: 250, y: 50, label: "B"},
            {x: 250, y: 250, label: "C"},
            {x: 50, y: 250, label: "D"},
            {x: 150, y: 50, label: "E"}
          ],
          lines: [
            {from: 0, to: 1},
            {from: 1, to: 2},
            {from: 2, to: 3},
            {from: 3, to: 0},
            {from: 2, to: 4}
          ]
        },
        options: ["6", "8", "10", "12"],
        correctAnswer: 1,
        explanation: "解题步骤：\n1. 正方形ABCD的面积 = 4 × 4 = 16\n2. E是AB的中点，所以AE = EB = 2\n3. 三角形CBE的面积 = EB × BC ÷ 2 = 2 × 4 ÷ 2 = 4\n4. 三角形CDE的面积 = 正方形面积 - 三角形ABE面积 - 三角形CBE面积\n   = 16 - (2 × 4 ÷ 2) - 4 = 16 - 4 - 4 = 8\n\n所以三角形CDE的面积是8。"
      },
      {
        id: 4,
        type: "judgment",
        difficulty: "easy",
        question: "判断：两个奇数的和一定是偶数。",
        graph: null,
        options: null,
        correctAnswer: 1,
        explanation: "设两个奇数分别为 2m+1 和 2n+1（m、n为整数）\n它们的和为：(2m+1) + (2n+1) = 2m + 2n + 2 = 2(m+n+1)\n因为 2(m+n+1) 是2的倍数，所以是偶数。\n因此该判断是正确的。"
      },
      {
        id: 5,
        type: "choice",
        difficulty: "medium",
        question: "某商店进行促销活动，一件商品打八折出售，如果再打九折，最终价格是原价的多少？",
        graph: null,
        options: ["70%", "72%", "75%", "78%"],
        correctAnswer: 1,
        explanation: "设原价为100元：\n第一次打八折后：100 × 0.8 = 80元\n第二次打九折后：80 × 0.9 = 72元\n所以最终价格是原价的：72 ÷ 100 = 72%\n\n也可以直接计算：0.8 × 0.9 = 0.72 = 72%"
      }
    ];

    return questions[Math.floor(Math.random() * questions.length)];
  }

  checkAnswer() {
    if (this.currentQuestion?.type === "choice") {
      this.showAnswer = true;
    } else if (this.currentQuestion?.type === "judgment") {
      this.showAnswer = true;
    }
  }

  @Builder
  QuestionGraph(graph: Graph) {
    Canvas(this.context)
      .width('100%')
      .height(300)
      .backgroundColor('#f5f5f5')
      .onReady(() => {
        this.drawGraph(graph);
      })
  }

  private context = new CanvasRenderingContext2D(new CanvasRenderingContext2DSettings(true));

  drawGraph(graph: Graph) {
    const ctx = this.context;
    ctx.clearRect(0, 0, 300, 300);

    // 绘制线条
    ctx.lineWidth = 2;
    ctx.strokeStyle = '#2196F3';

    if (graph.lines) {
      graph.lines.forEach(line => {
        const fromPoint = graph.points[line.from];
        const toPoint = graph.points[line.to];
        ctx.beginPath();
        ctx.moveTo(fromPoint.x, fromPoint.y);
        ctx.lineTo(toPoint.x, toPoint.y);
        ctx.stroke();
      });
    }

    // 绘制点和标签
    ctx.font = '16px sans-serif';
    ctx.fillStyle = '#333';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';

    graph.points.forEach(point => {
      // 绘制点
      ctx.beginPath();
      ctx.arc(point.x, point.y, 4, 0, 2 * Math.PI);
      ctx.fillStyle = '#F44336';
      ctx.fill();

      // 绘制标签
      ctx.fillStyle = '#333';
      ctx.fillText(point.label, point.x, point.y - 15);
    });
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text("奥数练习")
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333')
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#fff')

      if (this.loading) {
        // 加载状态
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
          Text("正在生成题目...")
            .fontSize(16)
            .margin({ top: 20 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.currentQuestion) {
        // 题目内容
        Scroll() {
          Column() {
            // 难度标签
            Row() {
              Text(this.currentQuestion.difficulty === "easy" ? "简单" :
                   this.currentQuestion.difficulty === "medium" ? "中等" : "困难")
                .fontSize(14)
                .fontColor(this.currentQuestion.difficulty === "easy" ? "#4CAF50" :
                          this.currentQuestion.difficulty === "medium" ? "#FF9800" : "#F44336")
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .borderRadius(15)
                .backgroundColor(this.currentQuestion.difficulty === "easy" ? "#E8F5E9" :
                               this.currentQuestion.difficulty === "medium" ? "#FFF3E0" : "#FFEBEE")

              Text(this.currentQuestion.type === "choice" ? "选择题" : "判断题")
                .fontSize(14)
                .fontColor('#2196F3')
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .borderRadius(15)
                .backgroundColor('#E3F2FD')
                .margin({ left: 8 })
            }
            .margin({ bottom: 16 })

            // 题目内容
            Text(this.currentQuestion.question)
              .fontSize(18)
              .fontColor('#333')
              .lineHeight(28)
              .width('100%')

            // 图形展示
            if (this.currentQuestion.graph) {
              this.QuestionGraph(this.currentQuestion.graph)
                .margin({ top: 16, bottom: 16 })
            }

            // 选项（选择题）
            if (this.currentQuestion.type === "choice" && this.currentQuestion.options) {
              Column() {
                ForEach(this.currentQuestion.options, (option: string, index: number) => {
                  Row() {
                    Text(String.fromCharCode(65 + index) + ". " + option)
                      .fontSize(16)
                      .fontColor(this.showAnswer ?
                                (index === this.currentQuestion?.correctAnswer ? "#4CAF50" : "#666") :
                                this.userAnswer === String(index) ? "#2196F3" : "#333")
                  }
                  .width('100%')
                  .padding(16)
                  .backgroundColor(this.showAnswer ?
                                  (index === this.currentQuestion?.correctAnswer ? "#E8F5E9" : "#f5f5f5") :
                                  this.userAnswer === String(index) ? "#E3F2FD" : "#fff")
                  .borderRadius(12)
                  .margin({ bottom: 8 })
                  .border({
                    width: 2,
                    color: this.showAnswer ?
                           (index === this.currentQuestion?.correctAnswer ? "#4CAF50" : "#e0e0e0") :
                           this.userAnswer === String(index) ? "#2196F3" : "#e0e0e0"
                  })
                  .onClick(() => {
                    if (!this.showAnswer) {
                      this.userAnswer = String(index);
                    }
                  })
                })
              }
              .width('100%')
              .margin({ top: 16 })
            }

            // 选项（判断题）
            if (this.currentQuestion.type === "judgment") {
              Row() {
                // 正确选项
                Row() {
                  Text("√ 正确")
                    .fontSize(16)
                    .fontColor(this.showAnswer ?
                              (this.currentQuestion?.correctAnswer === 1 ? "#4CAF50" : "#666") :
                              this.userAnswer === "1" ? "#2196F3" : "#333")
                }
                .width('48%')
                .padding(16)
                .backgroundColor(this.showAnswer ?
                                (this.currentQuestion?.correctAnswer === 1 ? "#E8F5E9" : "#f5f5f5") :
                                this.userAnswer === "1" ? "#E3F2FD" : "#fff")
                .borderRadius(12)
                .justifyContent(FlexAlign.Center)
                .border({
                  width: 2,
                  color: this.showAnswer ?
                         (this.currentQuestion?.correctAnswer === 1 ? "#4CAF50" : "#e0e0e0") :
                         this.userAnswer === "1" ? "#2196F3" : "#e0e0e0"
                })
                .onClick(() => {
                  if (!this.showAnswer) {
                    this.userAnswer = "1";
                  }
                })

                // 错误选项
                Row() {
                  Text("× 错误")
                    .fontSize(16)
                    .fontColor(this.showAnswer ?
                              (this.currentQuestion?.correctAnswer === 0 ? "#4CAF50" : "#666") :
                              this.userAnswer === "0" ? "#2196F3" : "#333")
                }
                .width('48%')
                .padding(16)
                .backgroundColor(this.showAnswer ?
                                (this.currentQuestion?.correctAnswer === 0 ? "#E8F5E9" : "#f5f5f5") :
                                this.userAnswer === "0" ? "#E3F2FD" : "#fff")
                .borderRadius(12)
                .justifyContent(FlexAlign.Center)
                .border({
                  width: 2,
                  color: this.showAnswer ?
                         (this.currentQuestion?.correctAnswer === 0 ? "#4CAF50" : "#e0e0e0") :
                         this.userAnswer === "0" ? "#2196F3" : "#e0e0e0"
                })
                .onClick(() => {
                  if (!this.showAnswer) {
                    this.userAnswer = "0";
                  }
                })
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
              .margin({ top: 16 })
            }

            // 解析展示
            if (this.showAnswer && this.currentQuestion.explanation) {
              Column() {
                Text("解析")
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333')
                  .width('100%')
                  .margin({ bottom: 12 })

                Text(this.currentQuestion.explanation)
                  .fontSize(15)
                  .fontColor('#666')
                  .lineHeight(24)
                  .width('100%')
              }
              .width('100%')
              .padding(20)
              .backgroundColor('#FFF9C4')
              .borderRadius(12)
              .margin({ top: 20 })
            }

            // 操作按钮
            if (!this.showAnswer) {
              Row() {
                Button("提交答案")
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .width('100%')
                  .height(48)
                  .backgroundColor(this.userAnswer ? '#2196F3' : '#BDBDBD')
                  .enabled(this.userAnswer !== "")
                  .onClick(() => {
                    this.checkAnswer();
                  })
              }
              .width('100%')
              .margin({ top: 20 })
            } else {
              Row() {
                Button("下一题")
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .width('100%')
                  .height(48)
                  .backgroundColor('#4CAF50')
                  .onClick(() => {
                    this.generateNewQuestion();
                  })
              }
              .width('100%')
              .margin({ top: 20 })
            }
          }
          .width('100%')
          .padding(20)
        }
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#fafafa')
  }
}

// 数据模型定义
interface MathQuestion {
  id: number;
  type: "choice" | "judgment";
  difficulty: "easy" | "medium" | "hard";
  question: string;
  graph: Graph | null;
  options: string[] | null;
  correctAnswer: number; // 选择题是选项索引，判断题0=错误，1=正确
  explanation: string;
}

interface Graph {
  type: string;
  points: Array<{x: number, y: number, label: string}>;
  lines: Array<{from: number, to: number}> | null;
}
