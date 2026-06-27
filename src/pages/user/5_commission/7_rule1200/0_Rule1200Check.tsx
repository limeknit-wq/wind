import { useMemo, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import { OrgFilter, SelectFilter, MonthFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { FormSelect } from '../../../../components/shared/FormField';
import { commissionApi } from '../../../../api/5_commission';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';
import { FEE_RULES, isIncluded, ITEM_OPTIONS, type RuleIn } from './feeRules';
import './rule1200.css';

/* ── 1200% 한도 검증 (v3 모델) ──
   판정단위 = 증권번호(트리 root). 증권원장 → 수수료이벤트(1:N).
   ① 지급기준: (순수수료등 + 1년경과 예상해약환급금) ÷ 월보험료 ≤ 1,200%
   ② 시점별 : 초년도 어느 시점에도 누적수수료등 ÷ 월보험료 ≤ 1,200% (미래 환수로 상계 불가)
   → 둘 다 충족해야 적합. 초과 시 '환수해야할 금액'만큼 peak 이전 차월에 환수하면 정상화. */

type Txn = '지급' | '환수' | '취소';
type Mode = '율' | '금액';

interface FeeEvent {
  id: string;
  month: number;   // 차월(지급시기)
  txn: Txn;
  item: string;    // 수수료항목 (기준표 조회키)
  mode: Mode;
  rate: number;    // 수수료율(%)
  amount: number;  // 입력금액(원)
}

interface Policy {
  id: string;
  policyNumber: string;
  contractor: string;
  product: string;
  monthlyPremium: number;  // 월보험료 P
  surrenderValue: number;  // 1년경과 예상해약환급금 (CSV)
  events: FeeEvent[];
}

let seq = 0;
const uid = (pfx: string) => { seq += 1; return `${pfx}-${seq}-${seq * 7 + 3}`; };

const won = (n: number) => Math.round(n || 0).toLocaleString('ko-KR');
const digits = (s: string) => Number(s.replace(/[^0-9]/g, '')) || 0;
const TXN_OPTIONS = [{ label: '지급', value: '지급' }, { label: '환수', value: '환수' }, { label: '취소', value: '취소' }];
const MODE_OPTIONS = [{ label: '율(%)', value: '율' }, { label: '금액(원)', value: '금액' }];

function evBase(p: Policy, e: FeeEvent) { return e.mode === '율' ? Math.round(p.monthlyPremium * e.rate / 100) : e.amount; }
function evIncl(p: Policy, e: FeeEvent) {
  const base = evBase(p, e);
  const signed = e.txn === '지급' ? base : -base;
  return isIncluded(e.item) ? signed : 0;
}

function calcPolicy(p: Policy) {
  const P = p.monthlyPremium;
  let net = 0, paidSum = 0;
  p.events.forEach((e) => {
    const incl = evIncl(p, e);
    net += incl;
    if (e.txn === '지급') paidSum += incl;
  });
  const baseSum = net + p.surrenderValue;
  const ratePay = P > 0 ? (baseSum / P) * 100 : 0;
  const months = Array.from(new Set(p.events.map((e) => e.month))).sort((a, b) => a - b);
  let peak = 0, peakMonth = 0;
  months.forEach((t) => {
    let cum = 0;
    p.events.forEach((e) => { if (e.month <= t) cum += evIncl(p, e); });
    const r = P > 0 ? (cum / P) * 100 : 0;
    if (r > peak) { peak = r; peakMonth = t; }
  });
  const limit = P * 12;
  const pass = P > 0 && ratePay <= 1200 && peak <= 1200;
  const needRefund = Math.max(0, Math.max(baseSum, (peak / 100) * P) - limit);
  const doneRefund = paidSum - net;
  return { net, baseSum, ratePay, peak, peakMonth, limit, pass, needRefund, doneRefund, paidSum };
}

function tone(ratio: number): 'ok' | 'warn' | 'risk' | 'bad' {
  if (ratio > 1200) return 'bad';
  if (ratio > 1000) return 'risk';
  if (ratio > 800) return 'warn';
  return 'ok';
}

function seedPolicies(): Policy[] {
  const M = '모집수수료(초년도 1~12회차)';
  return [
    { id: uid('pol'), policyNumber: 'P-2026-001', contractor: '홍길동', product: '(무)종신보험A', monthlyPremium: 100000, surrenderValue: 0, events: [
      { id: uid('ev'), month: 1, txn: '지급', item: M, mode: '율', rate: 800, amount: 0 },
      { id: uid('ev'), month: 6, txn: '지급', item: '현금/물품/여행 시책(실적비례·초년도)', mode: '율', rate: 500, amount: 0 },
      { id: uid('ev'), month: 11, txn: '환수', item: M, mode: '율', rate: 100, amount: 0 },
    ] },
    { id: uid('pol'), policyNumber: 'P-2026-002', contractor: '김영희', product: '(무)건강보험B', monthlyPremium: 150000, surrenderValue: 300000, events: [
      { id: uid('ev'), month: 1, txn: '지급', item: M, mode: '율', rate: 600, amount: 0 },
      { id: uid('ev'), month: 3, txn: '지급', item: '경조·검진·학자금·장기근속·축하금(실적비례)', mode: '금액', rate: 0, amount: 200000 },
      { id: uid('ev'), month: 7, txn: '지급', item: '모집인 성과수수료', mode: '율', rate: 200, amount: 0 },
    ] },
    { id: uid('pol'), policyNumber: 'P-2026-003', contractor: '이철수', product: '(무)연금보험C', monthlyPremium: 200000, surrenderValue: 0, events: [
      { id: uid('ev'), month: 1, txn: '지급', item: M, mode: '율', rate: 750, amount: 0 },
      { id: uid('ev'), month: 2, txn: '지급', item: '연도상 등 시상(모집인)', mode: '금액', rate: 0, amount: 300000 },
      { id: uid('ev'), month: 4, txn: '지급', item: '모집수수료(13회차~)', mode: '율', rate: 250, amount: 0 },
      { id: uid('ev'), month: 5, txn: '취소', item: M, mode: '율', rate: 750, amount: 0 },
    ] },
    { id: uid('pol'), policyNumber: 'P-2026-004', contractor: '최민수', product: '(무)종신보험A', monthlyPremium: 100000, surrenderValue: 0, events: [
      { id: uid('ev'), month: 1, txn: '지급', item: M, mode: '율', rate: 1500, amount: 0 },
    ] },
    { id: uid('pol'), policyNumber: 'P-2026-005', contractor: '정수진', product: '(무)건강보험B', monthlyPremium: 100000, surrenderValue: 0, events: [
      { id: uid('ev'), month: 1, txn: '지급', item: M, mode: '율', rate: 1250, amount: 0 },
    ] },
  ];
}

const SUB_TABS = ['증권 검증', '산입 기준표(설정)'] as const;

export default function Rule1200Check() {
  const [tab, setTab] = useState<string>(SUB_TABS[0]);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startMonth, setStartMonth] = useState('');
  const [endMonth, setEndMonth] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [policies, setPolicies] = useState<Policy[]>(seedPolicies);
  const [selectedId, setSelectedId] = useState<string>('');

  const selected = policies.find((p) => p.id === selectedId) || policies[0];

  const setPolicy = (id: string, patch: Partial<Policy>) =>
    setPolicies((prev) => prev.map((p) => (p.id === id ? { ...p, ...patch } : p)));
  const setPolNum = (id: string, key: 'monthlyPremium' | 'surrenderValue', v: string) =>
    setPolicy(id, { [key]: digits(v) } as Partial<Policy>);

  const setEvent = (polId: string, evId: string, patch: Partial<FeeEvent>) =>
    setPolicies((prev) => prev.map((p) => p.id !== polId ? p : { ...p, events: p.events.map((e) => e.id === evId ? { ...e, ...patch } : e) }));
  const addEvent = (polId: string) =>
    setPolicies((prev) => prev.map((p) => p.id !== polId ? p : { ...p, events: [...p.events, { id: uid('ev'), month: 1, txn: '지급', item: ITEM_OPTIONS[0].value, mode: '율', rate: 0, amount: 0 }] }));
  const removeEvent = (polId: string, evId: string) =>
    setPolicies((prev) => prev.map((p) => p.id !== polId ? p : { ...p, events: p.events.filter((e) => e.id !== evId) }));

  const addPolicy = () => {
    const np: Policy = { id: uid('pol'), policyNumber: '', contractor: '', product: '', monthlyPremium: 0, surrenderValue: 0, events: [] };
    setPolicies((prev) => [...prev, np]);
    setSelectedId(np.id);
  };

  const handleSearch = () => {
    commissionApi.getRule1200Contracts({
      storeCode: getStoreCode(orgValues),
      startMonth: startMonth ? startMonth.replace(/-/g, '') : undefined,
      endMonth: endMonth ? endMonth.replace(/-/g, '') : undefined,
      insuranceCompanyCode: insuranceCompany || undefined,
    }).then((res) => {
      const result = res.data as any;
      const list = result?.content ?? result;
      if (Array.isArray(list) && list.length > 0) {
        setPolicies(list.map((d: any) => ({
          id: uid('pol'),
          policyNumber: d.policyNumber ?? '',
          contractor: d.contractorName ?? d.contractor ?? '',
          product: d.productName ?? '',
          monthlyPremium: Number(d.monthlyPremium ?? d.premium ?? 0),
          surrenderValue: Number(d.surrenderValue ?? d.expectedSurrenderValue ?? 0),
          events: Array.isArray(d.events) ? d.events.map((e: any) => ({
            id: uid('ev'), month: Number(e.month ?? 1), txn: (e.txn ?? '지급') as Txn,
            item: e.item ?? ITEM_OPTIONS[0].value, mode: (e.mode ?? '율') as Mode,
            rate: Number(e.rate ?? 0), amount: Number(e.amount ?? 0),
          })) : [],
        })));
      }
    }).catch(() => { /* 백엔드 미연동: 현재 입력 유지 */ });
  };

  const summary = useMemo(() => {
    let ok = 0, bad = 0, needSum = 0, doneSum = 0;
    policies.forEach((p) => {
      if (p.monthlyPremium <= 0) return;
      const c = calcPolicy(p);
      if (c.pass) ok += 1; else bad += 1;
      needSum += c.needRefund;
      doneSum += c.doneRefund;
    });
    return { total: policies.length, ok, bad, needSum, doneSum };
  }, [policies]);

  return (
    <div className="page-content">
      <div className="sub-tabs">
        {SUB_TABS.map((t) => (
          <button key={t} type="button" className={`sub-tab${tab === t ? ' active' : ''}`} onClick={() => setTab(t)}>{t}</button>
        ))}
      </div>

      {tab === '산입 기준표(설정)' ? (
        <RuleTable />
      ) : (
        <>
          <FilterArea onSearch={handleSearch} showExcel>
            <FilterRow>
              <OrgFilter values={orgValues} onChange={setOrgValues} />
              <MonthFilter label="계약년월" value={startMonth} onChange={setStartMonth} showQuickButtons />
              <MonthFilter label="~" value={endMonth} onChange={setEndMonth} />
            </FilterRow>
            <FilterRow>
              <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={ALL_INSURANCE_OPTIONS} />
            </FilterRow>
          </FilterArea>

          <div className="rule1200-cards">
            <div className="rule1200-card"><div className="rule1200-card-label">총 증권</div><div className="rule1200-card-value">{summary.total}<small> 건</small></div></div>
            <div className="rule1200-card"><div className="rule1200-card-label">적합</div><div className="rule1200-card-value tone-ok">{summary.ok}<small> 건</small></div></div>
            <div className="rule1200-card"><div className="rule1200-card-label">부적합</div><div className="rule1200-card-value tone-bad">{summary.bad}<small> 건</small></div></div>
            <div className="rule1200-card"><div className="rule1200-card-label">환수해야할 금액 합계</div><div className="rule1200-card-value tone-bad">{won(summary.needSum)}<small> 원</small></div></div>
          </div>

          <div className="rule1200-legend">
            <b>판정</b> : ① 지급기준 (순수수료등 + 예상해약환급금) ÷ 월보험료 ≤ 1,200% &nbsp;②&nbsp; 시점별 누적 ÷ 월보험료 ≤ 1,200% (미래 환수로 상계 불가) → <b>둘 다 충족해야 적합</b>
            <span className="rule1200-legend-ex">초과 시 ‘환수해야할 금액’만큼 peak 시점 이전 차월에 환수하면 비율이 정상화됩니다. (시행 2026.7.1)</span>
          </div>

          <div className="rule1200-toolbar">
            <span className="rule1200-hint">증권 행을 클릭하면 아래에 해당 증권의 수수료이벤트가 표시됩니다.</span>
            <div className="rule1200-toolbar-btns">
              <button type="button" className="btn btn-sm btn-outline-primary" onClick={addPolicy}>+ 증권 추가</button>
              <button type="button" className="btn btn-sm btn-outline-secondary" onClick={() => { setPolicies(seedPolicies()); setSelectedId(''); }}>샘플 초기화</button>
            </div>
          </div>

          {/* 증권원장 */}
          <div className="rule1200-grid-wrap">
            <table className="rule1200-grid">
              <thead>
                <tr>
                  <th className="grp-c">증권번호</th><th className="grp-c">계약자</th><th className="grp-c">상품명</th>
                  <th className="grp-c">월보험료</th><th className="grp-c">예상해약환급금</th>
                  <th className="grp-r">순수수료등</th><th className="grp-r">지급기준%</th><th className="grp-r">시점최대%</th>
                  <th className="grp-r">한도(1200%)</th><th className="grp-r">환수해야할</th><th className="grp-r">판정</th><th />
                </tr>
              </thead>
              <tbody>
                {policies.map((p) => {
                  const c = calcPolicy(p);
                  const isSel = selected?.id === p.id;
                  return (
                    <tr key={p.id} className={isSel ? 'sel' : ''} onClick={() => setSelectedId(p.id)}>
                      <td><input className="rule1200-in" value={p.policyNumber} onChange={(e) => setPolicy(p.id, { policyNumber: e.target.value })} /></td>
                      <td><input className="rule1200-in sm2" value={p.contractor} onChange={(e) => setPolicy(p.id, { contractor: e.target.value })} /></td>
                      <td><input className="rule1200-in wide" value={p.product} onChange={(e) => setPolicy(p.id, { product: e.target.value })} /></td>
                      <td><input className="rule1200-in num" value={p.monthlyPremium ? won(p.monthlyPremium) : ''} onChange={(e) => setPolNum(p.id, 'monthlyPremium', e.target.value)} /></td>
                      <td><input className="rule1200-in num" value={p.surrenderValue ? won(p.surrenderValue) : ''} onChange={(e) => setPolNum(p.id, 'surrenderValue', e.target.value)} /></td>
                      <td className="rule1200-calc strong">{won(c.net)}</td>
                      <td className={`rule1200-calc tone-${tone(c.ratePay)}`}>{p.monthlyPremium > 0 ? `${Math.round(c.ratePay)}%` : '-'}</td>
                      <td className={`rule1200-calc tone-${tone(c.peak)}`}>{p.monthlyPremium > 0 ? `${Math.round(c.peak)}%` : '-'}</td>
                      <td className="rule1200-calc">{won(c.limit)}</td>
                      <td className={`rule1200-calc ${c.needRefund > 0 ? 'tone-bad' : ''}`}>{won(c.needRefund)}</td>
                      <td>{p.monthlyPremium > 0 && <span className={`rule1200-badge tone-${c.pass ? 'ok' : 'bad'}`}>{c.pass ? '적합' : '부적합'}</span>}</td>
                      <td><button type="button" className="btn btn-sm btn-danger" onClick={(e) => { e.stopPropagation(); setPolicies((prev) => prev.filter((x) => x.id !== p.id)); }} aria-label="삭제">×</button></td>
                    </tr>
                  );
                })}
                {policies.length === 0 && <tr><td colSpan={12} className="rule1200-empty">증권을 추가하거나 상단에서 불러오세요.</td></tr>}
              </tbody>
            </table>
          </div>

          {/* 수수료이벤트 (선택 증권) */}
          {selected && (
            <div className="rule1200-detail">
              {(() => {
                const c = calcPolicy(selected);
                return (
                  <>
                    <div className="rule1200-detail-head">
                      <b>수수료이벤트</b> — {selected.policyNumber || '(증권번호 미입력)'} · 월보험료 {won(selected.monthlyPremium)}원
                      <button type="button" className="btn btn-sm btn-outline-primary rule1200-addev" onClick={() => addEvent(selected.id)}>+ 이벤트 추가</button>
                    </div>
                    {c.needRefund > 0 && (
                      <div className="rule1200-refund-banner">
                        ⚠ 환수해야할 금액 <b>{won(c.needRefund)}원</b> · 시점최대 비율 {Math.round(c.peak)}% (t={c.peakMonth}차월)
                        — peak 이전 차월에 ‘환수’ 이벤트로 {won(c.needRefund)}원을 반영하면 비율이 1,200% 이내로 정상화됩니다.
                        {c.doneRefund > 0 && <span> (현재 환수·취소 반영: {won(c.doneRefund)}원)</span>}
                      </div>
                    )}
                    <div className="rule1200-grid-wrap">
                      <table className="rule1200-grid">
                        <thead>
                          <tr>
                            <th>차월</th><th>거래</th><th>수수료항목</th><th>비용구분</th><th>산입</th>
                            <th>방식</th><th>율(%)</th><th>금액(원)</th><th>산정금액</th><th>산입금액</th><th>시점누적%</th><th />
                          </tr>
                        </thead>
                        <tbody>
                          {selected.events.map((e) => {
                            const rule = FEE_RULES.find((r) => r.item === e.item);
                            const base = evBase(selected, e);
                            const incl = evIncl(selected, e);
                            let cum = 0;
                            selected.events.forEach((x) => { if (x.month <= e.month) cum += evIncl(selected, x); });
                            const cumRate = selected.monthlyPremium > 0 ? (cum / selected.monthlyPremium) * 100 : 0;
                            return (
                              <tr key={e.id}>
                                <td><input className="rule1200-in num sm" value={e.month ? String(e.month) : ''} onChange={(ev) => setEvent(selected.id, e.id, { month: digits(ev.target.value) })} /></td>
                                <td><FormSelect value={e.txn} onChange={(v) => setEvent(selected.id, e.id, { txn: v as Txn })} options={TXN_OPTIONS} width={72} /></td>
                                <td><FormSelect value={e.item} onChange={(v) => setEvent(selected.id, e.id, { item: v })} options={ITEM_OPTIONS} width={260} /></td>
                                <td className="rule1200-muted">{rule?.category ?? '-'}</td>
                                <td className={`rule1200-incl ${isIncluded(e.item) ? 'yes' : 'no'}`}>{rule ? rule.ruleIn : '×'}</td>
                                <td><FormSelect value={e.mode} onChange={(v) => setEvent(selected.id, e.id, { mode: v as Mode })} options={MODE_OPTIONS} width={84} /></td>
                                <td><input className="rule1200-in num sm" disabled={e.mode !== '율'} value={e.mode === '율' && e.rate ? String(e.rate) : ''} onChange={(ev) => setEvent(selected.id, e.id, { rate: digits(ev.target.value) })} /></td>
                                <td><input className="rule1200-in num" disabled={e.mode !== '금액'} value={e.mode === '금액' && e.amount ? won(e.amount) : ''} onChange={(ev) => setEvent(selected.id, e.id, { amount: digits(ev.target.value) })} /></td>
                                <td className="rule1200-calc">{won(base)}</td>
                                <td className={`rule1200-calc ${incl < 0 ? 'tone-bad' : ''}`}>{won(incl)}</td>
                                <td className={`rule1200-calc tone-${tone(cumRate)}`}>{Math.round(cumRate)}%</td>
                                <td><button type="button" className="btn btn-sm btn-danger" onClick={() => removeEvent(selected.id, e.id)} aria-label="삭제">×</button></td>
                              </tr>
                            );
                          })}
                          {selected.events.length === 0 && <tr><td colSpan={12} className="rule1200-empty">이벤트를 추가하세요.</td></tr>}
                        </tbody>
                      </table>
                    </div>
                  </>
                );
              })()}
            </div>
          )}
        </>
      )}
    </div>
  );
}

/* 산입 기준표(설정) — 붙임2 GA 비용분류 및 처리기준 */
function RuleTable() {
  const cls = (r: RuleIn) => (r === '○' ? 'yes' : r === '예외' ? 'exc' : 'no');
  return (
    <div className="rule1200-grid-wrap mt-1">
      <div className="rule1200-legend">
        <b>산입 기준표</b> — ‘1200% 산입’이 <span className="rule1200-incl yes">○</span> 인 항목만 한도 계산에 반영됩니다. <span className="rule1200-incl no">×</span>·<span className="rule1200-incl exc">예외</span> 및 13회차~ 는 미산입.
      </div>
      <table className="rule1200-grid">
        <thead>
          <tr>
            <th className="grp-c">비용구분</th><th className="grp-c">수수료항목</th><th className="grp-c">지급대상</th>
            <th className="grp-c">유지회차</th><th className="grp-r">1200% 산입</th><th className="grp-c">설명/비고</th>
          </tr>
        </thead>
        <tbody>
          {FEE_RULES.map((r, i) => (
            <tr key={i}>
              <td className="rule1200-muted">{r.category}</td>
              <td>{r.item}</td>
              <td className="rule1200-muted">{r.payee}</td>
              <td className="rule1200-muted">{r.period}</td>
              <td className={`rule1200-incl ${cls(r.ruleIn)}`}>{r.ruleIn}</td>
              <td className="rule1200-muted">{r.note || ''}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
