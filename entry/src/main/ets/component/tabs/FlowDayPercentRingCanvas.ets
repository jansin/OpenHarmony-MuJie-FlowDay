@Component
export struct FlowDayPercentRingCanvas {
  @Prop @Watch('scheduleRepaint') percent: number = 0;
  @Prop @Watch('scheduleRepaint') accentHex: string = '#7B73FF';
  @Prop @Watch('scheduleRepaint') trackHex: string = '#EEF0FF';
  @Prop @Watch('scheduleRepaint') ringSize: number = 118;
  @Prop @Watch('scheduleRepaint') strokeWidth: number = 10;

  private readonly settings: RenderingContextSettings = new RenderingContextSettings(true);
  private readonly ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private canvasReady: boolean = false;

  private clamp01(): number {
    const v: number = this.percent <= 0 ? 0 : (this.percent >= 100 ? 1 : this.percent / 100);
    return Math.max(0, Math.min(1, v));
  }

  private paint(): void {
    const w = this.ringSize;
    const h = this.ringSize;
    const cx = w / 2;
    const cy = h / 2;
    const r = Math.min(w, h) / 2 - this.strokeWidth;
    this.ctx.clearRect(0, 0, w, h);
    this.ctx.lineWidth = this.strokeWidth;
    this.ctx.lineCap = 'round';

    this.ctx.strokeStyle = this.trackHex;
    this.ctx.beginPath();
    this.ctx.arc(cx, cy, r, 0, Math.PI * 2);
    this.ctx.stroke();

    const ratio: number = this.clamp01();
    if (ratio > 0.001) {
      this.ctx.strokeStyle = this.accentHex;
      this.ctx.beginPath();
      const start = -Math.PI / 2;
      const sweep = ratio * Math.PI * 2;
      this.ctx.arc(cx, cy, r, start, start + sweep);
      this.ctx.stroke();
    }
  }

  private scheduleRepaint(): void {
    if (this.canvasReady) {
      this.paint();
    }
  }

  build() {
    Canvas(this.ctx)
      .width(this.ringSize)
      .height(this.ringSize)
      .onReady(() => {
        this.canvasReady = true;
        this.paint();
      });
  }
}
