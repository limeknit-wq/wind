package com.appdoggaebi.megaliferootback.fc.security;

import com.appdoggaebi.megaliferootback.fc.service.FcSubscriptionService;
import io.jsonwebtoken.JwtException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;

import java.nio.charset.StandardCharsets;

/**
 * {@link RequiresSubscription} 가 붙은 핸들러를 미구독자가 호출하면 402(구독 필요)로 차단.
 *
 * <p>프론트 게이팅의 백엔드 방어선(defense-in-depth). JWT(noEmp)를 직접 파싱해 활성 구독을 확인한다.
 * - 토큰 없음/위조 → 401 (인증 필요)
 * - 활성 구독 없음 → 402 + 헤더 {@code X-Subscription-Required: true} (프론트가 업그레이드 유도)
 */
@Component
@RequiredArgsConstructor
public class FcSubscriptionInterceptor implements HandlerInterceptor {

    private static final Logger log = LoggerFactory.getLogger(FcSubscriptionInterceptor.class);

    private final FcSubscriptionService subscriptionService;
    private final FcJwtParser jwtParser;

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        if (!(handler instanceof HandlerMethod hm)) {
            return true;
        }
        boolean gated = hm.hasMethodAnnotation(RequiresSubscription.class)
                || hm.getBeanType().isAnnotationPresent(RequiresSubscription.class);
        if (!gated) {
            return true;
        }

        String header = request.getHeader("Authorization");
        if (header == null || !header.startsWith("Bearer ")) {
            return writeError(response, 401, "인증 필요", false);
        }
        String noEmp;
        try {
            noEmp = jwtParser.getNoEmp(header.substring(7));
        } catch (JwtException e) {
            return writeError(response, 401, "유효하지 않은 토큰", false);
        }
        if (noEmp == null || noEmp.isBlank()) {
            return writeError(response, 401, "토큰에 사원코드(noEmp) 없음", false);
        }
        if (!subscriptionService.isActive(noEmp)) {
            log.info("[Subscription] blocked noEmp={} path={}", noEmp, request.getRequestURI());
            return writeError(response, 402, "구독 후 이용할 수 있는 기능입니다.", true);
        }
        return true;
    }

    /** FcApiResponse 형태의 에러 JSON 직접 작성. */
    private boolean writeError(HttpServletResponse response, int status, String message, boolean subscriptionRequired) throws Exception {
        response.setStatus(status);
        response.setContentType("application/json;charset=UTF-8");
        if (subscriptionRequired) {
            response.setHeader("X-Subscription-Required", "true");
        }
        String body = "{\"result\":false,\"message\":\"" + message + "\",\"content\":null}";
        response.getWriter().write(new String(body.getBytes(StandardCharsets.UTF_8), StandardCharsets.UTF_8));
        return false;
    }
}
