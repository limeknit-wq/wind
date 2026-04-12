interface FontSizeControlProps {
  scale: number;
  onIncrease: () => void;
  onDecrease: () => void;
  onReset: () => void;
  title?: string;
}

/**
 * 글자 크기 조절 UI (A- / % / A+ / 리셋).
 * 상태와 영속화는 상위에서 `useFontScale` 훅으로 관리한다.
 */
export default function FontSizeControl({
  scale,
  onIncrease,
  onDecrease,
  onReset,
  title,
}: FontSizeControlProps) {
  return (
    <div className="font-size-control" title={title}>
      <button
        type="button"
        className="font-size-control-btn"
        onClick={onDecrease}
        title="글자 작게"
        aria-label="글자 작게"
      >
        A-
      </button>
      <span
        className="font-size-control-value"
        onClick={onReset}
        title="클릭하여 초기화"
      >
        {Math.round(scale * 100)}%
      </span>
      <button
        type="button"
        className="font-size-control-btn"
        onClick={onIncrease}
        title="글자 크게"
        aria-label="글자 크게"
      >
        A+
      </button>
    </div>
  );
}
