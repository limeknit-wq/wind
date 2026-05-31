package com.appdoggaebi.megaliferootback.config;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;

@Component
public class JwtUtil {

    private static final String SECRET = "megalife-root-jwt-secret-key-2026-must-be-256-bits!";
    private static final long EXPIRATION_MS = 7L * 24 * 60 * 60 * 1000; // 7 days

    private final SecretKey key = Keys.hmacShaKeyFor(SECRET.getBytes(StandardCharsets.UTF_8));

    public String generateToken(String idUser, String noEmp, String nmKorname, String cdAuthority, String ynAdmin) {
        return Jwts.builder()
                .subject(idUser)
                .claim("noEmp", noEmp)
                .claim("name", nmKorname)
                .claim("authority", cdAuthority)
                .claim("admin", ynAdmin)
                .issuedAt(new Date())
                .expiration(new Date(System.currentTimeMillis() + EXPIRATION_MS))
                .signWith(key)
                .compact();
    }

    public Claims parseToken(String token) {
        return Jwts.parser()
                .verifyWith(key)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    public boolean isValid(String token) {
        try {
            parseToken(token);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    public String getUserId(String token) {
        return parseToken(token).getSubject();
    }

    public String getNoEmp(String token) {
        return parseToken(token).get("noEmp", String.class);
    }
}
