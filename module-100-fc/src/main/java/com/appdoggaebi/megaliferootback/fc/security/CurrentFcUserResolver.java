package com.appdoggaebi.megaliferootback.fc.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.core.MethodParameter;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.bind.support.WebDataBinderFactory;
import org.springframework.web.context.request.NativeWebRequest;
import org.springframework.web.method.support.HandlerMethodArgumentResolver;
import org.springframework.web.method.support.ModelAndViewContainer;
import org.springframework.web.server.ResponseStatusException;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;

/**
 * {@link CurrentFcUser} 어노테이션이 붙은 컨트롤러 파라미터에 {@link FcUserContext}를 주입.
 *
 * 동작:
 * 1. Authorization 헤더에서 Bearer 토큰 추출
 * 2. JWT 서명 검증 + 클레임 파싱
 * 3. noEmp / authority 추출 후 FcUserContext 반환
 *
 * 실패 시 401(UNAUTHORIZED) 응답:
 * - 헤더 부재 / Bearer 아님
 * - 토큰 위조 / 만료
 * - noEmp 클레임 누락
 *
 * 시크릿은 app 모듈의 JwtUtil과 동일 (운영 환경 분리 시 application.yml로 추출 권장).
 */
@Component
public class CurrentFcUserResolver implements HandlerMethodArgumentResolver {

    // app 모듈 JwtUtil.SECRET 과 동일해야 함
    private static final String SECRET = "megalife-root-jwt-secret-key-2026-must-be-256-bits!";
    private final SecretKey key = Keys.hmacShaKeyFor(SECRET.getBytes(StandardCharsets.UTF_8));

    @Override
    public boolean supportsParameter(MethodParameter parameter) {
        return parameter.hasParameterAnnotation(CurrentFcUser.class)
                && parameter.getParameterType().equals(FcUserContext.class);
    }

    @Override
    public Object resolveArgument(MethodParameter parameter,
                                  ModelAndViewContainer mavContainer,
                                  NativeWebRequest webRequest,
                                  WebDataBinderFactory binderFactory) {
        HttpServletRequest request = (HttpServletRequest) webRequest.getNativeRequest();
        String header = request.getHeader("Authorization");
        if (header == null || !header.startsWith("Bearer ")) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "인증 필요");
        }
        String token = header.substring(7);
        try {
            Claims claims = Jwts.parser()
                    .verifyWith(key)
                    .build()
                    .parseSignedClaims(token)
                    .getPayload();

            String noEmp = claims.get("noEmp", String.class);
            String authority = claims.get("authority", String.class);

            if (noEmp == null || noEmp.isBlank()) {
                throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "토큰에 사원코드(noEmp) 없음");
            }
            return new FcUserContext(noEmp, authority);
        } catch (JwtException e) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "유효하지 않은 토큰");
        }
    }
}
