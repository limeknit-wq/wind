import type { ComponentType } from 'react';

// ── 1. 커뮤니티 ──
// 사업단장
import BuHeadBoard from '../../pages/user/1_community/0_bu-head/0_BuHeadBoard';
// 수수료
import CommFeeTransferFund from '../../pages/user/1_community/1_comm-fee/0_TransferFund';
import CommFeeRegulation from '../../pages/user/1_community/1_comm-fee/1_Regulation';
import ProductPerformance from '../../pages/user/1_community/1_comm-fee/2_ProductPerformance';
// 전사공지
import CompanyNotice from '../../pages/user/1_community/2_company-notice/0_Notice';
import CompanyContract from '../../pages/user/1_community/2_company-notice/1_Contract';
import CompanyCompliance from '../../pages/user/1_community/2_company-notice/2_Compliance';
import CompanyRegulation from '../../pages/user/1_community/2_company-notice/3_Regulation';
import CompanyEtc from '../../pages/user/1_community/2_company-notice/4_Etc';
import HrDocs from '../../pages/user/1_community/2_company-notice/5_HrDocs';
import InsuranceManual from '../../pages/user/1_community/2_company-notice/6_InsuranceManual';
// 상품(교육)
import HqProduct from '../../pages/user/1_community/3_product-edu/0_HqProduct';
import LifeInsurance from '../../pages/user/1_community/3_product-edu/1_LifeInsurance';
import NonLifeInsurance from '../../pages/user/1_community/3_product-edu/2_NonLifeInsurance';
import Video from '../../pages/user/1_community/3_product-edu/3_Video';
import NewSales from '../../pages/user/1_community/3_product-edu/4_NewSales';
import MarketingEdu from '../../pages/user/1_community/3_product-edu/5_MarketingEdu';
import InsuranceTax from '../../pages/user/1_community/3_product-edu/6_InsuranceTax';
import OldEduVideo from '../../pages/user/1_community/3_product-edu/7_OldEduVideo';
import OldProduct from '../../pages/user/1_community/3_product-edu/8_OldProduct';
// 업무연락
import WorkContactAppointmentStatus from '../../pages/user/1_community/4_work-contact/0_AppointmentStatus';
import WorkContactNotice from '../../pages/user/1_community/4_work-contact/1_Notice';
import WorkContactForms from '../../pages/user/1_community/4_work-contact/2_Forms';
import OfficeShare from '../../pages/user/1_community/4_work-contact/3_OfficeShare';
// 사업단게시판
import MetaRich from '../../pages/user/1_community/5_bu-board/0_MetaRich';
import RootValue from '../../pages/user/1_community/5_bu-board/1_RootValue';
import RootFinance from '../../pages/user/1_community/5_bu-board/2_RootFinance';
import RootInshu from '../../pages/user/1_community/5_bu-board/3_RootInshu';
import MiraeLife from '../../pages/user/1_community/5_bu-board/4_MiraeLife';
import RootLife from '../../pages/user/1_community/5_bu-board/5_RootLife';
import RootDirect from '../../pages/user/1_community/5_bu-board/6_RootDirect';
import RootWealth from '../../pages/user/1_community/5_bu-board/7_RootWealth';
import Woorinara from '../../pages/user/1_community/5_bu-board/8_Woorinara';
import InshuAsset from '../../pages/user/1_community/5_bu-board/9_InshuAsset';
import FinancePlaza from '../../pages/user/1_community/5_bu-board/10_FinancePlaza';
import GreenAsset from '../../pages/user/1_community/5_bu-board/11_GreenAsset';
import RootSolomon from '../../pages/user/1_community/5_bu-board/12_RootSolomon';
import RootGwangju from '../../pages/user/1_community/5_bu-board/13_RootGwangju';
import RootF from '../../pages/user/1_community/5_bu-board/14_RootF';
import RootNsi from '../../pages/user/1_community/5_bu-board/15_RootNsi';
// 본사게시판
import WorkBoard from '../../pages/user/1_community/6_hq-board/0_WorkBoard';
import HqRegulation from '../../pages/user/1_community/6_hq-board/1_HqRegulation';

// ── 2. 인사조직 ──
// 조직기본
import OrgCode from '../../pages/user/2_hr/0_org-basic/0_OrgCode';
import OrgStatus from '../../pages/user/2_hr/0_org-basic/1_OrgStatus';
import InsuranceBranchCode from '../../pages/user/2_hr/0_org-basic/2_InsuranceBranchCode';
import InsuranceBranchCodeHq from '../../pages/user/2_hr/0_org-basic/3_InsuranceBranchCodeHq';
import AssocBranchRequest from '../../pages/user/2_hr/0_org-basic/4_AssocBranchRequest';
import AssocBranchStatus from '../../pages/user/2_hr/0_org-basic/5_AssocBranchStatus';
import DutyContact from '../../pages/user/2_hr/0_org-basic/6_DutyContact';
// 지점자산(시설)관리
import BranchLease from '../../pages/user/2_hr/1_branch-asset/0_BranchLease';
import InsuranceItRequest from '../../pages/user/2_hr/1_branch-asset/1_InsuranceItRequest';
import BuItEquipment from '../../pages/user/2_hr/1_branch-asset/2_BuItEquipment';
// 신청서(후보자)
import CandidateRegister from '../../pages/user/2_hr/2_candidate/0_CandidateRegister';
import RejoinTransfer from '../../pages/user/2_hr/2_candidate/1_RejoinTransfer';
// 사원관리
import EmployeeInfoAdmin from '../../pages/user/2_hr/3_employee-mgmt/0_EmployeeInfoAdmin';
import EmployeeInfo from '../../pages/user/2_hr/3_employee-mgmt/1_EmployeeInfo';
import EmployeeStatus from '../../pages/user/2_hr/3_employee-mgmt/2_EmployeeStatus';
import BranchHeadcount from '../../pages/user/2_hr/3_employee-mgmt/3_BranchHeadcount';
import AgentCodeBu from '../../pages/user/2_hr/3_employee-mgmt/4_AgentCodeBu';
import AgentCodeInsurance from '../../pages/user/2_hr/3_employee-mgmt/5_AgentCodeInsurance';
import AgentCodeEmployee from '../../pages/user/2_hr/3_employee-mgmt/6_AgentCodeEmployee';
import ContinuingEdu from '../../pages/user/2_hr/3_employee-mgmt/7_ContinuingEdu';
import FCSelfSurvey from '../../pages/user/2_hr/3_employee-mgmt/8_FCSelfSurvey';
// 보험사신청관리
import AppointmentBranch from '../../pages/user/2_hr/4_insurance-request/0_AppointmentBranch';
import AppointmentMgmt from '../../pages/user/2_hr/4_insurance-request/1_AppointmentMgmt';
import Dismissal from '../../pages/user/2_hr/4_insurance-request/2_Dismissal';
import TransferRequest from '../../pages/user/2_hr/4_insurance-request/3_Transfer';
import FcHrForm from '../../pages/user/2_hr/4_insurance-request/4_FcHrForm';
import BranchCodeRequest from '../../pages/user/2_hr/4_insurance-request/5_BranchCodeRequest';
// 퇴사신청관리
import ResignationMgmt from '../../pages/user/2_hr/5_resignation/0_ResignationMgmt';
// 증명서발급관리
import CertificateIssue from '../../pages/user/2_hr/6_certificate-mgmt/0_CertificateIssue';
import FcIncomeList from '../../pages/user/2_hr/6_certificate-mgmt/1_FcIncomeList';
// 재정보증관리
import SeoulGuarantee from '../../pages/user/2_hr/7_financial-guarantee/0_SeoulGuarantee';
import GuaranteeHistory from '../../pages/user/2_hr/7_financial-guarantee/1_GuaranteeHistory';
import CourtDocs from '../../pages/user/2_hr/7_financial-guarantee/2_CourtDocs';
import PerformanceGuarantee from '../../pages/user/2_hr/7_financial-guarantee/3_PerformanceGuarantee';
// 직원관리(내근)
import HqItEquipment from '../../pages/user/2_hr/8_office-staff-mgmt/0_HqItEquipment';
// 사업단업무지원
import CorpDocsRequest from '../../pages/user/2_hr/9_bu-support/0_CorpDocsRequest';
import SealLedger from '../../pages/user/2_hr/9_bu-support/1_SealLedger';
import BuPassword from '../../pages/user/2_hr/9_bu-support/2_BuPassword';

// ── 3. 계약관리 ──
// 계약관리(본사)
import NewContractClosing from '../../pages/user/3_contract/0_hq/0_NewContractClosing';
import ContractStatusHQ from '../../pages/user/3_contract/0_hq/1_ContractStatusHQ';
import NonMaintained from '../../pages/user/3_contract/0_hq/2_NonMaintained';
import CollectionContract from '../../pages/user/3_contract/0_hq/3_CollectionContract';
import ContractStatusOrg from '../../pages/user/3_contract/0_hq/4_ContractStatusOrg';
import RetentionConfirmed from '../../pages/user/3_contract/0_hq/5_RetentionConfirmed';
import RetentionHigh from '../../pages/user/3_contract/0_hq/6_RetentionHigh';
import DataUpload from '../../pages/user/3_contract/0_hq/7_DataUpload';
// 계약관리(사업단)
import ContractRegister from '../../pages/user/3_contract/1_business-unit/0_ContractRegister';
import ContractStatusBUOrg from '../../pages/user/3_contract/1_business-unit/1_ContractStatusBUOrg';
import SimpleContractRegister from '../../pages/user/3_contract/1_business-unit/2_SimpleContractRegister';
import ShareStatus from '../../pages/user/3_contract/1_business-unit/3_ShareStatus';
// 보험상품비교
import ConfirmationPrint from '../../pages/user/3_contract/2_insurance-compare/0_ConfirmationPrint';
// 수금이관 관리
import CollectionTransferInquiry from '../../pages/user/3_contract/3_collection-transfer/0_CollectionTransferInquiry';

// ── 4. 통계관리 ──
// 마감현황(본사DATA)
import DailyReportHq from '../../pages/user/4_stats/0_closing-hq/0_DailyReport';
import InsuranceRankHq from '../../pages/user/4_stats/0_closing-hq/1_InsuranceRank';
import PerformanceSummaryHq from '../../pages/user/4_stats/0_closing-hq/2_PerformanceSummary';
import InsuranceStatusHq from '../../pages/user/4_stats/0_closing-hq/3_InsuranceStatus';
import MonthlyPerformanceHq from '../../pages/user/4_stats/0_closing-hq/4_MonthlyPerformance';
import DeptRankHq from '../../pages/user/4_stats/0_closing-hq/5_DeptRank';
// 마감현황(사업단DATA)
import DailyReportBu from '../../pages/user/4_stats/1_closing-bu/0_DailyReport';
import InsuranceRankBu from '../../pages/user/4_stats/1_closing-bu/1_InsuranceRank';
import PerformanceSummaryBu from '../../pages/user/4_stats/1_closing-bu/2_PerformanceSummary';
import InsuranceStatusBu from '../../pages/user/4_stats/1_closing-bu/3_InsuranceStatus';
import MonthlyPerformanceBu from '../../pages/user/4_stats/1_closing-bu/4_MonthlyPerformance';
import DeptRankBu from '../../pages/user/4_stats/1_closing-bu/5_DeptRank';

// ── 5. 수수료 ──
// 규정관리
import EmployeePayRate from '../../pages/user/5_commission/5_rule/0_EmployeePayRate';
import CommissionContractUpload from '../../pages/user/5_commission/5_rule/1_CommissionContractUpload';
import CommissionRuleMCB from '../../pages/user/5_commission/5_rule/2_CommissionRuleMCB';
import CommissionRuleIncome from '../../pages/user/5_commission/5_rule/3_CommissionRuleIncome';
import CommissionRuleStandard from '../../pages/user/5_commission/5_rule/4_CommissionRuleStandard';
import EmployeePayRateStandard from '../../pages/user/5_commission/5_rule/5_EmployeePayRateStandard';
import CommissionOVOrg from '../../pages/user/5_commission/5_rule/6_CommissionOVOrg';
import RefundRuleRegistration from '../../pages/user/5_commission/5_rule/7_RefundRuleRegistration';
import MCBUpload from '../../pages/user/5_commission/5_rule/8_MCBUpload';
import SichaekRegister from '../../pages/user/5_commission/5_rule/9_SichaekRegister';
// 수입수수료 등록
import TransferFundStatement from '../../pages/user/5_commission/0_income/0_TransferFundStatement';
// 지급수수료정산
import PaymentByPolicy from '../../pages/user/5_commission/1_payment/0_ByPolicy';
import PaymentByAgent from '../../pages/user/5_commission/1_payment/1_ByAgent';
import PaymentDetail from '../../pages/user/5_commission/1_payment/6_Detail';
import PaymentDetailStd from '../../pages/user/5_commission/1_payment/2_DetailStd';
import PaymentAgentStatus from '../../pages/user/5_commission/1_payment/3_AgentStatus';
import CommissionListStd from '../../pages/user/5_commission/1_payment/4_ListStd';
import CommissionListCollection from '../../pages/user/5_commission/1_payment/5_ListCollection';
// 적립금 미환수
import ReserveMgmt from '../../pages/user/5_commission/2_reserve/0_ReserveMgmt';
import Unreturned from '../../pages/user/5_commission/2_reserve/1_Unreturned';
import RiskDeposit from '../../pages/user/5_commission/2_reserve/2_RiskDeposit';
import RiskDepositBalance from '../../pages/user/5_commission/2_reserve/3_RiskDepositBalance';
// 예외처리
import ExceptionIncomePayment from '../../pages/user/5_commission/3_exception/0_IncomePayment';
// 수당명세서
import AllowanceOrg from '../../pages/user/5_commission/4_allowance/0_AllowanceOrg';
import AllowancePersonal from '../../pages/user/5_commission/4_allowance/1_AllowancePersonal';
import AllowanceBu from '../../pages/user/5_commission/4_allowance/2_AllowanceBu';
import AllowanceBuPeriod from '../../pages/user/5_commission/4_allowance/3_AllowanceBuPeriod';
import SichaekOrg from '../../pages/user/5_commission/4_allowance/4_SichaekOrg';

// ── 6. 경리회계 ──
// 입출금관리
import FcAccountTransfer from '../../pages/user/6_accounting/0_deposit-withdrawal/0_FcAccountTransfer';
import HoldPerson from '../../pages/user/6_accounting/0_deposit-withdrawal/1_HoldPerson';
// 사업단 회계
import CashReport from '../../pages/user/6_accounting/1_bu-accounting/0_CashReport';
import CashReportEtc from '../../pages/user/6_accounting/1_bu-accounting/1_CashReportEtc';
import TaxInvoice from '../../pages/user/6_accounting/1_bu-accounting/2_TaxInvoice';
import BuProfitLoss from '../../pages/user/6_accounting/1_bu-accounting/3_BuProfitLoss';
// 소득관리
import FcAllowanceDetail from '../../pages/user/6_accounting/2_income-mgmt/0_FcAllowanceDetail';
import FcIncomeDetail from '../../pages/user/6_accounting/2_income-mgmt/1_FcIncomeDetail';
// 소득정산
import IncomeSettlement from '../../pages/user/6_accounting/3_income-settlement/0_IncomeSettlement';
import IncomeSettlementLedger from '../../pages/user/6_accounting/3_income-settlement/1_IncomeSettlementLedger';
// 수수료지급
import CommissionPaymentStatus from '../../pages/user/6_accounting/4_commission-payment/0_CommissionPaymentStatus';
// 사업소득
import BusinessIncomeDeclaration from '../../pages/user/6_accounting/5_business-income/0_BusinessIncomeDeclaration';
// 4대보험
import InsuranceManagement from '../../pages/user/6_accounting/6_insurance/0_InsuranceManagement';

// ── 7. 준법감시 ──
// 0. 준법게시판
import ComplianceMgmtBoard from '../../pages/user/7_compliance/0_board/0_MgmtBoard';
import RegulationMgmt from '../../pages/user/7_compliance/0_board/1_RegulationMgmt';
import ComplianceForms from '../../pages/user/7_compliance/0_board/2_ComplianceForms';
// 1. 교육운영
import CourseCompletion from '../../pages/user/7_compliance/1_edu/0_CourseCompletion';
import CompleteSalesTarget from '../../pages/user/7_compliance/1_edu/1_CompleteSalesTarget';
// 2. 민원 및 불완전판매 관리
import ComplaintMgmt from '../../pages/user/7_compliance/2_complaint-incomplete/0_ComplaintMgmt';
import InsuranceVoc from '../../pages/user/7_compliance/2_complaint-incomplete/1_InsuranceVoc';
import IncompleteSalesMgmt from '../../pages/user/7_compliance/2_complaint-incomplete/2_IncompleteSalesMgmt';
import IncompleteSalesStats from '../../pages/user/7_compliance/2_complaint-incomplete/3_IncompleteSalesStats';
import RealtimeReport from '../../pages/user/7_compliance/2_complaint-incomplete/4_RealtimeReport';
// 3. Sales Monitoring
import HighAmountLapse from '../../pages/user/7_compliance/3_sales-monitoring/0_HighAmountLapse';
import WholeLifeMulti from '../../pages/user/7_compliance/3_sales-monitoring/1_WholeLifeMulti';
import InactiveAgent from '../../pages/user/7_compliance/3_sales-monitoring/2_InactiveAgent';
import DuplicateContract from '../../pages/user/7_compliance/3_sales-monitoring/3_DuplicateContract';
import MonthEndConcentrated from '../../pages/user/7_compliance/3_sales-monitoring/4_MonthEndConcentrated';
import RecruiterCollectorDiff from '../../pages/user/7_compliance/3_sales-monitoring/5_RecruiterCollectorDiff';
import MultiContractAgent from '../../pages/user/7_compliance/3_sales-monitoring/6_MultiContractAgent';
import SelfContract from '../../pages/user/7_compliance/3_sales-monitoring/7_SelfContract';
import RetentionDetail from '../../pages/user/7_compliance/3_sales-monitoring/8_RetentionDetail';
import OverdueRate from '../../pages/user/7_compliance/3_sales-monitoring/9_OverdueRate';
import InterestContract from '../../pages/user/7_compliance/3_sales-monitoring/10_InterestContract';
import HrCautionPerson from '../../pages/user/7_compliance/3_sales-monitoring/11_HrCautionPerson';
// 4. 점검관리
import WrittenStats from '../../pages/user/7_compliance/4_inspection/0_WrittenStats';
import FieldInspectionHistory from '../../pages/user/7_compliance/4_inspection/1_FieldInspectionHistory';
import FieldInspectionStats from '../../pages/user/7_compliance/4_inspection/2_FieldInspectionStats';
// 5. 제재현황
import RootSanction from '../../pages/user/7_compliance/5_sanction/0_RootSanction';
import InstitutionSanction from '../../pages/user/7_compliance/5_sanction/1_InstitutionSanction';
import SanctionStats from '../../pages/user/7_compliance/5_sanction/2_SanctionStats';
import RiskMonitoringIndicator from '../../pages/user/7_compliance/6_report/11_RiskMonitoringIndicator';
import FssInspectionData from '../../pages/user/7_compliance/6_report/12_FssInspectionData';
// 6. 보고서
import RealtimeIndicator from '../../pages/user/7_compliance/6_report/0_RealtimeIndicator';
import InsuranceAgencyStatus from '../../pages/user/7_compliance/6_report/1_InsuranceAgencyStatus';
import BranchCommissionStatus from '../../pages/user/7_compliance/6_report/2_BranchCommissionStatus';
import NewContractLife from '../../pages/user/7_compliance/6_report/3_NewContractLife';
import NewContractNonlife from '../../pages/user/7_compliance/6_report/4_NewContractNonlife';
import AssocBranchPerformance from '../../pages/user/7_compliance/6_report/5_AssocBranchPerformance';
import AgentRetention13 from '../../pages/user/7_compliance/6_report/6_AgentRetention13';
import AgentActivityRate from '../../pages/user/7_compliance/6_report/7_AgentActivityRate';
import InternalControlCheck from '../../pages/user/7_compliance/6_report/8_InternalControlCheck';
import SelfActionResult from '../../pages/user/7_compliance/6_report/9_SelfActionResult';
import AgentMandatoryEdu from '../../pages/user/7_compliance/6_report/10_AgentMandatoryEdu';
// 7. 리스크관리(RMS)
import RmsDataUpload from '../../pages/user/7_compliance/7_rms/0_DataUpload';
import RmsResult from '../../pages/user/7_compliance/7_rms/1_Result';
import RmsWeight from '../../pages/user/7_compliance/7_rms/2_Weight';
import RmsBuDistribution from '../../pages/user/7_compliance/7_rms/3_BuDistribution';
import RmsOrgResidualRisk from '../../pages/user/7_compliance/7_rms/4_OrgResidualRisk';

// ── 8. 자동차 ──
import AutoContractRegister from '../../pages/user/8_auto/0_contract/0_AutoContractRegister';
import AutoContractStatus from '../../pages/user/8_auto/0_contract/1_AutoContractStatus';
import ExpiryList from '../../pages/user/8_auto/0_contract/2_ExpiryList';
import PaymentEndorsement from '../../pages/user/8_auto/0_contract/3_PaymentEndorsement';
// 비교견적
import CompareRegister from '../../pages/user/8_auto/1_compare/0_CompareRegister';
import CompareStatus from '../../pages/user/8_auto/1_compare/1_CompareStatus';
// 자동차게시판
import AutoNotice from '../../pages/user/8_auto/2_board/0_AutoNotice';
import CompareVerification from '../../pages/user/8_auto/2_board/1_CompareVerification';
// 기초자료
import BasicDataList from '../../pages/user/8_auto/3_basic-data/0_BasicDataList';

// ── 9. 본사업무 ──
import HqWorkGeneral from '../../pages/user/9_hq-work/0_main/0_General';
import PopupMgmt from '../../pages/user/9_hq-work/1_system/0_PopupMgmt';
import TestMenu from '../../pages/user/9_hq-work/1_system/1_TestMenu';
import OvFlatRateRule from '../../pages/user/9_hq-work/1_system/2_OvFlatRateRule';

// ── 10. 약관조회 ──
import RootAIPage from '../../pages/user/10_rag/1_root-ai-page/0_RootAIPage';
import OpenSearchPage from '../../pages/user/10_rag/2_opensearch-page/0_OpenSearchPage';

// ── 그룹웨어 (전자결재 + 알림센터) ──
import ApprovalCompose from '../../pages/user/11_groupware/0_approval/0_ApprovalCompose';
import ApprovalBox from '../../pages/user/11_groupware/0_approval/1_ApprovalBox';
import ApprovalDetail from '../../pages/user/11_groupware/0_approval/2_ApprovalDetail';
import ApprovalLineRule from '../../pages/user/11_groupware/0_approval/3_ApprovalLineRule';
import NotificationCenter from '../../pages/user/11_groupware/1_notification/0_NotificationCenter';
// 그룹웨어 확장 (B)
import LeaveRequest from '../../pages/user/11_groupware/2_leave/0_LeaveRequest';
import LeaveApproval from '../../pages/user/11_groupware/2_leave/1_LeaveApproval';
import Attendance from '../../pages/user/11_groupware/3_attendance/0_Attendance';
import ExpenseRequest from '../../pages/user/11_groupware/4_expense/0_ExpenseRequest';
import ExpenseApproval from '../../pages/user/11_groupware/4_expense/1_ExpenseApproval';
import WorkReport from '../../pages/user/11_groupware/5_report/0_WorkReport';
import Todo from '../../pages/user/11_groupware/6_todo/0_Todo';
import Reservation from '../../pages/user/11_groupware/7_reservation/0_Reservation';
import OrgChart from '../../pages/user/11_groupware/8_orgchart/0_OrgChart';
import SurveyPage from '../../pages/user/11_groupware/9_survey/0_Survey';

// ── 상담지원 결제센터 (C) ──
import ProductMaster from '../../pages/user/12_payment/0_products/0_ProductMaster';
import PaymentRequest from '../../pages/user/12_payment/1_request/0_PaymentRequest';
import PaymentConfirm from '../../pages/user/12_payment/2_confirm/0_PaymentConfirm';
import Refund from '../../pages/user/12_payment/3_refund/0_Refund';
import Credit from '../../pages/user/12_payment/4_credit/0_Credit';
import PaymentSettlement from '../../pages/user/12_payment/5_settlement/0_Settlement';
import PaymentStats from '../../pages/user/12_payment/6_stats/0_PaymentStats';

// ── 채권·통지 자동화센터 (D) ──
import NoticeCompose from '../../pages/user/13_notice/0_compose/0_NoticeCompose';
import NoticeBox from '../../pages/user/13_notice/1_box/0_NoticeBox';
import SendMgmt from '../../pages/user/13_notice/2_send/0_SendMgmt';
import TemplateMgmt from '../../pages/user/13_notice/3_template/0_TemplateMgmt';
import DocDesign from '../../pages/user/13_notice/4_design/0_DocDesign';
import Followup from '../../pages/user/13_notice/5_followup/0_Followup';

// ── 준법 광고심의·블랙리스트 (E) ──
import AdReview from '../../pages/user/7_compliance/8_ad-review/0_AdReview';
import IllegalAd from '../../pages/user/7_compliance/8_ad-review/1_IllegalAd';
import Blacklist from '../../pages/user/7_compliance/8_ad-review/2_Blacklist';
// ── 시스템관리 (E) ──
import MenuAuth from '../../pages/user/9_hq-work/2_admin-system/0_MenuAuth';
import FormMgmt from '../../pages/user/9_hq-work/2_admin-system/1_FormMgmt';
import CodeMgmt from '../../pages/user/9_hq-work/2_admin-system/2_CodeMgmt';
import ExcelLog from '../../pages/user/9_hq-work/2_admin-system/3_ExcelLog';

// ── 보강 묶음 (F) ──
import CorpCard from '../../pages/user/6_accounting/7_corp-card/0_CorpCard';
import CorpCardExpense from '../../pages/user/6_accounting/7_corp-card/1_Expense';
import SichaekIncome from '../../pages/user/5_commission/6_sichaek/0_SichaekIncome';
import SichaekPayment from '../../pages/user/5_commission/6_sichaek/1_SichaekPayment';
import GoodsSichaek from '../../pages/user/5_commission/6_sichaek/2_GoodsSichaek';
import Rule1200Check from '../../pages/user/5_commission/7_rule1200/0_Rule1200Check';
import ConfirmationMatch from '../../pages/user/3_contract/2_insurance-compare/1_ConfirmationMatch';
import ConfirmationStats from '../../pages/user/3_contract/2_insurance-compare/2_ConfirmationStats';
import CertifiedAgent from '../../pages/user/2_hr/3_employee-mgmt/9_CertifiedAgent';
import DbDistribution from '../../pages/user/9_hq-work/3_db-distribution/0_DbDistribution';
import DbStats from '../../pages/user/9_hq-work/3_db-distribution/1_DbStats';

// ── 11. 관리자 ──
// 대시보드
import AdminDashboard from '../../pages/admin/0_dashboard/0_Dashboard';
// 사내 메신저
import Messenger from '../../pages/admin/1_messenger/0_Messenger';
// 설계사관리
import PlannerList from '../../pages/admin/1_planner-mgmt/0_PlannerList';
import PlannerApproval from '../../pages/admin/1_planner-mgmt/1_PlannerApproval';
// DB상품관리
import ProductMgmt from '../../pages/admin/2_db-product/0_ProductMgmt';
// 지원관리
import DesignRequest from '../../pages/admin/3_support/0_DesignRequest';
import ConciergeRequest from '../../pages/admin/3_support/1_ConciergeRequest';
// 교육관리
import AdminLectureList from '../../pages/admin/4_education/0_LectureList';
import LectureRegister from '../../pages/admin/4_education/1_LectureRegister';
import StudentMgmt from '../../pages/admin/4_education/2_StudentMgmt';
// 정산관리
import DbSalesHistory from '../../pages/admin/5_settlement/0_DbSalesHistory';
import AdminPointPayment from '../../pages/admin/5_settlement/1_PointPayment';
import AdminPerformancePage from '../../pages/admin/5_settlement/2_Performance';
import AdminPaymentPage from '../../pages/admin/5_settlement/3_Payment';
import AdminStatistics from '../../pages/admin/5_settlement/4_Statistics';
// 게시판관리
import AdminNoticeMgmt from '../../pages/admin/6_board-mgmt/0_NoticeMgmt';
import AdminPopupBanner from '../../pages/admin/6_board-mgmt/1_PopupBanner';
import TermsPolicy from '../../pages/admin/6_board-mgmt/2_TermsPolicy';
import FaqMgmt from '../../pages/admin/6_board-mgmt/3_FaqMgmt';
import InquiryMgmt from '../../pages/admin/6_board-mgmt/4_InquiryMgmt';
// 시스템설정
import AdminAccountPage from '../../pages/admin/7_system/0_AdminAccount';
import SecuritySettings from '../../pages/admin/7_system/1_SecuritySettings';
import SystemLogPage from '../../pages/admin/7_system/2_SystemLog';
import DisplaySettings from '../../pages/admin/7_system/3_DisplaySettings';

/**
 * Path-to-Component mapping for all authenticated routes.
 * Used by KeepAliveOutlet to render tab components without React Router remounting.
 */
export const routeMap: Record<string, ComponentType> = {

  // ── 1. 커뮤니티 ──
  '/community/bu-head/board': BuHeadBoard,
  '/community/comm-fee/transfer-fund': CommFeeTransferFund,
  '/community/comm-fee/regulation': CommFeeRegulation,
  '/community/comm-fee/product-performance': ProductPerformance,
  '/community/company-notice/notice': CompanyNotice,
  '/community/company-notice/contract': CompanyContract,
  '/community/company-notice/compliance': CompanyCompliance,
  '/community/company-notice/regulation': CompanyRegulation,
  '/community/company-notice/etc': CompanyEtc,
  '/community/company-notice/hr-docs': HrDocs,
  '/community/company-notice/insurance-manual': InsuranceManual,
  '/community/product-edu/hq-product': HqProduct,
  '/community/product-edu/life-insurance': LifeInsurance,
  '/community/product-edu/non-life-insurance': NonLifeInsurance,
  '/community/product-edu/video': Video,
  '/community/product-edu/new-sales': NewSales,
  '/community/product-edu/marketing-edu': MarketingEdu,
  '/community/product-edu/insurance-tax': InsuranceTax,
  '/community/product-edu/old-edu-video': OldEduVideo,
  '/community/product-edu/old-product': OldProduct,
  '/community/work-contact/appointment-status': WorkContactAppointmentStatus,
  '/community/work-contact/notice': WorkContactNotice,
  '/community/work-contact/forms': WorkContactForms,
  '/community/work-contact/office-share': OfficeShare,
  '/community/bu-board/meta-rich': MetaRich,
  '/community/bu-board/root-value': RootValue,
  '/community/bu-board/root-finance': RootFinance,
  '/community/bu-board/root-inshu': RootInshu,
  '/community/bu-board/mirae-life': MiraeLife,
  '/community/bu-board/root-life': RootLife,
  '/community/bu-board/root-direct': RootDirect,
  '/community/bu-board/root-wealth': RootWealth,
  '/community/bu-board/woorinara': Woorinara,
  '/community/bu-board/inshu-asset': InshuAsset,
  '/community/bu-board/finance-plaza': FinancePlaza,
  '/community/bu-board/green-asset': GreenAsset,
  '/community/bu-board/root-solomon': RootSolomon,
  '/community/bu-board/root-gwangju': RootGwangju,
  '/community/bu-board/root-f': RootF,
  '/community/bu-board/root-nsi': RootNsi,
  '/community/hq-board/work-board': WorkBoard,
  '/community/hq-board/hq-regulation': HqRegulation,

  // ── 2. 인사조직 ──
  '/hr/org-basic/org-code': OrgCode,
  '/hr/org-basic/org-status': OrgStatus,
  '/hr/org-basic/insurance-branch-code': InsuranceBranchCode,
  '/hr/org-basic/insurance-branch-code-hq': InsuranceBranchCodeHq,
  '/hr/org-basic/assoc-branch-request': AssocBranchRequest,
  '/hr/org-basic/assoc-branch-status': AssocBranchStatus,
  '/hr/org-basic/duty-contact': DutyContact,
  '/hr/branch-asset/branch-lease': BranchLease,
  '/hr/branch-asset/insurance-it-request': InsuranceItRequest,
  '/hr/branch-asset/bu-it-equipment': BuItEquipment,
  '/hr/candidate/register': CandidateRegister,
  '/hr/candidate/rejoin-transfer': RejoinTransfer,
  '/hr/employee-mgmt/info-admin': EmployeeInfoAdmin,
  '/hr/employee-mgmt/info': EmployeeInfo,
  '/hr/employee-mgmt/status': EmployeeStatus,
  '/hr/employee-mgmt/branch-headcount': BranchHeadcount,
  '/hr/employee-mgmt/agent-code-bu': AgentCodeBu,
  '/hr/employee-mgmt/agent-code-insurance': AgentCodeInsurance,
  '/hr/employee-mgmt/agent-code-employee': AgentCodeEmployee,
  '/hr/employee-mgmt/continuing-edu': ContinuingEdu,
  '/hr/employee-mgmt/fc-self-survey': FCSelfSurvey,
  '/hr/insurance-request/appointment-branch': AppointmentBranch,
  '/hr/insurance-request/appointment-mgmt': AppointmentMgmt,
  '/hr/insurance-request/dismissal': Dismissal,
  '/hr/insurance-request/transfer': TransferRequest,
  '/hr/insurance-request/branch-code-request': BranchCodeRequest,
  '/hr/insurance-request/fc-hr-form': FcHrForm,
  '/hr/resignation/mgmt': ResignationMgmt,
  '/hr/certificate-mgmt/issue': CertificateIssue,
  '/hr/certificate-mgmt/fc-income-list': FcIncomeList,
  '/hr/financial-guarantee/seoul-guarantee': SeoulGuarantee,
  '/hr/financial-guarantee/history': GuaranteeHistory,
  '/hr/financial-guarantee/court-docs': CourtDocs,
  '/hr/financial-guarantee/performance-guarantee': PerformanceGuarantee,
  '/hr/office-staff-mgmt/hq-it-equipment': HqItEquipment,
  '/hr/bu-support/corp-docs-request': CorpDocsRequest,
  '/hr/bu-support/seal-ledger': SealLedger,
  '/hr/bu-support/bu-password': BuPassword,

  // ── 3. 계약관리 ──
  '/contract/hq/new-contract-closing': NewContractClosing,
  '/contract/hq/contract-status': ContractStatusHQ,
  '/contract/hq/non-maintained': NonMaintained,
  '/contract/hq/collection-contract': CollectionContract,
  '/contract/hq/contract-status-org': ContractStatusOrg,
  '/contract/hq/retention-confirmed': RetentionConfirmed,
  '/contract/hq/retention-high': RetentionHigh,
  '/contract/hq/data-upload': DataUpload,
  '/contract/business-unit/register': ContractRegister,
  '/contract/business-unit/status-org': ContractStatusBUOrg,
  '/contract/business-unit/simple-register': SimpleContractRegister,
  '/contract/business-unit/share-status': ShareStatus,
  '/contract/insurance-compare/confirmation-print': ConfirmationPrint,
  '/contract/collection-transfer/inquiry': CollectionTransferInquiry,

  // ── 4. 통계관리 ──
  '/stats/closing-hq/daily-report': DailyReportHq,
  '/stats/closing-hq/insurance-rank': InsuranceRankHq,
  '/stats/closing-hq/performance-summary': PerformanceSummaryHq,
  '/stats/closing-hq/insurance-status': InsuranceStatusHq,
  '/stats/closing-hq/monthly-performance': MonthlyPerformanceHq,
  '/stats/closing-hq/dept-rank': DeptRankHq,
  '/stats/closing-bu/daily-report': DailyReportBu,
  '/stats/closing-bu/insurance-rank': InsuranceRankBu,
  '/stats/closing-bu/performance-summary': PerformanceSummaryBu,
  '/stats/closing-bu/insurance-status': InsuranceStatusBu,
  '/stats/closing-bu/monthly-performance': MonthlyPerformanceBu,
  '/stats/closing-bu/dept-rank': DeptRankBu,

  // ── 5. 수수료 ──
  '/commission/rule/employee-pay-rate': EmployeePayRate,
  '/commission/rule/commission-rule-income': CommissionRuleIncome,
  '/commission/rule/contract-upload': CommissionContractUpload,
  '/commission/rule/mcb': CommissionRuleMCB,
  '/commission/rule/commission-rule-standard': CommissionRuleStandard,
  '/commission/rule/employee-pay-rate-std': EmployeePayRateStandard,
  '/commission/rule/contract-upload-std': CommissionRuleStandard, // 수수료계약업로드(표준) — 임시
  '/commission/rule/ov-org': CommissionOVOrg,
  '/commission/rule/refund-std': RefundRuleRegistration,
  '/commission/rule/mcb-upload': MCBUpload,
  '/commission/rule/sichaek-register': SichaekRegister,
  '/commission/income/transfer-fund-statement': TransferFundStatement,
  '/commission/payment/by-policy': PaymentByPolicy,
  '/commission/payment/by-agent': PaymentByAgent,
  '/commission/payment/detail': PaymentDetail,
  '/commission/payment/detail-std': PaymentDetailStd,
  '/commission/payment/agent-status': PaymentAgentStatus,
  '/commission/payment/list-std': CommissionListStd,
  '/commission/payment/list-collection': CommissionListCollection,
  '/commission/reserve/mgmt': ReserveMgmt,
  '/commission/reserve/unreturned': Unreturned,
  '/commission/reserve/risk-deposit': RiskDeposit,
  '/commission/reserve/risk-deposit-balance': RiskDepositBalance,
  '/commission/exception/income-payment': ExceptionIncomePayment,
  '/commission/allowance/org': AllowanceOrg,
  '/commission/allowance/personal': AllowancePersonal,
  '/commission/allowance/bu': AllowanceBu,
  '/commission/allowance/bu-period': AllowanceBuPeriod,
  '/commission/sichaek/org': SichaekOrg,

  // ── 6. 경리회계 ──
  '/accounting/deposit-withdrawal/fc-account-transfer': FcAccountTransfer,
  '/accounting/deposit-withdrawal/hold-person': HoldPerson,
  '/accounting/bu-accounting/cash-report': CashReport,
  '/accounting/bu-accounting/cash-report-etc': CashReportEtc,
  '/accounting/bu-accounting/tax-invoice': TaxInvoice,
  '/accounting/bu-accounting/bu-profit-loss': BuProfitLoss,
  '/accounting/income-mgmt/fc-allowance-detail': FcAllowanceDetail,
  '/accounting/income-mgmt/fc-income-detail': FcIncomeDetail,
  '/accounting/income-settlement/income-settlement': IncomeSettlement,
  '/accounting/income-settlement/income-settlement-ledger': IncomeSettlementLedger,
  '/accounting/commission-payment/commission-payment-status': CommissionPaymentStatus,
  '/accounting/business-income/business-income-declaration': BusinessIncomeDeclaration,
  '/accounting/insurance/insurance-management': InsuranceManagement,

  // ── 7. 준법감시 ──
  '/compliance/board/mgmt-board': ComplianceMgmtBoard,
  '/compliance/board/regulation-mgmt': RegulationMgmt,
  '/compliance/board/forms': ComplianceForms,
  '/compliance/edu/course-completion': CourseCompletion,
  '/compliance/edu/complete-sales-target': CompleteSalesTarget,
  '/compliance/complaint/mgmt': ComplaintMgmt,
  '/compliance/complaint/insurance-voc': InsuranceVoc,
  '/compliance/incomplete-sales/mgmt': IncompleteSalesMgmt,
  '/compliance/incomplete-sales/stats': IncompleteSalesStats,
  '/compliance/realtime-monitoring/report': RealtimeReport,
  '/compliance/intensive/high-amount-lapse': HighAmountLapse,
  '/compliance/intensive/whole-life-multi': WholeLifeMulti,
  '/compliance/intensive/inactive-agent': InactiveAgent,
  '/compliance/intensive/duplicate-contract': DuplicateContract,
  '/compliance/monitoring/month-end-concentrated': MonthEndConcentrated,
  '/compliance/monitoring/recruiter-collector-diff': RecruiterCollectorDiff,
  '/compliance/monitoring/multi-contract-agent': MultiContractAgent,
  '/compliance/monitoring/self-contract': SelfContract,
  '/compliance/monitoring/retention-detail': RetentionDetail,
  '/compliance/monitoring/overdue-rate': OverdueRate,
  '/compliance/interest-hr/interest-contract': InterestContract,
  '/compliance/interest-hr/hr-caution-person': HrCautionPerson,
  '/compliance/self-inspection/written-stats': WrittenStats,
  '/compliance/field-inspection/history': FieldInspectionHistory,
  '/compliance/field-inspection/stats': FieldInspectionStats,
  '/compliance/sanction/root': RootSanction,
  '/compliance/sanction/institution': InstitutionSanction,
  '/compliance/sanction/stats': SanctionStats,
  '/compliance/risk-report/risk-monitoring-indicator': RiskMonitoringIndicator,
  '/compliance/periodic-report/fss-inspection-data': FssInspectionData,
  '/compliance/risk-report/realtime-indicator': RealtimeIndicator,
  '/compliance/periodic-report/insurance-agency-status': InsuranceAgencyStatus,
  '/compliance/periodic-report/branch-commission-status': BranchCommissionStatus,
  '/compliance/periodic-report/new-contract-life': NewContractLife,
  '/compliance/periodic-report/new-contract-nonlife': NewContractNonlife,
  '/compliance/periodic-report/assoc-branch-performance': AssocBranchPerformance,
  '/compliance/periodic-report/agent-retention-13': AgentRetention13,
  '/compliance/periodic-report/agent-activity-rate': AgentActivityRate,
  '/compliance/periodic-report/internal-control-check': InternalControlCheck,
  '/compliance/periodic-report/self-action-result': SelfActionResult,
  '/compliance/periodic-report/agent-mandatory-edu': AgentMandatoryEdu,
  '/compliance/rms/data-upload': RmsDataUpload,
  '/compliance/rms/result': RmsResult,
  '/compliance/rms/weight': RmsWeight,
  '/compliance/rms/bu-distribution': RmsBuDistribution,
  '/compliance/rms/org-residual-risk': RmsOrgResidualRisk,

  // ── 8. 자동차 ──
  '/auto/contract/register': AutoContractRegister,
  '/auto/contract/status': AutoContractStatus,
  '/auto/contract/expiry-list': ExpiryList,
  '/auto/contract/payment-endorsement': PaymentEndorsement,
  '/auto/compare/register': CompareRegister,
  '/auto/compare/status': CompareStatus,
  '/auto/board/notice': AutoNotice,
  '/auto/board/compare-verification': CompareVerification,
  '/auto/basic-data/list': BasicDataList,

  // ── 9. 본사업무 ──
  '/hq-work/main/general': HqWorkGeneral,
  '/hq-work/system/popup-mgmt': PopupMgmt,
  '/hq-work/system/test-menu': TestMenu,
  '/hq-work/system/ov-flat-rate': OvFlatRateRule,

  // ── 10. 루트 AI ──
  '/rag/root-ai': RootAIPage,
  '/rag/opensearch': OpenSearchPage,

  // ── 그룹웨어 (전자결재 + 알림센터) ──
  '/groupware/approval/compose': ApprovalCompose,
  '/groupware/approval/box': ApprovalBox,
  '/groupware/approval/detail': ApprovalDetail,
  '/groupware/approval/line-rule': ApprovalLineRule,
  '/groupware/notification': NotificationCenter,
  '/groupware/leave': LeaveRequest,
  '/groupware/leave/approval': LeaveApproval,
  '/groupware/attendance': Attendance,
  '/groupware/expense': ExpenseRequest,
  '/groupware/expense/approval': ExpenseApproval,
  '/groupware/work-report': WorkReport,
  '/groupware/todo': Todo,
  '/groupware/reservation': Reservation,
  '/groupware/orgchart': OrgChart,
  '/groupware/survey': SurveyPage,

  // ── 상담지원 결제센터 (C) ──
  '/payment/products': ProductMaster,
  '/payment/request': PaymentRequest,
  '/payment/confirm': PaymentConfirm,
  '/payment/refund': Refund,
  '/payment/credit': Credit,
  '/payment/settlement': PaymentSettlement,
  '/payment/stats': PaymentStats,

  // ── 채권·통지 자동화센터 (D) ──
  '/notice/compose': NoticeCompose,
  '/notice/box': NoticeBox,
  '/notice/send': SendMgmt,
  '/notice/template': TemplateMgmt,
  '/notice/design': DocDesign,
  '/notice/followup': Followup,

  // ── 준법 광고심의·블랙리스트 (E) ──
  '/compliance/ad-review/review': AdReview,
  '/compliance/ad-review/illegal': IllegalAd,
  '/compliance/ad-review/blacklist': Blacklist,

  // ── 시스템관리 (E) ──
  '/hq-work/admin-system/menu-auth': MenuAuth,
  '/hq-work/admin-system/form': FormMgmt,
  '/hq-work/admin-system/code': CodeMgmt,
  '/hq-work/admin-system/excel-log': ExcelLog,

  // ── 경리회계 보강 (F) ──
  '/accounting/corp-card/card': CorpCard,
  '/accounting/corp-card/expense': CorpCardExpense,

  // ── 수수료 시책 (F) ──
  '/commission/sichaek/income': SichaekIncome,
  '/commission/sichaek/payment': SichaekPayment,
  '/commission/sichaek/goods': GoodsSichaek,
  '/commission/rule-1200/check': Rule1200Check,

  // ── 계약 확인서 (F) ──
  '/contract/insurance-compare/match': ConfirmationMatch,
  '/contract/insurance-compare/stats': ConfirmationStats,

  // ── 인사 우수인증설계사 (F) ──
  '/hr/employee-mgmt/certified-agent': CertifiedAgent,

  // ── 본사업무 DB영업 (F) ──
  '/hq-work/db-distribution/distribute': DbDistribution,
  '/hq-work/db-distribution/stats': DbStats,

  // ── 11. 관리자 ──
  '/admin/dashboard': AdminDashboard,
  '/messenger': Messenger,
  '/admin/planner/list': PlannerList,
  '/admin/planner/approval': PlannerApproval,
  '/admin/db-product/mgmt': ProductMgmt,
  '/admin/support/design-request': DesignRequest,
  '/admin/support/concierge-request': ConciergeRequest,
  '/admin/education/lecture-list': AdminLectureList,
  '/admin/education/lecture-register': LectureRegister,
  '/admin/education/student-mgmt': StudentMgmt,
  '/admin/settlement/db-sales': DbSalesHistory,
  '/admin/settlement/point-payment': AdminPointPayment,
  '/admin/settlement/performance': AdminPerformancePage,
  '/admin/settlement/payment': AdminPaymentPage,
  '/admin/settlement/statistics': AdminStatistics,
  '/admin/board/notice': AdminNoticeMgmt,
  '/admin/board/popup-banner': AdminPopupBanner,
  '/admin/board/terms-policy': TermsPolicy,
  '/admin/board/faq': FaqMgmt,
  '/admin/board/inquiry': InquiryMgmt,
  '/admin/system/account': AdminAccountPage,
  '/admin/system/security': SecuritySettings,
  '/admin/system/log': SystemLogPage,
  '/admin/system/display': DisplaySettings,
};
