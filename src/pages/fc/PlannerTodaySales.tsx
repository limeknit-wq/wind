import { useState, useCallback, useEffect } from 'react';
import { useNavigate, type NavigateFunction } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader } from '../../components/fc';
import { plannerApi } from '../../api/100_planner';
import type { PlannerScheduleItem, PlannerCustomerListItem, PlannerCustomerProgressStatus, PlannerEducationProductListItem } from '../../types/planner';
import {
  DEAL, SHORTCUT,
  type ToneKey, type DealItem,
} from './todaySalesData';

/* ───────── 일정 → 상담 변환 (실데이터) ───────── */
export interface ScheduleConsult { time: string | null; customerId: number | null; customerName: string; memo: string; type: string; }
const toConsult = (it: PlannerScheduleItem): ScheduleConsult => ({
  time: it.allDay ? null : it.startTime,
  customerId: it.customerId,
  customerName: it.customerName ?? '고객 미정',
  memo: it.memo ?? it.title,
  type: it.scheduleType,
});
// '고객 미팅'만 실제 상담으로 간주 · 시간 순(종일/미정 뒤로)
const toConsults = (items: PlannerScheduleItem[]): ScheduleConsult[] =>
  items.filter((it) => it.scheduleType === '고객 미팅').map(toConsult)
    .sort((a, b) => (a.time ?? '99:99').localeCompare(b.time ?? '99:99'));
const ymd = (d: Date) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;

/**
 * 오늘의 세일즈 — 2027 분급제 MDRT 성장 청사진 대시보드.
 * Phase 1: 하드코딩(mock) 데이터 UI. Phase 2 에서 실데이터 + Gemini 연동.
 */

/* ───────── 공통 헬퍼 ───────── */
const AV = (i: number) => `fts-av${i % 5}`;
const pc = (cur: number, tgt: number) => Math.min(100, Math.round((cur / tgt) * 100));

/* ───────── 발굴 고객 (실데이터: 고객 진행상태별) ───────── */
type DiscoverKey = 'new' | 'exist' | 'giveup';
interface DiscoverReal {
  id: number; name: string; region: string; phone: string;
  status: PlannerCustomerProgressStatus; recentContactAt: string | null; dbTypeLabel: string;
  todayAction?: string | null;     // Gemini 추천문구 (recommendAi)
  recommendedContact?: string;     // 추천 연락 수단
}
// 진행상태 → 발굴 그룹: 신규=대기, 진행중리드=진행, 포기=취소 (계약은 제외)
const DGROUPS: { key: DiscoverKey; status: PlannerCustomerProgressStatus; sort: '등록일순' | '최근 접촉일순'; label: string; short: string; sub: string; ic: string; tone: ToneKey }[] = [
  { key: 'new', status: '대기', sort: '등록일순', label: '신규 DB 고객', short: '신규 DB', sub: '최근 등록 · 신규 발굴', ic: '🆕', tone: 'bl' },
  { key: 'exist', status: '진행', sort: '최근 접촉일순', label: '진행중 고객 (리드 고객)', short: '진행중(리드)', sub: '진행중 리드 재접촉', ic: '🔁', tone: 'gr' },
  { key: 'giveup', status: '취소', sort: '최근 접촉일순', label: '포기 고객 (리커넥팅)', short: '포기 고객', sub: '취소 고객 리커넥팅', ic: '♻️', tone: 'or' },
];
const STATUS_TONE: Record<PlannerCustomerProgressStatus, ToneKey> = { 대기: 'bl', 진행: 'gr', 계약: 'gr', 취소: 'rd' };
const toReal = (it: PlannerCustomerListItem): DiscoverReal => ({
  id: it.id, name: it.name, region: it.region ?? '', phone: it.phone,
  status: it.progressStatus, recentContactAt: it.recentContactAt, dbTypeLabel: it.dbTypeLabel,
});
function daysAgo(dt: string | null): string {
  if (!dt) return '연락 이력 없음';
  const d = new Date(dt.replace(' ', 'T'));
  if (isNaN(d.getTime())) return '연락 이력 없음';
  const diff = Math.floor((Date.now() - d.getTime()) / 86400000);
  return diff <= 0 ? '오늘 연락' : `${diff}일 전 연락`;
}
function DiscoverRealRow({ c, navigate, toast, aiLoading = false }: { c: DiscoverReal; navigate: NavigateFunction; toast: (m: string) => void; aiLoading?: boolean }) {
  return (
    <div className="fts-drow">
      <div className="fts-drow-top">
        <button className="fts-name-link" onClick={() => navigate(`/planner/customers/${c.id}`)}>{c.name}</button>
        <span className={`fts-tag fts-t-${STATUS_TONE[c.status]}`}>{c.status}</span>
        {c.dbTypeLabel && <span className="fts-tag fts-t-gy">{c.dbTypeLabel}</span>}
      </div>
      <div className="fts-drow-meta">📍 {c.region || '지역 미입력'} · 📞 {c.phone || '-'} · 🕑 {daysAgo(c.recentContactAt)}</div>
      {c.todayAction
        ? <div className="fts-drow-ai">💡 <b>AI 추천</b>{c.recommendedContact && c.recommendedContact !== '-' ? ` (${c.recommendedContact})` : ''} · {c.todayAction}</div>
        : aiLoading ? <div className="fts-drow-ai fts-muted">🤖 AI 추천 분석 중…</div> : null}
      <div className="fts-drow-foot">
        <div className="fts-drow-icons">
          <button className="fts-ib" title="전화" onClick={() => toast(`📞 ${c.phone} 연결`)}>📞</button>
          <button className="fts-ib" title="문자" onClick={() => toast(`✉️ ${c.name}님께 문자 발송`)}>✉️</button>
          <button className="fts-ib" title="카톡" onClick={() => toast(`💬 ${c.name}님께 카카오톡 발송`)}>💬</button>
        </div>
        <button className="fts-detail-link" onClick={() => navigate(`/planner/customers/${c.id}`)}>상세정보 →</button>
      </div>
    </div>
  );
}

/* ───────── 섹션 메타 ───────── */
type SectionId = 'discover' | 'today' | 'prep' | 'deal' | 'edu' | 'close' | 'care' | 'notice';
const SECTION_META: Record<SectionId, { ic: string; tone: ToneKey; ti: string; sub: string; count: number }> = {
  discover: { ic: '🔍', tone: 'or', ti: '오늘 발굴할 고객', sub: '신규 DB · 진행중(리드) · 포기(리커넥팅)', count: 0 },
  today: { ic: '🤝', tone: 'or', ti: '오늘 진행할 상담', sub: '오늘 일정 · 고객 미팅', count: 0 },
  prep: { ic: '📋', tone: 'pp', ti: '오늘 준비할 상담', sub: '내일 일정 · 고객 미팅', count: 0 },
  deal: { ic: '📑', tone: 'am', ti: '오늘 계약 진행건', sub: '청약·심사·증권 발행 현황', count: DEAL.length },
  edu: { ic: '🎓', tone: 'bl', ti: '오늘 들어야 할 교육', sub: '추천 강의 카탈로그', count: 0 },
  close: { ic: '🎯', tone: 'gr', ti: '오늘 클로징할 고객', sub: '진행 고객 · 골든타임 · AI 멘트', count: 0 },
  care: { ic: '💎', tone: 'pp', ti: '오늘 사후관리할 고객', sub: '계약 고객 유지 관리', count: 0 },
  notice: { ic: '📝', tone: 'rd', ti: '오늘 확인할 고지질문', sub: '오늘 상담 고객 · 표준 질문지', count: 0 },
};

/* ════════════════════════ 행(Row) 컴포넌트 ════════════════════════ */
function AutoBar({ toast }: { toast: (m: string) => void }) {
  return (
    <div className="fts-autobar">
      <label className="fts-chk"><input type="checkbox" defaultChecked /><span>자동 발송</span></label>
      <select className="fts-autosel" defaultValue="channel">
        <option value="channel">분기: 채널 자동(카톡→실패 시 문자)</option>
        <option value="group">분기: 그룹별 맞춤문구 발송</option>
        <option value="time">분기: 응답률 높은 시간대 예약발송</option>
      </select>
      <button className="fts-btn fts-sm fts-btn-pri" onClick={() => toast('▶ 포기고객 분기별 자동발송 실행')}>▶ 실행</button>
    </div>
  );
}

/* ───────── 교육 (실데이터: 강의 카탈로그) ───────── */
interface EduReal { id: number; title: string; instructor: string | null; minutes: number | null; level: string | null; lessons: number | null; }
const toEdu = (it: PlannerEducationProductListItem): EduReal => ({ id: it.id, title: it.title, instructor: it.instructor, minutes: it.totalMinutes, level: it.level, lessons: it.totalLessons });
function fmtMin(min: number | null): string {
  if (!min || min <= 0) return '-';
  const h = Math.floor(min / 60), m = min % 60;
  return h ? `${h}시간 ${m}분` : `${m}분`;
}
function EduRealRow({ e, i, navigate }: { e: EduReal; i: number; navigate: NavigateFunction }) {
  return (
    <div className="fts-row fts-row--col fts-edu-row">
      <div className="fts-eh">
        <div className={`fts-avatar ${AV(i)} fts-avatar--sq`}>▶</div>
        <div className="fts-grow"><div className="fts-nm">{e.title} {e.level && <span className="fts-tag fts-t-bl">{e.level}</span>}</div></div>
        <span className="fts-dur">⏱ {fmtMin(e.minutes)}</span>
      </div>
      <div className="fts-meta">{[e.instructor ? `강사 ${e.instructor}` : null, e.lessons ? `총 ${e.lessons}강` : null].filter(Boolean).join(' · ') || '강의'}</div>
      <div className="fts-ef"><button className="fts-btn fts-sm fts-btn-pri" onClick={() => navigate(`/planner/education/${e.id}`)}>📖 강의 보러가기 →</button></div>
    </div>
  );
}

function TimePill({ tm }: { tm: string }) {
  const [h, m] = tm.split(':');
  return <div className="fts-timepill">{h}<small>:{m}</small></div>;
}

// 실데이터(일정) 기반 상담 행 — 상세보기는 실제 고객 상세로 이동
function ConsultRow({ c, navigate, toast }: { c: ScheduleConsult; navigate: NavigateFunction; toast: (m: string) => void }) {
  return (
    <div className="fts-crow">
      {c.time ? <TimePill tm={c.time} /> : <div className="fts-timepill fts-timepill--allday">종일</div>}
      <div className="fts-grow">
        <div className="fts-drow-top"><b className="fts-deal-nm">{c.customerName}</b><span className="fts-tag fts-t-bl">{c.type}</span></div>
        <div className="fts-drow-meta">{c.memo}</div>
      </div>
      <button className={`fts-btn fts-sm ${c.customerId ? 'fts-btn-pri' : 'fts-btn-ghost'}`}
        onClick={() => c.customerId ? navigate(`/planner/customers/${c.customerId}`) : toast('연결된 고객이 없습니다')}>상세보기</button>
    </div>
  );
}

function ConsultEmpty({ label }: { label: string }) {
  return <div className="fts-empty">{label}</div>;
}

function DealRow({ d, toast }: { d: DealItem; i: number; toast: (m: string) => void }) {
  return (
    <div className="fts-deal">
      <div className="fts-deal-top">
        <div className="fts-deal-head">
          <span className={`fts-tag fts-t-${d.tone}`}>{d.st}</span>
          <b className="fts-deal-nm">{d.nm}</b>
        </div>
        <div className="fts-deal-act">
          <span className="fts-deal-pct">{d.pct}%</span>
          <button className="fts-btn fts-sm fts-btn-pri" onClick={() => toast(`📂 ${d.nm} 계약건 열기`)}>처리</button>
        </div>
      </div>
      <div className="fts-drow-meta">{d.memo}</div>
      <div className="fts-deal-why">⭐ <b>추천이유</b> · {d.why}</div>
    </div>
  );
}


/* ════════════════════════ MDRT 청사진 카드 ════════════════════════ */
interface MdrtMetrics {
  active: number | null;        // 활성 고객자산 (진행+계약)
  newThisMonth: number | null;  // 이번 달 신규 등록
  meetings: number | null;      // 이번 달 고객 미팅
  goalContracts: number | null; // 월 계약 목표 (goal)
  goalAmount: number | null;    // 월 실적 목표 (goal)
  loading: boolean;
}
/* 상단 요약 — 이번 달 영업 흐름 / 이번 달 목표 / 보완 가이드 + 청사진 배너 (Figma 리디자인) */
function SalesSummary({ metrics, openShortcut, navigate }: { metrics: MdrtMetrics; openShortcut: (tab: string) => void; navigate: NavigateFunction }) {
  const N = (v: number | null) => (metrics.loading ? '…' : v == null ? '—' : v.toLocaleString());
  const month = new Date().getMonth() + 1;
  const goal = (v: number | null, suffix: string, prefix = '') =>
    metrics.loading ? '…' : v == null ? '미설정' : `${prefix}${v.toLocaleString()}${suffix}`;
  return (
    <div className="fts-sum">
      <div className="fts-sum-cards">
        {/* 이번 달 영업 흐름 (실데이터) */}
        <section className="fts-sum-card">
          <div className="fts-sum-tt"><span className="fts-sum-ic">📍</span>이번 달 영업 흐름</div>
          <div className="fts-sum-rows">
            <div className="fts-sum-row"><span>활성 고객자산</span><b>{N(metrics.active)} 명</b></div>
            <div className="fts-sum-row"><span>{month}월 신규 DB</span><b>{N(metrics.newThisMonth)} 건</b></div>
            <div className="fts-sum-row"><span>{month}월 고객 미팅</span><b>{N(metrics.meetings)} 건</b></div>
          </div>
        </section>
        {/* 이번 달 목표 (실데이터) */}
        <section className="fts-sum-card">
          <div className="fts-sum-tt"><span className="fts-sum-ic">🎯</span>이번 달 목표</div>
          <div className="fts-sum-rows">
            <div className="fts-sum-row"><span>월 계약 목표 건수</span><b>{goal(metrics.goalContracts, ' 건')}</b></div>
            <div className="fts-sum-row"><span>월 실적 목표 금액</span><b>{goal(metrics.goalAmount, '', '￦')}</b></div>
          </div>
          <button className="fts-sum-link" onClick={() => navigate('/planner/report')}>실적 리포트 확인 →</button>
        </section>
        {/* 보완 가이드 (정적 모델) */}
        <section className="fts-sum-card">
          <div className="fts-sum-tt"><span className="fts-sum-ic">✅</span>보완 가이드<span className="fts-sum-pill">월 2건 → 월 8건 기준</span></div>
          <div className="fts-sum-rows">
            {SHORTCUT.fill.map((x, k) => (
              <div className="fts-sum-row" key={k}><span>{x.src}</span><b className="fts-accent">+ {x.add}건</b></div>
            ))}
          </div>
        </section>
      </div>
      {/* 청사진 배너 → 목표 달성 가이드 모달 */}
      <button className="fts-sum-banner" onClick={() => openShortcut('gap')}>
        <span className="fts-sum-banner-tx">📈 2027 분급제에도 지금 수입과 안정을 지키는 길</span>
        <span className="fts-sum-banner-acts">
          <span className="fts-sum-banner-go">가이드 보기 →</span>
          <span className="fts-sum-banner-go fts-sum-banner-go--muted">2027년 1월 MDRT 기준 →</span>
        </span>
      </button>
    </div>
  );
}

/* ════════════════════════ 모달 ════════════════════════ */
function ModalShell({ icon, tone, title, sub, tabs, activeTab, onTab, children, footer, onClose }:
  {
    icon: string; tone: ToneKey; title: string; sub: string;
    tabs?: { id: string; label: string }[]; activeTab?: string; onTab?: (id: string) => void;
    children: React.ReactNode; footer: React.ReactNode; onClose: () => void;
  }) {
  return (
    <div className="fts-modal-bg" onClick={(e) => { if (e.target === e.currentTarget) onClose(); }}>
      <div className="fts-modal" role="dialog" aria-modal="true">
        <div className="fts-modal-h">
          <div className={`fts-ico fts-c-${tone}`}>{icon}</div>
          <div className="fts-grow"><h3>{title}</h3><div className="fts-modal-sub">{sub}</div></div>
          <button className="fts-x" onClick={onClose}>✕</button>
        </div>
        {tabs && (
          <div className="fts-tabs">
            {tabs.map((t) => (
              <button key={t.id} className={activeTab === t.id ? 'fts-on' : ''} onClick={() => onTab?.(t.id)}>{t.label}</button>
            ))}
          </div>
        )}
        <div className="fts-modal-b">{children}</div>
        <div className="fts-modal-f">{footer}</div>
      </div>
    </div>
  );
}

/* 전체 N건 (섹션 세부) */
function SectionModal({ id, discover, today, prep, edu, care, aiLoadingIds, navigate, toast, onClose }:
  { id: SectionId; discover: Record<DiscoverKey, DiscoverReal[]>; today: ScheduleConsult[]; prep: ScheduleConsult[];
    edu: EduReal[]; care: DiscoverReal[]; aiLoadingIds: Set<number>; navigate: NavigateFunction;
    toast: (m: string) => void; onClose: () => void }) {
  const [discTab, setDiscTab] = useState('new');
  const m = SECTION_META[id];
  let body: React.ReactNode = null;
  let count = m.count;
  if (id === 'discover') {
    count = DGROUPS.reduce((a, g) => a + discover[g.key].length, 0);
    const dmap: Record<string, DiscoverReal[]> = { new: discover.new, exist: discover.exist, giveup: discover.giveup };
    const cur = discTab === 'close' ? [] : (dmap[discTab] ?? []);
    body = (
      <>
        <div className="fts-disc-tabs fts-modal-disctabs">
          {([['new', '신규 DB', discover.new.length], ['exist', '진행 중', discover.exist.length], ['close', '클로징 예정', 0], ['giveup', '취소·리커넥팅', discover.giveup.length]] as const).map(([k, label, n]) => (
            <button key={k} className={discTab === k ? 'on' : ''} onClick={() => setDiscTab(k)}>{label}<span className="fts-panel-badge">{n}</span></button>
          ))}
        </div>
        {discTab === 'giveup' && <AutoBar toast={toast} />}
        {discTab === 'close' ? <ConsultEmpty label="클로징 예정 고객 데이터가 준비되면 표시됩니다." />
          : cur.length ? cur.map((c) => <DiscoverRealRow key={c.id} c={c} navigate={navigate} toast={toast} aiLoading={aiLoadingIds.has(c.id)} />)
            : <ConsultEmpty label="해당 고객이 없습니다." />}
      </>
    );
  } else if (id === 'today') {
    count = today.length;
    body = today.length ? today.map((c, i) => <ConsultRow key={i} c={c} navigate={navigate} toast={toast} />)
      : <ConsultEmpty label="오늘 예정된 고객 상담이 없습니다." />;
  } else if (id === 'prep') {
    count = prep.length;
    body = prep.length ? prep.map((c, i) => <ConsultRow key={i} c={c} navigate={navigate} toast={toast} />)
      : <ConsultEmpty label="내일 예정된 고객 상담이 없습니다." />;
  }
  else if (id === 'deal') body = DEAL.map((d, i) => <DealRow key={i} d={d} i={i} toast={toast} />);
  else if (id === 'edu') {
    count = edu.length;
    body = edu.length ? edu.map((e, i) => <EduRealRow key={e.id} e={e} i={i} navigate={navigate} />)
      : <ConsultEmpty label="등록된 강의가 없습니다." />;
  } else if (id === 'care') {
    count = care.length;
    body = care.length ? care.map((c) => <DiscoverRealRow key={c.id} c={c} navigate={navigate} toast={toast} />)
      : <ConsultEmpty label="관리할 계약 고객이 없습니다." />;
  }

  return (
    <ModalShell icon={m.ic} tone={m.tone} title={m.ti} sub={`${m.sub} · 전체 ${count}건`} onClose={onClose}
      footer={<>
        <button className="fts-btn fts-btn-ghost" onClick={onClose}>닫기</button>
        <button className="fts-btn fts-btn-pri" onClick={() => toast(`🔗 ${m.ti} 관리 페이지로 이동`)}>관리 페이지 열기</button>
      </>}>
      <div className="fts-modal-rows">{body}</div>
    </ModalShell>
  );
}

/* MDRT 청사진 상세 (5탭) */
function ShortcutModal({ initialTab, toast, onClose }: { initialTab: string; toast: (m: string) => void; onClose: () => void }) {
  const [tab, setTab] = useState(initialTab === 'today' ? 'today' : initialTab === 'gap' ? 'gap' : 'plan');
  const tabs = [
    { id: 'gap', label: '내 위치·격차' }, { id: 'plan', label: '월간 행동 청사진' },
    { id: 'cash', label: '분급제 현금 흐름' }, { id: 'asset', label: '고객자산 모델' }, { id: 'today', label: '오늘의 행동' },
  ];
  return (
    <ModalShell icon="🎯" tone="or" title="목표 달성 가이드"
      sub="수입과 안정을 지키는 ROOT MDRT 성장 청사진"
      tabs={tabs} activeTab={tab} onTab={setTab} onClose={onClose}
      footer={<>
        <button className="fts-btn fts-btn-ghost" onClick={onClose}>닫기</button>
        <button className="fts-btn fts-btn-pri" onClick={() => toast('🔗 내 성장 청사진 관리 페이지로 이동')}>내 청사진 보기</button>
      </>}>
      {tab === 'gap' && (
        <div className="fts-pane">
          <div className="fts-note fts-blue">📍 현재 <b>MDRT 생산성 도달률 {SHORTCUT.reach}%</b> (월 계약 2건 / 목표 8건). 아래는 항목별 <b>현재 → 목표 → 부족(▲)</b>입니다.</div>
          <div className="fts-sec-title">📊 목표(MDRT급)와의 격차</div>
          <table className="fts-tbl">
            <thead><tr><th>행동 지표</th><th>현재</th><th>목표</th><th>부족(▲)</th><th>달성률</th></tr></thead>
            <tbody>{SHORTCUT.gap.map((g, k) => {
              const p = pc(g.cur, g.tgt), lack = g.tgt - g.cur;
              return <tr key={k}><td className="fts-l">{g.item}</td><td>{g.cur}{g.unit}</td><td>{g.tgt}{g.unit}</td>
                <td className="fts-lack">▲ {lack}{g.unit}</td><td><div className="fts-gb"><i style={{ width: `${p}%` }} /></div></td></tr>;
            })}</tbody>
          </table>
          <div className="fts-sec-title">🧭 격차를 메우는 가이드 — 부족 6건 채우기</div>
          <table className="fts-tbl">
            <thead><tr><th>경로</th><th>추가 계약</th><th>실행 방법</th></tr></thead>
            <tbody>{SHORTCUT.fill.map((x, k) => <tr key={k}><td className="fts-l">{x.src}</td><td><b className="fts-accent">+{x.add}건</b></td><td className="fts-l">{x.how}</td></tr>)}
              <tr className="fts-warn"><td className="fts-l"><b>합계</b></td><td><b>+6건</b></td><td className="fts-l">현재 2건 + 6건 = <b>월 8건(MDRT급)</b></td></tr></tbody>
          </table>
          <div className="fts-note">✅ <b>오늘 당장:</b> 신규 DB 5명 · 기존 고객 3명 · 리커넥팅 2명 연락 + 상담 준비 1건. 매일 이만큼이 쌓여 격차가 메워집니다.</div>
        </div>
      )}
      {tab === 'plan' && (
        <div className="fts-pane">
          <div className="fts-note fts-blue">🎯 지금 수입을 지키는 한 줄: <b>매달 신규 DB {SHORTCUT.db} → 12명을 만나 → 월 {SHORTCUT.deal} 계약</b>. 단 8건을 신규에만 기대지 말고 <b>신규 3 · 기존 2 · 소개 2 · 리커넥팅 1</b>로 나눠 만드세요.</div>
          <div className="fts-sec-title">📌 월 8건이 만들어지는 네 갈래</div>
          <table className="fts-tbl">
            <thead><tr><th>경로</th><th>월 행동량</th><th>계약</th></tr></thead>
            <tbody>{SHORTCUT.funnel.map((x, k) => <tr key={k}><td className="fts-l">{x.src}</td><td className="fts-l">{x.flow}</td><td><b className="fts-accent">{x.n}건</b></td></tr>)}
              <tr className="fts-warn"><td className="fts-l"><b>합계</b></td><td className="fts-l">—</td><td><b>8건</b></td></tr></tbody>
          </table>
          <div className="fts-note">📈 이 8건은 <b>MDRT급 생산성</b>입니다. 다만 분급제에선 이 생산성이 <b>3~4년 누적</b>되어야 MDRT급 현금흐름으로 바뀝니다.</div>
        </div>
      )}
      {tab === 'cash' && (
        <div className="fts-pane">
          <div className="fts-sec-title">💰 같은 8건/월, 수수료 지급 방식별 월 현금흐름</div>
          <table className="fts-tbl">
            <thead><tr><th>시점</th><th>즉시수수료 (현재)</th><th>4년 분급 (2027.1 적용)</th></tr></thead>
            <tbody>{SHORTCUT.cash.map((r, k) => <tr key={k}><td className="fts-l">{r.y}</td><td className="fts-muted">{r.now}</td><td>{r.y4}</td></tr>)}
              <tr className="fts-warn"><td className="fts-l"><b>지금 수입 회복</b></td><td>{SHORTCUT.recover.now}</td><td><b>{SHORTCUT.recover.y4}</b></td></tr></tbody>
          </table>
          <div className="fts-note">🔎 즉시수수료는 계약 즉시 월 {SHORTCUT.income}이 들어오지만 1~2년 뒤엔 끊깁니다. 4년 분급은 초반이 얇은 대신, 8건을 꾸준히 쌓으면 <b>약 4년차</b>에 같은 수입이 회복되고 그 뒤로는 더 안정적으로 유지됩니다.</div>
          <div className="fts-note fts-blue">※ 4년 분급은 <b>2027년 1월 시행 예정</b>입니다. 수치는 보험사 수수료율·유지율·환수율·GA 정책에 따라 자동 보정됩니다.</div>
        </div>
      )}
      {tab === 'asset' && (
        <div className="fts-pane">
          <div className="fts-note fts-blue">🌱 분급제의 안정은 ‘이번 달 계약’이 아니라 <b>유지되는 고객자산</b>에서 나옵니다. 첫 목표는 MDRT가 아니라 <b>고객자산 100명 → 활성 300명</b>입니다.</div>
          <div className="fts-sec-title">📚 연차별 고객자산 모델</div>
          <table className="fts-tbl">
            <thead><tr><th>연차</th><th>누적 고객</th><th>활성 고객</th><th>핵심 소개고객</th><th>월 계약</th><th>상태</th></tr></thead>
            <tbody>{SHORTCUT.asset.map((r, k) => <tr key={k}>{r.map((c, j) => <td key={j} className={j === 0 ? 'fts-l' : ''}>{c}</td>)}</tr>)}</tbody>
          </table>
          <div className="fts-note">♻️ ROOT에서 DB는 버려지는 명단이 아니라 <b>기록·분석·재기회</b>의 고객자산입니다. 거절·미응답도 리커넥팅 후보로 전환해 매달 50명을 다시 살립니다.</div>
        </div>
      )}
      {tab === 'today' && (
        <div className="fts-pane">
          <div className="fts-note">📆 월간 청사진을 <b>오늘 하루 행동</b>으로 내린 것입니다. 멀리 있는 MDRT가 아니라, 오늘 이만큼이 쌓여 만들어집니다.</div>
          <table className="fts-tbl">
            <thead><tr><th>오늘 할 일</th><th>목표</th></tr></thead>
            <tbody>{SHORTCUT.today.map((r, k) => <tr key={k}><td className="fts-l">{r[0]}</td><td><b>{r[1]}</b></td></tr>)}</tbody>
          </table>
          <div className="fts-note fts-blue">💬 오늘 5명에게 연락하고, 3명을 점검하고, 2명을 다시 살리는 행동이 쌓여 분급제 시대의 수입과 안정을 만듭니다.</div>
        </div>
      )}
    </ModalShell>
  );
}

/* 유지 고객 관리 — 컴팩트 행 (오른쪽 패널) */
function CareRow({ c, navigate, toast }: { c: DiscoverReal; navigate: NavigateFunction; toast: (m: string) => void }) {
  return (
    <div className="fts-crow">
      <div className={`fts-avatar ${AV(c.id)}`}>{c.name[0]}</div>
      <div className="fts-grow">
        <button className="fts-name-link" onClick={() => navigate(`/planner/customers/${c.id}`)}>{c.name}</button>
        <div className="fts-meta">🕑 {daysAgo(c.recentContactAt)}{c.region ? ` · ${c.region}` : ''}</div>
      </div>
      <div className="fts-crow-acts">
        <button className="fts-ib" title="전화" onClick={() => toast(`📞 ${c.name}님 전화 연결`)}>📞</button>
        <button className="fts-ib" title="문자" onClick={() => toast(`✉️ ${c.name}님께 문자 발송`)}>✉️</button>
        <button className="fts-ib" title="카톡" onClick={() => toast(`💬 ${c.name}님께 카카오톡 발송`)}>💬</button>
      </div>
    </div>
  );
}

/* ════════════════════════ Figma 패널 (2패널 리디자인) ════════════════════════ */
function Panel({ title, badge, onMore, tabs, activeTab, onTab, children }:
  { title?: string; badge?: number; onMore?: () => void;
    tabs?: { id: string; label: string; badge?: number }[]; activeTab?: string; onTab?: (id: string) => void;
    children: React.ReactNode }) {
  return (
    <section className="fts-panel">
      <div className="fts-panel-h">
        {tabs ? (
          <div className="fts-panel-tabs">
            {tabs.map((t) => (
              <button key={t.id} className={activeTab === t.id ? 'on' : ''} onClick={() => onTab?.(t.id)}>
                {t.label}{t.badge != null && <span className="fts-panel-badge">{t.badge}</span>}
              </button>
            ))}
          </div>
        ) : (
          <div className="fts-panel-tt">{title}{badge != null && <span className="fts-panel-badge">{badge}</span>}</div>
        )}
        {onMore && <button className="fts-panel-more" onClick={onMore}>더보기 ›</button>}
      </div>
      <div className="fts-panel-b">{children}</div>
    </section>
  );
}

/* 오늘 확인할 고지질문 — 공지(정적, UI) */
const NOTICE_STATIC = [
  { ic: '📢', ti: '보험료 인상 안내', desc: '7월 적용 · 주요 3개 상품 평균 2.3% 인상 예정' },
  { ic: '✅', ti: '부담보 특별 협의 요청', desc: '김태리 고객 심사 관련 추가 서류 요청 접수' },
];

/* 오늘 발굴할 고객 — 진행중/클로징/취소 탭 (실데이터) */
function DiscoverTabs({ discover, aiLoadingIds, discLoading, navigate, toast }:
  { discover: Record<DiscoverKey, DiscoverReal[]>; aiLoadingIds: Set<number>; discLoading: boolean; navigate: NavigateFunction; toast: (m: string) => void }) {
  const [tab, setTab] = useState<'exist' | 'close' | 'giveup'>('exist');
  const list = tab === 'giveup' ? discover.giveup : tab === 'exist' ? discover.exist : [];
  return (
    <div className="fts-disc-sub">
      <div className="fts-disc-tabs">
        {([['exist', '진행 중', discover.exist.length], ['close', '클로징 예정', null], ['giveup', '취소·리커넥팅', discover.giveup.length]] as const).map(([id, label, n]) => (
          <button key={id} className={tab === id ? 'on' : ''} onClick={() => setTab(id)}>{label}{n != null && <span className="fts-panel-badge">{n}</span>}</button>
        ))}
      </div>
      {tab === 'giveup' && <AutoBar toast={toast} />}
      {discLoading ? <ConsultEmpty label="불러오는 중…" />
        : tab === 'close' ? <ConsultEmpty label="클로징 예정 고객 데이터가 준비되면 표시됩니다." />
          : list.length ? list.slice(0, 3).map((c) => <DiscoverRealRow key={c.id} c={c} navigate={navigate} toast={toast} aiLoading={aiLoadingIds.has(c.id)} />)
            : <ConsultEmpty label="해당 고객이 없습니다." />}
    </div>
  );
}

/* 오늘 진행할 상담 / 준비할 상담 (실데이터, 탭) */
function ConsultTabsCard({ today, prep, schedLoading, navigate, toast }:
  { today: ScheduleConsult[]; prep: ScheduleConsult[]; schedLoading: boolean; navigate: NavigateFunction; toast: (m: string) => void }) {
  const [tab, setTab] = useState<'today' | 'prep'>('today');
  const list = tab === 'today' ? today : prep;
  return (
    <Panel tabs={[{ id: 'today', label: '오늘 진행할 상담', badge: today.length }, { id: 'prep', label: '준비할 상담', badge: prep.length }]}
      activeTab={tab} onTab={(id) => setTab(id as 'today' | 'prep')}>
      {schedLoading ? <ConsultEmpty label="불러오는 중…" />
        : list.length ? list.map((c, i) => <ConsultRow key={i} c={c} navigate={navigate} toast={toast} />)
          : <ConsultEmpty label={tab === 'today' ? '예정된 고객 상담이 없습니다.' : '준비할 상담이 없습니다.'} />}
    </Panel>
  );
}

/* ════════════════════════ 페이지 ════════════════════════ */
type ModalState =
  | { type: 'section'; id: SectionId }
  | { type: 'shortcut'; tab: string }
  | null;

export default function PlannerTodaySales() {
  const navigate = useNavigate();
  const [modal, setModal] = useState<ModalState>(null);
  const [toastMsg, setToastMsg] = useState<string | null>(null);

  // 일정(고객 미팅) → 오늘 진행할 상담 / 내일 준비할 상담
  const [today, setToday] = useState<ScheduleConsult[]>([]);
  const [prep, setPrep] = useState<ScheduleConsult[]>([]);
  const [schedLoading, setSchedLoading] = useState(true);

  // 발굴 고객 (진행상태별: 신규=대기 / 리드=진행 / 포기=취소)
  const [discover, setDiscover] = useState<Record<DiscoverKey, DiscoverReal[]>>({ new: [], exist: [], giveup: [] });
  const [discLoading, setDiscLoading] = useState(true);
  const [aiLoadingIds, setAiLoadingIds] = useState<Set<number>>(new Set());

  // 교육 강의 카탈로그 / 사후관리 = 계약 고객
  const [edu, setEdu] = useState<EduReal[]>([]);
  const [eduLoading, setEduLoading] = useState(true);
  const [care, setCare] = useState<DiscoverReal[]>([]);
  const [careLoading, setCareLoading] = useState(true);

  // MDRT 청사진 지표 (추적 가능한 것만 실데이터 — 클라이언트 집계)
  const [mdrt, setMdrt] = useState<MdrtMetrics>({ active: null, newThisMonth: null, meetings: null, goalContracts: null, goalAmount: null, loading: true });

  useEffect(() => {
    const now = new Date();
    const tomorrow = new Date(now);
    tomorrow.setDate(now.getDate() + 1);
    let alive = true;
    Promise.all([
      plannerApi.schedule.getByDate(ymd(now)),
      plannerApi.schedule.getByDate(ymd(tomorrow)),
    ])
      .then(([t, p]) => {
        if (!alive) return;
        setToday(toConsults(t.data));
        setPrep(toConsults(p.data));
      })
      .catch(() => { /* 일정 조회 실패 — 빈 목록으로 표시 */ })
      .finally(() => { if (alive) setSchedLoading(false); });
    return () => { alive = false; };
  }, []);

  useEffect(() => {
    let alive = true;
    Promise.all(DGROUPS.map((g) => plannerApi.customer.getList({ progressStatus: g.status, sort: g.sort, size: 12 })))
      .then((res) => {
        if (!alive) return;
        const next = { new: [], exist: [], giveup: [] } as Record<DiscoverKey, DiscoverReal[]>;
        DGROUPS.forEach((g, i) => { next[g.key] = res[i].data.content.map(toReal); });
        setDiscover(next);

        // Gemini 추천문구 배치 (force=false → 캐시 우선, stale 만 재계산)
        const ids = DGROUPS.flatMap((g) => next[g.key].map((c) => c.id));
        if (!ids.length) return;
        setAiLoadingIds(new Set(ids));
        plannerApi.customer.recommendAi(ids, false)
          .then((r) => {
            if (!alive) return;
            const map = new Map(r.data.map((x) => [x.id, x]));
            setDiscover((prev) => {
              const merged = { ...prev } as Record<DiscoverKey, DiscoverReal[]>;
              DGROUPS.forEach((g) => {
                merged[g.key] = prev[g.key].map((c) => {
                  const ai = map.get(c.id);
                  return ai ? { ...c, todayAction: ai.todayAction, recommendedContact: ai.recommendedContact } : c;
                });
              });
              return merged;
            });
          })
          .catch(() => { /* AI 추천 실패 — 문구 없이 표시 */ })
          .finally(() => { if (alive) setAiLoadingIds(new Set()); });
      })
      .catch(() => { /* 고객 조회 실패 — 빈 목록 */ })
      .finally(() => { if (alive) setDiscLoading(false); });
    return () => { alive = false; };
  }, []);

  useEffect(() => {
    let alive = true;
    plannerApi.education.list({ size: 6 })
      .then((res) => { if (alive) setEdu(res.data.content.map(toEdu)); })
      .catch(() => { /* 교육 조회 실패 */ })
      .finally(() => { if (alive) setEduLoading(false); });
    plannerApi.customer.getList({ progressStatus: '계약', sort: '최근 접촉일순', size: 12 })
      .then((res) => { if (alive) setCare(res.data.content.map(toReal)); })
      .catch(() => { /* 사후관리 고객 조회 실패 */ })
      .finally(() => { if (alive) setCareLoading(false); });
    return () => { alive = false; };
  }, []);

  useEffect(() => {
    let alive = true;
    const now = new Date();
    const monthStart = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-01`;
    const todayStr = ymd(now);
    Promise.all([
      plannerApi.goal.getCurrent().catch(() => null),
      plannerApi.customer.getList({ size: 1 }).catch(() => null),
      plannerApi.customer.getList({ registeredFrom: monthStart, registeredTo: todayStr, size: 1 }).catch(() => null),
      plannerApi.schedule.getRange({ from: monthStart, to: todayStr }).catch(() => null),
    ]).then(([g, all, fresh, range]) => {
      if (!alive) return;
      const sc = all?.data.statusCounts;
      setMdrt({
        active: sc ? (sc['진행'] ?? 0) + (sc['계약'] ?? 0) : null,
        newThisMonth: fresh ? fresh.data.totalElements : null,
        meetings: range ? range.data.filter((s) => s.scheduleType === '고객 미팅').length : null,
        goalContracts: g?.data?.goalContracts ?? null,
        goalAmount: g?.data?.goalAmount ?? null,
        loading: false,
      });
    });
    return () => { alive = false; };
  }, []);

  const toast = useCallback((msg: string) => {
    setToastMsg(msg);
    window.clearTimeout((toast as unknown as { _t?: number })._t);
    (toast as unknown as { _t?: number })._t = window.setTimeout(() => setToastMsg(null), 2100);
  }, []);

  const openSection = (id: SectionId) => setModal({ type: 'section', id });
  const openShortcut = (tab: string) => setModal({ type: 'shortcut', tab });
  const closeModal = () => setModal(null);

  return (
    <div className="fcc-page">
      <PlannerTopBar
        breadcrumb={[{ label: '오늘의 세일즈' }]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcc-content">
        <PlannerPageHeader
          title="오늘의 세일즈"
          subtitle="2027 분급제 MDRT 성장 청사진 · 오늘의 발굴·상담·클로징·관리를 한 화면에서."
        />

        <div className="fts-2col">
          {/* ───── 왼쪽 패널 ───── */}
          <div className="fts-col fts-col-left">
            {/* 상단 요약 + 청사진 배너 */}
            <SalesSummary metrics={mdrt} openShortcut={openShortcut} navigate={navigate} />

            {/* 오늘 발굴할 고객 (신규 DB + 진행중/클로징/취소 탭) */}
            <Panel title="오늘 발굴할 고객" onMore={() => openSection('discover')}>
              <div className="fts-disc-sub">
                <div className="fts-disc-sub-h">신규 DB<span className="fts-panel-badge">{discover.new.length}</span></div>
                {discLoading ? <ConsultEmpty label="불러오는 중…" />
                  : discover.new.length ? discover.new.slice(0, 2).map((c) => <DiscoverRealRow key={c.id} c={c} navigate={navigate} toast={toast} aiLoading={aiLoadingIds.has(c.id)} />)
                    : <ConsultEmpty label="신규 DB 고객이 없습니다." />}
              </div>
              <DiscoverTabs discover={discover} aiLoadingIds={aiLoadingIds} discLoading={discLoading} navigate={navigate} toast={toast} />
            </Panel>

            {/* 하단: 고지질문 | 교육 */}
            <div className="fts-left-bottom">
              <Panel title="오늘 확인할 고지질문">
                {NOTICE_STATIC.map((n, i) => (
                  <div className="fts-notice-item" key={i}>
                    <span className="fts-notice-ic">{n.ic}</span>
                    <div className="fts-grow"><div className="fts-notice-ti">{n.ti}</div><div className="fts-notice-desc">{n.desc}</div></div>
                  </div>
                ))}
              </Panel>
              <Panel title="오늘 들어야 할 교육" onMore={() => openSection('edu')}>
                {eduLoading ? <ConsultEmpty label="불러오는 중…" />
                  : edu.length ? edu.slice(0, 3).map((e, i) => <EduRealRow key={e.id} e={e} i={i} navigate={navigate} />)
                    : <ConsultEmpty label="등록된 강의가 없습니다." />}
              </Panel>
            </div>
          </div>

          {/* ───── 오른쪽 패널 ───── */}
          <div className="fts-col fts-col-right">
            {/* 유지 고객 관리 (계약 고객 실데이터) */}
            <Panel title="유지 고객 관리">
              {careLoading ? <ConsultEmpty label="불러오는 중…" />
                : care.length ? care.slice(0, 5).map((c) => <CareRow key={c.id} c={c} navigate={navigate} toast={toast} />)
                  : <ConsultEmpty label="관리할 계약 고객이 없습니다." />}
            </Panel>

            {/* 오늘 계약 진행건 (UI) */}
            <Panel title="오늘 계약 진행건" badge={DEAL.length} onMore={() => openSection('deal')}>
              {DEAL.map((d, i) => <DealRow key={i} d={d} i={i} toast={toast} />)}
            </Panel>

            {/* 오늘 진행할 / 준비할 상담 (일정 실데이터, 탭) */}
            <ConsultTabsCard today={today} prep={prep} schedLoading={schedLoading} navigate={navigate} toast={toast} />
          </div>
        </div>
      </div>

      {/* 모달 */}
      {modal?.type === 'section' && (
        <SectionModal id={modal.id} discover={discover} today={today} prep={prep} edu={edu} care={care} aiLoadingIds={aiLoadingIds} navigate={navigate} toast={toast} onClose={closeModal} />
      )}
      {modal?.type === 'shortcut' && <ShortcutModal initialTab={modal.tab} toast={toast} onClose={closeModal} />}

      {/* 토스트 */}
      {toastMsg && <div className="fts-toast">{toastMsg}</div>}
    </div>
  );
}
