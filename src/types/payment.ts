/**
 * 상담지원 서비스 결제센터 도메인 타입
 *
 * 맥락: FC(설계사)는 직접 카드 결제를 하지 않고 ROOT 결제전송/결제링크로 결제하며,
 * 지사↔본사는 결제요청을 송수신한다. 카드정보는 PG가 처리하고 시스템에는 승인결과만 저장한다.
 * "DB구매" 표현을 쓰지 않으며, 상담 성사/계약/수수료를 보장하지 않는다.
 */

/** 결제 모델 */
export type PaymentModel = 'ROOT_SEND' | 'PAY_LINK' | 'BRANCH_HQ';

/** 결제요청 송수신 방향 */
export type PaymentDirection = 'SEND' | 'RECEIVE';

/** 상품/이용권 마스터 */
export interface PaymentProduct {
  id?: number;
  productCode: string;
  productName: string;
  /** 상품 구분: 단건상품 / 이용권 */
  category: string;
  /** 판매 금액(원) */
  price: number;
  /** 부가세 포함 여부 */
  vatIncluded: boolean;
  /** 이용권 유효기간(일). 단건상품이면 미사용 */
  validDays?: number;
  /** 판매상태: 판매중 / 판매중지 */
  status: string;
  description?: string;
  updatedAt?: string;
}

/** 결제요청 (송수신 내역) */
export interface PaymentRequest {
  id?: number;
  requestDate?: string;
  /** 결제 모델 */
  model: PaymentModel;
  /** 송신/수신 */
  direction: PaymentDirection;
  productName: string;
  amount: number;
  /** 결제 대상자(설계사/지사) 이름 */
  payerName: string;
  /** 휴대폰/이메일 등 발송 수단 */
  payerContact?: string;
  /** 결제링크 URL (PAY_LINK 모델) */
  link?: string;
  /** 요청/수신 상태: 요청, 발송완료, 결제완료, 만료, 취소 */
  status: string;
  /** 지사↔본사 모델에서 상대 조직명 */
  counterpartOrg?: string;
  remarks?: string;
}

/** 결제확인함 항목 (관리자) */
export interface PaymentConfirm {
  id?: number;
  paymentDate?: string;
  productName: string;
  amount: number;
  /** 결제수단: 카드, 계좌이체, 가상계좌, 크레딧 */
  method: string;
  payerName: string;
  payerOrg?: string;
  /** PG 승인번호 (승인결과만 저장) */
  approvalNo?: string;
  /** 상태: 입금대기, 입금확인, 지급완료 */
  status: string;
}

/** 환불요청 */
export interface Refund {
  id?: number;
  requestDate?: string;
  /** 원거래 결제 ID */
  paymentId?: number;
  productName: string;
  /** 원결제 금액(원) */
  paymentAmount: number;
  /** 환불 유형: 전액 / 부분 */
  refundType: string;
  /** 환불 금액(원) */
  refundAmount: number;
  /** 환불 수단: 카드취소, 계좌이체, 크레딧 */
  refundMethod: string;
  reason: string;
  /** 상태: 승인대기, 승인, 반려 */
  status: string;
  payerName?: string;
}

/** 크레딧 내역 */
export interface Credit {
  id?: number;
  date?: string;
  /** 유형: 충전 / 차감 / 만료 */
  type: string;
  /** 변동 금액(원). 차감/만료는 음수 */
  amount: number;
  /** 변동 후 잔액(원) */
  balance: number;
  /** 유효기간 만료일 */
  expireDate?: string;
  description?: string;
}

/** PG 정산 현황 */
export interface Settlement {
  id?: number;
  settlementDate?: string;
  /** PG사명 */
  pgName: string;
  /** 결제 건수 */
  count: number;
  /** 매출 금액(원) */
  salesAmount: number;
  /** PG 수수료(원) */
  fee: number;
  /** 정산(입금) 금액(원) */
  netAmount: number;
  /** 상태: 정산예정, 정산완료 */
  status: string;
}

/** 결제/환불 통계 요약 */
export interface PaymentStatsSummary {
  totalPaymentAmount: number;
  totalPaymentCount: number;
  totalRefundAmount: number;
  totalRefundCount: number;
}

/** 결제/환불 통계 (월별 행 + 요약) */
export interface PaymentStats {
  summary: PaymentStatsSummary;
  monthly: PaymentStatsMonthly[];
}

export interface PaymentStatsMonthly {
  month: string;
  paymentCount: number;
  paymentAmount: number;
  refundCount: number;
  refundAmount: number;
  netAmount: number;
}
