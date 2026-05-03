import { Document } from '@react-pdf/renderer';
import { registerFonts } from './fonts';
import Cover, { type ReportMeta } from './Cover';
import IntroPage from './IntroPage';
import RiskGuidePage from './RiskGuidePage';
import IndexCover from './IndexCover';
import HoldingsSummary from './HoldingsSummary';
import OnePageCoverage from './OnePageCoverage';
import ContractDetailPage from './ContractDetailPage';
import HoldingsAppendix from './HoldingsAppendix';
import { isHoldingDisplayed } from './mapper';
import type { InsurageReport } from '../../../types/insurage';

registerFonts();

export interface ReportProps {
  report: InsurageReport;
}

export default function Report({ report }: ReportProps) {
  const { customer, insurance } = report;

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

  // 보험현황 분석 페이지: 정상 매월/일시납 정액 (자동차는 보장분석 대상 외)
  // 계약년월 오래된 순 — 보유계약 리스트와 동일 정렬 유지
  const detailContracts = insurance.contracts
    .filter(isHoldingDisplayed)
    .sort((a, b) => (a.startDate ?? '').localeCompare(b.startDate ?? ''));

  return (
    <Document
      title={`${customer.name} 보장분석 리포트`}
      author="MEGALIFE"
      creator="MEGALIFE ROOT"
      producer="MEGALIFE ROOT"
    >
      <Cover meta={meta} />
      <IntroPage />
      <RiskGuidePage />
      <IndexCover
        index={1}
        titleKo="보유계약 리스트"
        titleEn="List of holding contracts"
      />
      <HoldingsSummary customer={customer} report={report} />
      <OnePageCoverage contracts={insurance.contracts} />
      {detailContracts.map((c, i) => (
        <ContractDetailPage
          key={`${c.policyNumber ?? c.insuranceName ?? i}`}
          customer={customer}
          contract={c}
        />
      ))}
      <HoldingsAppendix />
      {/* TODO: INDEX2 생체나이 / INDEX3 종합 / INDEX4 질병 / INDEX5 암 / INDEX6 부록 */}
    </Document>
  );
}
