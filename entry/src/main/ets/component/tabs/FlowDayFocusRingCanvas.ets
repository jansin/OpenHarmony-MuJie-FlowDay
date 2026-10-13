const RING_SIZE_VP: number = 196;
const RING_STROKE_VP: number = 12;

@Component
export struct FlowDayFocusRingCanvas {
  @Prop @Watch('scheduleRepaint') sessionTotalSeconds: number = 0;
  @Prop @Watch('scheduleRepaint') remainingSeconds: number = 0;
  @Prop @Watch('scheduleRepaint') accentHex: string = '#7467F7';

  private readonly settings: RenderingContextSettings = new RenderingContextSettings(true);
  private readonly ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private canvasReady: boolean = false;

  private elapsedRatio(): number {
    const total: number = this.sessionTotalSeconds;
    if (total <= 0) {
      return 0;
    }
    return Math.max(0, Math.min(1, (total - this.remainingSeconds) / total));
  }

  private paint(): void {
    const w = RING_SIZE_VP;
    const h = RING_SIZE_VP;
    const cx = w / 2;
    const cy = h / 2;
    const r = Math.min(w, h) / 2 - RING_STROKE_VP;
    this.ctx.clearRect(0, 0, w, h);
    this.ctx.lineWidth = RING_STROKE_VP;
    this.ctx.lineCap = 'round';

    this.ctx.strokeStyle = '#EEF0FF';
    this.ctx.beginPath();
    this.ctx.arc(cx, cy, r, 0, Math.PI * 2);
    this.ctx.stroke();

    const clamped: number = this.elapsedRatio();
    if (clamped > 0.001) {
      this.ctx.strokeStyle = this.accentHex;
      this.ctx.beginPath();
      const start = -Math.PI / 2;
      const sweep = clamped * Math.PI * 2;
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
      .width(RING_SIZE_VP)
      .height(RING_SIZE_VP)
      .onReady(() => {
        this.canvasReady = true;
        this.paint();
      })
  }
}
