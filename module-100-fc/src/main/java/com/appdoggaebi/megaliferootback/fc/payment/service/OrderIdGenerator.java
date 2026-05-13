package com.appdoggaebi.megaliferootback.fc.payment.service;

import org.springframework.stereotype.Component;

import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * 토스 orderId 생성기.
 *
 * 토스 규칙: 6~64자, 영문 대소문자 / 숫자 / `-` / `_` 만 허용.
 * 포맷: {@code fc-{yyyyMMddHHmmss}-{rand10}} → 약 28자, 충돌 확률 거의 0.
 * 접두 `fc-` 로 다른 시스템 거래와 식별.
 */
@Component
public class OrderIdGenerator {

    private static final DateTimeFormatter TS = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");
    private static final String ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789";
    private final SecureRandom random = new SecureRandom();

    public String generate() {
        String ts = LocalDateTime.now().format(TS);
        StringBuilder rnd = new StringBuilder(10);
        for (int i = 0; i < 10; i++) {
            rnd.append(ALPHABET.charAt(random.nextInt(ALPHABET.length())));
        }
        return "fc-" + ts + "-" + rnd;
    }
}
