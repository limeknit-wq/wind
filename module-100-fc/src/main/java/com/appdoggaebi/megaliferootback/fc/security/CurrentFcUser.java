package com.appdoggaebi.megaliferootback.fc.security;

import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * FC 컨트롤러 메서드 파라미터에 붙이면 {@link FcUserContext}가 주입됨.
 * 토큰 부재 / 위조 / noEmp 누락 시 자동으로 401 응답.
 *
 * 사용:
 * <pre>
 *   public ResponseEntity&lt;?&gt; xxx(&#64;CurrentFcUser FcUserContext fcUser) { ... }
 * </pre>
 */
@Target(ElementType.PARAMETER)
@Retention(RetentionPolicy.RUNTIME)
@Documented
public @interface CurrentFcUser {
}
