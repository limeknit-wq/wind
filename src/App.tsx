import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import MainLayout from './components/layout/MainLayout';

// ── 0. My메가 > 마이페이지 ──
import MyInfo from './pages/0_my-mega/0_my-page/MyInfo';
import Schedule from './pages/0_my-mega/0_my-page/Schedule';
import Attendance from './pages/0_my-mega/0_my-page/Attendance';
import CommissionPersonal from './pages/0_my-mega/0_my-page/CommissionPersonal';
import CommissionUnit from './pages/0_my-mega/0_my-page/CommissionUnit';
import Certificate from './pages/0_my-mega/0_my-page/Certificate';
import FcIncome from './pages/0_my-mega/0_my-page/FcIncome';

// My메가 > 내근사원
import LeaveRequest from './pages/0_my-mega/1_office-staff/LeaveRequest';
import Salary from './pages/0_my-mega/1_office-staff/Salary';

// ── 1. 커뮤니티 ──
// 사업단장
import BuHeadBoard from './pages/1_community/0_bu-head/BuHeadBoard';
// 수수료
import CommFeeTransferFund from './pages/1_community/1_comm-fee/TransferFund';
import CommFeeRegulation from './pages/1_community/1_comm-fee/Regulation';
import ProductPerformance from './pages/1_community/1_comm-fee/ProductPerformance';
// 전사공지
import CompanyNotice from './pages/1_community/2_company-notice/Notice';
import CompanyContract from './pages/1_community/2_company-notice/Contract';
import CompanyCompliance from './pages/1_community/2_company-notice/Compliance';
import CompanyRegulation from './pages/1_community/2_company-notice/Regulation';
import CompanyEtc from './pages/1_community/2_company-notice/Etc';
import HrDocs from './pages/1_community/2_company-notice/HrDocs';
import InsuranceManual from './pages/1_community/2_company-notice/InsuranceManual';
// 상품(교육)
import HqProduct from './pages/1_community/3_product-edu/HqProduct';
import LifeInsurance from './pages/1_community/3_product-edu/LifeInsurance';
import NonLifeInsurance from './pages/1_community/3_product-edu/NonLifeInsurance';
import Video from './pages/1_community/3_product-edu/Video';
import NewSales from './pages/1_community/3_product-edu/NewSales';
import MarketingEdu from './pages/1_community/3_product-edu/MarketingEdu';
import InsuranceTax from './pages/1_community/3_product-edu/InsuranceTax';
import OldEduVideo from './pages/1_community/3_product-edu/OldEduVideo';
import OldProduct from './pages/1_community/3_product-edu/OldProduct';
// 업무연락
import WorkContactAppointmentStatus from './pages/1_community/4_work-contact/AppointmentStatus';
import WorkContactNotice from './pages/1_community/4_work-contact/Notice';
import WorkContactForms from './pages/1_community/4_work-contact/Forms';
import OfficeShare from './pages/1_community/4_work-contact/OfficeShare';
// 사업단게시판
import MetaRich from './pages/1_community/5_bu-board/MetaRich';
import MegaValue from './pages/1_community/5_bu-board/MegaValue';
import MegaFinance from './pages/1_community/5_bu-board/MegaFinance';
import MegaInshu from './pages/1_community/5_bu-board/MegaInshu';
import MiraeLife from './pages/1_community/5_bu-board/MiraeLife';
import MegaLife from './pages/1_community/5_bu-board/MegaLife';
import MegaDirect from './pages/1_community/5_bu-board/MegaDirect';
import MegaWealth from './pages/1_community/5_bu-board/MegaWealth';
import Woorinara from './pages/1_community/5_bu-board/Woorinara';
import InshuAsset from './pages/1_community/5_bu-board/InshuAsset';
import FinancePlaza from './pages/1_community/5_bu-board/FinancePlaza';
import GreenAsset from './pages/1_community/5_bu-board/GreenAsset';
import MegaSolomon from './pages/1_community/5_bu-board/MegaSolomon';
import MegaGwangju from './pages/1_community/5_bu-board/MegaGwangju';
import MegaF from './pages/1_community/5_bu-board/MegaF';
import MegaNsi from './pages/1_community/5_bu-board/MegaNsi';
// 본사게시판
import WorkBoard from './pages/1_community/6_hq-board/WorkBoard';
import HqRegulation from './pages/1_community/6_hq-board/HqRegulation';

// ── 2. 인사조직 ──
// 조직기본
import OrgCode from './pages/2_hr/0_org-basic/OrgCode';
import OrgStatus from './pages/2_hr/0_org-basic/OrgStatus';
import InsuranceBranchCode from './pages/2_hr/0_org-basic/InsuranceBranchCode';
import InsuranceBranchCodeHq from './pages/2_hr/0_org-basic/InsuranceBranchCodeHq';
import AssocBranchRequest from './pages/2_hr/0_org-basic/AssocBranchRequest';
import AssocBranchStatus from './pages/2_hr/0_org-basic/AssocBranchStatus';
import DutyContact from './pages/2_hr/0_org-basic/DutyContact';
// 지점자산(시설)관리
import BranchLease from './pages/2_hr/1_branch-asset/BranchLease';
import InsuranceItRequest from './pages/2_hr/1_branch-asset/InsuranceItRequest';
import BuItEquipment from './pages/2_hr/1_branch-asset/BuItEquipment';
// 신청서(후보자)
import CandidateRegister from './pages/2_hr/2_candidate/CandidateRegister';
import RejoinTransfer from './pages/2_hr/2_candidate/RejoinTransfer';
// 사원관리
import EmployeeInfoAdmin from './pages/2_hr/3_employee-mgmt/EmployeeInfoAdmin';
import EmployeeInfo from './pages/2_hr/3_employee-mgmt/EmployeeInfo';
import EmployeeStatus from './pages/2_hr/3_employee-mgmt/EmployeeStatus';
import BranchHeadcount from './pages/2_hr/3_employee-mgmt/BranchHeadcount';
import AgentCodeBu from './pages/2_hr/3_employee-mgmt/AgentCodeBu';
import AgentCodeInsurance from './pages/2_hr/3_employee-mgmt/AgentCodeInsurance';
import AgentCodeEmployee from './pages/2_hr/3_employee-mgmt/AgentCodeEmployee';
import ContinuingEdu from './pages/2_hr/3_employee-mgmt/ContinuingEdu';
// 보험사신청관리
import AppointmentBranch from './pages/2_hr/4_insurance-request/AppointmentBranch';
import AppointmentMgmt from './pages/2_hr/4_insurance-request/AppointmentMgmt';
import Dismissal from './pages/2_hr/4_insurance-request/Dismissal';
import TransferRequest from './pages/2_hr/4_insurance-request/Transfer';
import FcHrForm from './pages/2_hr/4_insurance-request/FcHrForm';
// 퇴사신청관리
import ResignationMgmt from './pages/2_hr/5_resignation/ResignationMgmt';
// 증명서발급관리
import CertificateIssue from './pages/2_hr/6_certificate-mgmt/CertificateIssue';
import FcIncomeList from './pages/2_hr/6_certificate-mgmt/FcIncomeList';
// 재정보증관리
import SeoulGuarantee from './pages/2_hr/7_financial-guarantee/SeoulGuarantee';
import GuaranteeHistory from './pages/2_hr/7_financial-guarantee/GuaranteeHistory';
import CourtDocs from './pages/2_hr/7_financial-guarantee/CourtDocs';
// 직원관리(내근)
import HqItEquipment from './pages/2_hr/8_office-staff-mgmt/HqItEquipment';
// 사업단업무지원
import CorpDocsRequest from './pages/2_hr/9_bu-support/CorpDocsRequest';
import SealLedger from './pages/2_hr/9_bu-support/SealLedger';
import BuPassword from './pages/2_hr/9_bu-support/BuPassword';

// ── 3. 계약관리 ──
// 계약관리(본사)
import NewContractClosing from './pages/3_contract/0_hq/NewContractClosing';
import ContractStatusHQ from './pages/3_contract/0_hq/ContractStatusHQ';
import NonMaintained from './pages/3_contract/0_hq/NonMaintained';
import CollectionContract from './pages/3_contract/0_hq/CollectionContract';
import ContractStatusOrg from './pages/3_contract/0_hq/ContractStatusOrg';
import RetentionConfirmed from './pages/3_contract/0_hq/RetentionConfirmed';
import RetentionHigh from './pages/3_contract/0_hq/RetentionHigh';
import DataUpload from './pages/3_contract/0_hq/DataUpload';
// 계약관리(사업단)
import ContractRegister from './pages/3_contract/1_business-unit/ContractRegister';
import ContractStatusBUOrg from './pages/3_contract/1_business-unit/ContractStatusBUOrg';
import SimpleContractRegister from './pages/3_contract/1_business-unit/SimpleContractRegister';
import ShareStatus from './pages/3_contract/1_business-unit/ShareStatus';
// 보험상품비교
import ConfirmationPrint from './pages/3_contract/2_insurance-compare/ConfirmationPrint';
// 수금이관 관리
import CollectionTransferInquiry from './pages/3_contract/3_collection-transfer/CollectionTransferInquiry';

// ── 4. 통계관리 ──
// 마감현황(본사DATA)
import DailyReportHq from './pages/4_stats/0_closing-hq/DailyReport';
import InsuranceRankHq from './pages/4_stats/0_closing-hq/InsuranceRank';
import PerformanceSummaryHq from './pages/4_stats/0_closing-hq/PerformanceSummary';
import InsuranceStatusHq from './pages/4_stats/0_closing-hq/InsuranceStatus';
import MonthlyPerformanceHq from './pages/4_stats/0_closing-hq/MonthlyPerformance';
import DeptRankHq from './pages/4_stats/0_closing-hq/DeptRank';
// 마감현황(사업단DATA)
import DailyReportBu from './pages/4_stats/1_closing-bu/DailyReport';
import InsuranceRankBu from './pages/4_stats/1_closing-bu/InsuranceRank';
import PerformanceSummaryBu from './pages/4_stats/1_closing-bu/PerformanceSummary';
import InsuranceStatusBu from './pages/4_stats/1_closing-bu/InsuranceStatus';
import MonthlyPerformanceBu from './pages/4_stats/1_closing-bu/MonthlyPerformance';
import DeptRankBu from './pages/4_stats/1_closing-bu/DeptRank';

// ── 5. 수수료 ──
// 수입수수료 등록
import TransferFundStatement from './pages/5_commission/0_income/TransferFundStatement';
// 지급수수료정산
import PaymentByPolicy from './pages/5_commission/1_payment/ByPolicy';
import PaymentByAgent from './pages/5_commission/1_payment/ByAgent';
import PaymentDetailStd from './pages/5_commission/1_payment/DetailStd';
import PaymentAgentStatus from './pages/5_commission/1_payment/AgentStatus';
import CommissionListStd from './pages/5_commission/1_payment/ListStd';
import CommissionListCollection from './pages/5_commission/1_payment/ListCollection';
// 적립금 미환수
import ReserveMgmt from './pages/5_commission/2_reserve/ReserveMgmt';
import Unreturned from './pages/5_commission/2_reserve/Unreturned';
import RiskDeposit from './pages/5_commission/2_reserve/RiskDeposit';
import RiskDepositBalance from './pages/5_commission/2_reserve/RiskDepositBalance';
// 예외처리
import ExceptionIncomePayment from './pages/5_commission/3_exception/IncomePayment';
// 수당명세서
import AllowanceOrg from './pages/5_commission/4_allowance/AllowanceOrg';
import AllowancePersonal from './pages/5_commission/4_allowance/AllowancePersonal';
import AllowanceBu from './pages/5_commission/4_allowance/AllowanceBu';
import AllowanceBuPeriod from './pages/5_commission/4_allowance/AllowanceBuPeriod';

// ── 6. 경리회계 ──
// 입출금관리
import FcAccountTransfer from './pages/6_accounting/0_deposit-withdrawal/FcAccountTransfer';
import HoldPerson from './pages/6_accounting/0_deposit-withdrawal/HoldPerson';
// 사업단 회계
import CashReport from './pages/6_accounting/1_bu-accounting/CashReport';
import CashReportEtc from './pages/6_accounting/1_bu-accounting/CashReportEtc';
import TaxInvoice from './pages/6_accounting/1_bu-accounting/TaxInvoice';
import BuProfitLoss from './pages/6_accounting/1_bu-accounting/BuProfitLoss';

// ── 7. 준법감시 ──
// 준법게시판
import ComplianceMgmtBoard from './pages/7_compliance/0_board/MgmtBoard';
import RegulationMgmt from './pages/7_compliance/0_board/RegulationMgmt';
import ComplianceForms from './pages/7_compliance/0_board/ComplianceForms';
// 교육운영관리
import CourseCompletion from './pages/7_compliance/1_edu/CourseCompletion';
import CompleteSalesTarget from './pages/7_compliance/1_edu/CompleteSalesTarget';
// 민원관리
import ComplaintMgmt from './pages/7_compliance/2_complaint/ComplaintMgmt';
import InsuranceVoc from './pages/7_compliance/2_complaint/InsuranceVoc';
// 불완전판매관리
import IncompleteSalesMgmt from './pages/7_compliance/3_incomplete-sales/IncompleteSalesMgmt';
import IncompleteSalesStats from './pages/7_compliance/3_incomplete-sales/IncompleteSalesStats';
// 상시감시보고
import RealtimeReport from './pages/7_compliance/4_realtime-monitoring/RealtimeReport';
// 집중관리
import HighAmountLapse from './pages/7_compliance/5_intensive/HighAmountLapse';
import WholeLifeMulti from './pages/7_compliance/5_intensive/WholeLifeMulti';
import InactiveAgent from './pages/7_compliance/5_intensive/InactiveAgent';
import DuplicateContract from './pages/7_compliance/5_intensive/DuplicateContract';
// 모니터링
import MonthEndConcentrated from './pages/7_compliance/6_monitoring/MonthEndConcentrated';
import RecruiterCollectorDiff from './pages/7_compliance/6_monitoring/RecruiterCollectorDiff';
import MultiContractAgent from './pages/7_compliance/6_monitoring/MultiContractAgent';
import SelfContract from './pages/7_compliance/6_monitoring/SelfContract';
import RetentionDetail from './pages/7_compliance/6_monitoring/RetentionDetail';
import OverdueRate from './pages/7_compliance/6_monitoring/OverdueRate';
// 관심계약 및 인사유의자관리
import InterestContract from './pages/7_compliance/7_interest-hr/InterestContract';
import HrCautionPerson from './pages/7_compliance/7_interest-hr/HrCautionPerson';
// 자체점검관리
import WrittenStats from './pages/7_compliance/8_self-inspection/WrittenStats';
// 현장점검이력
import FieldInspectionHistory from './pages/7_compliance/9_field-inspection/FieldInspectionHistory';
import FieldInspectionStats from './pages/7_compliance/9_field-inspection/FieldInspectionStats';
// 제재현황
import MegaSanction from './pages/7_compliance/10_sanction/MegaSanction';
import InstitutionSanction from './pages/7_compliance/10_sanction/InstitutionSanction';
// Risk Report
import RealtimeIndicator from './pages/7_compliance/11_risk-report/RealtimeIndicator';
// 정기보고서
import InsuranceAgencyStatus from './pages/7_compliance/12_periodic-report/InsuranceAgencyStatus';
import BranchCommissionStatus from './pages/7_compliance/12_periodic-report/BranchCommissionStatus';
import NewContractLife from './pages/7_compliance/12_periodic-report/NewContractLife';
import NewContractNonlife from './pages/7_compliance/12_periodic-report/NewContractNonlife';
import AssocBranchPerformance from './pages/7_compliance/12_periodic-report/AssocBranchPerformance';
import AgentRetention13 from './pages/7_compliance/12_periodic-report/AgentRetention13';
import AgentActivityRate from './pages/7_compliance/12_periodic-report/AgentActivityRate';
import InternalControlCheck from './pages/7_compliance/12_periodic-report/InternalControlCheck';
import SelfActionResult from './pages/7_compliance/12_periodic-report/SelfActionResult';
import AgentMandatoryEdu from './pages/7_compliance/12_periodic-report/AgentMandatoryEdu';
// 리스크관리(RMS)
import RmsDataUpload from './pages/7_compliance/13_rms/DataUpload';
import RmsResult from './pages/7_compliance/13_rms/Result';
import RmsWeight from './pages/7_compliance/13_rms/Weight';
import RmsBuDistribution from './pages/7_compliance/13_rms/BuDistribution';
import RmsOrgResidualRisk from './pages/7_compliance/13_rms/OrgResidualRisk';

// ── 8. 자동차 ──
// 자동차
import AutoContractRegister from './pages/8_auto/0_contract/AutoContractRegister';
import AutoContractStatus from './pages/8_auto/0_contract/AutoContractStatus';
import ExpiryList from './pages/8_auto/0_contract/ExpiryList';
import PaymentEndorsement from './pages/8_auto/0_contract/PaymentEndorsement';
// 비교견적
import CompareRegister from './pages/8_auto/1_compare/CompareRegister';
import CompareStatus from './pages/8_auto/1_compare/CompareStatus';
// 자동차게시판
import AutoNotice from './pages/8_auto/2_board/AutoNotice';
import CompareVerification from './pages/8_auto/2_board/CompareVerification';
// 기초자료
import BasicDataList from './pages/8_auto/3_basic-data/BasicDataList';

// ── 9. 본사업무 ──
import HqWorkGeneral from './pages/9_hq-work/0_main/General';
import PopupMgmt from './pages/9_hq-work/1_system/PopupMgmt';
import TestMenu from './pages/9_hq-work/1_system/TestMenu';

function HomePage() {
  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', height: '100%', color: '#999' }}>
      <div style={{ textAlign: 'center' }}>
        <div style={{ fontSize: '48px', marginBottom: '16px', fontWeight: 700, color: '#2c3e6b', letterSpacing: '4px' }}>MEGA</div>
        <div style={{ fontSize: '14px', color: '#888' }}>Member of Excellent General Agency</div>
        <div style={{ fontSize: '12px', color: '#aaa', marginTop: '8px' }}>좌측 메뉴에서 원하는 항목을 선택하세요.</div>
      </div>
    </div>
  );
}

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route element={<MainLayout />}>
          <Route path="/" element={<HomePage />} />

          {/* ── 0. My메가 > 마이페이지 ── */}
          <Route path="/my-mega/my-page/my-info" element={<MyInfo />} />
          <Route path="/my-mega/my-page/schedule" element={<Schedule />} />
          <Route path="/my-mega/my-page/attendance" element={<Attendance />} />
          <Route path="/my-mega/my-page/commission-personal" element={<CommissionPersonal />} />
          <Route path="/my-mega/my-page/commission-unit" element={<CommissionUnit />} />
          <Route path="/my-mega/my-page/certificate" element={<Certificate />} />
          <Route path="/my-mega/my-page/fc-income" element={<FcIncome />} />
          {/* My메가 > 내근사원 */}
          <Route path="/my-mega/office-staff/leave-request" element={<LeaveRequest />} />
          <Route path="/my-mega/office-staff/salary" element={<Salary />} />

          {/* ── 1. 커뮤니티 ── */}
          {/* 사업단장 */}
          <Route path="/community/bu-head/board" element={<BuHeadBoard />} />
          {/* 수수료 */}
          <Route path="/community/comm-fee/transfer-fund" element={<CommFeeTransferFund />} />
          <Route path="/community/comm-fee/regulation" element={<CommFeeRegulation />} />
          <Route path="/community/comm-fee/product-performance" element={<ProductPerformance />} />
          {/* 전사공지 */}
          <Route path="/community/company-notice/notice" element={<CompanyNotice />} />
          <Route path="/community/company-notice/contract" element={<CompanyContract />} />
          <Route path="/community/company-notice/compliance" element={<CompanyCompliance />} />
          <Route path="/community/company-notice/regulation" element={<CompanyRegulation />} />
          <Route path="/community/company-notice/etc" element={<CompanyEtc />} />
          <Route path="/community/company-notice/hr-docs" element={<HrDocs />} />
          <Route path="/community/company-notice/insurance-manual" element={<InsuranceManual />} />
          {/* 상품(교육) */}
          <Route path="/community/product-edu/hq-product" element={<HqProduct />} />
          <Route path="/community/product-edu/life-insurance" element={<LifeInsurance />} />
          <Route path="/community/product-edu/non-life-insurance" element={<NonLifeInsurance />} />
          <Route path="/community/product-edu/video" element={<Video />} />
          <Route path="/community/product-edu/new-sales" element={<NewSales />} />
          <Route path="/community/product-edu/marketing-edu" element={<MarketingEdu />} />
          <Route path="/community/product-edu/insurance-tax" element={<InsuranceTax />} />
          <Route path="/community/product-edu/old-edu-video" element={<OldEduVideo />} />
          <Route path="/community/product-edu/old-product" element={<OldProduct />} />
          {/* 업무연락 */}
          <Route path="/community/work-contact/appointment-status" element={<WorkContactAppointmentStatus />} />
          <Route path="/community/work-contact/notice" element={<WorkContactNotice />} />
          <Route path="/community/work-contact/forms" element={<WorkContactForms />} />
          <Route path="/community/work-contact/office-share" element={<OfficeShare />} />
          {/* 사업단게시판 */}
          <Route path="/community/bu-board/meta-rich" element={<MetaRich />} />
          <Route path="/community/bu-board/mega-value" element={<MegaValue />} />
          <Route path="/community/bu-board/mega-finance" element={<MegaFinance />} />
          <Route path="/community/bu-board/mega-inshu" element={<MegaInshu />} />
          <Route path="/community/bu-board/mirae-life" element={<MiraeLife />} />
          <Route path="/community/bu-board/mega-life" element={<MegaLife />} />
          <Route path="/community/bu-board/mega-direct" element={<MegaDirect />} />
          <Route path="/community/bu-board/mega-wealth" element={<MegaWealth />} />
          <Route path="/community/bu-board/woorinara" element={<Woorinara />} />
          <Route path="/community/bu-board/inshu-asset" element={<InshuAsset />} />
          <Route path="/community/bu-board/finance-plaza" element={<FinancePlaza />} />
          <Route path="/community/bu-board/green-asset" element={<GreenAsset />} />
          <Route path="/community/bu-board/mega-solomon" element={<MegaSolomon />} />
          <Route path="/community/bu-board/mega-gwangju" element={<MegaGwangju />} />
          <Route path="/community/bu-board/mega-f" element={<MegaF />} />
          <Route path="/community/bu-board/mega-nsi" element={<MegaNsi />} />
          {/* 본사게시판 */}
          <Route path="/community/hq-board/work-board" element={<WorkBoard />} />
          <Route path="/community/hq-board/hq-regulation" element={<HqRegulation />} />

          {/* ── 2. 인사조직 ── */}
          {/* 조직기본 */}
          <Route path="/hr/org-basic/org-code" element={<OrgCode />} />
          <Route path="/hr/org-basic/org-status" element={<OrgStatus />} />
          <Route path="/hr/org-basic/insurance-branch-code" element={<InsuranceBranchCode />} />
          <Route path="/hr/org-basic/insurance-branch-code-hq" element={<InsuranceBranchCodeHq />} />
          <Route path="/hr/org-basic/assoc-branch-request" element={<AssocBranchRequest />} />
          <Route path="/hr/org-basic/assoc-branch-status" element={<AssocBranchStatus />} />
          <Route path="/hr/org-basic/duty-contact" element={<DutyContact />} />
          {/* 지점자산(시설)관리 */}
          <Route path="/hr/branch-asset/branch-lease" element={<BranchLease />} />
          <Route path="/hr/branch-asset/insurance-it-request" element={<InsuranceItRequest />} />
          <Route path="/hr/branch-asset/bu-it-equipment" element={<BuItEquipment />} />
          {/* 신청서(후보자) */}
          <Route path="/hr/candidate/register" element={<CandidateRegister />} />
          <Route path="/hr/candidate/rejoin-transfer" element={<RejoinTransfer />} />
          {/* 사원관리 */}
          <Route path="/hr/employee-mgmt/info-admin" element={<EmployeeInfoAdmin />} />
          <Route path="/hr/employee-mgmt/info" element={<EmployeeInfo />} />
          <Route path="/hr/employee-mgmt/status" element={<EmployeeStatus />} />
          <Route path="/hr/employee-mgmt/branch-headcount" element={<BranchHeadcount />} />
          <Route path="/hr/employee-mgmt/agent-code-bu" element={<AgentCodeBu />} />
          <Route path="/hr/employee-mgmt/agent-code-insurance" element={<AgentCodeInsurance />} />
          <Route path="/hr/employee-mgmt/agent-code-employee" element={<AgentCodeEmployee />} />
          <Route path="/hr/employee-mgmt/continuing-edu" element={<ContinuingEdu />} />
          {/* 보험사신청관리 */}
          <Route path="/hr/insurance-request/appointment-branch" element={<AppointmentBranch />} />
          <Route path="/hr/insurance-request/appointment-mgmt" element={<AppointmentMgmt />} />
          <Route path="/hr/insurance-request/dismissal" element={<Dismissal />} />
          <Route path="/hr/insurance-request/transfer" element={<TransferRequest />} />
          <Route path="/hr/insurance-request/fc-hr-form" element={<FcHrForm />} />
          {/* 퇴사신청관리 */}
          <Route path="/hr/resignation/mgmt" element={<ResignationMgmt />} />
          {/* 증명서발급관리 */}
          <Route path="/hr/certificate-mgmt/issue" element={<CertificateIssue />} />
          <Route path="/hr/certificate-mgmt/fc-income-list" element={<FcIncomeList />} />
          {/* 재정보증관리 */}
          <Route path="/hr/financial-guarantee/seoul-guarantee" element={<SeoulGuarantee />} />
          <Route path="/hr/financial-guarantee/history" element={<GuaranteeHistory />} />
          <Route path="/hr/financial-guarantee/court-docs" element={<CourtDocs />} />
          {/* 직원관리(내근) */}
          <Route path="/hr/office-staff-mgmt/hq-it-equipment" element={<HqItEquipment />} />
          {/* 사업단업무지원 */}
          <Route path="/hr/bu-support/corp-docs-request" element={<CorpDocsRequest />} />
          <Route path="/hr/bu-support/seal-ledger" element={<SealLedger />} />
          <Route path="/hr/bu-support/bu-password" element={<BuPassword />} />

          {/* ── 3. 계약관리 ── */}
          {/* 계약관리(본사) */}
          <Route path="/contract/hq/new-contract-closing" element={<NewContractClosing />} />
          <Route path="/contract/hq/contract-status" element={<ContractStatusHQ />} />
          <Route path="/contract/hq/non-maintained" element={<NonMaintained />} />
          <Route path="/contract/hq/collection-contract" element={<CollectionContract />} />
          <Route path="/contract/hq/contract-status-org" element={<ContractStatusOrg />} />
          <Route path="/contract/hq/retention-confirmed" element={<RetentionConfirmed />} />
          <Route path="/contract/hq/retention-high" element={<RetentionHigh />} />
          <Route path="/contract/hq/data-upload" element={<DataUpload />} />
          {/* 계약관리(사업단) */}
          <Route path="/contract/business-unit/register" element={<ContractRegister />} />
          <Route path="/contract/business-unit/status-org" element={<ContractStatusBUOrg />} />
          <Route path="/contract/business-unit/simple-register" element={<SimpleContractRegister />} />
          <Route path="/contract/business-unit/share-status" element={<ShareStatus />} />
          {/* 보험상품비교 */}
          <Route path="/contract/insurance-compare/confirmation-print" element={<ConfirmationPrint />} />
          {/* 수금이관 관리 */}
          <Route path="/contract/collection-transfer/inquiry" element={<CollectionTransferInquiry />} />

          {/* ── 4. 통계관리 ── */}
          {/* 마감현황(본사DATA) */}
          <Route path="/stats/closing-hq/daily-report" element={<DailyReportHq />} />
          <Route path="/stats/closing-hq/insurance-rank" element={<InsuranceRankHq />} />
          <Route path="/stats/closing-hq/performance-summary" element={<PerformanceSummaryHq />} />
          <Route path="/stats/closing-hq/insurance-status" element={<InsuranceStatusHq />} />
          <Route path="/stats/closing-hq/monthly-performance" element={<MonthlyPerformanceHq />} />
          <Route path="/stats/closing-hq/dept-rank" element={<DeptRankHq />} />
          {/* 마감현황(사업단DATA) */}
          <Route path="/stats/closing-bu/daily-report" element={<DailyReportBu />} />
          <Route path="/stats/closing-bu/insurance-rank" element={<InsuranceRankBu />} />
          <Route path="/stats/closing-bu/performance-summary" element={<PerformanceSummaryBu />} />
          <Route path="/stats/closing-bu/insurance-status" element={<InsuranceStatusBu />} />
          <Route path="/stats/closing-bu/monthly-performance" element={<MonthlyPerformanceBu />} />
          <Route path="/stats/closing-bu/dept-rank" element={<DeptRankBu />} />

          {/* ── 5. 수수료 ── */}
          {/* 수입수수료 등록 */}
          <Route path="/commission/income/transfer-fund-statement" element={<TransferFundStatement />} />
          {/* 지급수수료정산 */}
          <Route path="/commission/payment/by-policy" element={<PaymentByPolicy />} />
          <Route path="/commission/payment/by-agent" element={<PaymentByAgent />} />
          <Route path="/commission/payment/detail-std" element={<PaymentDetailStd />} />
          <Route path="/commission/payment/agent-status" element={<PaymentAgentStatus />} />
          <Route path="/commission/payment/list-std" element={<CommissionListStd />} />
          <Route path="/commission/payment/list-collection" element={<CommissionListCollection />} />
          {/* 적립금 미환수 */}
          <Route path="/commission/reserve/mgmt" element={<ReserveMgmt />} />
          <Route path="/commission/reserve/unreturned" element={<Unreturned />} />
          <Route path="/commission/reserve/risk-deposit" element={<RiskDeposit />} />
          <Route path="/commission/reserve/risk-deposit-balance" element={<RiskDepositBalance />} />
          {/* 예외처리 */}
          <Route path="/commission/exception/income-payment" element={<ExceptionIncomePayment />} />
          {/* 수당명세서 */}
          <Route path="/commission/allowance/org" element={<AllowanceOrg />} />
          <Route path="/commission/allowance/personal" element={<AllowancePersonal />} />
          <Route path="/commission/allowance/bu" element={<AllowanceBu />} />
          <Route path="/commission/allowance/bu-period" element={<AllowanceBuPeriod />} />

          {/* ── 6. 경리회계 ── */}
          {/* 입출금관리 */}
          <Route path="/accounting/deposit-withdrawal/fc-account-transfer" element={<FcAccountTransfer />} />
          <Route path="/accounting/deposit-withdrawal/hold-person" element={<HoldPerson />} />
          {/* 사업단 회계 */}
          <Route path="/accounting/bu-accounting/cash-report" element={<CashReport />} />
          <Route path="/accounting/bu-accounting/cash-report-etc" element={<CashReportEtc />} />
          <Route path="/accounting/bu-accounting/tax-invoice" element={<TaxInvoice />} />
          <Route path="/accounting/bu-accounting/bu-profit-loss" element={<BuProfitLoss />} />

          {/* ── 7. 준법감시 ── */}
          {/* 준법게시판 */}
          <Route path="/compliance/board/mgmt-board" element={<ComplianceMgmtBoard />} />
          <Route path="/compliance/board/regulation-mgmt" element={<RegulationMgmt />} />
          <Route path="/compliance/board/forms" element={<ComplianceForms />} />
          {/* 교육운영관리 */}
          <Route path="/compliance/edu/course-completion" element={<CourseCompletion />} />
          <Route path="/compliance/edu/complete-sales-target" element={<CompleteSalesTarget />} />
          {/* 민원관리 */}
          <Route path="/compliance/complaint/mgmt" element={<ComplaintMgmt />} />
          <Route path="/compliance/complaint/insurance-voc" element={<InsuranceVoc />} />
          {/* 불완전판매관리 */}
          <Route path="/compliance/incomplete-sales/mgmt" element={<IncompleteSalesMgmt />} />
          <Route path="/compliance/incomplete-sales/stats" element={<IncompleteSalesStats />} />
          {/* 상시감시보고 */}
          <Route path="/compliance/realtime-monitoring/report" element={<RealtimeReport />} />
          {/* 집중관리 */}
          <Route path="/compliance/intensive/high-amount-lapse" element={<HighAmountLapse />} />
          <Route path="/compliance/intensive/whole-life-multi" element={<WholeLifeMulti />} />
          <Route path="/compliance/intensive/inactive-agent" element={<InactiveAgent />} />
          <Route path="/compliance/intensive/duplicate-contract" element={<DuplicateContract />} />
          {/* 모니터링 */}
          <Route path="/compliance/monitoring/month-end-concentrated" element={<MonthEndConcentrated />} />
          <Route path="/compliance/monitoring/recruiter-collector-diff" element={<RecruiterCollectorDiff />} />
          <Route path="/compliance/monitoring/multi-contract-agent" element={<MultiContractAgent />} />
          <Route path="/compliance/monitoring/self-contract" element={<SelfContract />} />
          <Route path="/compliance/monitoring/retention-detail" element={<RetentionDetail />} />
          <Route path="/compliance/monitoring/overdue-rate" element={<OverdueRate />} />
          {/* 관심계약 및 인사유의자관리 */}
          <Route path="/compliance/interest-hr/interest-contract" element={<InterestContract />} />
          <Route path="/compliance/interest-hr/hr-caution-person" element={<HrCautionPerson />} />
          {/* 자체점검관리 */}
          <Route path="/compliance/self-inspection/written-stats" element={<WrittenStats />} />
          {/* 현장점검이력 */}
          <Route path="/compliance/field-inspection/history" element={<FieldInspectionHistory />} />
          <Route path="/compliance/field-inspection/stats" element={<FieldInspectionStats />} />
          {/* 제재현황 */}
          <Route path="/compliance/sanction/mega" element={<MegaSanction />} />
          <Route path="/compliance/sanction/institution" element={<InstitutionSanction />} />
          {/* Risk Report */}
          <Route path="/compliance/risk-report/realtime-indicator" element={<RealtimeIndicator />} />
          {/* 정기보고서 */}
          <Route path="/compliance/periodic-report/insurance-agency-status" element={<InsuranceAgencyStatus />} />
          <Route path="/compliance/periodic-report/branch-commission-status" element={<BranchCommissionStatus />} />
          <Route path="/compliance/periodic-report/new-contract-life" element={<NewContractLife />} />
          <Route path="/compliance/periodic-report/new-contract-nonlife" element={<NewContractNonlife />} />
          <Route path="/compliance/periodic-report/assoc-branch-performance" element={<AssocBranchPerformance />} />
          <Route path="/compliance/periodic-report/agent-retention-13" element={<AgentRetention13 />} />
          <Route path="/compliance/periodic-report/agent-activity-rate" element={<AgentActivityRate />} />
          <Route path="/compliance/periodic-report/internal-control-check" element={<InternalControlCheck />} />
          <Route path="/compliance/periodic-report/self-action-result" element={<SelfActionResult />} />
          <Route path="/compliance/periodic-report/agent-mandatory-edu" element={<AgentMandatoryEdu />} />
          {/* 리스크관리(RMS) */}
          <Route path="/compliance/rms/data-upload" element={<RmsDataUpload />} />
          <Route path="/compliance/rms/result" element={<RmsResult />} />
          <Route path="/compliance/rms/weight" element={<RmsWeight />} />
          <Route path="/compliance/rms/bu-distribution" element={<RmsBuDistribution />} />
          <Route path="/compliance/rms/org-residual-risk" element={<RmsOrgResidualRisk />} />

          {/* ── 8. 자동차 ── */}
          <Route path="/auto/contract/register" element={<AutoContractRegister />} />
          <Route path="/auto/contract/status" element={<AutoContractStatus />} />
          <Route path="/auto/contract/expiry-list" element={<ExpiryList />} />
          <Route path="/auto/contract/payment-endorsement" element={<PaymentEndorsement />} />
          {/* 비교견적 */}
          <Route path="/auto/compare/register" element={<CompareRegister />} />
          <Route path="/auto/compare/status" element={<CompareStatus />} />
          {/* 자동차게시판 */}
          <Route path="/auto/board/notice" element={<AutoNotice />} />
          <Route path="/auto/board/compare-verification" element={<CompareVerification />} />
          {/* 기초자료 */}
          <Route path="/auto/basic-data/list" element={<BasicDataList />} />

          {/* ── 9. 본사업무 ── */}
          <Route path="/hq-work/main/general" element={<HqWorkGeneral />} />
          <Route path="/hq-work/system/popup-mgmt" element={<PopupMgmt />} />
          <Route path="/hq-work/system/test-menu" element={<TestMenu />} />

          {/* 미구현 메뉴 fallback */}
          <Route path="*" element={<Navigate to="/" replace />} />
        </Route>
      </Routes>
    </BrowserRouter>
  );
}
