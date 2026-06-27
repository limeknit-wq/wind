import { useSyncExternalStore } from 'react';
import { groupwareApi } from '../api/11_groupware';
import type { NotificationItem } from '../components/shared/approval/types';

/**
 * 알림 공용 스토어 (외부 스토어 + useSyncExternalStore).
 * - orgStore / tabStore 패턴을 따른다.
 * - 실시간 수신은 WebSocket을 "시도"하되, 백엔드 미가동 등으로 실패하면
 *   조용히 폴링(30초)으로 폴백한다. 어떤 경우에도 런타임 크래시를 내지 않는다.
 */

let listeners: Array<() => void> = [];
let notifications: NotificationItem[] = [];
let unreadCount = 0;
let loaded = false;

let ws: WebSocket | null = null;
let pollTimer: ReturnType<typeof setInterval> | null = null;
let started = false;

function notify() {
  listeners.forEach((l) => l());
}

function recomputeUnread() {
  unreadCount = notifications.reduce((sum, n) => sum + (n.read ? 0 : 1), 0);
}

function applyList(list: NotificationItem[]) {
  notifications = Array.isArray(list) ? list : [];
  recomputeUnread();
  loaded = true;
  notify();
}

async function fetchNotifications(): Promise<void> {
  try {
    const res = await groupwareApi.getNotifications({ page: 0, size: 100 });
    const data: any = res.data;
    const list = Array.isArray(data) ? data : (data?.content ?? []);
    applyList(list);
  } catch {
    // 백엔드 미가동: 빈 목록 유지 (크래시 금지)
    if (!loaded) applyList([]);
  }
}

function startPolling() {
  if (pollTimer) return;
  pollTimer = setInterval(() => {
    void fetchNotifications();
  }, 30000);
}

function stopPolling() {
  if (pollTimer) {
    clearInterval(pollTimer);
    pollTimer = null;
  }
}

/** WebSocket 연결 시도 → 실패 시 폴링 폴백 */
function connectWebSocket() {
  const base = import.meta.env.VITE_WS_BASE_URL as string | undefined;
  if (!base || typeof WebSocket === 'undefined') {
    startPolling();
    return;
  }
  try {
    ws = new WebSocket(`${base.replace(/\/$/, '')}/groupware/notifications`);
    ws.onmessage = (event) => {
      try {
        const msg = JSON.parse(event.data) as NotificationItem;
        if (msg && msg.id) {
          notifications = [msg, ...notifications.filter((n) => n.id !== msg.id)];
          recomputeUnread();
          notify();
        }
      } catch {
        /* 잘못된 메시지 무시 */
      }
    };
    ws.onerror = () => {
      try { ws?.close(); } catch { /* ignore */ }
    };
    ws.onclose = () => {
      ws = null;
      startPolling(); // 연결 끊기면 폴링으로 폴백
    };
  } catch {
    // 생성 자체 실패 → 폴링
    startPolling();
  }
}

export const notificationStore = {
  getNotifications: () => notifications,
  getUnreadCount: () => unreadCount,
  isLoaded: () => loaded,

  subscribe: (listener: () => void) => {
    listeners.push(listener);
    return () => {
      listeners = listeners.filter((l) => l !== listener);
    };
  },

  /** 최초 로드 + 실시간 연결 시작 (멱등) */
  start: () => {
    if (started) return;
    started = true;
    void fetchNotifications();
    connectWebSocket();
  },

  /** 연결/타이머 정리 */
  stop: () => {
    started = false;
    stopPolling();
    try { ws?.close(); } catch { /* ignore */ }
    ws = null;
  },

  refresh: () => fetchNotifications(),

  /** 단건 읽음 처리 (낙관적 업데이트 후 서버 반영 시도) */
  markRead: (id: string) => {
    notifications = notifications.map((n) => (n.id === id ? { ...n, read: true } : n));
    recomputeUnread();
    notify();
    groupwareApi.markNotificationRead(id).catch(() => { /* 무시: 화면 상태는 이미 반영 */ });
  },

  /** 전체 읽음 처리 */
  markAllRead: () => {
    notifications = notifications.map((n) => ({ ...n, read: true }));
    recomputeUnread();
    notify();
    groupwareApi.markAllNotificationsRead().catch(() => { /* 무시 */ });
  },
};

export function useNotifications(): NotificationItem[] {
  return useSyncExternalStore(notificationStore.subscribe, notificationStore.getNotifications);
}

export function useUnreadCount(): number {
  return useSyncExternalStore(notificationStore.subscribe, notificationStore.getUnreadCount);
}
