import { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import { SelectFilter, CheckboxFilter } from '../../../../components/shared/FilterField';
import { BellIcon, CheckIcon } from '../../../../components/shared/icons';
import { notificationStore, useNotifications, useUnreadCount } from '../../../../store/notificationStore';
import type { NotificationCategory, NotificationItem } from '../../../../components/shared/approval';

const CATEGORY_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '결재', value: 'approval' },
  { label: '공지', value: 'notice' },
  { label: '시스템', value: 'system' },
  { label: '멘션', value: 'mention' },
];

const CATEGORY_LABEL: Record<NotificationCategory, string> = {
  approval: '결재',
  notice: '공지',
  system: '시스템',
  mention: '멘션',
};

export default function NotificationCenter() {
  const navigate = useNavigate();
  const notifications = useNotifications();
  const unread = useUnreadCount();
  const [category, setCategory] = useState('');
  const [unreadOnly, setUnreadOnly] = useState(false);

  // 진입 시 알림 로드 + 실시간 연결 시작 (멱등)
  useEffect(() => {
    notificationStore.start();
    void notificationStore.refresh();
  }, []);

  const filtered = useMemo(() => {
    return notifications.filter((n) => {
      if (category && n.category !== category) return false;
      if (unreadOnly && n.read) return false;
      return true;
    });
  }, [notifications, category, unreadOnly]);

  const handleClick = (n: NotificationItem) => {
    if (!n.read) notificationStore.markRead(n.id);
    if (n.link) navigate(n.link);
  };

  return (
    <div className="page-content">
      <FilterArea
        onSearch={() => notificationStore.refresh()}
        extraButtons={
          <button type="button" className="btn btn-outline-primary" onClick={() => notificationStore.markAllRead()}>
            모두 읽음
          </button>
        }
      >
        <FilterRow>
          <SelectFilter label="분류" value={category} onChange={setCategory} options={CATEGORY_OPTIONS} />
          <CheckboxFilter label="안읽음만" checked={unreadOnly} onChange={setUnreadOnly} text="안읽은 알림만 보기" />
        </FilterRow>
      </FilterArea>

      <div className="section-title mt-1">
        <div>
          <span>알림</span>
          <span className="record-count">[안읽음 {unread.toLocaleString()} / 전체 {notifications.length.toLocaleString()}]</span>
        </div>
      </div>

      <div className="gw-noti-list">
        {filtered.length === 0 ? (
          <div className="gw-noti-empty">
            <BellIcon size={22} /> 표시할 알림이 없습니다.
          </div>
        ) : (
          filtered.map((n) => (
            <button
              type="button"
              key={n.id}
              className={`gw-noti-item${n.read ? '' : ' gw-noti-item--unread'}`}
              onClick={() => handleClick(n)}
            >
              <span className={`gw-noti-cat gw-noti-cat--${n.category}`}>{CATEGORY_LABEL[n.category] ?? n.category}</span>
              <span className="gw-noti-body">
                <span className="gw-noti-title">{n.title}</span>
                {n.message && <span className="gw-noti-msg">{n.message}</span>}
              </span>
              <span className="gw-noti-meta">
                {n.createdAt}
                {n.read && <CheckIcon size={12} />}
              </span>
            </button>
          ))
        )}
      </div>
    </div>
  );
}
