package com.appdoggaebi.megaliferootback.auth.sms.service;

import com.appdoggaebi.megaliferootback.auth.sms.client.NcpSmsClient;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.security.SecureRandom;
import java.time.Instant;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * 휴대폰 SMS 인증 서비스 (인메모리 캐시 기반).
 *
 * 정책:
 * - 6자리 랜덤 코드, 만료 3분
 * - 같은 번호 1분 내 재발송 차단 (TOO_MANY_REQUESTS)
 * - verify 성공 시 코드 무효화 (1회용)
 * - 시도 횟수 5회 초과 시 코드 무효화 (brute force 차단)
 *
 * 추후 다중 서버/영구 보관 필요 시 DB 또는 Redis 로 교체.
 */
@Service
public class PhoneVerificationService {

    private static final Logger log = LoggerFactory.getLogger(PhoneVerificationService.class);

    private static final long CODE_TTL_SECONDS = 180;       // 3분 만료
    private static final long RESEND_COOLDOWN_SECONDS = 60; // 1분 재발송 차단
    private static final int MAX_VERIFY_ATTEMPTS = 5;

    private final NcpSmsClient smsClient;
    private final SecureRandom random = new SecureRandom();
    private final ConcurrentHashMap<String, Entry> store = new ConcurrentHashMap<>();

    public PhoneVerificationService(NcpSmsClient smsClient) {
        this.smsClient = smsClient;
    }

    /** 인증번호 발송. 재발송 쿨다운 안에 있으면 429. */
    public void sendCode(String phoneNo) {
        String norm = normalize(phoneNo);
        long now = Instant.now().getEpochSecond();
        Entry prev = store.get(norm);
        if (prev != null && now - prev.createdAt < RESEND_COOLDOWN_SECONDS) {
            long wait = RESEND_COOLDOWN_SECONDS - (now - prev.createdAt);
            throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS,
                    "재발송은 " + wait + "초 후 가능합니다.");
        }
        String code = String.format("%06d", random.nextInt(1_000_000));
        store.put(norm, new Entry(code, now));
        String content = "[ROOT] 본인확인 인증번호는 [" + code + "] 입니다.";
        try {
            NcpSmsClient.SendResult result = smsClient.send(norm, content);
            if (!result.isSuccess()) {
                store.remove(norm);
                throw new ResponseStatusException(HttpStatus.BAD_GATEWAY,
                        "SMS 발송 실패 (status=" + result.statusCode() + ")");
            }
        } catch (RuntimeException e) {
            store.remove(norm);
            throw e;
        }
        log.info("[PhoneVerify] code issued for {}", mask(norm));
    }

    /** 인증번호 검증. 일치 시 코드 폐기. */
    public void verifyCode(String phoneNo, String code) {
        if (phoneNo == null || code == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "휴대폰 번호와 인증번호가 필요합니다.");
        }
        String norm = normalize(phoneNo);
        Entry entry = store.get(norm);
        if (entry == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "발급된 인증번호가 없습니다. 다시 발송해주세요.");
        }
        long now = Instant.now().getEpochSecond();
        if (now - entry.createdAt > CODE_TTL_SECONDS) {
            store.remove(norm);
            throw new ResponseStatusException(HttpStatus.GONE,
                    "인증번호가 만료되었습니다. 다시 발송해주세요.");
        }
        int attempts = entry.attempts.incrementAndGet();
        if (attempts > MAX_VERIFY_ATTEMPTS) {
            store.remove(norm);
            throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS,
                    "인증 시도 횟수를 초과했습니다. 다시 발송해주세요.");
        }
        if (!entry.code.equals(code.trim())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "인증번호가 일치하지 않습니다.");
        }
        store.remove(norm);
        log.info("[PhoneVerify] verified {}", mask(norm));
    }

    /** 휴대폰 번호 정규화 — 하이픈/공백 제거, 숫자만. */
    private String normalize(String phone) {
        if (phone == null) return "";
        return phone.replaceAll("[^0-9]", "");
    }

    private String mask(String phone) {
        if (phone == null || phone.length() < 8) return phone;
        return phone.substring(0, 3) + "****" + phone.substring(phone.length() - 4);
    }

    private static final class Entry {
        final String code;
        final long createdAt;
        final AtomicInteger attempts = new AtomicInteger(0);

        Entry(String code, long createdAt) {
            this.code = code;
            this.createdAt = createdAt;
        }
    }
}
