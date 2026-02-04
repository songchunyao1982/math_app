import router from '@ohos.router'
import { QuestionManager } from '../services/QuestionManager'
import { MathQuestion, Graph } from '../services/AIService'
import { AIConfig } from '../config/AIConfig'
import hilog from '@ohos.hilog'

@Entry
@Component
struct EnhancedIndex {
  @State currentQuestion: MathQuestion | null = null;
  @State userAnswer: string = "";
  @State showAnswer: boolean = false;
  @State loading: boolean = false;
  @State showSettings: boolean = false;
  @State selectedDifficulty: string = "medium";
  @State selectedType: string = "choice";
  @State selectedProvider: string = AIConfig.currentProvider;
  @State currentProviderName: string = "华为云盘古";

  private questionManager: QuestionManager = QuestionManager.getInstance();
  private context = new CanvasRenderingContext2D(new CanvasRenderingContext2DSettings(true));

  aboutToAppear() {
    this.updateProviderName();
    this.generateNewQuestion();
  }

  updateProviderName() {
    const providers = AIConfig.getAvailableProviders();
    const provider = providers.find(p => p.key === this.selectedProvider);
    if (provider) {
      this.currentProviderName = provider.name;
    }
  }

  generateNewQuestion() {
    this.loading = true;
    this.showAnswer = false;
    this.userAnswer = "";

    this.questionManager.generateNewQuestion(this.selectedDifficulty, this.selectedType)
      .then(question => {
        this.currentQuestion = question;
        this.loading = false;
      })
      .catch(error => {
        hilog.error(0x0000, 'EnhancedIndex', '生成题目失败: %{public}s', JSON.stringify(error));
        this.loading = false;
        // 使用默认题目
        this.currentQuestion = this.getDefaultQuestion();
      });
  }

  getDefaultQuestion(): MathQuestion {
    return {
      id: Date.now(),
      type: "choice" as "choice" | "judgment",
      difficulty: "medium" as "easy" | "medium" | "hard",
      question: "计算：25 × 4 + 25 × 6 = ?",
      graph: null,
      options: ["250", "260", "240", "270"],
      correctAnswer: 0,
      explanation: "运用分配律：\n25 × 4 + 25 × 6\n= 25 × (4 + 6)\n= 25 × 10\n= 250"
    };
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
      .borderRadius(12)
      .onReady(() => {
        this.drawGraph(graph);
      })
  }

  drawGraph(graph: Graph) {
    const ctx = this.context;
    const config = AIConfig.GRAPH_CONFIG;
    ctx.clearRect(0, 0, config.canvasWidth, config.canvasHeight);

    // 绘制线条
    ctx.lineWidth = config.lineWidth;
    ctx.strokeStyle = config.lineColor;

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
    ctx.font = `${config.fontSize}px sans-serif`;
    ctx.fillStyle = config.fontColor;
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';

    graph.points.forEach(point => {
      // 绘制点
      ctx.beginPath();
      ctx.arc(point.x, point.y, config.pointRadius, 0, 2 * Math.PI);
      ctx.fillStyle = config.pointColor;
      ctx.fill();

      // 绘制标签
      ctx.fillStyle = config.fontColor;
      ctx.fillText(point.label, point.x, point.y - 15);
    });
  }

  @Builder
  SettingsDialog() {
    Column() {
      Text("设置")
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 20 })

      // 难度选择
      Column() {
        Text("难度级别")
          .fontSize(16)
          .margin({ bottom: 10 })

        Row() {
          ForEach(["简单", "中等", "困难"], (label: string, index: number) => {
            let difficulty = ["easy", "medium", "hard"][index];
            Text(label)
              .fontSize(14)
              .fontColor(this.selectedDifficulty === difficulty ? "#fff" : "#666")
              .padding({ left: 15, right: 15, top: 8, bottom: 8 })
              .borderRadius(8)
              .backgroundColor(this.selectedDifficulty === difficulty ? "#2196F3" : "#f5f5f5")
              .margin({ right: 8 })
              .onClick(() => {
                this.selectedDifficulty = difficulty;
              })
          })
        }
      }
      .width('100%')
      .margin({ bottom: 20 })

      // 题型选择
      Column() {
        Text("题型")
          .fontSize(16)
          .margin({ bottom: 10 })

        Row() {
          Text("选择题")
            .fontSize(14)
            .fontColor(this.selectedType === "choice" ? "#fff" : "#666")
            .padding({ left: 20, right: 20, top: 10, bottom: 10 })
            .borderRadius(8)
            .backgroundColor(this.selectedType === "choice" ? "#2196F3" : "#f5f5f5")
            .margin({ right: 10 })
            .onClick(() => {
              this.selectedType = "choice";
            })

          Text("判断题")
            .fontSize(14)
            .fontColor(this.selectedType === "judgment" ? "#fff" : "#666")
            .padding({ left: 20, right: 20, top: 10, bottom: 10 })
            .borderRadius(8)
            .backgroundColor(this.selectedType === "judgment" ? "#2196F3" : "#f5f5f5")
            .onClick(() => {
              this.selectedType = "judgment";
            })
        }
      }
      .width('100%')
      .margin({ bottom: 20 })

      // AI提供商选择
      Column() {
        Text("AI服务提供商")
          .fontSize(16)
          .margin({ bottom: 10 })

        ForEach(AIConfig.getAvailableProviders(), (provider: {key: string, name: string}) => {
          Row() {
            Text(provider.name)
              .fontSize(14)
              .fontColor(this.selectedProvider === provider.key ? "#2196F3" : "#666")
              .layoutWeight(1)

            if (this.selectedProvider === provider.key) {
              Text("✓")
                .fontSize(16)
                .fontColor("#2196F3")
            }
          }
          .width('100%')
          .padding(12)
          .backgroundColor(this.selectedProvider === provider.key ? "#E3F2FD" : "#fff")
          .borderRadius(8)
          .margin({ bottom: 8 })
          .onClick(() => {
            this.selectedProvider = provider.key;
            AIConfig.setCurrentProvider(provider.key);
            this.updateProviderName();
          })
        })
      }
      .width('100%')
      .margin({ bottom: 20 })

      // 按钮
      Row() {
        Button("取消")
          .fontSize(16)
          .backgroundColor("#f5f5f5")
          .fontColor("#666")
          .width('45%')
          .height(44)
          .onClick(() => {
            this.showSettings = false;
          })

        Button("确定")
          .fontSize(16)
          .backgroundColor("#2196F3")
          .width('45%')
          .height(44)
          .onClick(() => {
            this.showSettings = false;
            this.generateNewQuestion();
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('90%')
    .padding(24)
    .backgroundColor('#fff')
    .borderRadius(16)
  }

  build() {
    Stack() {
      Column() {
        // 标题栏
        Row() {
          Text("奥数练习")
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333')
            .layoutWeight(1)

          // 设置按钮
          Text("⚙")
            .fontSize(24)
            .fontColor('#666')
            .padding(8)
            .onClick(() => {
              this.showSettings = true;
            })
        }
        .width('100%')
        .padding(20)
        .backgroundColor('#fff')

        // AI提供商信息
        Row() {
          Text("AI: " + this.currentProviderName)
            .fontSize(12)
            .fontColor('#999')
        }
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 10 })
        .justifyContent(FlexAlign.End)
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
              .fontColor('#666')
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.currentQuestion) {
          // 题目内容
          Scroll() {
            Column() {
              // 难度和类型标签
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

      // 设置弹窗
      if (this.showSettings) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0, 0, 0, 0.5)')
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.showSettings = false;
          })

        this.SettingsDialog()
          .onClick(() => {
            // 阻止点击事件穿透
          })
      }
    }
    .width('100%')
    .height('100%')
  }
}
