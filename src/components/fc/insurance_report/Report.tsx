import { Document } from '@react-pdf/renderer';
import { registerFonts } from './fonts';
import Cover, { type ReportMeta } from './Cover';
import IntroPage from './IntroPage';
import RiskGuidePage from './RiskGuidePage';
import ContentsPage from './ContentsPage';
import IndexCover from './IndexCover';
import HoldingsSummary from './HoldingsSummary';
import OnePageCoverage from './OnePageCoverage';
import ContractDetailPage from './ContractDetailPage';
import PaymentHistoryPage from './PaymentHistoryPage';
import HoldingsAppendix from './HoldingsAppendix';
import BioAgePage from './BioAgePage';
import HealthAnalysisPage from './HealthAnalysisPage';
import TreatmentPage from './TreatmentPage';
import IndexOverallDisease from './IndexOverallDisease';
import IndexOverallCancer from './IndexOverallCancer';
import IndexOverallMedical from './IndexOverallMedical';
import IndexOverallRetirement from './IndexOverallRetirement';
import DiseasePage from './DiseasePage';
import CancerPage from './CancerPage';
import RecommendedProductsPage from './RecommendedProductsPage';
import SajuPage from './SajuPage';
import SajuTojeongPage from './SajuTojeongPage';
import SajuIdiomsPage from './SajuIdiomsPage';
import { AppendixStatsAndAnticancer, AppendixAdvancedAndActualLoss } from './IndexAppendix';
import SurveySummaryPage from './SurveySummaryPage';
import PersonalityAnalysisPage from './PersonalityAnalysisPage';
import FamilyAnalysisPage from './FamilyAnalysisPage';
import FinanceCoachingPage from './FinanceCoachingPage';
import CareerAnalysisPage from './CareerAnalysisPage';
import KeyConcernCoachingPage from './KeyConcernCoachingPage';
import RecommendedProductsFcPage from './RecommendedProductsFcPage';
import { DISEASE_DETAILS } from './disease-data';
import { CANCER_DETAILS } from './cancer-data';
import { isHoldingDisplayed, isContractForCustomer } from './mapper';
import type { DiseaseRiskItem, CancerRiskItem, InsuranceReport, DiseaseRisks, CancerRisks } from '../../../types/insurance_report';

registerFonts();

/**
 * 보고서에 포함할 굵직한 항목 키 — PlannerInsuranceReport 의 "출력 항목 설정" 패널과 1:1.
 * 표지/소개/위험도 가이드/목차는 항상 포함 (토글 X).
 */
export type ReportSectionKey =
  | 'holdings'      // 보유계약 리스트
  | 'treatment'     // 진료 및 투약 내역
  | 'bioAge'        // 생체나이
  // ── advanced (사전 설문 응답 + AI 분석, survey 없으면 자동 제외) ──
  | 'surveySummary'        // 설문 응답 요약
  | 'financeCoaching'      // 재무·자산 코칭
  | 'careerAnalysis'       // 직업·커리어 분석
  | 'personalityAnalysis'  // 성향·가치관 분석
  | 'familyAnalysis'       // 가족·관계 분석
  // ────────────────────────────────────────────────────
  | 'overall'       // 종합 분석
  | 'health'        // 건강분석 (정밀 검진)
  | 'diseaseRisk'   // 질병 위험도
  | 'cancerRisk'    // 암 위험도
  | 'recommended'   // 추천 상품
  | 'recommendedFc'        // 추천 상품 (FC 전용, 기본 OFF)
  | 'keyConcernCoaching'   // 핵심 고민 & AI 코칭 (advanced)
  | 'saju'          // 사주풀이
  | 'appendix';     // 부록

export const ALL_SECTION_KEYS: ReportSectionKey[] = [
  'holdings',
  'treatment',
  'bioAge',
  'surveySummary',
  'financeCoaching',
  'careerAnalysis',
  'personalityAnalysis',
  'familyAnalysis',
  'overall',
  'health',
  'diseaseRisk',
  'cancerRisk',
  'recommended',
  'recommendedFc',
  'keyConcernCoaching',
  'saju',
  'appendix',
];

export interface ReportProps {
  report: InsuranceReport;
  /** 활성화된 INDEX 섹션 집합. 미지정 시 전체 포함. */
  enabledSections?: ReadonlySet<ReportSectionKey> | ReportSectionKey[];
}

/** 각 INDEX 섹션의 목차 라벨 (한글/영문) — ContentsPage 및 IndexCover 공통 사용 */
const SECTION_LABELS: Record<ReportSectionKey, { ko: string; en: string }> = {
  holdings:             { ko: '보유계약 리스트',             en: 'List of holding contracts' },
  treatment:            { ko: '진료 및 투약 내역',           en: 'Treatment & Medication History' },
  bioAge:               { ko: '생체나이 분석',               en: 'Biological Age Analysis' },
  surveySummary:        { ko: '설문 응답 요약',              en: 'Mentoring Survey Summary' },
  financeCoaching:      { ko: '재무·자산 코칭',              en: 'Financial Coaching' },
  careerAnalysis:       { ko: '직업·커리어 분석',            en: 'Career & Occupational Risk Analysis' },
  personalityAnalysis:  { ko: '성향·가치관 분석',            en: 'Personality & Values' },
  familyAnalysis:       { ko: '가족·관계 분석',              en: 'Family & Dependent Analysis' },
  overall:              { ko: '종합 분석',                   en: 'Overall Analysis' },
  health:               { ko: '건강분석',                    en: 'Health Analysis' },
  diseaseRisk:          { ko: '질병 위험도 & 보험 보장 분석', en: 'Disease Risk & Insurance Coverage' },
  cancerRisk:           { ko: '암 위험도 & 보험 보장 분석',   en: 'Cancer Risk & Insurance Coverage' },
  recommended:          { ko: '이번달 추천 상품',             en: 'Monthly Recommended Products' },
  recommendedFc:        { ko: '이번달 추천 상품 (FC 전용)',    en: 'Recommended Products (Agent only)' },
  keyConcernCoaching:   { ko: '핵심 고민 & AI 코칭',          en: 'Core Concern & AI Coaching' },
  saju:                 { ko: '사주풀이',                     en: 'Saju Reading' },
  appendix:             { ko: '부록',                         en: 'Appendix' },
};

/** 고급 분석 전용 6개 키 — survey 없거나 analysisLevel 이 advanced 가 아니면 자동 제외. */
const ADVANCED_ONLY_KEYS: ReadonlySet<ReportSectionKey> = new Set([
  'surveySummary', 'financeCoaching', 'careerAnalysis',
  'personalityAnalysis', 'familyAnalysis', 'keyConcernCoaching',
]);

export default function Report({ report, enabledSections }: ReportProps) {
  const { customer, insurance, estimates } = report;
  const enabledRaw: ReadonlySet<ReportSectionKey> = enabledSections
    ? (enabledSections instanceof Set ? enabledSections : new Set(enabledSections))
    : new Set(ALL_SECTION_KEYS);

  // 데이터-주도 자동 생략 — 토글이 ON 이어도 데이터가 비면 섹션·목차·INDEX 슬롯에서 제외.
  // 새 섹션 추가 시 자체 데이터 가용 여부를 여기에 같이 등록할 것.
  const isAdvanced = report.analysisLevel === 'advanced' && !!report.survey;
  const sectionAvailable = (k: ReportSectionKey): boolean => {
    if (k === 'treatment') return !!(report.treatments && report.treatments.length > 0);
    if (ADVANCED_ONLY_KEYS.has(k)) return isAdvanced;
    return true;
  };

  // 활성 순서대로 동적 INDEX 번호 재배정 (목차 + 각 IndexCover 가 같은 번호를 보게).
  // 토글 OFF 거나 데이터 빈 섹션은 enabledOrdered 에서 제외 — idx / TOC / on() 모두 같은 진실 소스 참조.
  const enabledOrdered = ALL_SECTION_KEYS.filter((k) => enabledRaw.has(k) && sectionAvailable(k));
  const enabledFinal = new Set(enabledOrdered);
  const on = (k: ReportSectionKey) => enabledFinal.has(k);
  const idx = enabledOrdered.reduce<Record<string, number>>((acc, k, i) => {
    acc[k] = i + 1;
    return acc;
  }, {});
  const contentsSections = enabledOrdered.map((k) => SECTION_LABELS[k]);

  const meta: ReportMeta = {
    customerName: customer.name,
    gender: customer.gender ?? '-',
    age: customer.age != null ? `${customer.age}세` : '-',
    insuredAgeDate: customer.insuredAgeDate ?? '-',
    examDate: customer.examDate ?? '-',
    analysisDate: customer.analysisDate ?? '-',
    managerName: customer.managerName ?? '-',
    branchName: customer.branchName ?? '-',
  };

  const detailContracts = insurance.contracts
    .filter(isHoldingDisplayed)
    .filter((c) => isContractForCustomer(c, customer.name))
    .sort((a, b) => (a.startDate ?? '').localeCompare(b.startDate ?? ''));

  // 본인 명의 계약의 증권번호 — 청구내역 필터링용
  const customerPolicyNumbers = new Set(
    insurance.contracts
      .filter((c) => isContractForCustomer(c, customer.name))
      .map((c) => c.policyNumber)
      .filter((p): p is string => !!p),
  );
  const customerPayments = insurance.payments.filter(
    (p) => p.policyNumber && customerPolicyNumbers.has(p.policyNumber),
  );

  return (
    <Document
      title={`${customer.name} AI · 빅데이터 기반 복합융질 보장분석 리포트`}
      author="SBT"
      creator="SBT ROOT"
      producer="SBT ROOT"
    >
      {/* 표지 + 소개 + 위험도 가이드 */}
      <Cover meta={meta} isAdvanced={isAdvanced} />
      <IntroPage />
      <RiskGuidePage />

      {/* 목차 — 활성 섹션만 포함 */}
      <ContentsPage sections={contentsSections} />

      {/* 보유계약 리스트 */}
      {on('holdings') && (
        <>
          <IndexCover index={idx.holdings} titleKo="보유계약 리스트" titleEn="List of holding contracts" />
          <HoldingsSummary customer={customer} report={report} />
          <OnePageCoverage report={report} />
          {detailContracts.map((c, i) => (
            <ContractDetailPage
              key={`${c.policyNumber ?? c.insuranceName ?? i}`}
              customer={customer}
              contract={c}
            />
          ))}
          <HoldingsAppendix />
          <PaymentHistoryPage customer={customer} payments={customerPayments} />
        </>
      )}

      {/* 진료 및 투약 내역 — on() 이 이미 sectionAvailable 검사 포함 (데이터 빈 경우 자동 off) */}
      {on('treatment') && (
        <>
          <IndexCover
            index={idx.treatment}
            titleKo="진료 및 투약 내역"
            titleEn="Treatment & Medication History"
            footnoteHeading="진료 및 투약 안내"
            footnoteBody="국민건강보험공단에서 제공하는 최근 진료·처방 내역입니다. 진료 1회차(병원 방문) 단위로 묶어 표시하며, 같은 날 병원·약국 동선이 자연스럽게 함께 표기됩니다."
          />
          <TreatmentPage customer={customer} treatments={report.treatments ?? []} />
        </>
      )}

      {/* 생체나이 */}
      {on('bioAge') && (
        <>
          <IndexCover
            index={idx.bioAge}
            titleKo="생체나이 분석"
            titleEn="Biological Age Analysis"
            footnoteHeading="생체나이 측정 결과"
            footnoteBody="생체나이는 건강검진결과와 질병진단 및 약물치료 여부, 음주, 흡연, 운동습관, 진료 및 투약 일수를 종합적으로 분석한 건강 지표입니다. 주민등록나이보다 실제 건강과 노화 상태를 더욱 정확하게 반영하며, 동일 성·연령 군과 비교한 상대적인 건강상태를 '나이'로 표현합니다."
          />
          <BioAgePage report={report} />
        </>
      )}

      {/* ── 고급 분석 — 사전 설문 기반 5개 INDEX (Phase B 에서 본문 추가) ── */}

      {on('surveySummary') && (
        <>
          <IndexCover
            index={idx.surveySummary}
            titleKo="설문 응답 요약"
            titleEn="Mentoring Survey Summary"
            footnoteHeading="설문 응답 요약"
            footnoteBody="사전 설문지에서 받은 10문항 응답을 정리합니다. 이후 챕터의 코칭은 이 응답을 기반으로 작성됩니다."
          />
          <SurveySummaryPage data={estimates.advanced?.surveySummary} />
        </>
      )}

      {on('financeCoaching') && (
        <>
          <IndexCover
            index={idx.financeCoaching}
            titleKo="재무·자산 코칭"
            titleEn="Financial Coaching"
            footnoteHeading="재무·자산 코칭"
            footnoteBody="가구 현금흐름과 자산 구성, 노후 시뮬레이션을 종합 분석합니다."
          />
          <FinanceCoachingPage data={estimates.advanced?.finance} />
        </>
      )}

      {on('careerAnalysis') && (
        <>
          <IndexCover
            index={idx.careerAnalysis}
            titleKo="직업·커리어 분석"
            titleEn="Career & Occupational Risk Analysis"
            footnoteHeading="직업·커리어 분석"
            footnoteBody="현재 직업의 건강·소득 리스크와 커리어 시나리오별 보장 시사점을 분석합니다."
          />
          <CareerAnalysisPage data={estimates.advanced?.career} />
        </>
      )}

      {on('personalityAnalysis') && (
        <>
          <IndexCover
            index={idx.personalityAnalysis}
            titleKo="성향·가치관 분석"
            titleEn="Personality & Values"
            footnoteHeading="성향·가치관 분석"
            footnoteBody="설문 Q2 응답을 기반으로 한 의사결정 스타일 분석입니다. 본 보고서의 어조와 코칭 방식이 이 결과를 따릅니다."
          />
          <PersonalityAnalysisPage data={estimates.advanced?.personality} />
        </>
      )}

      {on('familyAnalysis') && (
        <>
          <IndexCover
            index={idx.familyAnalysis}
            titleKo="가족·관계 분석"
            titleEn="Family & Dependent Analysis"
            footnoteHeading="가족·관계 분석"
            footnoteBody="가족 구성원별 상태, 부양 책임, 보장 시사점을 정리합니다."
          />
          <FamilyAnalysisPage data={estimates.advanced?.family} />
        </>
      )}

      {/* 종합 분석 */}
      {on('overall') && (
        <>
          <IndexCover
            index={idx.overall}
            titleKo="종합 분석"
            titleEn="Overall Analysis"
            footnoteHeading="종합분석"
            footnoteBody="질병, 암, 의료비, 노후, 사망 구분에 따른 보험보장분석을 제공합니다."
          />
          <IndexOverallDisease report={report} />
          <IndexOverallCancer report={report} />
          <IndexOverallMedical report={report} />
          <IndexOverallRetirement report={report} />
        </>
      )}

      {/* 건강분석 (정밀 검진 추천) */}
      {on('health') && (
        <>
          <IndexCover
            index={idx.health}
            titleKo="건강분석"
            titleEn="Health Analysis"
            footnoteHeading="정밀 검진 추천"
            footnoteBody="국가암검진사업·대한심장학회 등 한국 표준 가이드라인을 기반으로, 본인의 위험도 등급에 따라 권장 검사·주기·우선순위를 자동 산출합니다. 정확한 검진 일정은 의료진과 상담 후 결정해 주세요."
          />
          <HealthAnalysisPage customer={customer} report={report} />
        </>
      )}

      {/* 질병 위험도 9종 */}
      {on('diseaseRisk') && (
        <>
          <IndexCover
            index={idx.diseaseRisk}
            titleKo="질병 위험도 & 보험 보장 분석"
            titleEn="Disease Risk & Insurance Coverage"
          />
          {DISEASE_DETAILS.map(({ riskKey, detail }) => (
            <DiseasePage
              key={detail.key}
              report={report}
              detail={detail}
              risk={getDiseaseRisk(estimates.diseaseRisks, riskKey)}
            />
          ))}
        </>
      )}

      {/* 암 위험도 10종 */}
      {on('cancerRisk') && (
        <>
          <IndexCover
            index={idx.cancerRisk}
            titleKo="암 위험도 & 보험 보장 분석"
            titleEn="Cancer Risk & Insurance Coverage"
          />
          {CANCER_DETAILS.map(({ riskKey, detail }) => (
            <CancerPage
              key={detail.key}
              report={report}
              detail={detail}
              risk={getCancerRisk(estimates.cancerRisks, riskKey)}
            />
          ))}
        </>
      )}

      {/* 이번달 추천 상품 */}
      {on('recommended') && (
        <>
          <IndexCover
            index={idx.recommended}
            titleKo="이번달 추천 상품"
            titleEn="Monthly Recommended Products"
            footnoteHeading="추천 안내"
            footnoteBody="고객님의 보장 분석 결과(부족 담보)와 위험도 등급을 기반으로 선별한 이번달 추천 상품입니다. 실제 가입 시 보험료·면책 조건은 의향서 발행 시점의 약관에 따릅니다."
          />
          <RecommendedProductsPage customer={customer} report={report} />
        </>
      )}

      {/* 이번달 추천 상품 (FC 전용) — 기본 OFF. 시책·수수료 포함으로 고객 노출 금지 */}
      {on('recommendedFc') && (
        <>
          <IndexCover
            index={idx.recommendedFc}
            titleKo="이번달 추천 상품 (FC 전용)"
            titleEn="Recommended Products (Agent only)"
            footnoteHeading="설계사 전용 안내"
            footnoteBody="본 페이지는 시책·수수료 등 설계사 지급 내역을 포함합니다. 고객 보고서에는 절대 포함하지 않습니다."
          />
          <RecommendedProductsFcPage />
        </>
      )}

      {/* 핵심 고민 & AI 코칭 — 사주 직전 */}
      {on('keyConcernCoaching') && (
        <>
          <IndexCover
            index={idx.keyConcernCoaching}
            titleKo="핵심 고민 & AI 코칭"
            titleEn="Core Concern & AI Coaching"
            footnoteHeading="핵심 고민 진단"
            footnoteBody="설문 Q10 답변과 그 외 응답을 기반으로 한 의사결정 피로 진단과 단계별 로드맵, 생애 타임라인 코칭을 제공합니다."
          />
          <KeyConcernCoachingPage data={estimates.advanced?.coreConcern} />
        </>
      )}

      {/* 사주풀이 — ① 종합운세 (2페이지) + ④ 오행 100분위 (1페이지) */}
      {on('saju') && (
        <>
          <IndexCover
            index={idx.saju}
            titleKo="사주풀이"
            titleEn="Saju Reading"
            footnoteHeading="사주풀이 안내"
            footnoteBody="생년월일을 기반으로 한 한 해 운세 분석입니다. 종합·건강·재물·인간관계 운을 참고용으로 제공하며, 의학·재무적 결정의 근거가 될 수 없습니다."
          />
          <SajuPage customer={customer} saju={estimates.saju} />
          <SajuTojeongPage customer={customer} saju={estimates.saju} />
          <SajuIdiomsPage customer={customer} saju={estimates.saju} />
        </>
      )}

      {/* 부록 */}
      {on('appendix') && (
        <>
          <IndexCover
            index={idx.appendix}
            titleKo="부록"
            titleEn="Appendix"
          />
          <AppendixStatsAndAnticancer />
          <AppendixAdvancedAndActualLoss />
        </>
      )}
    </Document>
  );
}

function getDiseaseRisk(risks: DiseaseRisks | undefined, key: string): DiseaseRiskItem | undefined {
  if (!risks) return undefined;
  return (risks as Record<string, DiseaseRiskItem | undefined>)[key];
}

function getCancerRisk(risks: CancerRisks | undefined, key: string): CancerRiskItem | undefined {
  if (!risks) return undefined;
  return (risks as Record<string, CancerRiskItem | undefined>)[key];
}
