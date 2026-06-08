import { useEffect, useMemo, useRef, useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import { pdf } from '@react-pdf/renderer';
import { PlannerTopBar, PlannerPageHeader } from '../../components/fc';
import ReportPreviewPanel from '../../components/fc/insurance_report/PreviewPanel';
import Report from '../../components/fc/insurance_report/Report';
import { buildReport } from '../../components/fc/insurance_report/mapper';
import { computeSaju } from '../../components/fc/insurance_report/engines/saju-engine';
import { plannerApi } from '../../api/100_planner';
import type { ContractInfoData, HealthCheckupData } from '../../api/codef';
import type { InsuranceReport, SajuResult } from '../../types/insurance_report';
import { stripPhoneNumber } from '../../utils/phone';

// PlannerInsuranceDesign 에서 보고서 생성하기 버튼 누를 때 넘기는 state 형태.
interface ReportState {
  health: HealthCheckupData;
  treatment?: unknown;
  contract?: ContractInfoData | null;
  customer: {
    name?: string;
    gender?: '남' | '여';
    birthDate?: string; // YYYYMMDD
    /** 표시/저장용 휴대전화 (입력 형식 무관) */
    phone?: string;
    /** 고객 검색 모달에서 선택했으면 FC_고객.id */
    customerId?: number;
  };
}

const SAJU_TIMEOUT_MS = 15_000;

// NHIS 진료/투약 응답 — top-level 1행 = 진료 1회차, 그 안 resMediDetailList = 처방약 리스트.
// (마이데이터 도입 시 mapper/Report 통합 예정 — 현재는 raw 표시만)
interface TreatmentDetail {
  resTreatDate?: string;             // YYYYMMDD (약 처방일)
  resTreatTypeDet?: string;          // 입원/외래
  resPrescribeDrugName?: string;
  resPrescribeDrugEffect?: string;
  resPrescribeDays?: string;
  resBrand?: string;
  resFormula?: string;
  resCategorize?: string;
  resMedicationDirection?: string;
}
interface TreatmentRecord {
  resHospitalName?: string;
  resTreatStartDate?: string;        // YYYYMMDD
  resTreatType?: string;             // 일반입원/외래 등
  resVisitDays?: string;
  resPrescribeCnt?: string;
  resMedicationCnt?: string;
  resType?: string;                  // 본인/가족
  resMediDetailList?: TreatmentDetail[];
}
// 투약 테이블 평탄화 시 부모 진료 정보를 함께 캐리.
interface MedicationRow extends TreatmentDetail {
  parentHospital?: string;
  parentTreatDate?: string;
}

// "+" 로 인코딩된 공백 복원 (NHIS 응답이 URL-encoded 비슷한 포맷)
const decodeNhis = (s?: string) => (s ?? '').replace(/\+/g, ' ');
const formatYmd = (s?: string) => {
  if (!s || s.length !== 8) return s ?? '';
  return `${s.slice(0, 4)}-${s.slice(4, 6)}-${s.slice(6, 8)}`;
};

export default function PlannerInsuranceReport() {
  const navigate = useNavigate();
  const location = useLocation();
  const state = location.state as ReportState | null;

  // 데이터 없이 직접 진입한 경우 — Design 으로 안내.
  // (새로고침 시 navigate state 가 보존되긴 하지만 안전망)
  const hasData = !!state?.health;

  // 진료내역 (top-level 진료 1회차 단위) — 진료시작일 desc
  const treatmentRecords: TreatmentRecord[] = useMemo(() => {
    const t = state?.treatment;
    if (!Array.isArray(t)) return [];
    return [...(t as TreatmentRecord[])].sort(
      (a, b) => (b.resTreatStartDate ?? '').localeCompare(a.resTreatStartDate ?? ''),
    );
  }, [state]);

  // 투약내역 (처방약 단위 평탄화 + 부모 진료 정보 캐리) — 진료일 desc
  const medicationRows: MedicationRow[] = useMemo(() => {
    const rows: MedicationRow[] = [];
    for (const rec of treatmentRecords) {
      if (!Array.isArray(rec.resMediDetailList)) continue;
      for (const m of rec.resMediDetailList) {
        rows.push({
          ...m,
          parentHospital: rec.resHospitalName,
          parentTreatDate: rec.resTreatStartDate,
        });
      }
    }
    return rows.sort(
      (a, b) => (b.parentTreatDate ?? b.resTreatDate ?? '')
        .localeCompare(a.parentTreatDate ?? a.resTreatDate ?? ''),
    );
  }, [treatmentRecords]);

  const baseReport: InsuranceReport | null = useMemo(() => {
    if (!hasData || !state) return null;
    return buildReport({
      health: state.health,
      contract: state.contract ?? undefined,
      treatment: state.treatment,
      customer: state.customer ?? {},
    });
  }, [hasData, state]);

  // 사주풀이 비동기 enrichment.
  // PDF 는 사주 완료(또는 timeout) 후 1회만 렌더링 → react-pdf 중복 생성 회피.
  const [saju, setSaju] = useState<SajuResult | null>(null);
  const [sajuReady, setSajuReady] = useState(false);  // 사주 도착 OR timeout
  useEffect(() => {
    if (!baseReport) return;
    let cancelled = false;
    setSaju(null);
    setSajuReady(false);
    const timeout = setTimeout(() => { if (!cancelled) setSajuReady(true); }, SAJU_TIMEOUT_MS);
    computeSaju(baseReport)
      .then((result) => {
        if (cancelled) return;
        setSaju(result ?? null);
      })
      .finally(() => {
        if (!cancelled) setSajuReady(true);
        clearTimeout(timeout);
      });
    return () => { cancelled = true; clearTimeout(timeout); };
  }, [baseReport]);

  const reportWithSaju: InsuranceReport | null = useMemo(() => {
    if (!baseReport) return null;
    if (!saju) return baseReport;
    return { ...baseReport, estimates: { ...baseReport.estimates, saju } };
  }, [baseReport, saju]);

  // 사주 완료 후 1회 자동 저장 (PDF blob → POST /reports). 중복 방지 ref.
  // PreviewPanel 의 PDFViewer 가 먼저 자리 잡도록 3초 지연 — 동시 PDF 생성 시 메인 스레드
  // 경쟁으로 미리보기/다운로드가 지연되는 문제 회피.
  const savedRef = useRef(false);
  useEffect(() => {
    if (!sajuReady || !reportWithSaju || savedRef.current) return;
    if (!state?.customer?.name || !state?.customer?.phone) return;
    savedRef.current = true;
    const handle = setTimeout(async () => {
      try {
        const blob = await pdf(<Report report={reportWithSaju} />).toBlob();
        await plannerApi.reportArchive.upload({
          file: blob,
          customerName: state.customer.name!,
          customerPhone: stripPhoneNumber(state.customer.phone!),
          customerId: state.customer.customerId ?? null,
          reportType: 'AI보험분석',
        });
        // eslint-disable-next-line no-console
        console.log('[report-archive] 자동 저장 완료');
      } catch (e) {
        // 저장 실패는 미리보기/다운로드와 별개 — 조용히 경고 (savedRef true 라 재시도 X)
        // eslint-disable-next-line no-console
        console.warn('[report-archive] 자동 저장 실패', e);
      }
    }, 3000);
    return () => clearTimeout(handle);
  }, [sajuReady, reportWithSaju, state]);

  return (
    <div className="fcid-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '설계 요청', onClick: () => navigate('/planner/claim/ai-analysis') },
          { label: 'AI 보험 분석', onClick: () => navigate('/planner/claim/ai-analysis') },
          { label: '보고서 출력' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcid-content">
        <PlannerPageHeader
          title="AI 보험분석 보고서 출력"
          subtitle="건강검진 + 보험계약 데이터로 PDF 보고서를 생성합니다."
        />

        {!hasData && (
          <div className="fcid-card">
            <h2 className="fcid-card-title">데이터가 없습니다</h2>
            <p className="fcid-credit-desc">
              보고서를 생성하려면 먼저 건강검진 데이터를 가져와야 합니다.
            </p>
            <button
              type="button"
              className="fcid-credit-auth-btn"
              style={{ maxWidth: 240, marginTop: 16 }}
              onClick={() => navigate('/planner/claim/ai-analysis/design')}
            >
              데이터 연결 화면으로
            </button>
          </div>
        )}

        {hasData && reportWithSaju && (
          <>
            <div className="fcid-card">
              <h2 className="fcid-card-title">미리보기</h2>
              {!sajuReady ? (
                <div style={{ padding: 48, textAlign: 'center', color: 'var(--text-muted)' }}>
                  보고서를 생성중입니다... (최대 15초)
                </div>
              ) : (
                <ReportPreviewPanel report={reportWithSaju} enriching={false} />
              )}
            </div>

            {/* 진료 · 투약 묶음 — 진료 1건마다 카드, 그 안에 처방받은 약 미니 테이블.
                같은 진료일·병원에서 받은 약은 자연스럽게 한 카드 안에 묶임 */}
            <div className="fcid-card" style={{ marginTop: 24 }}>
              <h2 className="fcid-card-title">
                진료 · 투약 내역
                <span style={{ fontSize: 13, color: 'var(--text-muted)', marginLeft: 8 }}>
                  진료 {treatmentRecords.length}건 · 처방약 {medicationRows.length}건
                </span>
              </h2>
              {treatmentRecords.length === 0 ? (
                <p className="fcid-credit-desc">진료/투약 데이터가 없습니다.</p>
              ) : (
                <div className="fcid-visit-list">
                  {treatmentRecords.map((rec, i) => (
                    <div key={i} className="fcid-visit-card">
                      <div className="fcid-visit-header">
                        <span className="fcid-visit-date">{formatYmd(rec.resTreatStartDate)}</span>
                        <span className="fcid-visit-hospital">{decodeNhis(rec.resHospitalName)}</span>
                        <span className="fcid-visit-type">{decodeNhis(rec.resTreatType)}</span>
                      </div>
                      <div className="fcid-visit-meta">
                        <span>내원 {rec.resVisitDays ?? 0}일</span>
                        <span>처방 {rec.resPrescribeCnt ?? 0}회</span>
                        <span>투약 {rec.resMedicationCnt ?? 0}회</span>
                        {rec.resType && <span>{decodeNhis(rec.resType)}</span>}
                      </div>
                      {(rec.resMediDetailList ?? []).length === 0 ? (
                        <p className="fcid-visit-empty">처방약 정보 없음</p>
                      ) : (
                        <div className="fcid-treatment-table-wrap">
                          <table className="fcid-treatment-table">
                            <thead>
                              <tr>
                                <th>구분</th>
                                <th>약명</th>
                                <th>효능</th>
                                <th>일수</th>
                                <th>제형</th>
                                <th>제조사</th>
                                <th>분류</th>
                              </tr>
                            </thead>
                            <tbody>
                              {(rec.resMediDetailList ?? []).map((m, j) => (
                                <tr key={j}>
                                  <td>{decodeNhis(m.resTreatTypeDet)}</td>
                                  <td>{decodeNhis(m.resPrescribeDrugName)}</td>
                                  <td>{decodeNhis(m.resPrescribeDrugEffect)}</td>
                                  <td>{m.resPrescribeDays ?? ''}</td>
                                  <td>{decodeNhis(m.resFormula)}</td>
                                  <td>{decodeNhis(m.resBrand)}</td>
                                  <td>{decodeNhis(m.resCategorize)}</td>
                                </tr>
                              ))}
                            </tbody>
                          </table>
                        </div>
                      )}
                    </div>
                  ))}
                </div>
              )}
            </div>
          </>
        )}
      </div>
    </div>
  );
}
