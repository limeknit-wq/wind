// 테스트 주석 - push 확인용
import { useState, useRef, useEffect } from 'react';
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { ThemeProvider } from './contexts/ThemeContext';
import { AuthProvider, useAuth } from './contexts/AuthContext';
import MainLayout from './components/layout/MainLayout';
import PlannerLayout from './components/layout/PlannerLayout';
import LoginPage from './pages/user/LoginPage';
import FindAccountPage from './pages/user/FindAccountPage';
import SignUpPage from './pages/user/SignUpPage';
import RoleSelectPage from './pages/user/RoleSelectPage';
import PlannerDashboard from './pages/fc/PlannerDashboard';
import PlannerDbStore from './pages/fc/PlannerDbStore';
import PlannerSchedule from './pages/fc/PlannerSchedule';
import PlannerClaim from './pages/fc/PlannerClaim';
import PlannerClaimRequest from './pages/fc/PlannerClaimRequest';
import PlannerReport from './pages/fc/PlannerReport';
import PlannerNotice from './pages/fc/PlannerNotice';
import PlannerCustomers from './pages/fc/PlannerCustomers';
import PlannerEducation from './pages/fc/PlannerEducation';
import PlannerEducationMyClassroom from './pages/fc/PlannerEducationMyClassroom';
import PlannerEducationLayout from './components/layout/PlannerEducationLayout';
import PlannerDesignRequest from './pages/fc/PlannerDesignRequest';
import PlannerHero from './pages/fc/PlannerHero';
import PlannerSettings from './pages/fc/PlannerSettings';
import PlannerNoticeDetail from './pages/fc/PlannerNoticeDetail';
import PlannerNoticeWrite from './pages/fc/PlannerNoticeWrite';
import PlannerInquiry from './pages/fc/PlannerInquiry';
import PlannerInquiryDetail from './pages/fc/PlannerInquiryDetail';
import PlannerEduDetail from './pages/fc/PlannerEduDetail';
import PlannerEduPlayer from './pages/fc/PlannerEduPlayer';
import PlannerCart from './pages/fc/PlannerCart';
import PlannerPointCharge from './pages/fc/PlannerPointCharge';
import PlannerPaymentHistory from './pages/fc/PlannerPaymentHistory';
import PlannerPaymentComplete from './pages/fc/PlannerPaymentComplete';
import PlannerInsuranceAnalysis from './pages/fc/PlannerInsuranceAnalysis';
import PlannerDevTest from './pages/fc/PlannerDevTest';
import PlannerDevTestJongwan from './pages/fc/PlannerDevTestJongwan';

// ── 0. My루트 > 마이페이지 ──
import MyInfo from './pages/user/0_my-root/0_my-page/0_MyInfo';
import Schedule from './pages/user/0_my-root/0_my-page/1_Schedule';
import Attendance from './pages/user/0_my-root/0_my-page/2_Attendance';
import CommissionPersonal from './pages/user/0_my-root/0_my-page/3_CommissionPersonal';
import CommissionUnit from './pages/user/0_my-root/0_my-page/4_CommissionUnit';
import Certificate from './pages/user/0_my-root/0_my-page/5_Certificate';
import FcIncome from './pages/user/0_my-root/0_my-page/6_FcIncome';

// My루트 > 테스트
import SplashTest from './pages/user/0_my-root/2_test/0_Splash';
// My루트 > 내근사원
import LeaveRequest from './pages/user/0_my-root/1_office-staff/0_LeaveRequest';
import Salary from './pages/user/0_my-root/1_office-staff/1_Salary';

// ── 1. 커뮤니티 ──
// 사업단장
import BuHeadBoard from './pages/user/1_community/0_bu-head/0_BuHeadBoard';
// 수수료
import CommFeeTransferFund from './pages/user/1_community/1_comm-fee/0_TransferFund';
import CommFeeRegulation from './pages/user/1_community/1_comm-fee/1_Regulation';
import ProductPerformance from './pages/user/1_community/1_comm-fee/2_ProductPerformance';
// 전사공지
import CompanyNotice from './pages/user/1_community/2_company-notice/0_Notice';
import CompanyContract from './pages/user/1_community/2_company-notice/1_Contract';
import CompanyCompliance from './pages/user/1_community/2_company-notice/2_Compliance';
import CompanyRegulation from './pages/user/1_community/2_company-notice/3_Regulation';
import CompanyEtc from './pages/user/1_community/2_company-notice/4_Etc';
import HrDocs from './pages/user/1_community/2_company-notice/5_HrDocs';
import InsuranceManual from './pages/user/1_community/2_company-notice/6_InsuranceManual';
// 상품(교육)
import HqProduct from './pages/user/1_community/3_product-edu/0_HqProduct';
import LifeInsurance from './pages/user/1_community/3_product-edu/1_LifeInsurance';
import NonLifeInsurance from './pages/user/1_community/3_product-edu/2_NonLifeInsurance';
import Video from './pages/user/1_community/3_product-edu/3_Video';
import NewSales from './pages/user/1_community/3_product-edu/4_NewSales';
import MarketingEdu from './pages/user/1_community/3_product-edu/5_MarketingEdu';
import InsuranceTax from './pages/user/1_community/3_product-edu/6_InsuranceTax';
import OldEduVideo from './pages/user/1_community/3_product-edu/7_OldEduVideo';
import OldProduct from './pages/user/1_community/3_product-edu/8_OldProduct';
// 업무연락
import WorkContactAppointmentStatus from './pages/user/1_community/4_work-contact/0_AppointmentStatus';
import WorkContactNotice from './pages/user/1_community/4_work-contact/1_Notice';
import WorkContactForms from './pages/user/1_community/4_work-contact/2_Forms';
import OfficeShare from './pages/user/1_community/4_work-contact/3_OfficeShare';
// 사업단게시판
import MetaRich from './pages/user/1_community/5_bu-board/0_MetaRich';
import RootValue from './pages/user/1_community/5_bu-board/1_RootValue';
import RootFinance from './pages/user/1_community/5_bu-board/2_RootFinance';
import RootInshu from './pages/user/1_community/5_bu-board/3_RootInshu';
import MiraeLife from './pages/user/1_community/5_bu-board/4_MiraeLife';
import RootLife from './pages/user/1_community/5_bu-board/5_RootLife';
import RootDirect from './pages/user/1_community/5_bu-board/6_RootDirect';
import RootWealth from './pages/user/1_community/5_bu-board/7_RootWealth';
import Woorinara from './pages/user/1_community/5_bu-board/8_Woorinara';
import InshuAsset from './pages/user/1_community/5_bu-board/9_InshuAsset';
import FinancePlaza from './pages/user/1_community/5_bu-board/10_FinancePlaza';
import GreenAsset from './pages/user/1_community/5_bu-board/11_GreenAsset';
import RootSolomon from './pages/user/1_community/5_bu-board/12_RootSolomon';
import RootGwangju from './pages/user/1_community/5_bu-board/13_RootGwangju';
import RootF from './pages/user/1_community/5_bu-board/14_RootF';
import RootNsi from './pages/user/1_community/5_bu-board/15_RootNsi';
// 본사게시판
import WorkBoard from './pages/user/1_community/6_hq-board/0_WorkBoard';
import HqRegulation from './pages/user/1_community/6_hq-board/1_HqRegulation';

// ── 2. 인사조직 ──
// 조직기본
import OrgCode from './pages/user/2_hr/0_org-basic/0_OrgCode';
import OrgStatus from './pages/user/2_hr/0_org-basic/1_OrgStatus';
import InsuranceBranchCode from './pages/user/2_hr/0_org-basic/2_InsuranceBranchCode';
import InsuranceBranchCodeHq from './pages/user/2_hr/0_org-basic/3_InsuranceBranchCodeHq';
import AssocBranchRequest from './pages/user/2_hr/0_org-basic/4_AssocBranchRequest';
import AssocBranchStatus from './pages/user/2_hr/0_org-basic/5_AssocBranchStatus';
import DutyContact from './pages/user/2_hr/0_org-basic/6_DutyContact';
// 지점자산(시설)관리
import BranchLease from './pages/user/2_hr/1_branch-asset/0_BranchLease';
import InsuranceItRequest from './pages/user/2_hr/1_branch-asset/1_InsuranceItRequest';
import BuItEquipment from './pages/user/2_hr/1_branch-asset/2_BuItEquipment';
// 신청서(후보자)
import CandidateRegister from './pages/user/2_hr/2_candidate/0_CandidateRegister';
import RejoinTransfer from './pages/user/2_hr/2_candidate/1_RejoinTransfer';
// 사원관리
import EmployeeInfoAdmin from './pages/user/2_hr/3_employee-mgmt/0_EmployeeInfoAdmin';
import EmployeeInfo from './pages/user/2_hr/3_employee-mgmt/1_EmployeeInfo';
import EmployeeStatus from './pages/user/2_hr/3_employee-mgmt/2_EmployeeStatus';
import BranchHeadcount from './pages/user/2_hr/3_employee-mgmt/3_BranchHeadcount';
import AgentCodeBu from './pages/user/2_hr/3_employee-mgmt/4_AgentCodeBu';
import AgentCodeInsurance from './pages/user/2_hr/3_employee-mgmt/5_AgentCodeInsurance';
import AgentCodeEmployee from './pages/user/2_hr/3_employee-mgmt/6_AgentCodeEmployee';
import ContinuingEdu from './pages/user/2_hr/3_employee-mgmt/7_ContinuingEdu';
// 보험사신청관리
import AppointmentBranch from './pages/user/2_hr/4_insurance-request/0_AppointmentBranch';
import AppointmentMgmt from './pages/user/2_hr/4_insurance-request/1_AppointmentMgmt';
import Dismissal from './pages/user/2_hr/4_insurance-request/2_Dismissal';
import TransferRequest from './pages/user/2_hr/4_insurance-request/3_Transfer';
import FcHrForm from './pages/user/2_hr/4_insurance-request/4_FcHrForm';
// 퇴사신청관리
import ResignationMgmt from './pages/user/2_hr/5_resignation/0_ResignationMgmt';
// 증명서발급관리
import CertificateIssue from './pages/user/2_hr/6_certificate-mgmt/0_CertificateIssue';
import FcIncomeList from './pages/user/2_hr/6_certificate-mgmt/1_FcIncomeList';
// 재정보증관리
import SeoulGuarantee from './pages/user/2_hr/7_financial-guarantee/0_SeoulGuarantee';
import GuaranteeHistory from './pages/user/2_hr/7_financial-guarantee/1_GuaranteeHistory';
import CourtDocs from './pages/user/2_hr/7_financial-guarantee/2_CourtDocs';
// 직원관리(내근)
import HqItEquipment from './pages/user/2_hr/8_office-staff-mgmt/0_HqItEquipment';
// 사업단업무지원
import CorpDocsRequest from './pages/user/2_hr/9_bu-support/0_CorpDocsRequest';
import SealLedger from './pages/user/2_hr/9_bu-support/1_SealLedger';
import BuPassword from './pages/user/2_hr/9_bu-support/2_BuPassword';

// ── 3. 계약관리 ──
// 계약관리(본사)
import NewContractClosing from './pages/user/3_contract/0_hq/0_NewContractClosing';
import ContractStatusHQ from './pages/user/3_contract/0_hq/1_ContractStatusHQ';
import NonMaintained from './pages/user/3_contract/0_hq/2_NonMaintained';
import CollectionContract from './pages/user/3_contract/0_hq/3_CollectionContract';
import ContractStatusOrg from './pages/user/3_contract/0_hq/4_ContractStatusOrg';
import RetentionConfirmed from './pages/user/3_contract/0_hq/5_RetentionConfirmed';
import RetentionHigh from './pages/user/3_contract/0_hq/6_RetentionHigh';
import DataUpload from './pages/user/3_contract/0_hq/7_DataUpload';
// 계약관리(사업단)
import ContractRegister from './pages/user/3_contract/1_business-unit/0_ContractRegister';
import ContractStatusBUOrg from './pages/user/3_contract/1_business-unit/1_ContractStatusBUOrg';
import SimpleContractRegister from './pages/user/3_contract/1_business-unit/2_SimpleContractRegister';
import ShareStatus from './pages/user/3_contract/1_business-unit/3_ShareStatus';
// 보험상품비교
import ConfirmationPrint from './pages/user/3_contract/2_insurance-compare/0_ConfirmationPrint';
// 수금이관 관리
import CollectionTransferInquiry from './pages/user/3_contract/3_collection-transfer/0_CollectionTransferInquiry';

// ── 4. 통계관리 ──
// 마감현황(본사DATA)
import DailyReportHq from './pages/user/4_stats/0_closing-hq/0_DailyReport';
import InsuranceRankHq from './pages/user/4_stats/0_closing-hq/1_InsuranceRank';
import PerformanceSummaryHq from './pages/user/4_stats/0_closing-hq/2_PerformanceSummary';
import InsuranceStatusHq from './pages/user/4_stats/0_closing-hq/3_InsuranceStatus';
import MonthlyPerformanceHq from './pages/user/4_stats/0_closing-hq/4_MonthlyPerformance';
import DeptRankHq from './pages/user/4_stats/0_closing-hq/5_DeptRank';
// 마감현황(사업단DATA)
import DailyReportBu from './pages/user/4_stats/1_closing-bu/0_DailyReport';
import InsuranceRankBu from './pages/user/4_stats/1_closing-bu/1_InsuranceRank';
import PerformanceSummaryBu from './pages/user/4_stats/1_closing-bu/2_PerformanceSummary';
import InsuranceStatusBu from './pages/user/4_stats/1_closing-bu/3_InsuranceStatus';
import MonthlyPerformanceBu from './pages/user/4_stats/1_closing-bu/4_MonthlyPerformance';
import DeptRankBu from './pages/user/4_stats/1_closing-bu/5_DeptRank';

// ── 5. 수수료 ──
// 수입수수료 등록
import TransferFundStatement from './pages/user/5_commission/0_income/0_TransferFundStatement';
// 지급수수료정산
import PaymentByPolicy from './pages/user/5_commission/1_payment/0_ByPolicy';
import PaymentByAgent from './pages/user/5_commission/1_payment/1_ByAgent';
import PaymentDetailStd from './pages/user/5_commission/1_payment/2_DetailStd';
import PaymentAgentStatus from './pages/user/5_commission/1_payment/3_AgentStatus';
import CommissionListStd from './pages/user/5_commission/1_payment/4_ListStd';
import CommissionListCollection from './pages/user/5_commission/1_payment/5_ListCollection';
// 적립금 미환수
import ReserveMgmt from './pages/user/5_commission/2_reserve/0_ReserveMgmt';
import Unreturned from './pages/user/5_commission/2_reserve/1_Unreturned';
import RiskDeposit from './pages/user/5_commission/2_reserve/2_RiskDeposit';
import RiskDepositBalance from './pages/user/5_commission/2_reserve/3_RiskDepositBalance';
// 예외처리
import ExceptionIncomePayment from './pages/user/5_commission/3_exception/0_IncomePayment';
// 수당명세서
import AllowanceOrg from './pages/user/5_commission/4_allowance/0_AllowanceOrg';
import AllowancePersonal from './pages/user/5_commission/4_allowance/1_AllowancePersonal';
import AllowanceBu from './pages/user/5_commission/4_allowance/2_AllowanceBu';
import AllowanceBuPeriod from './pages/user/5_commission/4_allowance/3_AllowanceBuPeriod';

// ── 6. 경리회계 ──
// 입출금관리
import FcAccountTransfer from './pages/user/6_accounting/0_deposit-withdrawal/0_FcAccountTransfer';
import HoldPerson from './pages/user/6_accounting/0_deposit-withdrawal/1_HoldPerson';
// 사업단 회계
import CashReport from './pages/user/6_accounting/1_bu-accounting/0_CashReport';
import CashReportEtc from './pages/user/6_accounting/1_bu-accounting/1_CashReportEtc';
import TaxInvoice from './pages/user/6_accounting/1_bu-accounting/2_TaxInvoice';
import BuProfitLoss from './pages/user/6_accounting/1_bu-accounting/3_BuProfitLoss';

// 소득관리
import FcAllowanceDetail from './pages/user/6_accounting/2_income-mgmt/0_FcAllowanceDetail';
import FcIncomeDetail from './pages/user/6_accounting/2_income-mgmt/1_FcIncomeDetail';
// 소득정산
import IncomeSettlement from './pages/user/6_accounting/3_income-settlement/0_IncomeSettlement';
import IncomeSettlementLedger from './pages/user/6_accounting/3_income-settlement/1_IncomeSettlementLedger';
// 수수료지급
import CommissionPaymentStatus from './pages/user/6_accounting/4_commission-payment/0_CommissionPaymentStatus';
// 사업소득
import BusinessIncomeDeclaration from './pages/user/6_accounting/5_business-income/0_BusinessIncomeDeclaration';
// 4대보험관리
import InsuranceMgmt from './pages/user/6_accounting/6_insurance/0_InsuranceManagement';

// ── 7. 준법감시 ──
// 준법게시판
import ComplianceMgmtBoard from './pages/user/7_compliance/0_board/0_MgmtBoard';
import RegulationMgmt from './pages/user/7_compliance/0_board/1_RegulationMgmt';
import ComplianceForms from './pages/user/7_compliance/0_board/2_ComplianceForms';
// 교육운영관리
import CourseCompletion from './pages/user/7_compliance/1_edu/0_CourseCompletion';
import CompleteSalesTarget from './pages/user/7_compliance/1_edu/1_CompleteSalesTarget';
// 민원관리
import ComplaintMgmt from './pages/user/7_compliance/2_complaint/0_ComplaintMgmt';
import InsuranceVoc from './pages/user/7_compliance/2_complaint/1_InsuranceVoc';
// 불완전판매관리
import IncompleteSalesMgmt from './pages/user/7_compliance/3_incomplete-sales/0_IncompleteSalesMgmt';
import IncompleteSalesStats from './pages/user/7_compliance/3_incomplete-sales/1_IncompleteSalesStats';
// 상시감시보고
import RealtimeReport from './pages/user/7_compliance/4_realtime-monitoring/0_RealtimeReport';
// 집중관리
import HighAmountLapse from './pages/user/7_compliance/5_intensive/0_HighAmountLapse';
import WholeLifeMulti from './pages/user/7_compliance/5_intensive/1_WholeLifeMulti';
import InactiveAgent from './pages/user/7_compliance/5_intensive/2_InactiveAgent';
import DuplicateContract from './pages/user/7_compliance/5_intensive/3_DuplicateContract';
// 모니터링
import MonthEndConcentrated from './pages/user/7_compliance/6_monitoring/0_MonthEndConcentrated';
import RecruiterCollectorDiff from './pages/user/7_compliance/6_monitoring/1_RecruiterCollectorDiff';
import MultiContractAgent from './pages/user/7_compliance/6_monitoring/2_MultiContractAgent';
import SelfContract from './pages/user/7_compliance/6_monitoring/3_SelfContract';
import RetentionDetail from './pages/user/7_compliance/6_monitoring/4_RetentionDetail';
import OverdueRate from './pages/user/7_compliance/6_monitoring/5_OverdueRate';
// 관심계약 및 인사유의자관리
import InterestContract from './pages/user/7_compliance/7_interest-hr/0_InterestContract';
import HrCautionPerson from './pages/user/7_compliance/7_interest-hr/1_HrCautionPerson';
// 자체점검관리
import WrittenStats from './pages/user/7_compliance/8_self-inspection/0_WrittenStats';
// 현장점검이력
import FieldInspectionHistory from './pages/user/7_compliance/9_field-inspection/0_FieldInspectionHistory';
import FieldInspectionStats from './pages/user/7_compliance/9_field-inspection/1_FieldInspectionStats';
// 제재현황
import RootSanction from './pages/user/7_compliance/10_sanction/0_RootSanction';
import InstitutionSanction from './pages/user/7_compliance/10_sanction/1_InstitutionSanction';
// Risk Report
import RealtimeIndicator from './pages/user/7_compliance/11_risk-report/0_RealtimeIndicator';
// 정기보고서
import InsuranceAgencyStatus from './pages/user/7_compliance/12_periodic-report/0_InsuranceAgencyStatus';
import BranchCommissionStatus from './pages/user/7_compliance/12_periodic-report/1_BranchCommissionStatus';
import NewContractLife from './pages/user/7_compliance/12_periodic-report/2_NewContractLife';
import NewContractNonlife from './pages/user/7_compliance/12_periodic-report/3_NewContractNonlife';
import AssocBranchPerformance from './pages/user/7_compliance/12_periodic-report/4_AssocBranchPerformance';
import AgentRetention13 from './pages/user/7_compliance/12_periodic-report/5_AgentRetention13';
import AgentActivityRate from './pages/user/7_compliance/12_periodic-report/6_AgentActivityRate';
import InternalControlCheck from './pages/user/7_compliance/12_periodic-report/7_InternalControlCheck';
import SelfActionResult from './pages/user/7_compliance/12_periodic-report/8_SelfActionResult';
import AgentMandatoryEdu from './pages/user/7_compliance/12_periodic-report/9_AgentMandatoryEdu';
// 리스크관리(RMS)
import RmsDataUpload from './pages/user/7_compliance/13_rms/0_DataUpload';
import RmsResult from './pages/user/7_compliance/13_rms/1_Result';
import RmsWeight from './pages/user/7_compliance/13_rms/2_Weight';
import RmsBuDistribution from './pages/user/7_compliance/13_rms/3_BuDistribution';
import RmsOrgResidualRisk from './pages/user/7_compliance/13_rms/4_OrgResidualRisk';

// ── 8. 자동차 ──
// 자동차
import AutoContractRegister from './pages/user/8_auto/0_contract/0_AutoContractRegister';
import AutoContractStatus from './pages/user/8_auto/0_contract/1_AutoContractStatus';
import ExpiryList from './pages/user/8_auto/0_contract/2_ExpiryList';
import PaymentEndorsement from './pages/user/8_auto/0_contract/3_PaymentEndorsement';
// 비교견적
import CompareRegister from './pages/user/8_auto/1_compare/0_CompareRegister';
import CompareStatus from './pages/user/8_auto/1_compare/1_CompareStatus';
// 자동차게시판
import AutoNotice from './pages/user/8_auto/2_board/0_AutoNotice';
import CompareVerification from './pages/user/8_auto/2_board/1_CompareVerification';
// 기초자료
import BasicDataList from './pages/user/8_auto/3_basic-data/0_BasicDataList';

// ── 9. 본사업무 ──
import HqWorkGeneral from './pages/user/9_hq-work/0_main/0_General';
import PopupMgmt from './pages/user/9_hq-work/1_system/0_PopupMgmt';
import TestMenu from './pages/user/9_hq-work/1_system/1_TestMenu';

// ── 10. 약관조회 ──
import InsuranceQAPage from './pages/user/10_rag/2_insurance-qa-page/0_InsuranceQAPage';
import InsuranceQACoveragePage from './pages/user/10_rag/2_insurance-qa-page/1_InsuranceQACoveragePage';
import InsuranceQARecommendPage from './pages/user/10_rag/2_insurance-qa-page/2_InsuranceQARecommendPage';

// ── 11. 관리자 ──
// 대시보드
import AdminDashboard from './pages/admin/0_dashboard/0_Dashboard';
// 설계사관리
import PlannerList from './pages/admin/1_planner-mgmt/0_PlannerList';
import PlannerApproval from './pages/admin/1_planner-mgmt/1_PlannerApproval';
// DB상품관리
import ProductMgmt from './pages/admin/2_db-product/0_ProductMgmt';
// 지원관리
import DesignRequest from './pages/admin/3_support/0_DesignRequest';
import ConciergeRequest from './pages/admin/3_support/1_ConciergeRequest';
// 교육관리
import AdminLectureList from './pages/admin/4_education/0_LectureList';
import LectureRegister from './pages/admin/4_education/1_LectureRegister';
import StudentMgmt from './pages/admin/4_education/2_StudentMgmt';
// 정산관리
import DbSalesHistory from './pages/admin/5_settlement/0_DbSalesHistory';
import AdminPointPayment from './pages/admin/5_settlement/1_PointPayment';
import AdminPerformancePage from './pages/admin/5_settlement/2_Performance';
import AdminPaymentPage from './pages/admin/5_settlement/3_Payment';
import AdminStatistics from './pages/admin/5_settlement/4_Statistics';
// 게시판관리
import AdminNoticeMgmt from './pages/admin/6_board-mgmt/0_NoticeMgmt';
import AdminPopupBanner from './pages/admin/6_board-mgmt/1_PopupBanner';
import TermsPolicy from './pages/admin/6_board-mgmt/2_TermsPolicy';
import FaqMgmt from './pages/admin/6_board-mgmt/3_FaqMgmt';
import InquiryMgmt from './pages/admin/6_board-mgmt/4_InquiryMgmt';
// 시스템설정
import AdminAccountPage from './pages/admin/7_system/0_AdminAccount';
import SecuritySettings from './pages/admin/7_system/1_SecuritySettings';
import SystemLogPage from './pages/admin/7_system/2_SystemLog';
import DisplaySettings from './pages/admin/7_system/3_DisplaySettings';

function PlannerRoutes() {
  return (
    <Routes>
      <Route element={<PlannerLayout />}>
        <Route path="/planner/dashboard" element={<PlannerDashboard />} />
        <Route path="/planner/notice" element={<PlannerNotice />} />
        <Route path="/planner/notice/write" element={<PlannerNoticeWrite />} />
        <Route path="/planner/notice/:id" element={<PlannerNoticeDetail />} />
        <Route path="/planner/inquiry" element={<PlannerInquiry />} />
        <Route path="/planner/inquiry/:id" element={<PlannerInquiryDetail />} />
        <Route path="/planner/customers" element={<PlannerCustomers />} />
        <Route path="/planner/db-store" element={<PlannerDbStore />} />
        <Route path="/planner/schedule" element={<PlannerSchedule />} />
        <Route path="/planner/education" element={<PlannerEducationLayout />}>
          <Route index element={<PlannerEducation />} />
          <Route path="my-classroom" element={<PlannerEducationMyClassroom />} />
          <Route path=":id" element={<PlannerEduDetail />} />
          <Route path=":id/play" element={<PlannerEduPlayer />} />
        </Route>
        <Route path="/planner/design-request" element={<PlannerDesignRequest />} />
        <Route path="/planner/claim" element={<PlannerClaim />} />
        <Route path="/planner/claim/request" element={<PlannerClaimRequest />} />
        <Route path="/planner/report" element={<PlannerReport />} />
        <Route path="/planner/hero" element={<PlannerHero />} />
        <Route path="/planner/dev-test" element={<PlannerDevTest />} />
        <Route path="/planner/dev-test/jongwan" element={<PlannerDevTestJongwan />} />
        <Route path="/planner/cart" element={<PlannerCart />} />
        <Route path="/planner/point-charge" element={<PlannerPointCharge />} />
        <Route path="/planner/payment-history" element={<PlannerPaymentHistory />} />
        <Route path="/planner/payment-complete" element={<PlannerPaymentComplete />} />
        <Route path="/planner/insurance-analysis" element={<PlannerInsuranceAnalysis />} />
        <Route path="/planner/settings" element={<PlannerSettings />} />
        <Route path="*" element={<Navigate to="/planner/dashboard" replace />} />
      </Route>
    </Routes>
  );
}

function AuthenticatedRoutes() {
  return (
      <Routes>
        <Route element={<MainLayout />}>
          <Route path="/" element={<Navigate to="/admin/dashboard" replace />} />

          {/* ── 0. My루트 > 마이페이지 ── */}
          <Route path="/my-root/my-page/my-info" element={<MyInfo />} />
          <Route path="/my-root/my-page/schedule" element={<Schedule />} />
          <Route path="/my-root/my-page/attendance" element={<Attendance />} />
          <Route path="/my-root/my-page/commission-personal" element={<CommissionPersonal />} />
          <Route path="/my-root/my-page/commission-unit" element={<CommissionUnit />} />
          <Route path="/my-root/my-page/certificate" element={<Certificate />} />
          <Route path="/my-root/my-page/fc-income" element={<FcIncome />} />
          {/* My루트 > 테스트 */}
          <Route path="/my-root/test/splash" element={<SplashTest />} />
          {/* My루트 > 내근사원 */}
          <Route path="/my-root/office-staff/leave-request" element={<LeaveRequest />} />
          <Route path="/my-root/office-staff/salary" element={<Salary />} />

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
          <Route path="/community/bu-board/root-value" element={<RootValue />} />
          <Route path="/community/bu-board/root-finance" element={<RootFinance />} />
          <Route path="/community/bu-board/root-inshu" element={<RootInshu />} />
          <Route path="/community/bu-board/mirae-life" element={<MiraeLife />} />
          <Route path="/community/bu-board/root-life" element={<RootLife />} />
          <Route path="/community/bu-board/root-direct" element={<RootDirect />} />
          <Route path="/community/bu-board/root-wealth" element={<RootWealth />} />
          <Route path="/community/bu-board/woorinara" element={<Woorinara />} />
          <Route path="/community/bu-board/inshu-asset" element={<InshuAsset />} />
          <Route path="/community/bu-board/finance-plaza" element={<FinancePlaza />} />
          <Route path="/community/bu-board/green-asset" element={<GreenAsset />} />
          <Route path="/community/bu-board/root-solomon" element={<RootSolomon />} />
          <Route path="/community/bu-board/root-gwangju" element={<RootGwangju />} />
          <Route path="/community/bu-board/root-f" element={<RootF />} />
          <Route path="/community/bu-board/root-nsi" element={<RootNsi />} />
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

          {/* 소득관리 */}
          <Route path="/accounting/income-mgmt/fc-allowance-detail" element={<FcAllowanceDetail />} />
          <Route path="/accounting/income-mgmt/fc-income-detail" element={<FcIncomeDetail />} />
          {/* 소득정산 */}
          <Route path="/accounting/income-settlement/income-settlement" element={<IncomeSettlement />} />
          <Route path="/accounting/income-settlement/income-settlement-ledger" element={<IncomeSettlementLedger />} />
          {/* 수수료지급 */}
          <Route path="/accounting/commission-payment/commission-payment-status" element={<CommissionPaymentStatus />} />
          {/* 사업소득 */}
          <Route path="/accounting/business-income/business-income-declaration" element={<BusinessIncomeDeclaration />} />
          {/* 4대보험관리 */}
          <Route path="/accounting/insurance/insurance-management" element={<InsuranceMgmt />} />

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
          <Route path="/compliance/sanction/root" element={<RootSanction />} />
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

          {/* ── 10. 약관조회 ── */}
          <Route path="/rag/insurance-qa/recommend" element={<InsuranceQARecommendPage />} />
          <Route path="/rag/insurance-qa/coverage" element={<InsuranceQACoveragePage />} />
          <Route path="/rag/insurance-qa/single" element={<InsuranceQAPage />} />

          {/* ── 11. 관리자 ── */}
          {/* 대시보드 */}
          <Route path="/admin/dashboard" element={<AdminDashboard />} />
          {/* 설계사관리 */}
          <Route path="/admin/planner/list" element={<PlannerList />} />
          <Route path="/admin/planner/approval" element={<PlannerApproval />} />
          {/* DB상품관리 */}
          <Route path="/admin/db-product/mgmt" element={<ProductMgmt />} />
          {/* 지원관리 */}
          <Route path="/admin/support/design-request" element={<DesignRequest />} />
          <Route path="/admin/support/concierge-request" element={<ConciergeRequest />} />
          {/* 교육관리 */}
          <Route path="/admin/education/lecture-list" element={<AdminLectureList />} />
          <Route path="/admin/education/lecture-register" element={<LectureRegister />} />
          <Route path="/admin/education/student-mgmt" element={<StudentMgmt />} />
          {/* 정산관리 */}
          <Route path="/admin/settlement/db-sales" element={<DbSalesHistory />} />
          <Route path="/admin/settlement/point-payment" element={<AdminPointPayment />} />
          <Route path="/admin/settlement/performance" element={<AdminPerformancePage />} />
          <Route path="/admin/settlement/payment" element={<AdminPaymentPage />} />
          <Route path="/admin/settlement/statistics" element={<AdminStatistics />} />
          {/* 게시판관리 */}
          <Route path="/admin/board/notice" element={<AdminNoticeMgmt />} />
          <Route path="/admin/board/popup-banner" element={<AdminPopupBanner />} />
          <Route path="/admin/board/terms-policy" element={<TermsPolicy />} />
          <Route path="/admin/board/faq" element={<FaqMgmt />} />
          <Route path="/admin/board/inquiry" element={<InquiryMgmt />} />
          {/* 시스템설정 */}
          <Route path="/admin/system/account" element={<AdminAccountPage />} />
          <Route path="/admin/system/security" element={<SecuritySettings />} />
          <Route path="/admin/system/log" element={<SystemLogPage />} />
          <Route path="/admin/system/display" element={<DisplaySettings />} />

          {/* 미구현 메뉴 fallback */}
          <Route path="*" element={<Navigate to="/" replace />} />
        </Route>
      </Routes>
  );
}

export default function App() {
  return (
    <ThemeProvider>
      <AuthProvider>
        <BrowserRouter>
          <AppRouter />
        </BrowserRouter>
      </AuthProvider>
    </ThemeProvider>
  );
}

const SPLASH_SLICE_COUNT = 15;

function SplashVideo({ onEnd }: { onEnd: () => void }) {
  return (
    <div className="splash-video-overlay">
      <video autoPlay muted playsInline onEnded={onEnd} className="splash-video">
        <source src="/root_splash.mp4" type="video/mp4" />
      </video>
    </div>
  );
}

function SplashAnim({ onEnd }: { onEnd: () => void }) {
  useEffect(() => {
    const timer = setTimeout(onEnd, 2500);
    return () => clearTimeout(timer);
  }, [onEnd]);

  return (
    <div className="splash-video-overlay">
      <div className="splash-screen splash-screen-fullscreen">
        <div className="splash-stack">
          <span className="splash-text splash-warp">ROOT</span>
          {Array.from({ length: SPLASH_SLICE_COUNT }, (_, i) => (
            <span key={i} className={`splash-text splash-slice splash-s${i + 1}`} aria-hidden="true">
              ROOT
            </span>
          ))}
        </div>
      </div>
    </div>
  );
}

function AppRouter() {
  const { isLoggedIn } = useAuth();
  const [splashType, setSplashType] = useState<'video' | 'anim' | null>(null);
  const [roleSelected, setRoleSelected] = useState<boolean>(
    () => sessionStorage.getItem('selectedRole') !== null
  );
  const prevLoggedIn = useRef(false);

  useEffect(() => {
    if (isLoggedIn && !prevLoggedIn.current) {
      const type = sessionStorage.getItem('splashType') as 'video' | 'anim' | null;
      sessionStorage.removeItem('splashType');
      setSplashType(type);
      // 새 로그인이면 역할 선택 초기화
      sessionStorage.removeItem('selectedRole');
      setRoleSelected(false);
    }
    prevLoggedIn.current = isLoggedIn;
  }, [isLoggedIn]);

  if (!isLoggedIn) {
    return (
      <Routes>
        <Route path="/find-account" element={<FindAccountPage />} />
        <Route path="/sign-up" element={<SignUpPage />} />
        <Route path="*" element={<LoginPage />} />
      </Routes>
    );
  }

  if (splashType === 'video') {
    return <SplashVideo onEnd={() => setSplashType(null)} />;
  }
  if (splashType === 'anim') {
    return <SplashAnim onEnd={() => setSplashType(null)} />;
  }

  if (!roleSelected) {
    return (
      <RoleSelectPage
        onSelect={(role) => {
          sessionStorage.setItem('selectedRole', role);
          setRoleSelected(true);
        }}
      />
    );
  }

  const selectedRole = sessionStorage.getItem('selectedRole');
  if (selectedRole === 'planner') {
    return <PlannerRoutes />;
  }

  return <AuthenticatedRoutes />;
}
