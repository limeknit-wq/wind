import { Fragment } from 'react';
import { SearchIcon, CartIcon, BellIcon } from '../shared/icons';

export interface PlannerTopBarBreadcrumbItem {
  label: string;
  onClick?: () => void;
}

export interface PlannerTopBarProps {
  breadcrumb: PlannerTopBarBreadcrumbItem[];
  searchPlaceholder?: string;
  searchValue?: string;
  onSearchChange?: (value: string) => void;
  cartCount?: number;
  onCartClick?: () => void;
  onNotificationClick?: () => void;
  showSearch?: boolean;
  showCart?: boolean;
  showNotification?: boolean;
}

export default function PlannerTopBar({
  breadcrumb,
  searchPlaceholder = '통합 검색 (공지, 상품, 고객)...',
  searchValue,
  onSearchChange,
  cartCount,
  onCartClick,
  onNotificationClick,
  showSearch = true,
  showCart = true,
  showNotification = true,
}: PlannerTopBarProps) {
  return (
    <div className="fc-topbar">
      <div className="fc-topbar-breadcrumb">
        {breadcrumb.map((item, idx) => {
          const isLast = idx === breadcrumb.length - 1;
          return (
            <Fragment key={`${item.label}-${idx}`}>
              {idx > 0 && <span className="fc-topbar-breadcrumb-sep">/</span>}
              <span
                className={isLast ? 'fc-topbar-breadcrumb-current' : 'fc-topbar-breadcrumb-home'}
                onClick={item.onClick}
              >
                {item.label}
              </span>
            </Fragment>
          );
        })}
      </div>
      <div className="fc-topbar-right">
        {showSearch && (
          <div className="fc-topbar-search-wrap">
            <input
              type="text"
              className="fc-topbar-search-input"
              placeholder={searchPlaceholder}
              value={searchValue ?? ''}
              onChange={(e) => onSearchChange?.(e.target.value)}
            />
            <span className="fc-topbar-search-icon"><SearchIcon /></span>
          </div>
        )}
        {showCart && (
          <button
            className={
              cartCount !== undefined
                ? 'fc-topbar-icon-btn fc-topbar-icon-btn--badge'
                : 'fc-topbar-icon-btn'
            }
            aria-label="장바구니"
            onClick={onCartClick}
          >
            <CartIcon />
            {cartCount !== undefined && (
              <span className="fc-topbar-badge">{cartCount}</span>
            )}
          </button>
        )}
        {showNotification && (
          <button
            className="fc-topbar-icon-btn"
            aria-label="알림"
            onClick={onNotificationClick}
          >
            <BellIcon />
          </button>
        )}
      </div>
    </div>
  );
}
