import { useEffect, useRef, useState } from 'react';

interface Props {
  /** 서명이 바뀔 때마다 base64 PNG(dataURL)를 전달. 비었으면 null */
  onChange: (dataUrl: string | null) => void;
  /** 캔버스 높이(px). 기본 170 */
  height?: number;
  /** 마운트 시 복원할 기존 서명 (base64 PNG). 모달 재오픈 시 이전 서명 표시용 */
  initialDataUrl?: string | null;
}

/**
 * 손글씨 전자서명 패드. 마우스/터치(pointer 이벤트) 모두 지원.
 * 한 획을 떼도 캔버스는 그대로 유지되어 여러 획(예: 한글 이름)을 이어 쓸 수 있다.
 * 잉크 색은 CSS 변수(--text-primary)를 런타임에 읽어 다크모드에 대응한다.
 */
export default function SignatureCanvas({ onChange, height = 170, initialDataUrl = null }: Props) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const wrapRef = useRef<HTMLDivElement | null>(null);
  const drawing = useRef(false);
  const dirty = useRef(!!initialDataUrl);
  const last = useRef<{ x: number; y: number } | null>(null);
  const [hasInk, setHasInk] = useState(!!initialDataUrl);

  // 캔버스를 컨테이너 폭에 맞춰 초기화 (DPR 보정으로 또렷하게). 기존 서명이 있으면 복원.
  useEffect(() => {
    const canvas = canvasRef.current;
    const wrap = wrapRef.current;
    if (!canvas || !wrap) return;

    const setup = () => {
      const w = wrap.clientWidth;
      const dpr = window.devicePixelRatio || 1;
      canvas.width = Math.floor(w * dpr);
      canvas.height = Math.floor(height * dpr);
      canvas.style.width = `${w}px`;
      canvas.style.height = `${height}px`;
      const ctx = canvas.getContext('2d');
      if (ctx) {
        ctx.scale(dpr, dpr);
        ctx.lineWidth = 2.2;
        ctx.lineCap = 'round';
        ctx.lineJoin = 'round';
        if (initialDataUrl) {
          const img = new Image();
          img.onload = () => ctx.drawImage(img, 0, 0, w, height);
          img.src = initialDataUrl;
        }
      }
    };
    setup();
    window.addEventListener('resize', setup);
    return () => window.removeEventListener('resize', setup);
    // initialDataUrl 은 마운트 시 1회 복원용 — 의존성에 넣으면 매 획마다 재초기화되어 제외
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [height]);

  const pos = (e: React.PointerEvent<HTMLCanvasElement>) => {
    const rect = canvasRef.current!.getBoundingClientRect();
    return { x: e.clientX - rect.left, y: e.clientY - rect.top };
  };

  const start = (e: React.PointerEvent<HTMLCanvasElement>) => {
    e.preventDefault();
    canvasRef.current?.setPointerCapture(e.pointerId);
    drawing.current = true;
    last.current = pos(e);
  };

  const move = (e: React.PointerEvent<HTMLCanvasElement>) => {
    if (!drawing.current || !last.current) return;
    const ctx = canvasRef.current?.getContext('2d');
    if (!ctx) return;
    const ink = getComputedStyle(document.documentElement)
      .getPropertyValue('--text-primary')
      .trim() || '#222';
    ctx.strokeStyle = ink;
    const p = pos(e);
    ctx.beginPath();
    ctx.moveTo(last.current.x, last.current.y);
    ctx.lineTo(p.x, p.y);
    ctx.stroke();
    last.current = p;
    if (!dirty.current) {
      dirty.current = true;
      setHasInk(true);
    }
  };

  const end = () => {
    if (!drawing.current) return;
    drawing.current = false;
    last.current = null;
    if (dirty.current && canvasRef.current) {
      onChange(canvasRef.current.toDataURL('image/png'));
    }
  };

  const clear = () => {
    const canvas = canvasRef.current;
    const ctx = canvas?.getContext('2d');
    if (canvas && ctx) {
      ctx.clearRect(0, 0, canvas.width, canvas.height);
    }
    dirty.current = false;
    setHasInk(false);
    onChange(null);
  };

  return (
    <div className="sigpad">
      <div className="sigpad-canvas-wrap" ref={wrapRef}>
        <canvas
          ref={canvasRef}
          className="sigpad-canvas"
          onPointerDown={start}
          onPointerMove={move}
          onPointerUp={end}
          onPointerLeave={end}
          onPointerCancel={end}
        />
        {!hasInk && <span className="sigpad-placeholder">이곳에 서명해 주세요</span>}
      </div>
      <button type="button" className="sigpad-clear" onClick={clear}>
        <span className="material-symbols-rounded">ink_eraser</span>
        다시 서명
      </button>
    </div>
  );
}
