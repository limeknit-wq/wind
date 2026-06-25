import { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader, FcSelect } from '../../components/fc';

type Tab = 'renewal' | 'insurance-age' | 'waiver' | 'compound';

const TABS: { key: Tab; label: string }[] = [
  { key: 'renewal', label: '갱신/비갱신 계산기' },
  { key: 'insurance-age', label: '보험나이 계산기' },
  { key: 'waiver', label: '면책·감액기간 계산기' },
  { key: 'compound', label: '복리 적립 계산기' },
];

const won = (n: number) => `${Math.round(n).toLocaleString('ko-KR')}원`;
const addDays = (d: Date, days: number) => { const x = new Date(d); x.setDate(x.getDate() + days); return x; };
const addMonths = (d: Date, months: number) => { const x = new Date(d); x.setMonth(x.getMonth() + months); return x; };
const fmtDot = (d: Date) => `${d.getFullYear()}.${d.getMonth() + 1}.${d.getDate()}`;

export default function PlannerConvenienceCalculators() {
  const navigate = useNavigate();
  const [tab, setTab] = useState<Tab>('renewal');

  return (
    <div className="fccal-page">
      <PlannerTopBar
        breadcrumb={[{ label: '편의 기능' }, { label: '계산기 모음' }]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fccal-content">
        <PlannerPageHeader
          title="계산기 모음"
          subtitle="영업에 자주 쓰는 계산을 한 곳에서."
        />

        <div className="fcdd-tabs fccal-tabs">
          {TABS.map((t) => (
            <button
              key={t.key}
              type="button"
              className={`fcdd-tab${tab === t.key ? ' active' : ''}`}
              onClick={() => setTab(t.key)}
            >
              {t.label}
            </button>
          ))}
        </div>

        {tab === 'renewal' && <RenewalCalc />}
        {tab === 'insurance-age' && <InsuranceAgeCalc />}
        {tab === 'waiver' && <WaiverReductionCalc />}
        {tab === 'compound' && <CompoundCalc />}
      </div>
    </div>
  );
}

/* ──────────────────────────────────────────────────────────────
 * 갱신 / 비갱신 누적 보험료 비교
 * ────────────────────────────────────────────────────────────── */
const CYCLE_OPTIONS = ['1', '2', '3', '5', '10', '15', '20'];

function RenewalCalc() {
  const [nonRenew, setNonRenew] = useState('');   // 비갱신 월보험료
  const [renew, setRenew] = useState('');         // 갱신 초기 월보험료
  const [cycle, setCycle] = useState('10');       // 갱신 주기(년)
  const [rate, setRate] = useState('');           // 갱신 시 인상률(%)
  const [years, setYears] = useState('');         // 총 비교 기간(년)

  const result = useMemo(() => {
    const nr = Number(nonRenew), rn = Number(renew), c = Number(cycle), r = Number(rate) / 100, T = Number(years);
    if (!(nr > 0) || !(rn > 0) || !(c > 0) || !(T > 0)) return null;
    const rows: { year: number; renewMonthly: number; renewCum: number; nonCum: number }[] = [];
    let renewCum = 0, nonCum = 0, breakeven: number | null = null;
    for (let y = 1; y <= T; y++) {
      const cycleIndex = Math.floor((y - 1) / c);
      const renewMonthly = rn * Math.pow(1 + r, cycleIndex);
      renewCum += renewMonthly * 12;
      nonCum += nr * 12;
      if (breakeven === null && renewCum > nonCum) breakeven = y;
      rows.push({ year: y, renewMonthly, renewCum, nonCum });
    }
    return { rows, breakeven, renewTotal: renewCum, nonTotal: nonCum };
  }, [nonRenew, renew, cycle, rate, years]);

  return (
    <div className="fccal-grid2">
      <div className="fccal-notice">
        <span className="material-symbols-rounded fccal-notice-icon">info</span>
        <div className="fccal-notice-body">
          <p>
            갱신형 실제 보험료는 고정 인상률이 아니라 <strong>갱신 시점의 나이·위험률·손해율에 따라 매번 다시 산출</strong>되며,
            나이가 오를수록 인상폭이 커지는 경향이 있습니다. 이 계산기는 ‘매 갱신마다 동일한 %로 복리 인상’을 가정한 <strong>참고용</strong>입니다.
          </p>
          <p className="fccal-notice-ref">
            참고(대략 · 정확한 수치 아님): 보수적으로는 <strong>갱신 1회당 30~50%</strong>(갱신 주기가 길수록 더 크게),
            실손의료보험처럼 매년 오르는 형태는 <strong>갱신 주기 1년 + 연 10% 안팎</strong>을 넣어 보세요.
            실제 수치는 상품·연령·보험사마다 다르므로 각 상품의 <strong>갱신 예시 보험료표</strong>를 확인하세요.
          </p>
        </div>
      </div>
      <div className="fccal-card fccal-form">
        <Field label="비갱신형 월보험료 (원)">
          <MoneyInput value={nonRenew} onChange={setNonRenew} placeholder="예: 50,000" />
        </Field>
        <Field label="갱신형 초기 월보험료 (원)">
          <MoneyInput value={renew} onChange={setRenew} placeholder="예: 30,000" />
        </Field>
        <Field label="갱신 주기 (년)">
          <FcSelect value={cycle} onChange={setCycle} options={CYCLE_OPTIONS.map((v) => ({ value: v, label: `${v}년` }))} />
        </Field>
        <Field label="갱신 시 인상률 (%)">
          <input className="fccal-input" type="number" inputMode="decimal" value={rate}
            onChange={(e) => setRate(e.target.value)} placeholder="예: 30" />
        </Field>
        <Field label="총 비교 기간 (년)">
          <input className="fccal-input" type="number" inputMode="numeric" value={years}
            onChange={(e) => setYears(e.target.value)} placeholder="예: 20" />
        </Field>
        <p className="fccal-hint">갱신형은 {cycle || '-'}년마다 보험료가 {rate || '-'}% 인상된다고 가정해 누적 납입액을 비교합니다.</p>
      </div>

      <div className="fccal-card">
        {!result ? (
          <div className="fccal-empty">값을 입력하면 비교 결과가 표시됩니다.</div>
        ) : (
          <>
            <div className="fccal-cmp-stats">
              <div className={`fccal-cmp-stat${result.renewTotal < result.nonTotal ? ' fccal-cmp-stat--cheaper' : ''}`}>
                <span>갱신형 총 납입{result.renewTotal < result.nonTotal ? ' · 저렴' : ''}</span>
                <strong>{won(result.renewTotal)}</strong>
              </div>
              <div className={`fccal-cmp-stat${result.nonTotal < result.renewTotal ? ' fccal-cmp-stat--cheaper' : ''}`}>
                <span>비갱신형 총 납입{result.nonTotal < result.renewTotal ? ' · 저렴' : ''}</span>
                <strong>{won(result.nonTotal)}</strong>
              </div>
            </div>
            <div className="fccal-cmp-head">
              <span>{years}년 총 납입액 차이</span>
              <strong>{won(Math.abs(result.renewTotal - result.nonTotal))}</strong>
              <small className="fccal-cmp-head-sub">
                {result.renewTotal > result.nonTotal ? '갱신형이 더 많이 납입' : result.renewTotal < result.nonTotal ? '비갱신형이 더 많이 납입' : '두 형태 동일'}
              </small>
            </div>
            <div className="fccal-cmp-note">
              <span className="material-symbols-rounded">flag</span>
              <span>{result.breakeven ? `${result.breakeven}년차부터 갱신형 누적이 비갱신형을 추월합니다` : '비교 기간 내 역전이 없습니다'}</span>
            </div>

            <div className="fccal-table-wrap">
              <table className="fccal-table">
                <thead>
                  <tr><th>년차</th><th>갱신형 월보험료</th><th>갱신형 누적</th><th>비갱신형 누적</th></tr>
                </thead>
                <tbody>
                  {result.rows.map((row) => (
                    <tr key={row.year} className={result.breakeven === row.year ? 'fccal-row-breakeven' : ''}>
                      <td>{row.year}년</td>
                      <td>{won(row.renewMonthly)}</td>
                      <td>{won(row.renewCum)}</td>
                      <td>{won(row.nonCum)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </>
        )}
      </div>
    </div>
  );
}

/* ──────────────────────────────────────────────────────────────
 * 보험나이 계산기 (만나이 기준 6개월 끝수 반올림)
 * ────────────────────────────────────────────────────────────── */
function todayStr() {
  const d = new Date();
  const p = (n: number) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`;
}

function calcAges(birthStr: string, refStr: string) {
  const birth = new Date(birthStr);
  const ref = new Date(refStr);
  if (isNaN(birth.getTime()) || isNaN(ref.getTime()) || ref < birth) return null;

  // 만나이
  const hadBirthday =
    ref.getMonth() > birth.getMonth() ||
    (ref.getMonth() === birth.getMonth() && ref.getDate() >= birth.getDate());
  const fullAge = ref.getFullYear() - birth.getFullYear() - (hadBirthday ? 0 : 1);

  // 직전 생일 이후 경과 개월수 → 6개월 이상이면 +1 (보험나이)
  const lastBday = new Date(ref.getFullYear() - (hadBirthday ? 0 : 1), birth.getMonth(), birth.getDate());
  let months = (ref.getFullYear() - lastBday.getFullYear()) * 12 + (ref.getMonth() - lastBday.getMonth());
  if (ref.getDate() < lastBday.getDate()) months--;
  const insAge = fullAge + (months >= 6 ? 1 : 0);

  // 상령일(보험료 변경일) = 생년월일 + 6개월 (매년 같은 월·일에 보험나이가 1세 상승)
  const sang = new Date(birth.getFullYear(), birth.getMonth() + 6, birth.getDate());
  const sangStr = `${sang.getFullYear()}.${sang.getMonth() + 1}.${sang.getDate()}`;

  return { fullAge, insAge, months, sangStr };
}

function InsuranceAgeCalc() {
  const [birth, setBirth] = useState('');
  const [ref, setRef] = useState(todayStr());
  const result = useMemo(() => (birth ? calcAges(birth, ref) : null), [birth, ref]);

  return (
    <div className="fccal-grid2">
      <div className="fccal-card fccal-form">
        <Field label="생년월일">
          <input className="fccal-input" type="date" value={birth} onChange={(e) => setBirth(e.target.value)} max={todayStr()} />
        </Field>
        <Field label="기준일 (계약일)">
          <input className="fccal-input" type="date" value={ref} onChange={(e) => setRef(e.target.value)} />
        </Field>
        <p className="fccal-hint">보험나이는 기준일의 만 나이를 기준으로, 직전 생일 이후 6개월 미만은 버리고 6개월 이상은 1세를 더해 계산합니다. 상령일(보험료 변경일)은 생년월일에 6개월을 더한 날짜입니다.</p>
      </div>

      <div className="fccal-card">
        {!result ? (
          <div className="fccal-empty">생년월일을 입력하면 결과가 표시됩니다.</div>
        ) : (
          <div className="fccal-age-result">
            <div className="fccal-age-boxes">
              <div className="fccal-age-box">
                <span>만 나이</span>
                <strong>{result.fullAge}세</strong>
              </div>
              <div className="fccal-age-box fccal-age-box--accent">
                <span>보험나이</span>
                <strong>{result.insAge}세</strong>
              </div>
            </div>
            <p className="fccal-age-note">
              직전 생일로부터 {result.months}개월 경과 → {result.months >= 6 ? '6개월 이상이라 +1세' : '6개월 미만이라 만나이 유지'}
            </p>
            <div className="fccal-sangryeong">
              <span className="fccal-sangryeong-label">상령일 · 보험료 변경일</span>
              <strong className="fccal-sangryeong-date">{result.sangStr}</strong>
            </div>
            <p className="fccal-age-note">
              상령일은 생년월일에 6개월을 더한 날짜입니다. 매년 이 날(같은 월·일)을 기준으로 보험나이가 한 살 올라가며 보험료가 변경됩니다.
            </p>
          </div>
        )}
      </div>
    </div>
  );
}

/* ──────────────────────────────────────────────────────────────
 * 면책 · 감액기간 종료일
 * ────────────────────────────────────────────────────────────── */
function WaiverReductionCalc() {
  const [contractDate, setContractDate] = useState(todayStr());
  const [waitingDays, setWaitingDays] = useState('90');
  const [redMonths, setRedMonths] = useState('24');
  const [redRate, setRedRate] = useState('50');
  const [redBasis, setRedBasis] = useState<'coverStart' | 'contract'>('coverStart');

  const result = useMemo(() => {
    const base = new Date(contractDate);
    if (isNaN(base.getTime())) return null;
    const wd = Number(waitingDays) || 0;
    const rm = Number(redMonths) || 0;
    const rate = Number(redRate) || 0;
    const coverStartDate = addDays(base, wd);
    // 감액 기준: 보장개시일/계약일 + 개월
    const redEndRaw = addMonths(redBasis === 'coverStart' ? coverStartDate : base, rm);
    // 100% 보장 시작일은 보장개시일보다 빠를 수 없음 (감액 0/면책 미달 시 보정)
    const hundredDate = redEndRaw > coverStartDate ? redEndRaw : coverStartDate;
    return {
      contractStr: fmtDot(base),
      coverStart: fmtDot(coverStartDate),
      hundred: fmtDot(hundredDate),
      // 각 구간의 '마지막 날' = 다음 단계 시작 전날 (보장개시일/100%보장일과 하루 겹치지 않게)
      waitingEnd: fmtDot(addDays(coverStartDate, -1)),
      reducedEnd: fmtDot(addDays(hundredDate, -1)),
      wd, rm, rate,
      hasWaiting: wd > 0,
      hasReduction: rate > 0 && hundredDate > coverStartDate,
    };
  }, [contractDate, waitingDays, redMonths, redRate, redBasis]);

  return (
    <div className="fccal-grid2">
      <div className="fccal-notice">
        <span className="material-symbols-rounded fccal-notice-icon">info</span>
        <div className="fccal-notice-body">
          <p>
            상품(약관)마다 <strong>면책일수 · 감액기간 · 감액률</strong>, 그리고 <strong>감액 기준 시점(보장개시일/계약일)</strong>이 다릅니다.
            본 계산기는 입력값 기준의 <strong>참고용</strong>이며, 정확한 적용은 해당 상품 약관의 ‘보장개시일 · 감액’ 조항을 확인하세요.
          </p>
          <p className="fccal-notice-ref">
            일반적으로 암보험 등은 면책기간(예: 90일) 이후 감액기간(예: 1~2년) 동안 가입금액의 50%만 지급되는 경우가 많습니다.
          </p>
        </div>
      </div>
      <div className="fccal-card fccal-form">
        <Field label="계약일">
          <input className="fccal-input" type="date" value={contractDate} onChange={(e) => setContractDate(e.target.value)} />
        </Field>
        <Field label="면책기간 (일)">
          <input className="fccal-input" type="number" inputMode="numeric" value={waitingDays} onChange={(e) => setWaitingDays(e.target.value)} placeholder="예: 90" />
        </Field>
        <Field label="감액기간 (개월)">
          <input className="fccal-input" type="number" inputMode="numeric" value={redMonths} onChange={(e) => setRedMonths(e.target.value)} placeholder="예: 24" />
        </Field>
        <Field label="감액률 (%)">
          <input className="fccal-input" type="number" inputMode="numeric" value={redRate} onChange={(e) => setRedRate(e.target.value)} placeholder="예: 50" />
        </Field>
        <Field label="감액기간 기준">
          <div className="fccal-seg">
            <button type="button" className={`fccal-seg-btn${redBasis === 'coverStart' ? ' active' : ''}`} onClick={() => setRedBasis('coverStart')}>보장개시일 기준</button>
            <button type="button" className={`fccal-seg-btn${redBasis === 'contract' ? ' active' : ''}`} onClick={() => setRedBasis('contract')}>계약일 기준</button>
          </div>
        </Field>
        <p className="fccal-hint">감액기간 기준은 약관에 따라 다릅니다. 기본은 보장개시일 기준(면책 → 감액 연속)이며, 계약일 기준 상품이면 ‘계약일 기준’으로 바꿔주세요.</p>
      </div>

      <div className="fccal-card">
        {!result ? (
          <div className="fccal-empty">계약일을 입력하면 결과가 표시됩니다.</div>
        ) : (
          <div className="fccal-wr-grid">
            <div className={`fccal-wr-cell fccal-wr-cell--off${result.hasWaiting ? '' : ' fccal-wr-cell--inactive'}`}>
              <span className="fccal-wr-pill">면책</span>
              <strong className="fccal-wr-value">{result.hasWaiting ? `${result.contractStr} ~ ${result.waitingEnd}` : '없음'}</strong>
              <span className="fccal-wr-sub">{result.hasWaiting ? `${result.wd}일 · 보장 안 됨` : '면책기간 없음 · 즉시 보장'}</span>
            </div>
            <div className="fccal-wr-cell fccal-wr-cell--start">
              <span className="fccal-wr-pill">보장 개시일</span>
              <strong className="fccal-wr-value">{result.coverStart}</strong>
              <span className="fccal-wr-sub">{result.hasWaiting ? '이 날부터 보장 시작' : '계약일부터 즉시 보장'}</span>
            </div>
            <div className={`fccal-wr-cell fccal-wr-cell--reduced${result.hasReduction ? '' : ' fccal-wr-cell--inactive'}`}>
              <span className="fccal-wr-pill">감액 구간</span>
              <strong className="fccal-wr-value">{result.hasReduction ? `${result.coverStart} ~ ${result.reducedEnd}` : '없음'}</strong>
              <span className="fccal-wr-sub">
                {result.hasReduction
                  ? <>가입금액의 {result.rate}% 지급{redBasis === 'coverStart' ? ` · 보장개시일부터 ${result.rm}개월` : ` · 계약일+${result.rm}개월까지(면책 ${result.wd}일 포함)`}</>
                  : '감액 없음 · 보장개시일부터 전액'}
              </span>
            </div>
            <div className="fccal-wr-cell fccal-wr-cell--full">
              <span className="fccal-wr-pill">100% 보장</span>
              <strong className="fccal-wr-value">{result.hundred} ~</strong>
              <span className="fccal-wr-sub">{result.hasReduction ? '가입금액 전액 지급' : '보장개시일부터 전액 지급'}</span>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}

/* ──────────────────────────────────────────────────────────────
 * 복리 적립 (미래가치 시뮬레이터)
 * ────────────────────────────────────────────────────────────── */
function CompoundCalc() {
  const [initial, setInitial] = useState('');   // 초기 일시납
  const [monthly, setMonthly] = useState('');    // 월 적립금
  const [rate, setRate] = useState('');          // 연 수익률(%)
  const [years, setYears] = useState('');        // 기간(년)

  const result = useMemo(() => {
    const P0 = Number(initial) || 0;
    const PMT = Number(monthly) || 0;
    const R = (Number(rate) || 0) / 100 / 12;
    const N = (Number(years) || 0) * 12;
    if (N <= 0 || (P0 <= 0 && PMT <= 0)) return null;
    let balance = P0, principal = P0;
    const rows: { year: number; principal: number; balance: number }[] = [];
    for (let m = 1; m <= N; m++) {
      balance = balance * (1 + R) + PMT;
      principal += PMT;
      if (m % 12 === 0) rows.push({ year: m / 12, principal, balance });
    }
    return { fv: balance, principal, profit: balance - principal, rows };
  }, [initial, monthly, rate, years]);

  return (
    <div className="fccal-grid2">
      <div className="fccal-card fccal-form">
        <Field label="초기 일시납 (원)">
          <MoneyInput value={initial} onChange={setInitial} placeholder="예: 10,000,000" />
        </Field>
        <Field label="월 적립금 (원)">
          <MoneyInput value={monthly} onChange={setMonthly} placeholder="예: 300,000" />
        </Field>
        <Field label="연 수익률 (%)">
          <input className="fccal-input" type="number" inputMode="decimal" value={rate} onChange={(e) => setRate(e.target.value)} placeholder="예: 4" />
        </Field>
        <Field label="기간 (년)">
          <input className="fccal-input" type="number" inputMode="numeric" value={years} onChange={(e) => setYears(e.target.value)} placeholder="예: 20" />
        </Field>
        <p className="fccal-hint">월 복리로 적립·운용된다고 가정한 단순 시뮬레이션입니다. 실제 상품은 사업비·세금·공시이율 변동 등에 따라 달라집니다.</p>
      </div>

      <div className="fccal-card">
        {!result ? (
          <div className="fccal-empty">값을 입력하면 만기 평가금액이 계산됩니다.</div>
        ) : (
          <>
            <div className="fccal-cmp-head">
              <span>만기 평가금액</span>
              <strong>{won(result.fv)}</strong>
            </div>
            <div className="fccal-cmp-stats">
              <div className="fccal-cmp-stat">
                <span>총 납입원금</span>
                <strong>{won(result.principal)}</strong>
              </div>
              <div className="fccal-cmp-stat fccal-cmp-stat--profit">
                <span>운용 수익</span>
                <strong>+{won(result.profit)}</strong>
              </div>
            </div>
            <div className="fccal-table-wrap">
              <table className="fccal-table">
                <thead><tr><th>년차</th><th>납입 누계</th><th>평가금액</th><th>운용수익</th></tr></thead>
                <tbody>
                  {result.rows.map((r) => (
                    <tr key={r.year}>
                      <td>{r.year}년</td>
                      <td>{won(r.principal)}</td>
                      <td>{won(r.balance)}</td>
                      <td className="fccal-td-profit">+{won(r.balance - r.principal)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </>
        )}
      </div>
    </div>
  );
}

/** 금액 입력 — 저장은 숫자 문자열, 표시는 천단위 콤마 */
function MoneyInput({ value, onChange, placeholder }: { value: string; onChange: (v: string) => void; placeholder?: string }) {
  return (
    <input
      className="fccal-input"
      type="text"
      inputMode="numeric"
      value={value ? Number(value).toLocaleString('ko-KR') : ''}
      onChange={(e) => onChange(e.target.value.replace(/[^\d]/g, ''))}
      placeholder={placeholder}
    />
  );
}

function Field({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <label className="fccal-field">
      <span className="fccal-field-label">{label}</span>
      {children}
    </label>
  );
}
