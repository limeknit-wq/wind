export interface MenuItem {
  id: string;
  label: string;
  path?: string;
  children?: MenuItem[];
}

export const topMenuItems = [
  { id: 'community', label: '커뮤니티' },
  { id: 'hr', label: '인사조직' },
  { id: 'contract', label: '계약관리' },
  { id: 'stats', label: '통계관리' },
  { id: 'commission', label: '수수료' },
  { id: 'accounting', label: '경리회계' },
  { id: 'compliance', label: '준법감시' },
  { id: 'auto', label: '자동차' },
  { id: 'hq-work', label: '본사업무' },
  { id: 'rag', label: '약관조회' },
  { id: 'groupware', label: '그룹웨어' },
  { id: 'payment', label: '상담지원결제' },
  { id: 'notice', label: '채권·통지' },
];

export const sideMenuData: Record<string, MenuItem[]> = {
  'my-root': [
    {
      id: 'my-page',
      label: '마이페이지',
      children: [
        { id: 'my-info', label: '내정보', path: '/my-root/my-page/my-info' },
        { id: 'schedule', label: '일정관리', path: '/my-root/my-page/schedule' },
        { id: 'attendance', label: '출근관리', path: '/my-root/my-page/attendance' },
        { id: 'commission-personal', label: '수수료내역조회(본인)', path: '/my-root/my-page/commission-personal' },
        { id: 'commission-unit', label: '수수료내역조회(사업단)', path: '/my-root/my-page/commission-unit' },
        { id: 'certificate', label: '증명서신청발급', path: '/my-root/my-page/certificate' },
        { id: 'fc-income', label: 'FC소득신고출력', path: '/my-root/my-page/fc-income' },
      ],
    },
    {
      id: 'test',
      label: '테스트',
      children: [
        { id: 'splash-test', label: '스플래시 화면', path: '/my-root/test/splash' },
      ],
    },
    {
      id: 'office-staff',
      label: '내근사원',
      children: [
        { id: 'leave-request', label: '휴가신청', path: '/my-root/office-staff/leave-request' },
        { id: 'salary', label: '급여조회', path: '/my-root/office-staff/salary' },
      ],
    },
    {
      id: 'admin-dashboard',
      label: '대시보드',
      children: [
        { id: 'dashboard', label: '대시보드', path: '/admin/dashboard' },
      ],
    },
    {
      id: 'admin-planner',
      label: '설계사관리',
      children: [
        { id: 'planner-list', label: '설계사목록', path: '/admin/planner/list' },
        { id: 'planner-approval', label: '설계사승인', path: '/admin/planner/approval' },
      ],
    },
    {
      id: 'admin-db-product',
      label: 'DB상품관리',
      children: [
        { id: 'product-mgmt', label: 'DB상품관리', path: '/admin/db-product/mgmt' },
      ],
    },
    {
      id: 'admin-support',
      label: '지원관리',
      children: [
        { id: 'design-request', label: '설계지원요청', path: '/admin/support/design-request' },
        { id: 'concierge-request', label: '컨시어지요청', path: '/admin/support/concierge-request' },
      ],
    },
    {
      id: 'admin-education',
      label: '교육관리',
      children: [
        { id: 'lecture-list', label: '강의목록', path: '/admin/education/lecture-list' },
        { id: 'lecture-register', label: '강의등록', path: '/admin/education/lecture-register' },
        { id: 'student-mgmt', label: '수강생관리', path: '/admin/education/student-mgmt' },
      ],
    },
    {
      id: 'admin-settlement',
      label: '정산관리',
      children: [
        { id: 'db-sales', label: 'DB매출이력', path: '/admin/settlement/db-sales' },
        { id: 'point-payment', label: '포인트지급', path: '/admin/settlement/point-payment' },
        { id: 'performance', label: '실적현황', path: '/admin/settlement/performance' },
        { id: 'payment', label: '정산지급', path: '/admin/settlement/payment' },
        { id: 'statistics', label: '정산통계', path: '/admin/settlement/statistics' },
      ],
    },
    {
      id: 'admin-board-mgmt',
      label: '게시판관리',
      children: [
        { id: 'notice-mgmt', label: '공지사항관리', path: '/admin/board/notice' },
        { id: 'popup-banner', label: '팝업/배너관리', path: '/admin/board/popup-banner' },
        { id: 'terms-policy', label: '약관/정책관리', path: '/admin/board/terms-policy' },
        { id: 'faq-mgmt', label: 'FAQ관리', path: '/admin/board/faq' },
        { id: 'inquiry-mgmt', label: '1:1문의관리', path: '/admin/board/inquiry' },
      ],
    },
    {
      id: 'admin-system',
      label: '시스템설정',
      children: [
        { id: 'admin-account', label: '관리자계정', path: '/admin/system/account' },
        { id: 'security', label: '보안설정', path: '/admin/system/security' },
        { id: 'system-log', label: '시스템로그', path: '/admin/system/log' },
        { id: 'display-settings', label: '화면설정', path: '/admin/system/display' },
      ],
    },
  ],

  community: [
    {
      id: 'bu-head',
      label: '사업단장',
      children: [
        { id: 'bu-head-board', label: '사업단장', path: '/community/bu-head/board' },
      ],
    },
    {
      id: 'comm-fee',
      label: '수수료',
      children: [
        { id: 'transfer-fund', label: '이전자금', path: '/community/comm-fee/transfer-fund' },
        { id: 'comm-regulation', label: '규정(수수료)', path: '/community/comm-fee/regulation' },
        { id: 'product-performance', label: '상품별성적', path: '/community/comm-fee/product-performance' },
      ],
    },
    {
      id: 'company-notice',
      label: '전사공지',
      children: [
        { id: 'notice', label: '[회사]공지사항', path: '/community/company-notice/notice' },
        { id: 'contract-notice', label: '계약', path: '/community/company-notice/contract' },
        { id: 'compliance-notice', label: '준법', path: '/community/company-notice/compliance' },
        { id: 'regulation-notice', label: '규정', path: '/community/company-notice/regulation' },
        { id: 'etc-notice', label: '기타', path: '/community/company-notice/etc' },
        { id: 'hr-docs', label: '인사자료', path: '/community/company-notice/hr-docs' },
        { id: 'insurance-manual', label: '보험사메뉴얼', path: '/community/company-notice/insurance-manual' },
      ],
    },
    {
      id: 'product-edu',
      label: '상품(교육)',
      children: [
        { id: 'hq-product', label: '본사상품자료', path: '/community/product-edu/hq-product' },
        { id: 'life-insurance', label: '생명보험사', path: '/community/product-edu/life-insurance' },
        { id: 'non-life-insurance', label: '손해보험사', path: '/community/product-edu/non-life-insurance' },
        { id: 'video', label: '동영상자료', path: '/community/product-edu/video' },
        { id: 'new-sales', label: '(신)영업활용자료', path: '/community/product-edu/new-sales' },
        { id: 'marketing-edu', label: '마케팅및교육', path: '/community/product-edu/marketing-edu' },
        { id: 'insurance-tax', label: '실전보험과세금', path: '/community/product-edu/insurance-tax' },
        { id: 'old-edu-video', label: '(구)교육동영상', path: '/community/product-edu/old-edu-video' },
        { id: 'old-product', label: '(구)상품', path: '/community/product-edu/old-product' },
      ],
    },
    {
      id: 'work-contact',
      label: '업무연락',
      children: [
        { id: 'appointment-status', label: '위촉현황', path: '/community/work-contact/appointment-status' },
        { id: 'work-notice', label: '공지사항', path: '/community/work-contact/notice' },
        { id: 'forms', label: '양식', path: '/community/work-contact/forms' },
        { id: 'office-share', label: '사무실공유', path: '/community/work-contact/office-share' },
      ],
    },
    {
      id: 'bu-board',
      label: '사업단게시판',
      children: [
        { id: 'meta-rich', label: '메타리치', path: '/community/bu-board/meta-rich' },
        { id: 'root-value', label: '루트밸류', path: '/community/bu-board/root-value' },
        { id: 'root-finance', label: '루트금융서비스', path: '/community/bu-board/root-finance' },
        { id: 'root-inshu', label: '루트인슈', path: '/community/bu-board/root-inshu' },
        { id: 'mirae-life', label: '미래라이프', path: '/community/bu-board/mirae-life' },
        { id: 'root-life', label: '루트라이프', path: '/community/bu-board/root-life' },
        { id: 'root-direct', label: '루트다이렉트', path: '/community/bu-board/root-direct' },
        { id: 'root-wealth', label: '루트웰스', path: '/community/bu-board/root-wealth' },
        { id: 'woorinara', label: '우리나라', path: '/community/bu-board/woorinara' },
        { id: 'inshu-asset', label: '인슈에셋', path: '/community/bu-board/inshu-asset' },
        { id: 'finance-plaza', label: '금융프라자', path: '/community/bu-board/finance-plaza' },
        { id: 'green-asset', label: '푸른에셋', path: '/community/bu-board/green-asset' },
        { id: 'root-solomon', label: '루트솔로몬', path: '/community/bu-board/root-solomon' },
        { id: 'root-gwangju', label: '루트광주', path: '/community/bu-board/root-gwangju' },
        { id: 'root-f', label: '루트에프', path: '/community/bu-board/root-f' },
        { id: 'root-nsi', label: '루트엔에스아이', path: '/community/bu-board/root-nsi' },
      ],
    },
    {
      id: 'hq-board',
      label: '본사게시판',
      children: [
        { id: 'work-board', label: '업무게시판', path: '/community/hq-board/work-board' },
        { id: 'hq-regulation', label: '본사규정 및 기준', path: '/community/hq-board/hq-regulation' },
      ],
    },
  ],

  hr: [
    {
      id: 'org-basic',
      label: '조직기본',
      children: [
        { id: 'org-code', label: '조직(지점코드)관리', path: '/hr/org-basic/org-code' },
        { id: 'org-status', label: '조직현황', path: '/hr/org-basic/org-status' },
        { id: 'insurance-branch-code', label: '보험사지점코드 조회', path: '/hr/org-basic/insurance-branch-code' },
        { id: 'insurance-branch-code-hq', label: '보험사지점코드관리(본사)', path: '/hr/org-basic/insurance-branch-code-hq' },
        { id: 'assoc-branch-request', label: '협회_개설,변경,폐점 신청', path: '/hr/org-basic/assoc-branch-request' },
        { id: 'assoc-branch-status', label: '협회_지점현황', path: '/hr/org-basic/assoc-branch-status' },
        { id: 'duty-contact', label: '직무담당 연락망', path: '/hr/org-basic/duty-contact' },
      ],
    },
    {
      id: 'branch-asset',
      label: '지점자산(시설)관리',
      children: [
        { id: 'branch-lease', label: '지점임차관리', path: '/hr/branch-asset/branch-lease' },
        { id: 'insurance-it-request', label: '보험사전산신청', path: '/hr/branch-asset/insurance-it-request' },
        { id: 'bu-it-equipment', label: '사업단(전산,비품)관리', path: '/hr/branch-asset/bu-it-equipment' },
      ],
    },
    {
      id: 'candidate',
      label: '신청서(후보자)',
      children: [
        { id: 'candidate-register', label: '후보자등록', path: '/hr/candidate/register' },
        { id: 'rejoin-transfer', label: '재입사(전출입)신청', path: '/hr/candidate/rejoin-transfer' },
      ],
    },
    {
      id: 'employee-mgmt',
      label: '사원관리',
      children: [
        { id: 'employee-info-admin', label: '사원정보(관리자)', path: '/hr/employee-mgmt/info-admin' },
        { id: 'employee-info', label: '사원정보', path: '/hr/employee-mgmt/info' },
        { id: 'employee-status', label: '사원현황조회', path: '/hr/employee-mgmt/status' },
        { id: 'branch-headcount', label: '지점별 재적', path: '/hr/employee-mgmt/branch-headcount' },
        { id: 'agent-code-bu', label: '사용인코드_사업단(보험사)', path: '/hr/employee-mgmt/agent-code-bu' },
        { id: 'agent-code-insurance', label: '사용인코드(보험사)', path: '/hr/employee-mgmt/agent-code-insurance' },
        { id: 'agent-code-employee', label: '사용인코드(사원)', path: '/hr/employee-mgmt/agent-code-employee' },
        { id: 'continuing-edu', label: '보수교육관리', path: '/hr/employee-mgmt/continuing-edu' },
        { id: 'fc-self-survey', label: '설계사 자가설문', path: '/hr/employee-mgmt/fc-self-survey' },
        { id: 'certified-agent', label: '우수인증설계사관리', path: '/hr/employee-mgmt/certified-agent' },
      ],
    },
    {
      id: 'insurance-request',
      label: '보험사신청관리',
      children: [
        { id: 'appointment-branch', label: '위촉신청(지점)', path: '/hr/insurance-request/appointment-branch' },
        { id: 'appointment-mgmt', label: '위촉신청관리(사업단 본사)', path: '/hr/insurance-request/appointment-mgmt' },
        { id: 'dismissal-request', label: '보험사해촉신청', path: '/hr/insurance-request/dismissal' },
        { id: 'transfer-request', label: '보험사소속이동신청', path: '/hr/insurance-request/transfer' },
        { id: 'branch-code-request', label: '보험사지점코드신청', path: '/hr/insurance-request/branch-code-request' },
        { id: 'fc-hr-form', label: 'FC인사양식', path: '/hr/insurance-request/fc-hr-form' },
      ],
    },
    {
      id: 'resignation',
      label: '퇴사신청관리',
      children: [
        { id: 'resignation-mgmt', label: '퇴사신청관리', path: '/hr/resignation/mgmt' },
      ],
    },
    {
      id: 'certificate-mgmt',
      label: '증명서발급관리',
      children: [
        { id: 'certificate-issue', label: '증명서발급관리', path: '/hr/certificate-mgmt/issue' },
        { id: 'fc-income-list', label: 'FC소득신고리스트', path: '/hr/certificate-mgmt/fc-income-list' },
      ],
    },
    {
      id: 'financial-guarantee',
      label: '재정보증관리',
      children: [
        { id: 'seoul-guarantee', label: '서울보증보험관리', path: '/hr/financial-guarantee/seoul-guarantee' },
        { id: 'guarantee-history', label: '재정보증이력조회', path: '/hr/financial-guarantee/history' },
        { id: 'court-docs', label: '법원서류관리', path: '/hr/financial-guarantee/court-docs' },
        { id: 'performance-guarantee', label: '이행보증가입신청·증액대상자', path: '/hr/financial-guarantee/performance-guarantee' },
      ],
    },
    {
      id: 'office-staff-mgmt',
      label: '직원관리(내근)',
      children: [
        { id: 'hq-it-equipment', label: '본사(전산,비품)관리', path: '/hr/office-staff-mgmt/hq-it-equipment' },
      ],
    },
    {
      id: 'bu-support',
      label: '사업단업무지원',
      children: [
        { id: 'corp-docs-request', label: '법인서류신청', path: '/hr/bu-support/corp-docs-request' },
        { id: 'seal-ledger', label: '사용인감대장', path: '/hr/bu-support/seal-ledger' },
        { id: 'bu-password', label: '사업단비번관리', path: '/hr/bu-support/bu-password' },
      ],
    },
  ],

  contract: [
    {
      id: 'contract-hq',
      label: '계약관리(본사)',
      children: [
        { id: 'new-contract-closing', label: '신계약 마감조회(전월)', path: '/contract/hq/new-contract-closing' },
        { id: 'contract-status-hq', label: '계약현황(본사)', path: '/contract/hq/contract-status' },
        { id: 'contract-status-org', label: '계약현황 본사(조직)', path: '/contract/hq/contract-status-org' },
        { id: 'non-maintained', label: '미유지(연체,실효)', path: '/contract/hq/non-maintained' },
        { id: 'collection-contract', label: '수금계약조회', path: '/contract/hq/collection-contract' },
        { id: 'retention-confirmed', label: '유지율(확정)', path: '/contract/hq/retention-confirmed' },
        { id: 'retention-high', label: '유지율(고액)', path: '/contract/hq/retention-high' },
        { id: 'data-upload', label: '계약데이터업로드현황', path: '/contract/hq/data-upload' },
      ],
    },
    {
      id: 'contract-bu',
      label: '계약관리(사업단)',
      children: [
        { id: 'contract-register', label: '계약등록(사업단)', path: '/contract/business-unit/register' },
        { id: 'contract-status-bu-org', label: '계약현황 사업단(조직)', path: '/contract/business-unit/status-org' },
        { id: 'contract-simple-register', label: '계약간편등록(사업단)', path: '/contract/business-unit/simple-register' },
        { id: 'share-status', label: '쉐어현황', path: '/contract/business-unit/share-status' },
      ],
    },
    {
      id: 'insurance-compare',
      label: '보험상품비교',
      children: [
        { id: 'confirmation-print', label: '확인서출력', path: '/contract/insurance-compare/confirmation-print' },
        { id: 'confirmation-match', label: '확인서 계약매칭', path: '/contract/insurance-compare/match' },
        { id: 'confirmation-stats', label: '확인서 통계', path: '/contract/insurance-compare/stats' },
      ],
    },
    {
      id: 'collection-transfer',
      label: '수금이관 관리',
      children: [
        { id: 'collection-transfer-inquiry', label: '수금이관 조회', path: '/contract/collection-transfer/inquiry' },
      ],
    },
  ],

  stats: [
    {
      id: 'closing-hq',
      label: '마감현황(본사DATA)',
      children: [
        { id: 'daily-report-hq', label: '영업일보(인별,조직)', path: '/stats/closing-hq/daily-report' },
        { id: 'insurance-rank-hq', label: '보험사별 실적순위', path: '/stats/closing-hq/insurance-rank' },
        { id: 'performance-summary-hq', label: '업적총괄', path: '/stats/closing-hq/performance-summary' },
        { id: 'insurance-status-hq', label: '보험사별현황', path: '/stats/closing-hq/insurance-status' },
        { id: 'monthly-performance-hq', label: '월별업적현황', path: '/stats/closing-hq/monthly-performance' },
        { id: 'dept-rank-hq', label: '부문별업적순위', path: '/stats/closing-hq/dept-rank' },
      ],
    },
    {
      id: 'closing-bu',
      label: '마감현황(사업단DATA)',
      children: [
        { id: 'daily-report-bu', label: '영업일보(인별,조직)', path: '/stats/closing-bu/daily-report' },
        { id: 'insurance-rank-bu', label: '보험사별 실적순위', path: '/stats/closing-bu/insurance-rank' },
        { id: 'performance-summary-bu', label: '업적총괄', path: '/stats/closing-bu/performance-summary' },
        { id: 'insurance-status-bu', label: '보험사별현황', path: '/stats/closing-bu/insurance-status' },
        { id: 'monthly-performance-bu', label: '월별업적현황', path: '/stats/closing-bu/monthly-performance' },
        { id: 'dept-rank-bu', label: '부문별업적순위', path: '/stats/closing-bu/dept-rank' },
      ],
    },
  ],

  commission: [
    {
      id: 'commission-rule',
      label: '규정관리',
      children: [
        { id: 'employee-pay-rate', label: '사원지급율등록(A)', path: '/commission/rule/employee-pay-rate' },
        { id: 'commission-rule-income', label: '수수료규정(수입기준)', path: '/commission/rule/commission-rule-income' },
        { id: 'commission-contract-upload', label: '수수료계약업로드_수입', path: '/commission/rule/contract-upload' },
        { id: 'commission-rule-mcb', label: '수수료규정등록(MCB)', path: '/commission/rule/mcb' },
        { id: 'commission-rule-standard', label: '수수료규정(표준)', path: '/commission/rule/commission-rule-standard' },
        { id: 'employee-pay-rate-std', label: '사원지급율등록(표준)', path: '/commission/rule/employee-pay-rate-std' },
        { id: 'ov-org', label: '수수료OV조직등록(표준)', path: '/commission/rule/ov-org' },
        { id: 'refund-std', label: '환수규정등록(표준)', path: '/commission/rule/refund-std' },
        { id: 'mcb-upload', label: '계약관리수수료지급액업로드(MCB)', path: '/commission/rule/mcb-upload' },
        { id: 'sichaek-register', label: '시책등록', path: '/commission/rule/sichaek-register' },
      ],
    },
    {
      id: 'income-commission',
      label: '수입수수료 등록',
      children: [
        { id: 'transfer-fund-statement', label: '이전자금명세서', path: '/commission/income/transfer-fund-statement' },
      ],
    },
    {
      id: 'payment-settlement',
      label: '지급수수료정산',
      children: [
        { id: 'payment-by-policy', label: '지급수수료증번별현황', path: '/commission/payment/by-policy' },
        { id: 'payment-by-agent', label: '지급수수료설계사별현황', path: '/commission/payment/by-agent' },
        { id: 'payment-detail', label: '지급상세내역', path: '/commission/payment/detail' },
        { id: 'payment-detail-std', label: '지급상세내역(표준)', path: '/commission/payment/detail-std' },
        { id: 'payment-agent-status', label: '설계사별현황', path: '/commission/payment/agent-status' },
        { id: 'commission-list-std', label: '수수료건별리스트(표준)', path: '/commission/payment/list-std' },
        { id: 'commission-list-collection', label: '수수료건별리스트(표준)_수금조직', path: '/commission/payment/list-collection' },
      ],
    },
    {
      id: 'reserve-unreturned',
      label: '적립금 미환수',
      children: [
        { id: 'reserve-mgmt', label: '적립금관리', path: '/commission/reserve/mgmt' },
        { id: 'unreturned-mgmt', label: '미환수관리', path: '/commission/reserve/unreturned' },
        { id: 'risk-deposit', label: '위험예치준비금(리치)', path: '/commission/reserve/risk-deposit' },
        { id: 'risk-deposit-balance', label: '위험예치준비금대차(리치)', path: '/commission/reserve/risk-deposit-balance' },
      ],
    },
    {
      id: 'exception-handling',
      label: '예외처리(기타지급,공제)',
      children: [
        { id: 'exception-income-payment', label: '예외처리[수입_지급]', path: '/commission/exception/income-payment' },
      ],
    },
    {
      id: 'allowance-statement',
      label: '수당명세서',
      children: [
        { id: 'allowance-org', label: '수당명세서(조직)', path: '/commission/allowance/org' },
        { id: 'allowance-personal', label: '수당명세서(본인)', path: '/commission/allowance/personal' },
        { id: 'allowance-bu', label: '수당명세서(사업단)', path: '/commission/allowance/bu' },
        { id: 'allowance-bu-period', label: '수당명세서(사업단)_시점별', path: '/commission/allowance/bu-period' },
        { id: 'sichaek-org', label: '시책명세서(조직)', path: '/commission/sichaek/org' },
      ],
    },
    {
      id: 'sichaek-mgmt',
      label: '시책관리',
      children: [
        { id: 'sichaek-income', label: '시책수입(건별)', path: '/commission/sichaek/income' },
        { id: 'sichaek-payment', label: '시책지급(건별)', path: '/commission/sichaek/payment' },
        { id: 'sichaek-goods', label: '물품시책관리', path: '/commission/sichaek/goods' },
      ],
    },
    {
      id: 'rule-1200',
      label: '1200% 검증',
      children: [
        { id: 'rule-1200-check', label: '1200% 한도 검증', path: '/commission/rule-1200/check' },
      ],
    },
  ],

  accounting: [
    {
      id: 'deposit-withdrawal',
      label: '입출금관리',
      children: [
        { id: 'fc-account-transfer', label: 'FC계좌이체', path: '/accounting/deposit-withdrawal/fc-account-transfer' },
        { id: 'hold-person', label: '보류자관리', path: '/accounting/deposit-withdrawal/hold-person' },
      ],
    },
    {
      id: 'bu-accounting',
      label: '사업단 회계',
      children: [
        { id: 'cash-report', label: '시재표', path: '/accounting/bu-accounting/cash-report' },
        { id: 'cash-report-etc', label: '시재표(기타)', path: '/accounting/bu-accounting/cash-report-etc' },
        { id: 'tax-invoice', label: '전자(세금)계산서', path: '/accounting/bu-accounting/tax-invoice' },
        { id: 'bu-profit-loss', label: '사업단손익관리', path: '/accounting/bu-accounting/bu-profit-loss' },
      ],
    },
    {
      id: 'income-mgmt',
      label: '소득관리',
      children: [
        { id: 'fc-allowance-detail', label: 'FC수당내역', path: '/accounting/income-mgmt/fc-allowance-detail' },
        { id: 'fc-income-detail', label: 'FC소득내역', path: '/accounting/income-mgmt/fc-income-detail' },
      ],
    },
    {
      id: 'income-settlement',
      label: '소득정산',
      children: [
        { id: 'income-settlement', label: '소득정산', path: '/accounting/income-settlement/income-settlement' },
        { id: 'income-settlement-ledger', label: '소득정산대장', path: '/accounting/income-settlement/income-settlement-ledger' },
      ],
    },
    {
      id: 'commission-payment',
      label: '수수료지급',
      children: [
        { id: 'commission-payment-status', label: '수수료지급현황', path: '/accounting/commission-payment/commission-payment-status' },
      ],
    },
    {
      id: 'business-income',
      label: '사업소득',
      children: [
        { id: 'business-income-declaration', label: '사업소득 지급명세서제출', path: '/accounting/business-income/business-income-declaration' },
      ],
    },
    {
      id: 'insurance',
      label: '4대보험관리',
      children: [
        { id: 'insurance-management', label: '4대보험관리', path: '/accounting/insurance/insurance-management' },
      ],
    },
    {
      id: 'corp-card',
      label: '법인카드·지출',
      children: [
        { id: 'corp-card-card', label: '법인카드관리', path: '/accounting/corp-card/card' },
        { id: 'corp-card-expense', label: '지출·공제관리', path: '/accounting/corp-card/expense' },
      ],
    },
  ],

  compliance: [
    {
      id: 'compliance-board',
      label: '준법게시판',
      children: [
        { id: 'compliance-board-group', label: '준법게시판', children: [
          { id: 'compliance-mgmt-board', label: '준법경영게시판', path: '/compliance/board/mgmt-board' },
          { id: 'regulation-mgmt', label: '규정관리', path: '/compliance/board/regulation-mgmt' },
          { id: 'compliance-forms', label: '준법양식', path: '/compliance/board/forms' },
        ]},
      ],
    },
    {
      id: 'edu-operation',
      label: '교육운영',
      children: [
        { id: 'edu-mgmt-group', label: '교육운영관리', children: [
          { id: 'course-completion', label: '교육과정이수현황', path: '/compliance/edu/course-completion' },
          { id: 'complete-sales-target', label: '완전판매교육대상자', path: '/compliance/edu/complete-sales-target' },
        ]},
      ],
    },
    {
      id: 'complaint-incomplete',
      label: '민원 및 불완전판매 관리',
      children: [
        { id: 'complaint-group', label: '민원관리', children: [
          { id: 'complaint', label: '민원관리', path: '/compliance/complaint/mgmt' },
          { id: 'insurance-voc', label: '보험사민원(VOC)', path: '/compliance/complaint/insurance-voc' },
        ]},
        { id: 'incomplete-sales-group', label: '불완전판매관리', children: [
          { id: 'incomplete-sales-mgmt', label: '불완전판매관리', path: '/compliance/incomplete-sales/mgmt' },
          { id: 'incomplete-sales-stats', label: '불완전판매통계', path: '/compliance/incomplete-sales/stats' },
        ]},
        { id: 'realtime-report', label: '상시감시보고', path: '/compliance/realtime-monitoring/report' },
      ],
    },
    {
      id: 'sales-monitoring',
      label: 'Sales Monitoring',
      children: [
        { id: 'intensive-group', label: '집중관리', children: [
          { id: 'high-amount-lapse', label: '고액계약미유지', path: '/compliance/intensive/high-amount-lapse' },
          { id: 'whole-life-multi', label: '종신계약다건설계사', path: '/compliance/intensive/whole-life-multi' },
          { id: 'inactive-agent', label: '비가동자', path: '/compliance/intensive/inactive-agent' },
          { id: 'duplicate-contract', label: '동일계약분산계약', path: '/compliance/intensive/duplicate-contract' },
        ]},
        { id: 'monitoring-group', label: '모니터링', children: [
          { id: 'month-end-concentrated', label: '월말월초집중계약', path: '/compliance/monitoring/month-end-concentrated' },
          { id: 'recruiter-collector-diff', label: '모집자수금자상이', path: '/compliance/monitoring/recruiter-collector-diff' },
          { id: 'multi-contract-agent', label: '계약다건설계사', path: '/compliance/monitoring/multi-contract-agent' },
          { id: 'self-contract', label: '자기계약', path: '/compliance/monitoring/self-contract' },
          { id: 'retention-detail', label: '유지율상세', path: '/compliance/monitoring/retention-detail' },
          { id: 'overdue-rate', label: '연체율', path: '/compliance/monitoring/overdue-rate' },
        ]},
        { id: 'interest-hr-group', label: '관심계약및인사유의자관리', children: [
          { id: 'interest-contract', label: '관심계약유지관리', path: '/compliance/interest-hr/interest-contract' },
          { id: 'hr-caution-person', label: '인사유의자관리', path: '/compliance/interest-hr/hr-caution-person' },
        ]},
      ],
    },
    {
      id: 'inspection',
      label: '점검관리',
      children: [
        { id: 'self-inspection-group', label: '자체점검관리', children: [
          { id: 'written-inspection-stats', label: '서면점검통계', path: '/compliance/self-inspection/written-stats' },
        ]},
        { id: 'field-inspection-group', label: '현장점검이력', children: [
          { id: 'field-inspection-history', label: '현장점검이력관리', path: '/compliance/field-inspection/history' },
          { id: 'field-inspection-stats', label: '현장점검통계', path: '/compliance/field-inspection/stats' },
        ]},
      ],
    },
    {
      id: 'sanction',
      label: '제재현황',
      children: [
        { id: 'root-sanction', label: '메가 제재등록관리', path: '/compliance/sanction/root' },
        { id: 'institution-sanction', label: '기관제재등록관리', path: '/compliance/sanction/institution' },
        { id: 'sanction-stats', label: '제재조치통계', path: '/compliance/sanction/stats' },
      ],
    },
    {
      id: 'report',
      label: '보고서',
      children: [
        { id: 'risk-report-group', label: 'Risk Report', children: [
          { id: 'realtime-indicator', label: '상시감시지표', path: '/compliance/risk-report/realtime-indicator' },
          { id: 'risk-monitoring-indicator', label: '리스크감시지표', path: '/compliance/risk-report/risk-monitoring-indicator' },
        ]},
        { id: 'periodic-report-group', label: '정기보고서', children: [
          { id: 'insurance-agency-status', label: '법인보험대리점 현황', path: '/compliance/periodic-report/insurance-agency-status' },
          { id: 'branch-commission-status', label: '지점 보험사별수수료현황', path: '/compliance/periodic-report/branch-commission-status' },
          { id: 'new-contract-life', label: '신계약현황(생보)', path: '/compliance/periodic-report/new-contract-life' },
          { id: 'new-contract-nonlife', label: '신계약현황(손보)', path: '/compliance/periodic-report/new-contract-nonlife' },
          { id: 'assoc-branch-performance', label: '(협회등록)지점별 실적', path: '/compliance/periodic-report/assoc-branch-performance' },
          { id: 'agent-retention-13', label: '13차월 설계사 정착율', path: '/compliance/periodic-report/agent-retention-13' },
          { id: 'agent-activity-rate', label: '설계사 가동률', path: '/compliance/periodic-report/agent-activity-rate' },
          { id: 'internal-control-check', label: '내부통제기준준수여부점검실적', path: '/compliance/periodic-report/internal-control-check' },
          { id: 'self-action-result', label: '자체조치실적', path: '/compliance/periodic-report/self-action-result' },
          { id: 'agent-mandatory-edu', label: '설계사대상의무교육 추가교육', path: '/compliance/periodic-report/agent-mandatory-edu' },
          { id: 'fss-inspection-data', label: '금감원검사기초자료', path: '/compliance/periodic-report/fss-inspection-data' },
        ]},
      ],
    },
    {
      id: 'rms',
      label: '리스크관리(RMS)',
      children: [
        { id: 'rms-data-upload', label: '데이터업로드', path: '/compliance/rms/data-upload' },
        { id: 'rms-result', label: '결과조회', path: '/compliance/rms/result' },
        { id: 'rms-weight', label: '가중치설정', path: '/compliance/rms/weight' },
        { id: 'rms-bu-distribution', label: '사업단별분포(월별)', path: '/compliance/rms/bu-distribution' },
        { id: 'rms-org-residual-risk', label: '조직별잔존리스크', path: '/compliance/rms/org-residual-risk' },
      ],
    },
    {
      id: 'ad-review',
      label: '광고·블랙리스트',
      children: [
        { id: 'ad-review-review', label: '광고심의필', path: '/compliance/ad-review/review' },
        { id: 'ad-review-illegal', label: '불법광고관리', path: '/compliance/ad-review/illegal' },
        { id: 'ad-review-blacklist', label: '블랙리스트관리', path: '/compliance/ad-review/blacklist' },
      ],
    },
  ],

  auto: [
    {
      id: 'auto-contract',
      label: '자동차',
      children: [
        { id: 'auto-contract-register', label: '자동차 계약등록', path: '/auto/contract/register' },
        { id: 'auto-contract-status', label: '자동차 계약현황', path: '/auto/contract/status' },
        { id: 'auto-expiry-list', label: '만기리스트', path: '/auto/contract/expiry-list' },
        { id: 'auto-payment-endorsement', label: '수납,배서현황', path: '/auto/contract/payment-endorsement' },
      ],
    },
    {
      id: 'auto-compare',
      label: '비교견적',
      children: [
        { id: 'compare-register', label: '비교견적 등록', path: '/auto/compare/register' },
        { id: 'compare-status', label: '비교견적 현황', path: '/auto/compare/status' },
      ],
    },
    {
      id: 'auto-board',
      label: '자동차게시판',
      children: [
        { id: 'auto-notice', label: '공지사항', path: '/auto/board/notice' },
        { id: 'compare-verification', label: '비교검증의뢰', path: '/auto/board/compare-verification' },
      ],
    },
    {
      id: 'auto-basic-data',
      label: '기초자료',
      children: [
        { id: 'basic-data', label: '기초자료', path: '/auto/basic-data/list' },
      ],
    },
  ],

  'hq-work': [
    {
      id: 'hq-work-main',
      label: '본사업무',
      children: [
        { id: 'hq-work-general', label: '본사업무', path: '/hq-work/main/general' },
      ],
    },
    {
      id: 'system-mgmt',
      label: '시스템관리',
      children: [
        { id: 'popup-mgmt', label: '팝업관리', path: '/hq-work/system/popup-mgmt' },
        { id: 'test-menu', label: '테스트메뉴', path: '/hq-work/system/test-menu' },
        { id: 'ov-flat-rate', label: 'OV정률규정', path: '/hq-work/system/ov-flat-rate' },
      ],
    },
    {
      id: 'admin-system',
      label: '운영관리(권한·서식·코드)',
      children: [
        { id: 'menu-auth', label: '메뉴/권한관리', path: '/hq-work/admin-system/menu-auth' },
        { id: 'form-mgmt', label: '서식관리', path: '/hq-work/admin-system/form' },
        { id: 'code-mgmt', label: '공통코드관리', path: '/hq-work/admin-system/code' },
        { id: 'excel-log', label: '엑셀 업로드/다운로드 이력', path: '/hq-work/admin-system/excel-log' },
      ],
    },
    {
      id: 'db-sales',
      label: 'DB영업',
      children: [
        { id: 'db-distribution', label: 'DB분배', path: '/hq-work/db-distribution/distribute' },
        { id: 'db-stats', label: 'DB통계·분배현황', path: '/hq-work/db-distribution/stats' },
      ],
    },
  ],

  rag: [
    {
      id: 'root-ai-group',
      label: '약관조회',
      children: [
        { id: 'root-ai', label: '루트 AI', path: '/rag/root-ai' },
        { id: 'opensearch', label: 'OpenSearch 점검', path: '/rag/opensearch' },
      ],
    },
  ],

  groupware: [
    {
      id: 'gw-approval',
      label: '전자결재',
      children: [
        { id: 'gw-compose', label: '기안작성', path: '/groupware/approval/compose' },
        { id: 'gw-box', label: '결재함', path: '/groupware/approval/box' },
        { id: 'gw-line-rule', label: '전결규정', path: '/groupware/approval/line-rule' },
      ],
    },
    {
      id: 'gw-notification',
      label: '알림센터',
      children: [
        { id: 'gw-notification-center', label: '알림센터', path: '/groupware/notification' },
      ],
    },
    {
      id: 'gw-work',
      label: '근무관리',
      children: [
        { id: 'gw-leave', label: '휴가·연차', path: '/groupware/leave' },
        { id: 'gw-leave-approval', label: '휴가·연차 승인', path: '/groupware/leave/approval' },
        { id: 'gw-attendance', label: '근태관리', path: '/groupware/attendance' },
      ],
    },
    {
      id: 'gw-approval-linked',
      label: '결재연계',
      children: [
        { id: 'gw-expense', label: '지출결의', path: '/groupware/expense' },
        { id: 'gw-expense-approval', label: '지출결의 승인', path: '/groupware/expense/approval' },
        { id: 'gw-work-report', label: '업무보고', path: '/groupware/work-report' },
      ],
    },
    {
      id: 'gw-tools',
      label: '업무도구',
      children: [
        { id: 'gw-todo', label: '할일관리', path: '/groupware/todo' },
        { id: 'gw-reservation', label: '회의실·자원예약', path: '/groupware/reservation' },
        { id: 'gw-orgchart', label: '조직도·주소록', path: '/groupware/orgchart' },
        { id: 'gw-survey', label: '사내설문', path: '/groupware/survey' },
      ],
    },
  ],

  payment: [
    {
      id: 'pay-main',
      label: '상담지원결제',
      children: [
        { id: 'pay-products', label: '상품·이용권관리', path: '/payment/products' },
        { id: 'pay-request', label: '결제요청', path: '/payment/request' },
        { id: 'pay-confirm', label: '결제확인함', path: '/payment/confirm' },
        { id: 'pay-refund', label: '환불요청', path: '/payment/refund' },
        { id: 'pay-credit', label: '크레딧', path: '/payment/credit' },
        { id: 'pay-settlement', label: 'PG정산', path: '/payment/settlement' },
        { id: 'pay-stats', label: '결제통계', path: '/payment/stats' },
      ],
    },
  ],

  notice: [
    {
      id: 'noti-main',
      label: '채권·통지',
      children: [
        { id: 'noti-compose', label: '내용증명작성', path: '/notice/compose' },
        { id: 'noti-box', label: '승인요청현황·결재함', path: '/notice/box' },
        { id: 'noti-send', label: '발송관리', path: '/notice/send' },
        { id: 'noti-template', label: '템플릿관리', path: '/notice/template' },
        { id: 'noti-design', label: '공문 디자인', path: '/notice/design' },
        { id: 'noti-followup', label: '반송·후속관리', path: '/notice/followup' },
      ],
    },
  ],

};

/* ================================================================
   Portal Navigation Data — AdminPortalLayout 전용
   기존 topMenuItems / sideMenuData 는 건드리지 않음
   ================================================================ */

export interface PortalSection {
  label: string;         // flyout header title
  railLabel?: string;    // rail 표시명 (생략 시 label 사용)
  icon: string;          // SVG inner markup (viewBox 0 0 24 24)
  badge?: number;
}

export interface PortalMenuItem {
  label: string;
  path?: string;
  children?: { label: string; path: string }[];
}

export const portalSections: Record<string, PortalSection> = {
  messenger:   { label: '사내메신저', icon: '<path d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z"/>', badge: 4 },
  community:   { label: '커뮤니티', icon: '<path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>' },
  hr:          { label: '인사조직', icon: '<path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/>', badge: 5 },
  contract:    { label: '계약관리', icon: '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6"/>', badge: 12 },
  stats:       { label: '통계관리', icon: '<line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/>' },
  commission:  { label: '수수료',   icon: '<line x1="12" y1="1" x2="12" y2="23"/><path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"/>' },
  accounting:  { label: '경리회계', icon: '<rect x="2" y="5" width="20" height="14" rx="2"/><line x1="2" y1="10" x2="22" y2="10"/>' },
  compliance:  { label: '준법감시', icon: '<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>', badge: 3 },
  auto:        { label: '자동차',   icon: '<path d="M5 17H3v-5l2-5h11l3 5v5h-2"/><circle cx="7.5" cy="17.5" r="1.5"/><circle cx="16.5" cy="17.5" r="1.5"/>' },
  'hq-work':   { label: '본사업무', icon: '<path d="M3 21h18M5 21V7l8-4v18M19 21V11l-6-3"/>' },
  rag:         { label: '약관조회', icon: '<circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>' },
  groupware:   { label: '그룹웨어', icon: '<path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/>' },
  payment:     { label: '상담지원결제', icon: '<rect x="1" y="4" width="22" height="16" rx="2"/><line x1="1" y1="10" x2="23" y2="10"/>' },
  notice:      { label: '채권·통지', icon: '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6"/>' },
};

export const portalMenu: Record<string, PortalMenuItem[]> = {
  messenger: [
    { label: '메신저', children: [
      { label: '사내 메신저', path: '/messenger' },
    ]},
  ],
  community: [
    { label: '사업단장', children: [{ label: '사업단장', path: '/community/bu-head/board' }] },
    { label: '수수료', children: [
      { label: '이전자금', path: '/community/comm-fee/transfer-fund' },
      { label: '규정(수수료)', path: '/community/comm-fee/regulation' },
      { label: '상품별성적', path: '/community/comm-fee/product-performance' },
    ]},
    { label: '전사공지', children: [
      { label: '[회사]공지사항', path: '/community/company-notice/notice' },
      { label: '계약', path: '/community/company-notice/contract' },
      { label: '준법', path: '/community/company-notice/compliance' },
      { label: '규정', path: '/community/company-notice/regulation' },
      { label: '기타', path: '/community/company-notice/etc' },
      { label: '인사자료', path: '/community/company-notice/hr-docs' },
      { label: '보험사메뉴얼', path: '/community/company-notice/insurance-manual' },
    ]},
    { label: '상품(교육)', children: [
      { label: '본사상품자료', path: '/community/product-edu/hq-product' },
      { label: '생명보험사', path: '/community/product-edu/life-insurance' },
      { label: '손해보험사', path: '/community/product-edu/non-life-insurance' },
      { label: '동영상자료', path: '/community/product-edu/video' },
      { label: '(신)영업활용자료', path: '/community/product-edu/new-sales' },
      { label: '마케팅및교육', path: '/community/product-edu/marketing-edu' },
      { label: '실전보험과세금', path: '/community/product-edu/insurance-tax' },
      { label: '(구)교육동영상', path: '/community/product-edu/old-edu-video' },
      { label: '(구)상품', path: '/community/product-edu/old-product' },
    ]},
    { label: '업무연락', children: [
      { label: '위촉현황', path: '/community/work-contact/appointment-status' },
      { label: '공지사항', path: '/community/work-contact/notice' },
      { label: '양식', path: '/community/work-contact/forms' },
      { label: '사무실공유', path: '/community/work-contact/office-share' },
    ]},
    { label: '사업단게시판', children: [
      { label: '메타리치', path: '/community/bu-board/meta-rich' },
      { label: '루트밸류', path: '/community/bu-board/root-value' },
      { label: '루트금융서비스', path: '/community/bu-board/root-finance' },
      { label: '루트인슈', path: '/community/bu-board/root-inshu' },
      { label: '미래라이프', path: '/community/bu-board/mirae-life' },
      { label: '루트라이프', path: '/community/bu-board/root-life' },
      { label: '루트다이렉트', path: '/community/bu-board/root-direct' },
      { label: '루트웰스', path: '/community/bu-board/root-wealth' },
      { label: '우리나라', path: '/community/bu-board/woorinara' },
      { label: '인슈에셋', path: '/community/bu-board/inshu-asset' },
      { label: '금융프라자', path: '/community/bu-board/finance-plaza' },
      { label: '푸른에셋', path: '/community/bu-board/green-asset' },
      { label: '루트솔로몬', path: '/community/bu-board/root-solomon' },
      { label: '루트광주', path: '/community/bu-board/root-gwangju' },
      { label: '루트에프', path: '/community/bu-board/root-f' },
      { label: '루트엔에스아이', path: '/community/bu-board/root-nsi' },
    ]},
    { label: '본사게시판', children: [
      { label: '업무게시판', path: '/community/hq-board/work-board' },
      { label: '본사규정 및 기준', path: '/community/hq-board/hq-regulation' },
    ]},
  ],
  hr: [
    { label: '조직기본', children: [
      { label: '조직(지점코드)관리', path: '/hr/org-basic/org-code' },
      { label: '조직현황', path: '/hr/org-basic/org-status' },
      { label: '보험사지점코드 조회', path: '/hr/org-basic/insurance-branch-code' },
      { label: '보험사지점코드관리(본사)', path: '/hr/org-basic/insurance-branch-code-hq' },
      { label: '협회_개설,변경,폐점 신청', path: '/hr/org-basic/assoc-branch-request' },
      { label: '협회_지점현황', path: '/hr/org-basic/assoc-branch-status' },
      { label: '직무담당 연락망', path: '/hr/org-basic/duty-contact' },
    ]},
    { label: '지점자산(시설)관리', children: [
      { label: '지점임차관리', path: '/hr/branch-asset/branch-lease' },
      { label: '보험사전산신청', path: '/hr/branch-asset/insurance-it-request' },
      { label: '사업단(전산,비품)관리', path: '/hr/branch-asset/bu-it-equipment' },
    ]},
    { label: '신청서(후보자)', children: [
      { label: '후보자등록', path: '/hr/candidate/register' },
      { label: '재입사(전출입)신청', path: '/hr/candidate/rejoin-transfer' },
    ]},
    { label: '사원관리', children: [
      { label: '사원정보(관리자)', path: '/hr/employee-mgmt/info-admin' },
      { label: '사원정보', path: '/hr/employee-mgmt/info' },
      { label: '사원현황조회', path: '/hr/employee-mgmt/status' },
      { label: '지점별 재적', path: '/hr/employee-mgmt/branch-headcount' },
      { label: '사용인코드_사업단(보험사)', path: '/hr/employee-mgmt/agent-code-bu' },
      { label: '사용인코드(보험사)', path: '/hr/employee-mgmt/agent-code-insurance' },
      { label: '사용인코드(사원)', path: '/hr/employee-mgmt/agent-code-employee' },
      { label: '보수교육관리', path: '/hr/employee-mgmt/continuing-edu' },
      { label: '설계사 자가설문', path: '/hr/employee-mgmt/fc-self-survey' },
      { label: '우수인증설계사관리', path: '/hr/employee-mgmt/certified-agent' },
    ]},
    { label: '보험사신청관리', children: [
      { label: '위촉신청(지점)', path: '/hr/insurance-request/appointment-branch' },
      { label: '위촉신청관리(사업단 본사)', path: '/hr/insurance-request/appointment-mgmt' },
      { label: '보험사해촉신청', path: '/hr/insurance-request/dismissal' },
      { label: '보험사소속이동신청', path: '/hr/insurance-request/transfer' },
      { label: '보험사지점코드신청', path: '/hr/insurance-request/branch-code-request' },
      { label: 'FC인사양식', path: '/hr/insurance-request/fc-hr-form' },
    ]},
    { label: '퇴사신청관리', children: [{ label: '퇴사신청관리', path: '/hr/resignation/mgmt' }] },
    { label: '증명서발급관리', children: [
      { label: '증명서발급관리', path: '/hr/certificate-mgmt/issue' },
      { label: 'FC소득신고리스트', path: '/hr/certificate-mgmt/fc-income-list' },
    ]},
    { label: '재정보증관리', children: [
      { label: '서울보증보험관리', path: '/hr/financial-guarantee/seoul-guarantee' },
      { label: '재정보증이력조회', path: '/hr/financial-guarantee/history' },
      { label: '법원서류관리', path: '/hr/financial-guarantee/court-docs' },
      { label: '이행보증가입신청·증액대상자', path: '/hr/financial-guarantee/performance-guarantee' },
    ]},
    { label: '직원관리(내근)', children: [
      { label: '본사(전산,비품)관리', path: '/hr/office-staff-mgmt/hq-it-equipment' },
    ]},
    { label: '사업단업무지원', children: [
      { label: '법인서류신청', path: '/hr/bu-support/corp-docs-request' },
      { label: '사용인감대장', path: '/hr/bu-support/seal-ledger' },
      { label: '사업단비번관리', path: '/hr/bu-support/bu-password' },
    ]},
  ],
  contract: [
    { label: '계약관리(본사)', children: [
      { label: '신계약 마감조회(전월)', path: '/contract/hq/new-contract-closing' },
      { label: '계약현황(본사)', path: '/contract/hq/contract-status' },
      { label: '계약현황 본사(조직)', path: '/contract/hq/contract-status-org' },
      { label: '미유지(연체,실효)', path: '/contract/hq/non-maintained' },
      { label: '수금계약조회', path: '/contract/hq/collection-contract' },
      { label: '유지율(확정)', path: '/contract/hq/retention-confirmed' },
      { label: '유지율(고액)', path: '/contract/hq/retention-high' },
      { label: '계약데이터업로드현황', path: '/contract/hq/data-upload' },
    ]},
    { label: '계약관리(사업단)', children: [
      { label: '계약등록(사업단)', path: '/contract/business-unit/register' },
      { label: '계약현황 사업단(조직)', path: '/contract/business-unit/status-org' },
      { label: '계약간편등록(사업단)', path: '/contract/business-unit/simple-register' },
      { label: '쉐어현황', path: '/contract/business-unit/share-status' },
    ]},
    { label: '보험상품비교', children: [
      { label: '확인서출력', path: '/contract/insurance-compare/confirmation-print' },
      { label: '확인서 계약매칭', path: '/contract/insurance-compare/match' },
      { label: '확인서 통계', path: '/contract/insurance-compare/stats' },
    ]},
    { label: '수금이관 관리', children: [{ label: '수금이관 조회', path: '/contract/collection-transfer/inquiry' }] },
  ],
  stats: [
    { label: '마감현황(본사DATA)', children: [
      { label: '영업일보(인별,조직)', path: '/stats/closing-hq/daily-report' },
      { label: '보험사별 실적순위', path: '/stats/closing-hq/insurance-rank' },
      { label: '업적총괄', path: '/stats/closing-hq/performance-summary' },
      { label: '보험사별현황', path: '/stats/closing-hq/insurance-status' },
      { label: '월별업적현황', path: '/stats/closing-hq/monthly-performance' },
      { label: '부문별업적순위', path: '/stats/closing-hq/dept-rank' },
    ]},
    { label: '마감현황(사업단DATA)', children: [
      { label: '영업일보(인별,조직)', path: '/stats/closing-bu/daily-report' },
      { label: '보험사별 실적순위', path: '/stats/closing-bu/insurance-rank' },
      { label: '업적총괄', path: '/stats/closing-bu/performance-summary' },
      { label: '보험사별현황', path: '/stats/closing-bu/insurance-status' },
      { label: '월별업적현황', path: '/stats/closing-bu/monthly-performance' },
      { label: '부문별업적순위', path: '/stats/closing-bu/dept-rank' },
    ]},
  ],
  commission: [
    { label: '규정관리', children: [
      { label: '사원지급율등록(A)', path: '/commission/rule/employee-pay-rate' },
      { label: '수수료규정(수입기준)', path: '/commission/rule/commission-rule-income' },
      { label: '수수료계약업로드_수입', path: '/commission/rule/contract-upload' },
      { label: '수수료규정등록(MCB)', path: '/commission/rule/mcb' },
      { label: '수수료규정(표준)', path: '/commission/rule/commission-rule-standard' },
      { label: '사원지급율등록(표준)', path: '/commission/rule/employee-pay-rate-std' },
      { label: '수수료OV조직등록(표준)', path: '/commission/rule/ov-org' },
      { label: '환수규정등록(표준)', path: '/commission/rule/refund-std' },
      { label: '계약관리수수료지급액업로드(MCB)', path: '/commission/rule/mcb-upload' },
      { label: '시책등록', path: '/commission/rule/sichaek-register' },
    ]},
    { label: '수입수수료 등록', children: [{ label: '이전자금명세서', path: '/commission/income/transfer-fund-statement' }] },
    { label: '지급수수료정산', children: [
      { label: '지급수수료증번별현황', path: '/commission/payment/by-policy' },
      { label: '지급수수료설계사별현황', path: '/commission/payment/by-agent' },
      { label: '지급상세내역', path: '/commission/payment/detail' },
      { label: '지급상세내역(표준)', path: '/commission/payment/detail-std' },
      { label: '설계사별현황', path: '/commission/payment/agent-status' },
      { label: '수수료건별리스트(표준)', path: '/commission/payment/list-std' },
      { label: '수수료건별리스트(표준)_수금조직', path: '/commission/payment/list-collection' },
    ]},
    { label: '적립금 미환수', children: [
      { label: '적립금관리', path: '/commission/reserve/mgmt' },
      { label: '미환수관리', path: '/commission/reserve/unreturned' },
      { label: '위험예치준비금(리치)', path: '/commission/reserve/risk-deposit' },
      { label: '위험예치준비금대차(리치)', path: '/commission/reserve/risk-deposit-balance' },
    ]},
    { label: '예외처리(기타지급,공제)', children: [{ label: '예외처리[수입_지급]', path: '/commission/exception/income-payment' }] },
    { label: '수당명세서', children: [
      { label: '수당명세서(조직)', path: '/commission/allowance/org' },
      { label: '수당명세서(본인)', path: '/commission/allowance/personal' },
      { label: '수당명세서(사업단)', path: '/commission/allowance/bu' },
      { label: '수당명세서(사업단)_시점별', path: '/commission/allowance/bu-period' },
      { label: '시책명세서(조직)', path: '/commission/sichaek/org' },
    ]},
    { label: '시책관리', children: [
      { label: '시책수입(건별)', path: '/commission/sichaek/income' },
      { label: '시책지급(건별)', path: '/commission/sichaek/payment' },
      { label: '물품시책관리', path: '/commission/sichaek/goods' },
    ]},
    { label: '1200% 검증', children: [
      { label: '1200% 한도 검증', path: '/commission/rule-1200/check' },
    ]},
  ],
  accounting: [
    { label: '입출금관리', children: [
      { label: 'FC계좌이체', path: '/accounting/deposit-withdrawal/fc-account-transfer' },
      { label: '보류자관리', path: '/accounting/deposit-withdrawal/hold-person' },
    ]},
    { label: '사업단 회계', children: [
      { label: '시재표', path: '/accounting/bu-accounting/cash-report' },
      { label: '시재표(기타)', path: '/accounting/bu-accounting/cash-report-etc' },
      { label: '전자(세금)계산서', path: '/accounting/bu-accounting/tax-invoice' },
      { label: '사업단손익관리', path: '/accounting/bu-accounting/bu-profit-loss' },
    ]},
    { label: '소득관리', children: [
      { label: 'FC수당내역', path: '/accounting/income-mgmt/fc-allowance-detail' },
      { label: 'FC소득내역', path: '/accounting/income-mgmt/fc-income-detail' },
    ]},
    { label: '소득정산', children: [
      { label: '소득정산', path: '/accounting/income-settlement/income-settlement' },
      { label: '소득정산대장', path: '/accounting/income-settlement/income-settlement-ledger' },
    ]},
    { label: '수수료지급', children: [
      { label: '수수료지급현황', path: '/accounting/commission-payment/commission-payment-status' },
    ]},
    { label: '사업소득', children: [
      { label: '사업소득 지급명세서제출', path: '/accounting/business-income/business-income-declaration' },
    ]},
    { label: '4대보험관리', children: [
      { label: '4대보험관리', path: '/accounting/insurance/insurance-management' },
    ]},
    { label: '법인카드·지출', children: [
      { label: '법인카드관리', path: '/accounting/corp-card/card' },
      { label: '지출·공제관리', path: '/accounting/corp-card/expense' },
    ]},
  ],
  compliance: [
    { label: '준법게시판', children: [
      { label: '준법감시공지사항', path: '/compliance/board/mgmt-board' },
      { label: '규정관리', path: '/compliance/board/regulation-mgmt' },
      { label: '준법양식', path: '/compliance/board/forms' },
    ]},
    { label: '교육운영관리', children: [
      { label: '교육현황(GA교육이수현황)', path: '/compliance/edu/course-completion' },
      { label: '교육관리(GA교육이수)', path: '/compliance/edu/complete-sales-target' },
    ]},
    { label: '민원관리', children: [
      { label: '고충접수', path: '/compliance/complaint/mgmt' },
      { label: '고충접수현황', path: '/compliance/complaint/insurance-voc' },
    ]},
    { label: '불완전판매관리', children: [
      { label: '불완전판매현황(설계사별)', path: '/compliance/incomplete-sales/mgmt' },
      { label: '불완전판매통계', path: '/compliance/incomplete-sales/stats' },
    ]},
    { label: '상시감시보고', children: [{ label: '상시감시보고', path: '/compliance/realtime-monitoring/report' }] },
    { label: '집중관리', children: [
      { label: '고액계약미유지', path: '/compliance/intensive/high-amount-lapse' },
      { label: '종신계약다건설계사', path: '/compliance/intensive/whole-life-multi' },
      { label: '비가동자', path: '/compliance/intensive/inactive-agent' },
      { label: '동일계약분산계약', path: '/compliance/intensive/duplicate-contract' },
    ]},
    { label: '모니터링', children: [
      { label: '월말월초집중계약', path: '/compliance/monitoring/month-end-concentrated' },
      { label: '모집자수금자상이', path: '/compliance/monitoring/recruiter-collector-diff' },
      { label: '계약다건설계사', path: '/compliance/monitoring/multi-contract-agent' },
      { label: '자기계약', path: '/compliance/monitoring/self-contract' },
      { label: '유지율상세', path: '/compliance/monitoring/retention-detail' },
      { label: '연체율', path: '/compliance/monitoring/overdue-rate' },
    ]},
    { label: '관심계약 및 인사유의자관리', children: [
      { label: '관심계약유지관리', path: '/compliance/interest-hr/interest-contract' },
      { label: '인사유의자관리', path: '/compliance/interest-hr/hr-caution-person' },
    ]},
    { label: '자체점검관리', children: [{ label: '서면점검통계', path: '/compliance/self-inspection/written-stats' }] },
    { label: '현장점검이력', children: [
      { label: '현장점검이력관리', path: '/compliance/field-inspection/history' },
      { label: '현장점검통계', path: '/compliance/field-inspection/stats' },
    ]},
    { label: '제재현황', children: [
      { label: '루트 제재등록관리', path: '/compliance/sanction/root' },
      { label: '기관제재등록관리', path: '/compliance/sanction/institution' },
      { label: '제재조치통계', path: '/compliance/sanction/stats' },
    ]},
    { label: 'Risk Report', children: [
      { label: '상시감시지표', path: '/compliance/risk-report/realtime-indicator' },
      { label: '리스크감시지표', path: '/compliance/risk-report/risk-monitoring-indicator' },
    ]},
    { label: '정기보고서', children: [
      { label: '법인보험대리점 현황', path: '/compliance/periodic-report/insurance-agency-status' },
      { label: '지점 보험사별수수료현황', path: '/compliance/periodic-report/branch-commission-status' },
      { label: '신계약현황(생보)', path: '/compliance/periodic-report/new-contract-life' },
      { label: '신계약현황(손보)', path: '/compliance/periodic-report/new-contract-nonlife' },
      { label: '(협회등록)지점별 실적', path: '/compliance/periodic-report/assoc-branch-performance' },
      { label: '13차월 설계사 정착율', path: '/compliance/periodic-report/agent-retention-13' },
      { label: '설계사 가동률', path: '/compliance/periodic-report/agent-activity-rate' },
      { label: '내부통제기준준수여부점검실적', path: '/compliance/periodic-report/internal-control-check' },
      { label: '자체조치실적', path: '/compliance/periodic-report/self-action-result' },
      { label: '설계사대상의무교육 추가교육', path: '/compliance/periodic-report/agent-mandatory-edu' },
      { label: '금감원검사기초자료', path: '/compliance/periodic-report/fss-inspection-data' },
    ]},
    { label: '리스크관리(RMS)', children: [
      { label: '데이터업로드', path: '/compliance/rms/data-upload' },
      { label: '결과조회', path: '/compliance/rms/result' },
      { label: '가중치설정', path: '/compliance/rms/weight' },
      { label: '사업단별분포(월별)', path: '/compliance/rms/bu-distribution' },
      { label: '조직별잔존리스크', path: '/compliance/rms/org-residual-risk' },
    ]},
    { label: '광고·블랙리스트', children: [
      { label: '광고심의필', path: '/compliance/ad-review/review' },
      { label: '불법광고관리', path: '/compliance/ad-review/illegal' },
      { label: '블랙리스트관리', path: '/compliance/ad-review/blacklist' },
    ]},
  ],
  auto: [
    { label: '자동차', children: [
      { label: '자동차 계약등록', path: '/auto/contract/register' },
      { label: '자동차 계약현황', path: '/auto/contract/status' },
      { label: '만기리스트', path: '/auto/contract/expiry-list' },
      { label: '수납,배서현황', path: '/auto/contract/payment-endorsement' },
    ]},
    { label: '비교견적', children: [
      { label: '비교견적 등록', path: '/auto/compare/register' },
      { label: '비교견적 현황', path: '/auto/compare/status' },
    ]},
    { label: '자동차게시판', children: [
      { label: '공지사항', path: '/auto/board/notice' },
      { label: '비교검증의뢰', path: '/auto/board/compare-verification' },
    ]},
    { label: '기초자료', children: [{ label: '기초자료', path: '/auto/basic-data/list' }] },
  ],
  'hq-work': [
    { label: '본사업무', children: [{ label: '본사업무', path: '/hq-work/main/general' }] },
    { label: '시스템관리', children: [
      { label: '팝업관리', path: '/hq-work/system/popup-mgmt' },
      { label: 'OV정률규정', path: '/hq-work/system/ov-flat-rate' },
      { label: '테스트메뉴', path: '/hq-work/system/test-menu' },
    ]},
    { label: '운영관리(권한·서식·코드)', children: [
      { label: '메뉴/권한관리', path: '/hq-work/admin-system/menu-auth' },
      { label: '서식관리', path: '/hq-work/admin-system/form' },
      { label: '공통코드관리', path: '/hq-work/admin-system/code' },
      { label: '엑셀 업로드/다운로드 이력', path: '/hq-work/admin-system/excel-log' },
    ]},
    { label: 'DB영업', children: [
      { label: 'DB분배', path: '/hq-work/db-distribution/distribute' },
      { label: 'DB통계·분배현황', path: '/hq-work/db-distribution/stats' },
    ]},
  ],
  rag: [
    { label: '약관조회', children: [
      { label: '루트 AI', path: '/rag/root-ai' },
      { label: 'OpenSearch 점검', path: '/rag/opensearch' },
    ]},
  ],
  groupware: [
    { label: '전자결재', children: [
      { label: '기안작성', path: '/groupware/approval/compose' },
      { label: '결재함', path: '/groupware/approval/box' },
      { label: '전결규정', path: '/groupware/approval/line-rule' },
    ]},
    { label: '알림센터', children: [
      { label: '알림센터', path: '/groupware/notification' },
    ]},
    { label: '근무관리', children: [
      { label: '휴가·연차', path: '/groupware/leave' },
      { label: '휴가·연차 승인', path: '/groupware/leave/approval' },
      { label: '근태관리', path: '/groupware/attendance' },
    ]},
    { label: '결재연계', children: [
      { label: '지출결의', path: '/groupware/expense' },
      { label: '지출결의 승인', path: '/groupware/expense/approval' },
      { label: '업무보고', path: '/groupware/work-report' },
    ]},
    { label: '업무도구', children: [
      { label: '할일관리', path: '/groupware/todo' },
      { label: '회의실·자원예약', path: '/groupware/reservation' },
      { label: '조직도·주소록', path: '/groupware/orgchart' },
      { label: '사내설문', path: '/groupware/survey' },
    ]},
  ],
  payment: [
    { label: '상담지원결제', children: [
      { label: '상품·이용권관리', path: '/payment/products' },
      { label: '결제요청', path: '/payment/request' },
      { label: '결제확인함', path: '/payment/confirm' },
      { label: '환불요청', path: '/payment/refund' },
      { label: '크레딧', path: '/payment/credit' },
      { label: 'PG정산', path: '/payment/settlement' },
      { label: '결제통계', path: '/payment/stats' },
    ]},
  ],
  notice: [
    { label: '채권·통지', children: [
      { label: '내용증명작성', path: '/notice/compose' },
      { label: '승인요청현황·결재함', path: '/notice/box' },
      { label: '발송관리', path: '/notice/send' },
      { label: '템플릿관리', path: '/notice/template' },
      { label: '공문 디자인', path: '/notice/design' },
      { label: '반송·후속관리', path: '/notice/followup' },
    ]},
  ],
};
