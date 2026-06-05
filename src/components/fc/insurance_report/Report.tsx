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
import { AppendixStatsAndAnticancer, AppendixAdvancedAndActualLoss } from './IndexAppendix';
import { DISEASE_DETAILS } from './disease-data';
import { CANCER_DETAILS } from './cancer-data';
import { isHoldingDisplayed, isContractForCustomer } from './mapper';
import type { DiseaseRiskItem, CancerRiskItem, InsuranceReport, DiseaseRisks, CancerRisks } from '../../../types/insurance_report';

registerFonts();

export interface ReportProps {
  report: InsuranceReport;
}

export default function Report({ report }: ReportProps) {
  const { customer, insurance, estimates } = report;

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
      <Cover meta={meta} />
      <IntroPage />
      <RiskGuidePage />

      {/* 목차 */}
      <ContentsPage />

      {/* INDEX1 — 보유계약 리스트 */}
      <IndexCover index={1} titleKo="보유계약 리스트" titleEn="List of holding contracts" />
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

      {/* INDEX2 — 생체나이 */}
      <IndexCover
        index={2}
        titleKo="생체나이 분석"
        titleEn="Biological Age Analysis"
        footnoteHeading="생체나이 측정 결과"
        footnoteBody="생체나이는 건강검진결과와 질병진단 및 약물치료 여부, 음주, 흡연, 운동습관, 진료 및 투약 일수를 종합적으로 분석한 건강 지표입니다. 주민등록나이보다 실제 건강과 노화 상태를 더욱 정확하게 반영하며, 동일 성·연령 군과 비교한 상대적인 건강상태를 '나이'로 표현합니다."
      />
      <BioAgePage report={report} />

      {/* INDEX3 — 종합 분석 */}
      <IndexCover
        index={3}
        titleKo="종합 분석"
        titleEn="Overall Analysis"
        footnoteHeading="종합분석"
        footnoteBody="질병, 암, 의료비, 노후, 사망 구분에 따른 보험보장분석을 제공합니다."
      />
      <IndexOverallDisease report={report} />
      <IndexOverallCancer report={report} />
      <IndexOverallMedical report={report} />
      <IndexOverallRetirement report={report} />

      {/* INDEX4 — 건강분석 (정밀 검진 추천) */}
      <IndexCover
        index={4}
        titleKo="건강분석"
        titleEn="Health Analysis"
        footnoteHeading="정밀 검진 추천"
        footnoteBody="국가암검진사업·대한심장학회 등 한국 표준 가이드라인을 기반으로, 본인의 위험도 등급에 따라 권장 검사·주기·우선순위를 자동 산출합니다. 정확한 검진 일정은 의료진과 상담 후 결정해 주세요."
      />
      <HealthAnalysisPage customer={customer} report={report} />
      {report.treatments && report.treatments.length > 0 && (
        <TreatmentPage customer={customer} treatments={report.treatments} />
      )}

      {/* INDEX5 — 질병 위험도 9종 */}
      <IndexCover
        index={5}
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

      {/* INDEX6 — 암 위험도 10종 */}
      <IndexCover
        index={6}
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

      {/* INDEX7 — 이번달 추천 상품 */}
      <IndexCover
        index={7}
        titleKo="이번달 추천 상품"
        titleEn="Monthly Recommended Products"
        footnoteHeading="추천 안내"
        footnoteBody="고객님의 보장 분석 결과(부족 담보)와 위험도 등급을 기반으로 선별한 이번달 추천 상품입니다. 실제 가입 시 보험료·면책 조건은 의향서 발행 시점의 약관에 따릅니다."
      />
      <RecommendedProductsPage customer={customer} report={report} />

      {/* INDEX8 — 사주풀이 */}
      <IndexCover
        index={8}
        titleKo="사주풀이"
        titleEn="Saju Reading"
        footnoteHeading="사주풀이 안내"
        footnoteBody="생년월일을 기반으로 한 한 해 운세 분석입니다. 종합·건강·재물·인간관계 운을 참고용으로 제공하며, 의학·재무적 결정의 근거가 될 수 없습니다."
      />
      <SajuPage customer={customer} saju={estimates.saju} />

      {/* INDEX9 — 부록 */}
      <IndexCover
        index={9}
        titleKo="부록"
        titleEn="Appendix"
      />
      <AppendixStatsAndAnticancer />
      <AppendixAdvancedAndActualLoss />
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
