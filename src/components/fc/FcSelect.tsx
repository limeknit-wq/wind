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
}

export default function FcSelect({
  value,
  options,
  onChange,
  className,
  width,
  placeholder,
}: FcSelectProps) {
  const [open, setOpen] = useState(false);
  const rootRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    if (!open) return;
    const onDown = (e: MouseEvent) => {
      if (!rootRef.current?.contains(e.target as Node)) setOpen(false);
    };
    document.addEventListener('mousedown', onDown);
    return () => document.removeEventListener('mousedown', onDown);
  }, [open]);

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
        type="button"
        className={`fcdd-select${open ? ' open' : ''}${!current ? ' fcdd-select--placeholder' : ''}`}
        onClick={() => setOpen((v) => !v)}
        style={{ width: '100%' }}
      >
        <span>{current?.label ?? placeholder ?? ''}</span>
        <span className="material-symbols-rounded">expand_more</span>
      </button>
      {open && (
        <div className="fcdd-select-menu">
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
