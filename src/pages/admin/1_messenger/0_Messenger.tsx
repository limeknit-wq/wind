import { useMemo, useRef, useState, useEffect } from 'react';
import { useAuth } from '../../../contexts/AuthContext';
import './messenger.css';

/* ────────────────────────────────────────────────────────────
   사내 메신저 — 부서/채널/그룹 + 1:1 DM + 조직도 (프론트 전용/목업)
   추후 WebSocket·메시지 API 연동 시 state만 교체.
   ──────────────────────────────────────────────────────────── */

type Presence = 'online' | 'meeting' | 'away' | 'offline';
const PRESENCE_LABEL: Record<Presence, string> = {
  online: '온라인', meeting: '회의중', away: '자리비움', offline: '오프라인',
};

interface Member { id: string; name: string; rank: string; presence: Presence; }
interface Dept { dept: string; members: Member[]; }

interface Msg { id: string; senderId: string; text: string; time: string; }
interface Room {
  id: string;
  name: string;
  type: 'channel' | 'dm';
  scope?: '공지' | '부서' | '프로젝트';
  fav?: boolean;
  memberId?: string;        // dm 상대
  count?: number;           // channel 인원
  preview: string;
  time: string;
  unread: number;
  messages: Msg[];
}

/* 조직도 (부서별 임직원) */
const ORG: Dept[] = [
  { dept: '경영지원본부', members: [
    { id: 'u1', name: '김본부', rank: '본부장', presence: 'online' },
    { id: 'u5', name: '정인사', rank: '인사팀', presence: 'away' },
    { id: 'u6', name: '강회계', rank: '경리회계', presence: 'offline' },
  ]},
  { dept: '영업관리본부', members: [
    { id: 'u2', name: '이계약', rank: '계약팀장', presence: 'meeting' },
    { id: 'u3', name: '박수수', rank: '정산담당', presence: 'online' },
    { id: 'u7', name: '한영업', rank: '영업지원', presence: 'online' },
  ]},
  { dept: '준법감시실', members: [
    { id: 'u4', name: '최준법', rank: '준법감시', presence: 'online' },
  ]},
];

const ALL_MEMBERS: Member[] = ORG.flatMap((d) => d.members);

const INITIAL_ROOMS: Room[] = [
  {
    id: 'c-notice', name: '전사 공지', type: 'channel', scope: '공지', fav: true, count: 128,
    preview: '[필독] 6월 마감 일정 및 보수교육 안내', time: '오후 2:10', unread: 2,
    messages: [
      { id: 'm1', senderId: 'u1', text: '[필독] 6월 업무 마감 일정 안내드립니다.', time: '오후 2:05' },
      { id: 'm2', senderId: 'u1', text: '- 신계약 마감: 6/12(금)\n- 정산 확인: 6/15(월)\n- 보수교육 이수: 6/20(토)', time: '오후 2:10' },
    ],
  },
  {
    id: 'c-gangnam', name: '강남사업단', type: 'channel', scope: '부서', fav: true, count: 24,
    preview: '이계약: 오늘 검수 12건 공유드립니다.', time: '오후 1:42', unread: 5,
    messages: [
      { id: 'm1', senderId: 'u3', text: '오전 입금 정산 반영 완료했습니다.', time: '오후 1:30' },
      { id: 'm2', senderId: 'u2', text: '오늘 신계약 검수 12건 공유드립니다. 확인 부탁드려요.', time: '오후 1:42' },
    ],
  },
  {
    id: 'c-newcontract', name: '신계약-검수', type: 'channel', scope: '프로젝트', count: 8,
    preview: '한영업: 누락 건 재업로드 완료', time: '오후 12:50', unread: 0,
    messages: [
      { id: 'm1', senderId: 'u7', text: '누락 건 재업로드 완료했습니다.', time: '오후 12:50' },
    ],
  },
  {
    id: 'c-compliance', name: '준법 모니터링 TF', type: 'channel', scope: '프로젝트', count: 6,
    preview: '최준법: 광고심의 자료 업로드', time: '오전 11:20', unread: 0,
    messages: [
      { id: 'm1', senderId: 'u4', text: '이번 주 모니터링 지표 + 광고심의 자료 업로드했습니다.', time: '오전 11:20' },
    ],
  },
  {
    id: 'dm-u2', name: '이계약', type: 'dm', memberId: 'u2',
    preview: '확인해서 회신드릴게요!', time: '오후 1:05', unread: 1,
    messages: [
      { id: 'm1', senderId: 'u2', text: '팀장님, 신계약 검수 건 공유드립니다.', time: '오후 12:58' },
      { id: 'm2', senderId: 'me', text: '네 확인해볼게요. 몇 건인가요?', time: '오후 1:00' },
      { id: 'm3', senderId: 'u2', text: '12건입니다. 오후까지 부탁드려요.', time: '오후 1:03' },
      { id: 'm4', senderId: 'u2', text: '확인해서 회신드릴게요!', time: '오후 1:05' },
    ],
  },
  {
    id: 'dm-u5', name: '정인사', type: 'dm', memberId: 'u5',
    preview: '증명서 발급 완료했습니다 :)', time: '어제', unread: 0,
    messages: [
      { id: 'm1', senderId: 'me', text: '재직증명서 발급 가능할까요?', time: '어제' },
      { id: 'm2', senderId: 'u5', text: '증명서 발급 완료했습니다 :)', time: '어제' },
    ],
  },
];

function nowTime(): string {
  const d = new Date();
  const h = d.getHours();
  const m = String(d.getMinutes()).padStart(2, '0');
  const ap = h < 12 ? '오전' : '오후';
  const h12 = h % 12 === 0 ? 12 : h % 12;
  return `${ap} ${h12}:${m}`;
}

const Ico = {
  search: <path d="M11 19a8 8 0 1 0 0-16 8 8 0 0 0 0 16zM21 21l-4.35-4.35" />,
  send: <path d="M22 2 11 13M22 2l-7 20-4-9-9-4 20-7z" />,
  plus: <><line x1="12" y1="5" x2="12" y2="19" /><line x1="5" y1="12" x2="19" y2="12" /></>,
  hash: <><line x1="4" y1="9" x2="20" y2="9" /><line x1="4" y1="15" x2="20" y2="15" /><line x1="10" y1="3" x2="8" y2="21" /><line x1="16" y1="3" x2="14" y2="21" /></>,
  users: <><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" /><circle cx="9" cy="7" r="4" /><path d="M23 21v-2a4 4 0 0 0-3-3.87" /><path d="M16 3.13a4 4 0 0 1 0 7.75" /></>,
  smile: <><circle cx="12" cy="12" r="10" /><path d="M8 14s1.5 2 4 2 4-2 4-2" /><line x1="9" y1="9" x2="9.01" y2="9" /><line x1="15" y1="9" x2="15.01" y2="9" /></>,
};

export default function Messenger() {
  const { user } = useAuth();
  const myName = user?.name || '개발자';
  const myInitial = myName.charAt(0);

  const [tab, setTab] = useState<'chats' | 'org'>('chats');
  const [rooms, setRooms] = useState<Room[]>(INITIAL_ROOMS);
  const [activeId, setActiveId] = useState<string>('c-notice');
  const [draft, setDraft] = useState('');
  const [query, setQuery] = useState('');
  const bodyRef = useRef<HTMLDivElement>(null);

  const memberById = useMemo(() => {
    const map: Record<string, Member> = {};
    ALL_MEMBERS.forEach((m) => { map[m.id] = m; });
    return map;
  }, []);

  const activeRoom = rooms.find((r) => r.id === activeId) || null;

  useEffect(() => {
    if (bodyRef.current) bodyRef.current.scrollTop = bodyRef.current.scrollHeight;
  }, [activeId, activeRoom?.messages.length]);

  const openRoom = (id: string) => {
    setActiveId(id);
    setRooms((prev) => prev.map((r) => (r.id === id ? { ...r, unread: 0 } : r)));
  };

  const openDm = (m: Member) => {
    const existing = rooms.find((r) => r.type === 'dm' && r.memberId === m.id);
    setTab('chats');
    if (existing) { openRoom(existing.id); return; }
    const newRoom: Room = {
      id: `dm-${m.id}`, name: m.name, type: 'dm', memberId: m.id,
      preview: '', time: nowTime(), unread: 0, messages: [],
    };
    setRooms((prev) => [newRoom, ...prev]);
    setActiveId(newRoom.id);
  };

  const send = () => {
    const text = draft.trim();
    if (!text || !activeRoom) return;
    const msg: Msg = { id: `m-${Date.now()}`, senderId: 'me', text, time: nowTime() };
    setRooms((prev) => prev.map((r) =>
      r.id === activeRoom.id ? { ...r, messages: [...r.messages, msg], preview: text, time: msg.time } : r,
    ));
    setDraft('');
  };
  const onKey = (e: React.KeyboardEvent<HTMLTextAreaElement>) => {
    if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); send(); }
  };

  const q = query.trim();
  const matchRoom = (r: Room) => !q || r.name.includes(q) || r.preview.includes(q);
  const favs = rooms.filter((r) => r.fav && matchRoom(r));
  const channels = rooms.filter((r) => r.type === 'channel' && !r.fav && matchRoom(r));
  const dms = rooms.filter((r) => r.type === 'dm' && matchRoom(r));

  const RoomRow = (r: Room) => (
    <button key={r.id} className={`msgr-row${activeId === r.id ? ' active' : ''}`} onClick={() => openRoom(r.id)}>
      <div className={`msgr-av${r.type === 'channel' ? ' msgr-av-ch' : ''}`}>
        {r.type === 'channel'
          ? <svg viewBox="0 0 24 24" className="msgr-hash">{Ico.hash}</svg>
          : r.name.charAt(0)}
        {r.type === 'dm' && r.memberId && (
          <span className={`msgr-pres msgr-pres--${memberById[r.memberId]?.presence ?? 'offline'}`} />
        )}
      </div>
      <div className="msgr-row-main">
        <div className="msgr-name">
          {r.name}
          {r.type === 'channel' && <span className="msgr-count">{r.count}</span>}
          <span className="msgr-time">{r.time}</span>
        </div>
        <div className="msgr-row-prev">
          <span className="msgr-preview">{r.preview || '대화를 시작해보세요'}</span>
          {r.unread > 0 && <span className="msgr-badge">{r.unread}</span>}
        </div>
      </div>
    </button>
  );

  return (
    <div className="msgr">
      {/* ── 좌측 ── */}
      <aside className="msgr-side">
        <div className="msgr-side-head">
          <span className="msgr-title">사내 메신저</span>
          <button className="msgr-new" title="새 채널/대화"><svg viewBox="0 0 24 24">{Ico.plus}</svg></button>
        </div>
        <div className="msgr-search">
          <svg viewBox="0 0 24 24">{Ico.search}</svg>
          <input value={query} onChange={(e) => setQuery(e.target.value)} placeholder="채널·임직원 검색" />
        </div>

        <div className="msgr-tabs">
          <button className={`msgr-tab${tab === 'chats' ? ' on' : ''}`} onClick={() => setTab('chats')}>채팅</button>
          <button className={`msgr-tab${tab === 'org' ? ' on' : ''}`} onClick={() => setTab('org')}>조직도</button>
        </div>

        <div className="msgr-list">
          {tab === 'chats' ? (
            <>
              {favs.length > 0 && <><div className="msgr-divider">즐겨찾기</div>{favs.map(RoomRow)}</>}
              <div className="msgr-divider">채널 · 그룹</div>
              {channels.map(RoomRow)}
              <div className="msgr-divider">다이렉트 메시지</div>
              {dms.map(RoomRow)}
            </>
          ) : (
            <>
              <div className="msgr-me">
                <div className="msgr-av msgr-av-me">{myInitial}<span className="msgr-pres msgr-pres--online" /></div>
                <div className="msgr-row-main">
                  <div className="msgr-name">{myName} <span className="msgr-rank">나</span></div>
                  <div className="msgr-status">온라인</div>
                </div>
              </div>
              {ORG.map((d) => {
                const members = d.members.filter((m) => !q || m.name.includes(q) || m.rank.includes(q));
                if (members.length === 0) return null;
                return (
                  <div key={d.dept}>
                    <div className="msgr-divider">{d.dept} <span className="msgr-count">{members.length}</span></div>
                    {members.map((m) => (
                      <button key={m.id} className="msgr-row" onClick={() => openDm(m)}>
                        <div className="msgr-av">
                          {m.name.charAt(0)}
                          <span className={`msgr-pres msgr-pres--${m.presence}`} />
                        </div>
                        <div className="msgr-row-main">
                          <div className="msgr-name">{m.name} <span className="msgr-rank">{m.rank}</span></div>
                          <div className="msgr-status">{PRESENCE_LABEL[m.presence]}</div>
                        </div>
                      </button>
                    ))}
                  </div>
                );
              })}
            </>
          )}
        </div>
      </aside>

      {/* ── 우측 대화방 ── */}
      <section className="msgr-chat">
        {!activeRoom ? (
          <div className="msgr-empty"><svg viewBox="0 0 24 24">{Ico.smile}</svg><p>채널 또는 대화를 선택하세요</p></div>
        ) : (
          <>
            <header className="msgr-chat-head">
              <div className={`msgr-av msgr-av-sm${activeRoom.type === 'channel' ? ' msgr-av-ch' : ''}`}>
                {activeRoom.type === 'channel'
                  ? <svg viewBox="0 0 24 24" className="msgr-hash">{Ico.hash}</svg>
                  : activeRoom.name.charAt(0)}
              </div>
              <div className="msgr-chat-titlewrap">
                <div className="msgr-chat-title">
                  {activeRoom.name}
                  {activeRoom.scope && <span className={`msgr-scope msgr-scope--${activeRoom.scope}`}>{activeRoom.scope}</span>}
                </div>
                <div className="msgr-chat-sub">
                  {activeRoom.type === 'channel'
                    ? <><svg viewBox="0 0 24 24" className="msgr-sub-ico">{Ico.users}</svg>멤버 {activeRoom.count}명</>
                    : (activeRoom.memberId
                        ? `${memberById[activeRoom.memberId]?.rank ?? ''} · ${PRESENCE_LABEL[memberById[activeRoom.memberId]?.presence ?? 'offline']}`
                        : '')}
                </div>
              </div>
            </header>

            <div className="msgr-body" ref={bodyRef}>
              <div className="msgr-day"><span>오늘</span></div>
              {activeRoom.messages.map((m, i) => {
                const mine = m.senderId === 'me';
                const prev = activeRoom.messages[i - 1];
                const firstOfGroup = !prev || prev.senderId !== m.senderId;
                const who = mine ? { name: myName, rank: '나' } : memberById[m.senderId];
                return (
                  <div key={m.id} className={`msgr-line${firstOfGroup ? ' first' : ''}`}>
                    <div className="msgr-line-av">
                      {firstOfGroup
                        ? <div className={`msgr-av msgr-av-msg${mine ? ' msgr-av-me' : ''}`}>{who?.name?.charAt(0) ?? '?'}</div>
                        : <span className="msgr-line-htime">{m.time}</span>}
                    </div>
                    <div className="msgr-line-body">
                      {firstOfGroup && (
                        <div className="msgr-line-head">
                          <span className="msgr-line-name">{who?.name ?? '알 수 없음'}</span>
                          {who?.rank && <span className="msgr-line-rank">{who.rank}</span>}
                          <span className="msgr-line-time">{m.time}</span>
                        </div>
                      )}
                      <div className="msgr-line-text">{m.text}</div>
                    </div>
                  </div>
                );
              })}
            </div>

            <footer className="msgr-input">
              <button className="msgr-ico-btn" title="파일 첨부"><svg viewBox="0 0 24 24">{Ico.plus}</svg></button>
              <textarea value={draft} onChange={(e) => setDraft(e.target.value)} onKeyDown={onKey}
                placeholder={`${activeRoom.name}에 메시지 보내기`} rows={1} />
              <button className="msgr-send" onClick={send} disabled={!draft.trim()} title="전송">
                <svg viewBox="0 0 24 24">{Ico.send}</svg>
              </button>
            </footer>
          </>
        )}
      </section>
    </div>
  );
}
