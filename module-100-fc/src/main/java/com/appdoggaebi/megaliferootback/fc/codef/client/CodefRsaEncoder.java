package com.appdoggaebi.megaliferootback.fc.codef.client;

import com.appdoggaebi.megaliferootback.fc.config.FcCodefProperties;
import org.bouncycastle.jce.provider.BouncyCastleProvider;
import org.springframework.stereotype.Component;

import javax.crypto.Cipher;
import java.nio.charset.StandardCharsets;
import java.security.KeyFactory;
import java.security.PublicKey;
import java.security.Security;
import java.security.spec.X509EncodedKeySpec;
import java.util.Base64;

/**
 * CODEF credit4u 비번 등 평문 입력을 RSA/ECB/PKCS1Padding 으로 암호화.
 * 프론트 jsencrypt 의 기본 동작과 호환.
 */
@Component
public class CodefRsaEncoder {

    static {
        if (Security.getProvider(BouncyCastleProvider.PROVIDER_NAME) == null) {
            Security.addProvider(new BouncyCastleProvider());
        }
    }

    private final PublicKey publicKey;

    public CodefRsaEncoder(FcCodefProperties props) {
        String key = props.getPublicKey();
        this.publicKey = (key != null && !key.isBlank()) ? loadPublicKey(key) : null;
    }

    public String encrypt(String plain) {
        if (publicKey == null) throw new IllegalStateException("fc.codef.public-key 미설정 — CODEF 암호화 불가");
        if (plain == null) throw new IllegalArgumentException("암호화 대상 null");
        try {
            Cipher cipher = Cipher.getInstance("RSA/ECB/PKCS1Padding");
            cipher.init(Cipher.ENCRYPT_MODE, publicKey);
            byte[] cipherBytes = cipher.doFinal(plain.getBytes(StandardCharsets.UTF_8));
            return Base64.getEncoder().encodeToString(cipherBytes);
        } catch (Exception e) {
            throw new IllegalStateException("CODEF RSA 암호화 실패", e);
        }
    }

    private static PublicKey loadPublicKey(String base64) {
        if (base64 == null || base64.isBlank()) {
            return null;
        }
        String stripped = base64
                .replace("-----BEGIN PUBLIC KEY-----", "")
                .replace("-----END PUBLIC KEY-----", "")
                .replaceAll("\\s", "");
        try {
            byte[] decoded = Base64.getDecoder().decode(stripped);
            X509EncodedKeySpec spec = new X509EncodedKeySpec(decoded);
            return KeyFactory.getInstance("RSA").generatePublic(spec);
        } catch (Exception e) {
            throw new IllegalStateException("CODEF publicKey 파싱 실패", e);
        }
    }
}
