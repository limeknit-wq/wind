import type { ReactNode } from 'react';

export interface PlannerPageHeaderProps {
  title: ReactNode;
  subtitle?: ReactNode;
  rightAction?: ReactNode;
}

export default function PlannerPageHeader({
  title,
  subtitle,
  rightAction,
}: PlannerPageHeaderProps) {
  return (
    <div className="fc-pageheader">
      <div className="fc-pageheader-left">
        <h1 className="fc-pageheader-title">{title}</h1>
        {subtitle && <p className="fc-pageheader-subtitle">{subtitle}</p>}
      </div>
      {rightAction && <div className="fc-pageheader-right">{rightAction}</div>}
    </div>
  );
}
