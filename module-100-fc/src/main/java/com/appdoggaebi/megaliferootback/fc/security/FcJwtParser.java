package com.appdoggaebi.megaliferootback.fc.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;

/**
 * FC 모듈 전용 JWT 파서. app 모듈 JwtUtil과 동일 시크릿 사용 — 토큰 호환.
 * (관리자 모듈 직접 수정 금지 규칙으로 인해 시크릿을 공유 모듈로 옮기지 못함.
 *  app/.../config/JwtUtil.java 의 SECRET 상수와 반드시 동일하게 유지.)
 */
@Component
public class FcJwtParser {

    private static final String SECRET = "megalife-root-jwt-secret-key-2026-must-be-256-bits!";

    private final SecretKey key = Keys.hmacShaKeyFor(SECRET.getBytes(StandardCharsets.UTF_8));

    public Claims parse(String token) {
        return Jwts.parser()
                .verifyWith(key)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    public String getNoEmp(String token) {
        return parse(token).get("noEmp", String.class);
    }

    public String getAuthority(String token) {
        return parse(token).get("authority", String.class);
    }
}
