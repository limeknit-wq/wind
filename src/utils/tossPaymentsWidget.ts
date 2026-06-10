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
 * @param variantKey   (옵션) 위젯 변형 키. 기본 결제수단='root-test' / 약관='AGREEMENT' (토스 콘솔 등록값 기준)
 *
 * @returns widgets 인스턴스. setAmount 재호출 / requestPayment 호출에 사용.
 */
/**
 * 마운트 결과 캐시 (customerKey + paymentMethodSelector 단위).
 *
 * React StrictMode (dev)는 effect를 cleanup→재실행해서 mountPaymentWidgets가 두 번 호출됨.
 * 매번 새 widgets 인스턴스를 만들면 ① 토스 SDK가 "하나의 결제수단 위젯만 사용 가능" throw,
 * ② 사용자가 첫 인스턴스에 선택한 결제수단을 두 번째 인스턴스가 모르는 상태로 requestPayment 호출됨.
 *
 * 해결: 같은 customerKey면 첫 번째 mount의 Promise를 그대로 재사용 → 양쪽이 동일 인스턴스를 받음.
 * 네비게이션 등으로 DOM이 비워졌으면 캐시 무효화 후 재마운트.
 */
type MountCache = {
  customerKey: string;
  paymentSelector: string;
  paymentElement: Element;
  promise: Promise<TossPaymentsWidgets>;
};
let mountCache: MountCache | null = null;

export async function mountPaymentWidgets(opts: {
  customerKey: string;
  amount: number;
  paymentMethodSelector: string;
  agreementSelector: string;
  paymentMethodVariantKey?: string;
  agreementVariantKey?: string;
}): Promise<TossPaymentsWidgets> {
  // 캐시 재사용 조건: 같은 customerKey/selector + 캐시에 잡힌 DOM 엘리먼트가 여전히 document에 살아있음.
  // StrictMode 이중 실행 사이엔 DOM이 유지되므로 hit, 페이지 재방문 시엔 엘리먼트가 제거되어 miss.
  // (render 진행 중이라 childElementCount==0인 race condition도 안전하게 hit 처리됨)
  if (
    mountCache &&
    mountCache.customerKey === opts.customerKey &&
    mountCache.paymentSelector === opts.paymentMethodSelector &&
    document.contains(mountCache.paymentElement)
  ) {
    return mountCache.promise;
  }
  mountCache = null;

  const paymentEl = document.querySelector(opts.paymentMethodSelector);
  if (!paymentEl) {
    throw new Error(`결제수단 위젯 마운트 대상 DOM(${opts.paymentMethodSelector})이 없습니다.`);
  }

  const promise = (async () => {
    const toss = await getTossPayments();
    const widgets = toss.widgets({ customerKey: opts.customerKey });
    await widgets.setAmount({ currency: 'KRW', value: opts.amount });
    await Promise.all([
      widgets.renderPaymentMethods({
        selector: opts.paymentMethodSelector,
        variantKey: opts.paymentMethodVariantKey ?? 'root-test',
      }),
      widgets.renderAgreement({
        selector: opts.agreementSelector,
        variantKey: opts.agreementVariantKey ?? 'AGREEMENT',
      }),
    ]);
    return widgets;
  })();
  mountCache = {
    customerKey: opts.customerKey,
    paymentSelector: opts.paymentMethodSelector,
    paymentElement: paymentEl,
    promise,
  };
  promise.catch(() => {
    if (mountCache?.promise === promise) mountCache = null;
  });
  return promise;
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
