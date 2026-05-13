import { loadTossPayments, ANONYMOUS, type TossPaymentsWidgets } from '@tosspayments/tosspayments-sdk';

/**
 * 토스페이먼츠 결제위젯 v2 래퍼.
 *
 * - `loadTossPayments(clientKey)` 한 번만 호출 (앱 라이프타임 동안 캐시)
 * - 위젯 라이프사이클: `widgets({customerKey}) → setAmount → render*  → requestPayment`
 * - React 사용 패턴: useEffect 안에서 mount, cleanup 에서 destroy 처리하지 않아도
 *   같은 selector 에 재마운트 시 SDK 가 기존 인스턴스를 교체함 (Strict mode 이중 마운트 안전)
 *
 * 환경:
 *   .env.local VITE_TOSS_CLIENT_KEY (test_ck_* / test_gck_*)
 *   라이브 전환 시 동일 키 자리에 live_* 만 교체
 */

export const TOSS_CLIENT_KEY = import.meta.env.VITE_TOSS_CLIENT_KEY as string | undefined;
export { ANONYMOUS };

/** TossPayments 인스턴스 캐시. 동시 호출 시에도 1회만 로드됨. */
let tossPromise: ReturnType<typeof loadTossPayments> | null = null;

export function getTossPayments() {
  if (!TOSS_CLIENT_KEY) {
    throw new Error('VITE_TOSS_CLIENT_KEY 가 .env.local 에 설정되어 있지 않습니다.');
  }
  if (!tossPromise) {
    tossPromise = loadTossPayments(TOSS_CLIENT_KEY);
  }
  return tossPromise;
}

/**
 * 결제위젯 마운트.
 *
 * @param customerKey  사원코드(noEmp) — FC별 결제수단 식별. 익명 결제는 ANONYMOUS 전달
 * @param amount       결제 금액 (원 단위 정수)
 * @param paymentMethodSelector  결제수단 위젯을 그릴 DOM selector (예: '#payment-method')
 * @param agreementSelector      약관 위젯 selector (예: '#agreement')
 * @param variantKey   (옵션) 위젯 변형 키. 기본 'DEFAULT'/'AGREEMENT'
 *
 * @returns widgets 인스턴스. setAmount 재호출 / requestPayment 호출에 사용.
 */
export async function mountPaymentWidgets(opts: {
  customerKey: string;
  amount: number;
  paymentMethodSelector: string;
  agreementSelector: string;
  paymentMethodVariantKey?: string;
  agreementVariantKey?: string;
}): Promise<TossPaymentsWidgets> {
  const toss = await getTossPayments();
  const widgets = toss.widgets({ customerKey: opts.customerKey });
  await widgets.setAmount({ currency: 'KRW', value: opts.amount });
  await Promise.all([
    widgets.renderPaymentMethods({
      selector: opts.paymentMethodSelector,
      variantKey: opts.paymentMethodVariantKey ?? 'DEFAULT',
    }),
    widgets.renderAgreement({
      selector: opts.agreementSelector,
      variantKey: opts.agreementVariantKey ?? 'AGREEMENT',
    }),
  ]);
  return widgets;
}

/**
 * 결제창 호출. 성공 시 successUrl 로 리다이렉트 (paymentKey/orderId/amount 쿼리 부착).
 * 실패/취소 시 failUrl 리다이렉트.
 */
export async function requestPayment(widgets: TossPaymentsWidgets, opts: {
  orderId: string;
  orderName: string;
  successUrl: string;
  failUrl: string;
  customerEmail?: string;
  customerName?: string;
  customerMobilePhone?: string;
}) {
  await widgets.requestPayment({
    orderId: opts.orderId,
    orderName: opts.orderName,
    successUrl: opts.successUrl,
    failUrl: opts.failUrl,
    customerEmail: opts.customerEmail,
    customerName: opts.customerName,
    customerMobilePhone: opts.customerMobilePhone,
  });
}
