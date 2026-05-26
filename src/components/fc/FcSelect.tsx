import { useEffect, useRef, useState } from 'react';

export interface FcSelectOption {
  value: string;
  label?: string;
}

export interface FcSelectProps {
  value: string;
  options: (FcSelectOption | string)[];
  onChange: (value: string) => void;
  className?: string;
  width?: number | string;
  placeholder?: string;
  /** true 면 메뉴가 버튼 위쪽으로 펼쳐짐 (모달 하단 등 공간 부족 시). */
  dropUp?: boolean;
  /** true 면 클릭/입력 막음 (async 요청 진행 중 등). */
  disabled?: boolean;
}

export default function FcSelect({
  value,
  options,
  onChange,
  className,
  width,
  placeholder,
  dropUp,
  disabled,
}: FcSelectProps) {
  const [open, setOpen] = useState(false);
  const [menuPos, setMenuPos] = useState<{ top: number; left: number; width: number } | null>(null);
  const rootRef = useRef<HTMLDivElement | null>(null);
  const buttonRef = useRef<HTMLButtonElement | null>(null);
  const menuRef = useRef<HTMLDivElement | null>(null);

  // 외부 클릭 시 닫기
  useEffect(() => {
    if (!open) return;
    const onDown = (e: MouseEvent) => {
      const target = e.target as Node;
      if (rootRef.current?.contains(target)) return;
      if (menuRef.current?.contains(target)) return;
      setOpen(false);
    };
    document.addEventListener('mousedown', onDown);
    return () => document.removeEventListener('mousedown', onDown);
  }, [open]);

  // 메뉴 위치 계산 (모달 등 overflow 컨테이너 밖으로 띄우기 위해 position:fixed)
  useEffect(() => {
    if (!open) {
      setMenuPos(null);
      return;
    }
    const update = () => {
      const r = buttonRef.current?.getBoundingClientRect();
      if (!r) return;
      const menuH = menuRef.current?.offsetHeight ?? 0;
      const top = dropUp ? r.top - menuH - 4 : r.bottom + 4;
      setMenuPos({ top, left: r.left, width: r.width });
    };
    update();
    // 외부 스크롤(페이지·모달 body 등)로 트리거 위치가 바뀌면 닫음.
    // 단 메뉴 내부 옵션 리스트 스크롤은 무시 — 길어서 메뉴 안에서 스크롤할 때 닫히면 곤란.
    const onScroll = (e: Event) => {
      if (menuRef.current?.contains(e.target as Node)) return;
      setOpen(false);
    };
    const onResize = () => setOpen(false);
    window.addEventListener('scroll', onScroll, true);
    window.addEventListener('resize', onResize);
    return () => {
      window.removeEventListener('scroll', onScroll, true);
      window.removeEventListener('resize', onResize);
    };
  }, [open, dropUp]);

  // dropUp일 때 메뉴 실측 높이 반영 후 한 번 더 위치 보정
  useEffect(() => {
    if (!open || !dropUp || !menuRef.current) return;
    const r = buttonRef.current?.getBoundingClientRect();
    if (!r) return;
    const menuH = menuRef.current.offsetHeight;
    setMenuPos((prev) => (prev ? { ...prev, top: r.top - menuH - 4 } : prev));
  }, [open, dropUp]);

  const items = options.map((o) =>
    typeof o === 'string' ? { value: o, label: o } : { value: o.value, label: o.label ?? o.value }
  );
  const current = items.find((o) => o.value === value);

  return (
    <div
      ref={rootRef}
      className={`fcdd-select-wrap${className ? ' ' + className : ''}`}
      style={{ position: 'relative', width }}
    >
      <button
        ref={buttonRef}
        type="button"
        className={`fcdd-select${open ? ' open' : ''}${!current ? ' fcdd-select--placeholder' : ''}`}
        onClick={() => { if (!disabled) setOpen((v) => !v); }}
        disabled={disabled}
        style={{ width: '100%' }}
      >
        <span>{current?.label ?? placeholder ?? ''}</span>
        <span className="material-symbols-rounded">expand_more</span>
      </button>
      {open && menuPos && (
        <div
          ref={menuRef}
          className="fcdd-select-menu"
          style={{
            position: 'fixed',
            top: menuPos.top,
            left: menuPos.left,
            width: menuPos.width,
            margin: 0,
            zIndex: 10001,
          }}
        >
          {items.map((opt) => (
            <button
              key={opt.value}
              type="button"
              className={`fcdd-select-opt${value === opt.value ? ' active' : ''}`}
              onClick={() => {
                onChange(opt.value);
                setOpen(false);
              }}
            >
              {opt.label}
            </button>
          ))}
        </div>
      )}
    </div>
  );
}
