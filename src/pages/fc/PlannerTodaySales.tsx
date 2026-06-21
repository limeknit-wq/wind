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

// <b> 등 강조 HTML 이 섞인 짧은 문구 렌더용
function Html({ html, className }: { html: string; className?: string }) {
  return <span className={className} dangerouslySetInnerHTML={{ __html: html }} />;
}

function Why({ text }: { text: string }) {
  return (
    <div className="fts-why">🤖 <Html html={`<b>추천이유</b> · ${text}`} /></div>
  );
}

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
    <div className="fts-row fts-row--col">
      <div className="fts-row-head">
        <div className={`fts-avatar ${AV(c.id)}`}>{c.name[0]}</div>
        <div className="fts-grow">
          <div className="fts-nm">
            <button className="fts-name-link" onClick={() => navigate(`/planner/customers/${c.id}`)}>{c.name}</button>
            <span className={`fts-tag fts-t-${STATUS_TONE[c.status]}`}>{c.status}</span>
            {c.dbTypeLabel && <span className="fts-tag fts-t-gy">{c.dbTypeLabel}</span>}
          </div>
          <div className="fts-meta">📍 {c.region || '지역 미입력'} · 📞 {c.phone || '-'} · 🕑 {daysAgo(c.recentContactAt)}</div>
        </div>
      </div>
      {c.todayAction
        ? <div className="fts-quote">💡 <b>AI 추천</b>{c.recommendedContact && c.recommendedContact !== '-' ? ` (${c.recommendedContact})` : ''} · {c.todayAction}</div>
        : aiLoading ? <div className="fts-ai-pending">🤖 AI 추천 분석 중…</div> : null}
      <div className="fts-btn-row">
        <button className="fts-btn fts-sm fts-btn-kakao" onClick={() => toast(`💬 ${c.name}님께 카카오톡 발송`)}>💬 카톡</button>
        <button className="fts-btn fts-sm fts-btn-sms" onClick={() => toast(`✉️ ${c.name}님께 문자 발송`)}>✉️ 문자</button>
        <button className="fts-btn fts-sm fts-btn-ghost" onClick={() => toast(`📞 ${c.phone} 연결`)}>📞 전화</button>
        <button className="fts-btn fts-sm fts-btn-ghost" onClick={() => navigate(`/planner/customers/${c.id}`)}>상세</button>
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
    <div className="fts-row fts-row--col">
      <div className="fts-row-head">
        {c.time ? <TimePill tm={c.time} /> : <div className="fts-timepill fts-timepill--allday">종일</div>}
        <div className="fts-grow">
          <div className="fts-nm">{c.customerName} <span className="fts-tag fts-t-bl">{c.type}</span></div>
          <div className="fts-meta">{c.memo}</div>
        </div>
        <button className={`fts-btn fts-sm ${c.customerId ? 'fts-btn-pri' : 'fts-btn-ghost'}`}
          onClick={() => c.customerId ? navigate(`/planner/customers/${c.customerId}`) : toast('연결된 고객이 없습니다')}>상세보기</button>
      </div>
    </div>
  );
}

function ConsultEmpty({ label }: { label: string }) {
  return <div className="fts-empty">{label}</div>;
}

function NoticeRow({ c, i, openNotice }: { c: ScheduleConsult; i: number; openNotice: (name: string) => void }) {
  return (
    <div className="fts-row fts-row--col">
      <div className="fts-row-head">
        <div className={`fts-avatar ${AV(i)}`}>{c.customerName[0]}</div>
        <div className="fts-grow">
          <div className="fts-nm">{c.customerName} <span className="fts-tag fts-t-gy">{c.type}</span></div>
          <div className="fts-meta">{c.time ? `⏰ ${c.time} · ` : ''}{c.memo}</div>
        </div>
        <button className="fts-btn fts-sm fts-btn-pri" onClick={() => openNotice(c.customerName)}>질문지 보기</button>
      </div>
    </div>
  );
}

/* ───────── 클로징 (진행 고객 재사용 + 골든타임 + AI 멘트) ───────── */
// 마지막 연락 경과로 골든타임 분류
function goldenTime(dt: string | null): { label: string; tone: ToneKey } {
  if (!dt) return { label: '재접촉 필요', tone: 'am' };
  const d = new Date(dt.replace(' ', 'T'));
  if (isNaN(d.getTime())) return { label: '재접촉 필요', tone: 'am' };
  const diff = Math.floor((Date.now() - d.getTime()) / 86400000);
  if (diff <= 1) return { label: '지금', tone: 'rd' };
  if (diff <= 3) return { label: '오늘 중', tone: 'or' };
  if (diff <= 7) return { label: '이번 주', tone: 'gr' };
  return { label: '재접촉 필요', tone: 'am' };
}
function ClosingRow({ c, navigate, toast, aiLoading = false }: { c: DiscoverReal; navigate: NavigateFunction; toast: (m: string) => void; aiLoading?: boolean }) {
  const g = goldenTime(c.recentContactAt);
  const copyMent = () => {
    if (!c.todayAction) { toast('복사할 멘트가 없습니다'); return; }
    navigator.clipboard?.writeText(c.todayAction).catch(() => { /* clipboard 권한 없음 */ });
    toast('📋 멘트 복사됨');
  };
  return (
    <div className="fts-row fts-row--col">
      <div className="fts-row-head">
        <div className={`fts-avatar ${AV(c.id)}`}>{c.name[0]}</div>
        <div className="fts-grow">
          <div className="fts-nm">
            <button className="fts-name-link" onClick={() => navigate(`/planner/customers/${c.id}`)}>{c.name}</button>
            <span className={`fts-tag fts-t-${g.tone}`}>{g.label}</span>
          </div>
          <div className="fts-meta">🕑 {daysAgo(c.recentContactAt)}{c.recommendedContact && c.recommendedContact !== '-' ? ` · 추천 연락 ${c.recommendedContact}` : ''}</div>
        </div>
      </div>
      {c.todayAction ? <div className="fts-quote">🗣 {c.todayAction}</div> : aiLoading ? <div className="fts-ai-pending">🤖 AI 멘트 분석 중…</div> : null}
      <div className="fts-btn-row">
        <button className="fts-btn fts-sm fts-btn-blue" onClick={() => toast(`📞 ${c.name}님 전화 연결`)}>📞 전화</button>
        <button className="fts-btn fts-sm fts-btn-sms" onClick={() => toast(`✉️ ${c.name}님께 문자 발송`)}>✉️ 문자</button>
        <button className="fts-btn fts-sm fts-btn-kakao" onClick={() => toast(`💬 ${c.name}님께 카카오톡 발송`)}>💬 카톡</button>
        <button className="fts-btn fts-sm fts-btn-ghost" onClick={copyMent}>멘트 복사</button>
      </div>
    </div>
  );
}

function DealRow({ d, i, toast }: { d: DealItem; i: number; toast: (m: string) => void }) {
  return (
    <div className="fts-row fts-row--col">
      <div className="fts-row-head">
        <div className={`fts-avatar ${AV(i)}`}>{d.nm[0]}</div>
        <div className="fts-grow">
          <div className="fts-nm">{d.nm} <span className={`fts-tag fts-t-${d.tone}`}>{d.st}</span></div>
          <div className="fts-meta">{d.memo}</div>
        </div>
        <button className="fts-btn fts-sm fts-btn-ghost" onClick={() => toast(`📂 ${d.nm} 계약건 열기`)}>처리</button>
      </div>
      <div className="fts-bar"><i style={{ width: `${d.pct}%` }} /></div>
      <Why text={d.why} />
    </div>
  );
}


/* ════════════════════════ 카드 셸 ════════════════════════ */
function Card({ id, count, onMore, children, autobar }:
  { id: SectionId; count?: number; onMore: () => void; children: React.ReactNode; autobar?: React.ReactNode }) {
  const m = SECTION_META[id];
  return (
    <section className="fts-card">
      <div className="fts-card-h">
        <div className={`fts-ico fts-c-${m.tone}`}>{m.ic}</div>
        <div className="fts-card-ht">
          <div className="fts-card-tt">{m.ti}</div>
          <div className="fts-card-sub">{m.sub}{count != null ? ` · ${count}건` : ''}</div>
        </div>
        <button className="fts-more" onClick={onMore}>더보기 ›</button>
      </div>
      <div className="fts-card-b">{autobar}{children}</div>
    </section>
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
function ShortcutCard({ metrics, openShortcut, toast }: { metrics: MdrtMetrics; openShortcut: (tab: string) => void; toast: (m: string) => void }) {
  const N = (v: number | null) => (metrics.loading ? '…' : v == null ? '—' : v.toLocaleString());
  const month = new Date().getMonth() + 1;
  return (
    <section className="fts-sc-card">
      <div className="fts-sc-top">
        <div className="fts-sc-ic">🧭</div>
        <div className="fts-sc-ht">
          <div className="fts-sc-title">목표를 향한 지름길</div>
          <div className="fts-sc-sub"><b>지금 내 위치</b> · <b>목표와의 격차</b> · <b>메우는 가이드</b> · <b>계약고객 관리</b>를 한 장으로 — 2027 분급제에도 지금 수입과 안정을 지키는 길</div>
        </div>
        <span className="fts-sc-badge">현재 → 격차 → 가이드 → 관리</span>
      </div>

      <div className="fts-sc-lead">
        2027년 <span className="fts-pp">분급제로 전환되면서 수입 구조가 바뀝니다.</span> 이 지표는 그 변화 속에서 <b>내가 목표를 어떻게 달성해야 하는지</b>를 — 지금 내 위치, 목표와의 격차, 무엇을 더 하면 되는지까지 숫자로 알려줍니다.
      </div>

      <div className="fts-sc-row3">
        {/* STEP 1 — 실데이터 (이번 달 내 활동) */}
        <div className="fts-sc-block">
          <div className="fts-sc-bt"><span className="fts-step-n">STEP 1</span> 📍 지금 내 위치 <small>· {month}월 실데이터</small></div>
          <div className="fts-sc-nowlist">
            <div className="fts-sc-kpi">
              <small>활성 고객자산</small>
              <b>{N(metrics.active)}<span className="fts-of"> 명</span></b>
              <i className="fts-pct">진행 중 + 계약 고객</i>
            </div>
            <div className="fts-sc-kpi">
              <small>{month}월 신규 DB</small>
              <b>{N(metrics.newThisMonth)}<span className="fts-of"> 명</span></b>
              <i className="fts-pct">이번 달 신규 등록</i>
            </div>
            <div className="fts-sc-kpi">
              <small>{month}월 고객 미팅</small>
              <b>{N(metrics.meetings)}<span className="fts-of"> 건</span></b>
              <i className="fts-pct">일정 · 고객 미팅</i>
            </div>
          </div>
        </div>
        {/* STEP 2 — 실데이터 (이번 달 목표) */}
        <div className="fts-sc-block">
          <div className="fts-sc-bt"><span className="fts-step-n">STEP 2</span> 🎯 이번 달 목표 <small>· 실적 리포트 기준</small></div>
          {metrics.loading
            ? <div className="fts-empty">불러오는 중…</div>
            : metrics.goalContracts != null ? (
              <div className="fts-sc-goalbox">
                <div className="fts-goal-row"><span>월 계약 목표</span><b>{metrics.goalContracts.toLocaleString()}건</b></div>
                {metrics.goalAmount != null && <div className="fts-goal-row"><span>월 실적 목표</span><b>{metrics.goalAmount.toLocaleString()}원</b></div>}
                <div className="fts-goal-note">이번 달 계약 달성 집계는 계약일 기록이 준비되면 연결됩니다.</div>
              </div>
            ) : (
              <div className="fts-empty">이번 달 목표가 설정되지 않았습니다.<br />실적 리포트에서 목표를 설정하세요.</div>
            )}
        </div>
        {/* STEP 3 */}
        <div className="fts-sc-block">
          <div className="fts-sc-bt"><span className="fts-step-n">STEP 3</span> 🧭 메우는 가이드 <small>· 부족 6건</small></div>
          <div className="fts-sc-fill">
            <div className="fts-fill-head">월 2건 → 8건, <b>부족분 6건</b>을 네 갈래로 채웁니다</div>
            <div className="fts-fill-pills">
              {SHORTCUT.fill.map((x, k) => (
                <button className="fts-pl" key={k} title={x.how} onClick={() => toast(`↗ ${x.src} 채우기 — ${x.how}`)}>
                  {x.src} <b>+{x.add}건</b> <span className="fts-go">↗</span>
                </button>
              ))}
            </div>
            <div className="fts-fill-today"><span className="fts-guide-l">오늘 당장</span><br />신규 DB 5 · 기존 3 · 리커넥팅 2 연락 + 상담 준비 1</div>
          </div>
        </div>
        {/* STEP 4 */}
        <div className="fts-sc-block">
          <div className="fts-sc-bt"><span className="fts-step-n">STEP 4</span> 🤝 내 계약고객 관리 <small>· 유지가 곧 수입</small></div>
          <div className="fts-sc-clients">
            {SHORTCUT.clients.map((c, k) => (
              <div className="fts-cl-row" key={k}>
                <div className="fts-cl-info"><span className="fts-cl-nm">{c.nm}</span><span className="fts-cl-st">{c.st}</span></div>
                <div className="fts-cl-acts">
                  <button className="fts-cl-b fts-msg" onClick={() => toast(`💬 ${c.nm}님께 안부 문자 발송`)}>💬 안부</button>
                  <button className="fts-cl-b fts-call" onClick={() => toast(`📞 ${c.nm}님 전화 연결`)}>📞 전화</button>
                </div>
              </div>
            ))}
          </div>
          <div className="fts-cl-foot">계약이 <b>유지</b>돼야 위 수입이 실현됩니다. 안부 한 번이 유지율을 지킵니다.</div>
        </div>
      </div>

      <div className="fts-sc-foot">
        <div className="fts-note">🛡️ 위 회복은 <b>계약이 유지될 때</b> 이야기입니다. 그래서 <b>내 계약고객을 매달 챙겨야(안부·점검)</b> 유지율이 지켜지고, 월 1,200만(현재 수입)이 <b>4년 분급(2027.1 적용) 기준 약 4년차</b>에 회복됩니다.</div>
        <div className="fts-sc-acts">
          <button className="fts-sc-cta" onClick={() => openShortcut('gap')}>
            <span className="fts-sc-cta-ic">📊</span>
            <span className="fts-sc-cta-tx">2027년 1월<br /><b>MDRT의 기준</b></span>
            <span className="fts-sc-cta-arrow">›</span>
          </button>
        </div>
      </div>
    </section>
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
function SectionModal({ id, discover, today, prep, edu, care, aiLoadingIds, navigate, openNotice, toast, onClose }:
  { id: SectionId; discover: Record<DiscoverKey, DiscoverReal[]>; today: ScheduleConsult[]; prep: ScheduleConsult[];
    edu: EduReal[]; care: DiscoverReal[]; aiLoadingIds: Set<number>; navigate: NavigateFunction;
    openNotice: (k: string) => void; toast: (m: string) => void; onClose: () => void }) {
  const m = SECTION_META[id];
  let body: React.ReactNode = null;
  let count = m.count;
  if (id === 'discover') {
    count = DGROUPS.reduce((a, g) => a + discover[g.key].length, 0);
    body = DGROUPS.map((g) => (
      <div key={g.key} className="fts-disc-group">
        <div className="fts-grp-h"><span className={`fts-tag fts-t-${g.tone}`}>{g.ic} {g.label}</span><i>{discover[g.key].length}명</i></div>
        {g.key === 'giveup' && <AutoBar toast={toast} />}
        {discover[g.key].length
          ? discover[g.key].map((c) => <DiscoverRealRow key={c.id} c={c} navigate={navigate} toast={toast} aiLoading={aiLoadingIds.has(c.id)} />)
          : <ConsultEmpty label="해당 그룹 고객이 없습니다." />}
      </div>
    ));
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
  } else if (id === 'close') {
    count = discover.exist.length;
    body = discover.exist.length
      ? discover.exist.map((c) => <ClosingRow key={c.id} c={c} navigate={navigate} toast={toast} aiLoading={aiLoadingIds.has(c.id)} />)
      : <ConsultEmpty label="진행 중인 고객이 없습니다." />;
  }
  else if (id === 'care') {
    count = care.length;
    body = care.length ? care.map((c) => <DiscoverRealRow key={c.id} c={c} navigate={navigate} toast={toast} />)
      : <ConsultEmpty label="관리할 계약 고객이 없습니다." />;
  }
  else if (id === 'notice') {
    count = today.length;
    body = today.length ? today.map((c, i) => <NoticeRow key={i} c={c} i={i} openNotice={openNotice} />)
      : <ConsultEmpty label="오늘 예정된 고객 상담이 없습니다." />;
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
    { id: 'cash', label: '분급제 현금흐름' }, { id: 'asset', label: '고객자산 모델' }, { id: 'today', label: '오늘의 행동' },
  ];
  return (
    <ModalShell icon="🧭" tone="or" title="목표를 향한 지름길 · 현재 → 격차 → 가이드"
      sub={`지금 수입(월 ${SHORTCUT.income})과 안정을 지키는 행동 지도 · ROOT MDRT 성장 청사진`}
      tabs={tabs} activeTab={tab} onTab={setTab} onClose={onClose}
      footer={<>
        <button className="fts-btn fts-btn-ghost" onClick={onClose}>닫기</button>
        <button className="fts-btn fts-btn-pri" onClick={() => toast('🔗 내 성장 청사진 관리 페이지로 이동')}>내 청사진 열기</button>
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

/* 고지질문지 */
function NoticeModal({ name, toast, onClose }: { name: string; toast: (m: string) => void; onClose: () => void }) {
  return (
    <ModalShell icon="📝" tone="rd" title={`${name} · 고지의무 사전점검 질문지`} sub="표준 고지 질문지 · 상담 전 점검"
      onClose={onClose}
      footer={<>
        <button className="fts-btn fts-btn-ghost" onClick={() => toast('🖨 질문지 인쇄')}>인쇄</button>
        <button className="fts-btn fts-btn-pri" onClick={() => toast('✅ 고지 점검 결과 저장')}>점검 완료</button>
      </>}>
      <div className="fts-pane">
        <div className="fts-note fts-blue">ℹ️ 고객의 <b>진료·투약 내역이 연동되면</b> 위험 항목이 자동으로 강조됩니다. (현재는 표준 질문지)</div>

        <div className="fts-sec-title">A. 최근 3개월 이내 진료·투약</div>
        <div className="fts-q">
          <div className="fts-qh"><span className="fts-num">1</span> 최근 3개월 내 정기적으로 복용 중인 약(소화성궤양용제 등)이 있습니까?</div>
          <ul><li>복용 사유(위염/위궤양/역류성식도염/단순 속쓰림)</li><li>내시경 검사 여부 및 결과</li><li>현재 증상 지속/완치 여부</li></ul>
        </div>
        <div className="fts-q">
          <div className="fts-qh"><span className="fts-num">2</span> 최근 3개월 내 호흡기(감기·기관지) 진료를 받으셨습니까?</div>
          <ul><li>단순 감기 vs 만성 기관지 질환 구분</li><li>흉부 X-ray 등 추가검사 여부</li></ul>
        </div>

        <div className="fts-sec-title">B. 최근 1년 이내 추가검사·재검사</div>
        <div className="fts-q">
          <div className="fts-qh"><span className="fts-num">3</span> 건강검진에서 ‘재검·추적관찰’ 소견을 받으셨습니까?</div>
          <ul><li>위내시경·복부초음파 소견</li><li>공복혈당·간수치 이상 여부</li></ul>
        </div>

        <div className="fts-sec-title">C. 최근 5년 이내 입원·수술·진단</div>
        <div className="fts-q">
          <div className="fts-qh"><span className="fts-num">4</span> 입원 또는 수술(외래수술 포함) 이력이 있습니까?</div>
          <ul><li>질병명·시기·의료기관</li><li>입원 일수 / 수술명</li></ul>
        </div>
        <div className="fts-q">
          <div className="fts-qh"><span className="fts-num">5</span> 7대 질병(암·심장·뇌혈관·고혈압·당뇨 등) 진단·투약 이력이 있습니까?</div>
          <ul><li>진단 시기·약물 복용 지속 여부</li></ul>
        </div>

        <div className="fts-sec-title">D. 생활·직업 위험</div>
        <div className="fts-q">
          <div className="fts-qh"><span className="fts-num">6</span> 흡연·음주 습관 및 위험 취미(운전 외)가 있습니까?</div>
          <ul><li>흡연량/음주 빈도</li><li>이륜차·고위험 레저 여부</li></ul>
        </div>
        <div className="fts-q">
          <div className="fts-qh"><span className="fts-num">7</span> 직업상 위험요인(생산현장·중장비)이 있습니까?</div>
          <ul><li>직무 변경 예정 여부</li></ul>
        </div>
      </div>
    </ModalShell>
  );
}

/* ════════════════════════ 페이지 ════════════════════════ */
type ModalState =
  | { type: 'section'; id: SectionId }
  | { type: 'shortcut'; tab: string }
  | { type: 'notice'; name: string }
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
  const openNotice = (name: string) => setModal({ type: 'notice', name });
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

        {/* MDRT 청사진 */}
        <ShortcutCard metrics={mdrt} openShortcut={openShortcut} toast={toast} />

        {/* 멀티 카드 그리드 */}
        <div className="fts-grid">
          {/* 발굴 3그룹 (실데이터: 진행상태별 고객) */}
          {DGROUPS.map((g) => {
            const items = discover[g.key];
            const shown = items.slice(0, 3);
            const more = items.length - shown.length;
            return (
              <section className="fts-card" key={g.key}>
                <div className="fts-card-h">
                  <div className={`fts-ico fts-c-${g.tone}`}>{g.ic}</div>
                  <div className="fts-card-ht">
                    <div className="fts-card-tt">{g.label}</div>
                    <div className="fts-card-sub">{g.sub} · {items.length}명</div>
                  </div>
                  <button className="fts-more" onClick={() => openSection('discover')}>더보기 ›</button>
                </div>
                <div className="fts-card-b">
                  {g.key === 'giveup' && <AutoBar toast={toast} />}
                  {discLoading ? <ConsultEmpty label="불러오는 중…" />
                    : shown.length ? shown.map((c) => <DiscoverRealRow key={c.id} c={c} navigate={navigate} toast={toast} aiLoading={aiLoadingIds.has(c.id)} />)
                      : <ConsultEmpty label="해당 고객이 없습니다." />}
                  {more > 0 && (
                    <button className="fts-seemore" onClick={() => openSection('discover')}>＋ {more}명 더보기 →</button>
                  )}
                </div>
              </section>
            );
          })}

          {/* 오늘 진행할 상담 (일정 실데이터) */}
          <Card id="today" count={today.length} onMore={() => openSection('today')}>
            {schedLoading ? <ConsultEmpty label="불러오는 중…" />
              : today.length ? today.slice(0, 3).map((c, i) => <ConsultRow key={i} c={c} navigate={navigate} toast={toast} />)
                : <ConsultEmpty label="오늘 예정된 고객 상담이 없습니다." />}
            {today.length > 3 && <button className="fts-seemore" onClick={() => openSection('today')}>＋ {today.length - 3}건 더보기 →</button>}
          </Card>

          {/* 오늘 준비할 상담 = 내일 일정 (실데이터) */}
          <Card id="prep" count={prep.length} onMore={() => openSection('prep')}>
            {schedLoading ? <ConsultEmpty label="불러오는 중…" />
              : prep.length ? prep.slice(0, 3).map((c, i) => <ConsultRow key={i} c={c} navigate={navigate} toast={toast} />)
                : <ConsultEmpty label="내일 예정된 고객 상담이 없습니다." />}
            {prep.length > 3 && <button className="fts-seemore" onClick={() => openSection('prep')}>＋ {prep.length - 3}건 더보기 →</button>}
          </Card>

          {/* 오늘 계약 진행건 */}
          <Card id="deal" count={DEAL.length} onMore={() => openSection('deal')}>
            {DEAL.map((d, i) => <DealRow key={i} d={d} i={i} toast={toast} />)}
          </Card>

          {/* 오늘 들어야 할 교육 (강의 카탈로그 실데이터) */}
          <Card id="edu" count={edu.length} onMore={() => openSection('edu')}>
            {eduLoading ? <ConsultEmpty label="불러오는 중…" />
              : edu.length ? edu.slice(0, 2).map((e, i) => <EduRealRow key={e.id} e={e} i={i} navigate={navigate} />)
                : <ConsultEmpty label="등록된 강의가 없습니다." />}
            {edu.length > 2 && <button className="fts-seemore" onClick={() => openSection('edu')}>＋ {edu.length - 2}건 더보기 →</button>}
          </Card>

          {/* 오늘 클로징할 고객 (mock — 다음 Gemini 단계: 리커넥트 점수·멘트) */}
          <Card id="close" count={discover.exist.length} onMore={() => openSection('close')}>
            {discLoading ? <ConsultEmpty label="불러오는 중…" />
              : discover.exist.length ? discover.exist.slice(0, 2).map((c) => <ClosingRow key={c.id} c={c} navigate={navigate} toast={toast} aiLoading={aiLoadingIds.has(c.id)} />)
                : <ConsultEmpty label="진행 중인 고객이 없습니다." />}
            {discover.exist.length > 2 && <button className="fts-seemore" onClick={() => openSection('close')}>＋ {discover.exist.length - 2}명 더보기 →</button>}
          </Card>

          {/* 오늘 사후관리할 고객 = 계약 고객 (실데이터) */}
          <Card id="care" count={care.length} onMore={() => openSection('care')}>
            {careLoading ? <ConsultEmpty label="불러오는 중…" />
              : care.length ? care.slice(0, 3).map((c) => <DiscoverRealRow key={c.id} c={c} navigate={navigate} toast={toast} />)
                : <ConsultEmpty label="관리할 계약 고객이 없습니다." />}
            {care.length > 3 && <button className="fts-seemore" onClick={() => openSection('care')}>＋ {care.length - 3}명 더보기 →</button>}
          </Card>

          {/* 오늘 확인할 고지질문 = 오늘 상담 고객 (실데이터) */}
          <Card id="notice" count={today.length} onMore={() => openSection('notice')}>
            {schedLoading ? <ConsultEmpty label="불러오는 중…" />
              : today.length ? today.slice(0, 3).map((c, i) => <NoticeRow key={i} c={c} i={i} openNotice={openNotice} />)
                : <ConsultEmpty label="오늘 예정된 고객 상담이 없습니다." />}
            {today.length > 3 && <button className="fts-seemore" onClick={() => openSection('notice')}>＋ {today.length - 3}건 더보기 →</button>}
          </Card>
        </div>
      </div>

      {/* 모달 */}
      {modal?.type === 'section' && (
        <SectionModal id={modal.id} discover={discover} today={today} prep={prep} edu={edu} care={care} aiLoadingIds={aiLoadingIds} navigate={navigate} openNotice={openNotice} toast={toast} onClose={closeModal} />
      )}
      {modal?.type === 'shortcut' && <ShortcutModal initialTab={modal.tab} toast={toast} onClose={closeModal} />}
      {modal?.type === 'notice' && <NoticeModal name={modal.name} toast={toast} onClose={closeModal} />}

      {/* 토스트 */}
      {toastMsg && <div className="fts-toast">{toastMsg}</div>}
    </div>
  );
}
