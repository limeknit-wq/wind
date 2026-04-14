/** 관리자(Admin) 모듈 타입 정의 */

/** 설계사(플래너) */
export interface Planner {
  id: number;
  plannerCode: string;
  name: string;
  phone: string;
  email: string;
  businessUnit: string;
  branch: string;
  status: string;
  joinDate: string;
  licenseNumber: string;
  licenseExpiry: string;
}

/** 설계사 승인 요청 */
export interface PlannerApprovalItem {
  id: number;
  plannerCode: string;
  name: string;
  requestType: string;
  requestDate: string;
  businessUnit: string;
  branch: string;
  status: string;
  approver: string;
  approvedDate: string;
}

/** DB상품 */
export interface DbProduct {
  id: number;
  productCode: string;
  productName: string;
  category: string;
  insuranceCompany: string;
  saleStartDate: string;
  saleEndDate: string;
  status: string;
  price: number;
  description: string;
}

/** 설계지원 요청 */
export interface DesignRequest {
  id: number;
  requestNo: string;
  requestDate: string;
  plannerName: string;
  plannerCode: string;
  customerName: string;
  productType: string;
  status: string;
  assignee: string;
  completedDate: string;
}

/** 컨시어지 요청 */
export interface ConciergeRequest {
  id: number;
  requestNo: string;
  requestDate: string;
  plannerName: string;
  customerName: string;
  serviceType: string;
  status: string;
  assignee: string;
  completedDate: string;
  memo: string;
}

/** 강의(교육) */
export interface Lecture {
  id: number;
  lectureCode: string;
  title: string;
  instructor: string;
  category: string;
  startDate: string;
  endDate: string;
  location: string;
  capacity: number;
  enrolled: number;
  status: string;
}

/** 수강생 */
export interface Student {
  id: number;
  studentCode: string;
  name: string;
  plannerCode: string;
  lectureTitle: string;
  enrollDate: string;
  completionDate: string;
  status: string;
  score: number;
}

/** DB매출이력 */
export interface DbSalesHistory {
  id: number;
  salesDate: string;
  plannerCode: string;
  plannerName: string;
  productName: string;
  customerName: string;
  amount: number;
  status: string;
  paymentDate: string;
}

/** 포인트 지급 */
export interface PointPayment {
  id: number;
  paymentDate: string;
  plannerCode: string;
  plannerName: string;
  pointType: string;
  amount: number;
  description: string;
  status: string;
}

/** 실적 */
export interface AdminPerformance {
  id: number;
  yearMonth: string;
  businessUnit: string;
  branch: string;
  plannerCode: string;
  plannerName: string;
  contractCount: number;
  totalPremium: number;
  commission: number;
}

/** 정산(지급) */
export interface AdminPayment {
  id: number;
  paymentDate: string;
  plannerCode: string;
  plannerName: string;
  businessUnit: string;
  paymentType: string;
  amount: number;
  tax: number;
  netAmount: number;
  status: string;
}

/** 공지사항(CMS) */
export interface AdminNotice {
  id: number;
  title: string;
  category: string;
  content: string;
  author: string;
  createdDate: string;
  viewCount: number;
  isTop: boolean;
  status: string;
}

/** 팝업/배너 */
export interface PopupBanner {
  id: number;
  title: string;
  type: string;
  displayStartDate: string;
  displayEndDate: string;
  imageUrl: string;
  linkUrl: string;
  position: string;
  status: string;
}

/** 약관/정책 */
export interface TermsPolicy {
  id: number;
  title: string;
  category: string;
  version: string;
  effectiveDate: string;
  content: string;
  status: string;
  author: string;
  createdDate: string;
}

/** FAQ */
export interface FaqItem {
  id: number;
  category: string;
  question: string;
  answer: string;
  sortOrder: number;
  viewCount: number;
  status: string;
  createdDate: string;
}

/** 1:1 문의 */
export interface InquiryItem {
  id: number;
  inquiryNo: string;
  category: string;
  title: string;
  content: string;
  authorName: string;
  authorCode: string;
  createdDate: string;
  status: string;
  answer: string;
  answeredDate: string;
  answeredBy: string;
}

/** 관리자 계정 */
export interface AdminAccount {
  id: number;
  adminId: string;
  name: string;
  email: string;
  phone: string;
  role: string;
  department: string;
  status: string;
  lastLoginDate: string;
  createdDate: string;
}

/** 시스템 로그 */
export interface SystemLog {
  id: number;
  logDate: string;
  logTime: string;
  adminId: string;
  adminName: string;
  action: string;
  module: string;
  ipAddress: string;
  detail: string;
  result: string;
}
