package com.appdoggaebi.megaliferootback.fc.security;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;
import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;

/**
 * 컨트롤러 메서드 파라미터에 사용. JWT의 noEmp 클레임을 String으로 주입.
 * 토큰이 없거나 위조됐으면 401 UNAUTHORIZED 던짐.
 *
 * 사용 예:
 *   @PostMapping("/foo")
 *   public FcApiResponse<...> foo(@CurrentEmployeeCode String employeeCode, ...) { ... }
 */
@Target(ElementType.PARAMETER)
@Retention(RetentionPolicy.RUNTIME)
public @interface CurrentEmployeeCode {
}
