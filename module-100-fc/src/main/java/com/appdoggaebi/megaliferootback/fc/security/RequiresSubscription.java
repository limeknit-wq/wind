package com.appdoggaebi.megaliferootback.fc.security;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * 이 컨트롤러(또는 핸들러 메서드)는 "Basic 이상" 활성 구독이 있어야 호출 가능.
 *
 * <p>{@code FcSubscriptionInterceptor} 가 이 어노테이션을 감지해, 미구독이면 402(구독 필요)로 차단한다.
 * 설계요청(CODEF/설문/사주/고급보고서) · 보험청구(팩스/청구검토/보험사번호/팝빌) 컨트롤러에 부착.
 *
 * <p>경로 하드코딩 대신 어노테이션 기반 — 신규 게이트 대상은 클래스에 이 어노테이션만 붙이면 된다.
 * 단, 비구독자도 써야 하는 공유 엔드포인트(예: /goals 는 대시보드 공유)에는 붙이지 말 것.
 */
@Target({ElementType.TYPE, ElementType.METHOD})
@Retention(RetentionPolicy.RUNTIME)
public @interface RequiresSubscription {
}
