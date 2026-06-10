/** 컬럼 매핑 설정 */
export interface ColConfig {
  bonjeom_col: number | null; // 사업단시상금 (본점시상)
  fc_col: number;             // FC시상금
  saupdan_col: number;        // 사업단명
  bonbu_col: number;          // 본부
  jijeom_col: number;         // 지점
  code_col: number;           // 사원코드
  name_col: number;           // 사원명
  cert_col?: number;          // 증권번호
  date_col?: number;          // 계약일자
  product_col?: number;       // 상품명
  premium_col?: number;       // 보험료
  status_col?: number;        // 계약상태
  contractor_col?: number;    // 계약자명
  round_col?: number;         // 지급회차
}

/** 시트별 설정 */
export interface SheetConfig {
  sheetName: string;
  headerRow: number;
  colConfig: ColConfig;
  지급회차?: number;
  상태?: string;
  비고?: string;
  상품종류?: string;
  구분?: string;
  isRefund?: boolean;
  premiumMultiplier?: number;
  /** 동양생명 등 특수 로직이 필요한 경우 */
  customExtract?: (
    rows: any[][],
    headerRow: number,
    insuranceName: string,
  ) => ExtractedRow[];
}

/** 보험사별 설정 */
export interface InsuranceConfig {
  name: string;
  /** 파일명 매칭용 키워드 목록 */
  fileKeywords: string[];
  sheets: SheetConfig[];
}

/** 추출된 행 */
export interface ExtractedRow {
  사원코드_M: string;
  사원코드?: string;
  사원명: string;
  보험사: string;
  증권번호: string;
  계약일자: string;
  상품명: string;
  보험료: number;
  환산보험료: string;
  지급회차: number;
  지급수수료: number;
  계약자명: string;
  상품종류: string;
  구분: string;
  상태: string;
  비고: string;
  본부: string;
  지점: string;
  팀: string;
  본점시상: number;
  FC시상: number;
  해촉구분?: string;
  해촉일자?: string;
}

/** Worker 요청 메시지 */
export interface WorkerMessage {
  type: 'process';
  files: { name: string; buffer: ArrayBuffer }[];
}

/** Worker 응답 메시지 */
export interface WorkerResponse {
  type: 'progress' | 'result' | 'error' | 'log';
  /** progress 시 */
  current?: number;
  total?: number;
  label?: string;
  /** log 시 */
  logLevel?: 'info' | 'success' | 'warn' | 'error';
  message?: string;
  /** result 시: 보험사별 결과 */
  results?: {
    insuranceName: string;
    fileName: string;
    rowCount: number;
    buffer: ArrayBuffer;
  }[];
  /** error 시 */
  error?: string;
}
