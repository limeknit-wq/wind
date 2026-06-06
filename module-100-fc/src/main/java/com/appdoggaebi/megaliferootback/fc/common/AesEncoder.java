package com.appdoggaebi.megaliferootback.fc.common;

import com.appdoggaebi.megaliferootback.fc.config.FcCryptoProperties;
import org.springframework.stereotype.Component;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import javax.crypto.Cipher;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.util.Base64;

/**
 * 외부 서비스 자격증명 등 민감 평문을 AES-256-GCM 으로 양방향 암호화.
 *
 * 출력 포맷: base64( IV(12B) || ciphertext+tag(GCM 128bit tag 포함) ).
 * - GCM 모드 — IV 무작위(12B 권장) + 인증태그(16B). 변조 감지 가능.
 * - 같은 평문이라도 IV 달라 매 호출 결과 다름. DB 노출 시에도 평문 추측 불가.
 *
 * 키 보관: secrets-fc.yml 의 fc.crypto.aes-key (base64 32B). 운영은 SSM.
 */
@Component
public class AesEncoder {

    private static final Logger log = LoggerFactory.getLogger(AesEncoder.class);
    private static final String ALG = "AES";
    private static final String TRANSFORMATION = "AES/GCM/NoPadding";
    private static final int IV_LEN = 12;       // GCM 권장 IV 길이
    private static final int TAG_BITS = 128;    // GCM 인증 태그 (bit)

    private final SecretKey secretKey;
    private final SecureRandom random = new SecureRandom();

    public AesEncoder(FcCryptoProperties props) {
        String b64 = props.getAesKey();
        if (b64 == null || b64.isBlank()) {
            log.warn("fc.crypto.aes-key 미설정 — AES 암호화 기능 비활성화 (encrypt/decrypt 호출 시 예외 발생)");
            this.secretKey = null;
            return;
        }
        byte[] keyBytes = Base64.getDecoder().decode(b64);
        if (keyBytes.length != 32) {
            throw new IllegalStateException(
                    "fc.crypto.aes-key 길이 오류 — base64 32B(=256bit) 필요. 현재: " + keyBytes.length + "B");
        }
        this.secretKey = new SecretKeySpec(keyBytes, ALG);
    }

    /** 평문 → base64(iv || ciphertext+tag). null/빈문자열은 그대로 반환. */
    public String encrypt(String plain) {
        if (plain == null || plain.isEmpty()) return plain;
        if (secretKey == null) throw new IllegalStateException("fc.crypto.aes-key 미설정 — AES 암호화 사용 불가");
        try {
            byte[] iv = new byte[IV_LEN];
            random.nextBytes(iv);
            Cipher cipher = Cipher.getInstance(TRANSFORMATION);
            cipher.init(Cipher.ENCRYPT_MODE, secretKey, new GCMParameterSpec(TAG_BITS, iv));
            byte[] cipherBytes = cipher.doFinal(plain.getBytes(StandardCharsets.UTF_8));

            byte[] combined = new byte[IV_LEN + cipherBytes.length];
            System.arraycopy(iv, 0, combined, 0, IV_LEN);
            System.arraycopy(cipherBytes, 0, combined, IV_LEN, cipherBytes.length);
            return Base64.getEncoder().encodeToString(combined);
        } catch (Exception e) {
            throw new IllegalStateException("AES 암호화 실패", e);
        }
    }

    /** base64(iv || ciphertext+tag) → 평문. null/빈문자열은 그대로 반환. */
    public String decrypt(String encoded) {
        if (encoded == null || encoded.isEmpty()) return encoded;
        if (secretKey == null) throw new IllegalStateException("fc.crypto.aes-key 미설정 — AES 복호화 사용 불가");
        try {
            byte[] combined = Base64.getDecoder().decode(encoded);
            if (combined.length <= IV_LEN) {
                throw new IllegalArgumentException("암호문 길이 부족");
            }
            byte[] iv = new byte[IV_LEN];
            byte[] cipherBytes = new byte[combined.length - IV_LEN];
            System.arraycopy(combined, 0, iv, 0, IV_LEN);
            System.arraycopy(combined, IV_LEN, cipherBytes, 0, cipherBytes.length);

            Cipher cipher = Cipher.getInstance(TRANSFORMATION);
            cipher.init(Cipher.DECRYPT_MODE, secretKey, new GCMParameterSpec(TAG_BITS, iv));
            byte[] plain = cipher.doFinal(cipherBytes);
            return new String(plain, StandardCharsets.UTF_8);
        } catch (Exception e) {
            throw new IllegalStateException("AES 복호화 실패", e);
        }
    }
}
