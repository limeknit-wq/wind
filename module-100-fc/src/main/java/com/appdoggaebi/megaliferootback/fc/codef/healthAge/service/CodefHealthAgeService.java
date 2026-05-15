package com.appdoggaebi.megaliferootback.fc.codef.healthAge.service;

import com.appdoggaebi.megaliferootback.fc.codef.client.CodefClient;
import com.appdoggaebi.megaliferootback.fc.codef.client.CodefRsaEncoder;
import com.appdoggaebi.megaliferootback.fc.codef.dto.TwoWayContext;
import com.appdoggaebi.megaliferootback.fc.codef.healthAge.dto.HealthAgeAuthInput;
import org.springframework.stereotype.Service;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * CODEF NHIS 건강나이 알아보기.
 *
 * 6f0c3d3 커밋의 프론트 직접 호출 코드를 백엔드로 이관.
 * 본인 인증만으로 조회 가능 (userType="0"). 기존 NHIS 회원 ID/PW 사용 시 userType="1".
 */
@Service
public class CodefHealthAgeService {

    private static final String HEALTH_AGE_PATH = "/v1/kr/public/pp/hi-nhis-list/review-health-age";

    private final CodefClient codefClient;
    private final CodefRsaEncoder rsaEncoder;

    public CodefHealthAgeService(CodefClient codefClient, CodefRsaEncoder rsaEncoder) {
        this.codefClient = codefClient;
        this.rsaEncoder = rsaEncoder;
    }

    public Map<String, Object> start(HealthAgeAuthInput input) {
        return codefClient.post(HEALTH_AGE_PATH, basePayload(input));
    }

    public Map<String, Object> resume(HealthAgeAuthInput input, TwoWayContext twoWay) {
        if (twoWay == null || twoWay.getJobIndex() == null || twoWay.getThreadIndex() == null
                || twoWay.getJti() == null || twoWay.getTwoWayTimestamp() == null) {
            throw new IllegalArgumentException("twoWay 컨텍스트 누락");
        }
        Map<String, Object> payload = basePayload(input);
        payload.put("simpleAuth", "1");
        payload.put("is2Way", true);
        Map<String, Object> twoWayInfo = new LinkedHashMap<>();
        twoWayInfo.put("jobIndex", twoWay.getJobIndex());
        twoWayInfo.put("threadIndex", twoWay.getThreadIndex());
        twoWayInfo.put("jti", twoWay.getJti());
        twoWayInfo.put("twoWayTimestamp", twoWay.getTwoWayTimestamp());
        payload.put("twoWayInfo", twoWayInfo);
        return codefClient.post(HEALTH_AGE_PATH, payload);
    }

    /** 단일 호출 (인증 세션 재사용 시) — 1차 호출 후 1단계로 결과가 오는 경우용. */
    public Map<String, Object> callOnce(HealthAgeAuthInput input) {
        return codefClient.post(HEALTH_AGE_PATH, basePayload(input));
    }

    Map<String, Object> basePayload(HealthAgeAuthInput input) {
        if (input == null || input.getBirthDate() == null || input.getUserName() == null
                || input.getPhoneNo() == null || input.getTelecom() == null) {
            throw new IllegalArgumentException("필수 입력 누락 (userName/birthDate/phoneNo/telecom)");
        }
        String identity = input.getBirthDate();
        String birth6 = identity.length() >= 6 ? identity.substring(identity.length() - 6) : identity;

        Map<String, Object> p = new LinkedHashMap<>();
        p.put("organization", "0002");
        p.put("loginType", "5");
        p.put("loginTypeLevel", orDefault(input.getLoginTypeLevel(), "1"));
        p.put("userName", input.getUserName());
        p.put("birthDate", birth6);
        p.put("identity", identity);
        p.put("identityEncYn", "N");
        p.put("phoneNo", input.getPhoneNo());
        p.put("telecom", input.getTelecom());
        p.put("type", orDefault(input.getUserType(), "0"));
        if (input.getUserId() != null && !input.getUserId().isBlank()) p.put("userId", input.getUserId());
        if (input.getUserPassword() != null && !input.getUserPassword().isBlank()) {
            p.put("userPassword", rsaEncoder.encrypt(input.getUserPassword()));
        }
        if (input.getDate() != null && !input.getDate().isBlank()) p.put("date", input.getDate());
        if (input.getId() != null && !input.getId().isBlank()) p.put("id", input.getId());
        return p;
    }

    private static String orDefault(String v, String def) {
        return v == null || v.isBlank() ? def : v;
    }
}
