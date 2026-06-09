import { useEffect, type ReactNode, type MouseEvent } from 'react';
import { XIcon } from '../shared/icons';

export interface FcModalProps {
  open: boolean;
  onClose: () => void;
  title?: string;
  children: ReactNode;
  footer?: ReactNode;
  size?: 'md' | 'lg' | 'xl';
  closeOnBackdrop?: boolean;
  /** false 면 Escape 키로 닫히지 않음 (실수 닫힘 방지용). 기본 true. */
  closeOnEscape?: boolean;
  className?: string;
}

export default function FcModal({
  open,
  onClose,
  title,
  children,
  footer,
  size = 'md',
  closeOnBackdrop = true,
  closeOnEscape = true,
  className,
}: FcModalProps) {
  useEffect(() => {
    if (!open || !closeOnEscape) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [open, onClose, closeOnEscape]);

  if (!open) return null;

  const handleBackdrop = () => {
    if (closeOnBackdrop) onClose();
  };

  const stop = (e: MouseEvent) => e.stopPropagation();

  const sizeClass = size === 'lg' ? ' fc-modal--lg' : size === 'xl' ? ' fc-modal--xl' : '';
  const dialogClass = `fc-modal${sizeClass}${className ? ' ' + className : ''}`;

  return (
    <div className="fc-modal-overlay" onClick={handleBackdrop}>
      <div className={dialogClass} onClick={stop}>
        {title && (
          <div className="fc-modal-header">
            <h2 className="fc-modal-title">{title}</h2>
            <button
              type="button"
              className="fc-modal-close"
              onClick={onClose}
              aria-label="닫기"
            >
              <XIcon size={24} />
            </button>
          </div>
        )}
        <div className="fc-modal-body">{children}</div>
        {footer && <div className="fc-modal-actions">{footer}</div>}
      </div>
    </div>
  );
}
