package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.external.CodefClient;
import com.appdoggaebi.megaliferootback.fc.domain.dto.TwoWayContext;
import com.appdoggaebi.megaliferootback.fc.domain.dto.HealthCheckupAuthInput;
import org.springframework.stereotype.Service;

import java.time.Year;
import java.util.LinkedHashMap;
import java.util.Map;

@Service
public class CodefHealthService {

    private static final String HEALTH_PATH = "/v1/kr/public/pp/nhis-health-checkup/result";

    private final CodefClient codefClient;

    public CodefHealthService(CodefClient codefClient) {
        this.codefClient = codefClient;
    }

    public Map<String, Object> start(HealthCheckupAuthInput input) {
        return codefClient.post(HEALTH_PATH, basePayload(input));
    }

    public Map<String, Object> resume(HealthCheckupAuthInput input, TwoWayContext twoWay) {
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
        return codefClient.post(HEALTH_PATH, payload);
    }

    /** NHIS bundle SDK 호출 경로에서 사용 — payload 만 생성해서 외부 SDK 가 송신. */
    public Map<String, Object> buildStartPayload(HealthCheckupAuthInput input) {
        return basePayload(input);
    }

    /** NHIS bundle SDK 호출 경로에서 사용 — resume payload 생성 (twoWayInfo 포함). */
    public Map<String, Object> buildResumePayload(HealthCheckupAuthInput input, TwoWayContext twoWay) {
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
        return payload;
    }

    /**
     * 프론트 codef.ts basePayload 와 동일 로직.
     * identity = YYYYMMDD (8자리), birthDate = yymmdd (6자리)
     * inquiryType != "0" 일 때 searchStartYear/EndYear 자동 채움.
     */
    private Map<String, Object> basePayload(HealthCheckupAuthInput input) {
        if (input == null || input.getBirthDate() == null || input.getUserName() == null
                || input.getPhoneNo() == null || input.getTelecom() == null) {
            throw new IllegalArgumentException("필수 입력 누락 (userName/birthDate/phoneNo/telecom)");
        }
        String identity = input.getBirthDate();
        String birth6 = identity.length() >= 6 ? identity.substring(identity.length() - 6) : identity;

        String inquiryType = orDefault(input.getInquiryType(), "5");
        String type = orDefault(input.getType(), "1");
        boolean needsRange = !"0".equals(inquiryType);
        int thisYear = Year.now().getValue();
        String startYear = input.getSearchStartYear() != null
                ? input.getSearchStartYear()
                : (needsRange ? String.valueOf(thisYear - 10) : null);
        String endYear = input.getSearchEndYear() != null
                ? input.getSearchEndYear()
                : (needsRange ? String.valueOf(thisYear) : null);

        Map<String, Object> p = new LinkedHashMap<>();
        p.put("organization", "0002");
        p.put("loginType", "5");
        p.put("loginTypeLevel", orDefault(input.getLoginTypeLevel(), "1"));
        p.put("userName", input.getUserName());
        p.put("birthDate", birth6);
        p.put("identity", identity);
        p.put("phoneNo", input.getPhoneNo());
        p.put("telecom", input.getTelecom());
        p.put("identityEncYn", "N");
        p.put("inquiryType", inquiryType);
        p.put("type", type);
        if (input.getId() != null) p.put("id", input.getId());
        if (startYear != null) p.put("searchStartYear", startYear);
        if (endYear != null) p.put("searchEndYear", endYear);
        return p;
    }

    private static String orDefault(String v, String def) {
        return v == null || v.isBlank() ? def : v;
    }
}
