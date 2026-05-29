package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.external.CodefClient;
import com.appdoggaebi.megaliferootback.fc.domain.dto.TwoWayContext;
import com.appdoggaebi.megaliferootback.fc.domain.dto.TreatmentAuthInput;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * CODEF 진료 및 투약정보 (건강보험공단).
 *
 * 흐름은 건강검진과 동일 — 1차 start → 추가인증 응답 → 사용자 모바일 인증 →
 * 2차 resume(twoWayInfo + simpleAuth=1) → 진료내역 응답.
 *
 * 응답 데이터 핵심 필드 (PDF p7-8):
 * - resType, resTreatType, resTreatStartDate, resHospitalName
 * - resMediDetailList[] : resPrescribeDrugName/Days/Effect, resDrugCode, resTreatDate ...
 * - resMedicationCnt, resPrescribeCnt, resVisitDays
 */
@Service
public class CodefTreatmentService {

    private static final String TREATMENT_PATH = "/v1/kr/public/pp/nhis-treatment/information";
    private static final DateTimeFormatter YMD = DateTimeFormatter.ofPattern("yyyyMMdd");

    private final CodefClient codefClient;

    public CodefTreatmentService(CodefClient codefClient) {
        this.codefClient = codefClient;
    }

    public Map<String, Object> start(TreatmentAuthInput input) {
        return codefClient.post(TREATMENT_PATH, basePayload(input));
    }

    public Map<String, Object> resume(TreatmentAuthInput input, TwoWayContext twoWay) {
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
        return codefClient.post(TREATMENT_PATH, payload);
    }

    /** NHIS bundle SDK 호출 경로에서 사용 — payload 만 생성해서 외부 SDK 가 송신. */
    public Map<String, Object> buildStartPayload(TreatmentAuthInput input) {
        return basePayload(input);
    }

    /** NHIS bundle SDK 호출 경로에서 사용 — resume payload 생성 (twoWayInfo 포함). */
    public Map<String, Object> buildResumePayload(TreatmentAuthInput input, TwoWayContext twoWay) {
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

    private Map<String, Object> basePayload(TreatmentAuthInput input) {
        if (input == null || input.getBirthDate() == null || input.getUserName() == null
                || input.getPhoneNo() == null || input.getTelecom() == null) {
            throw new IllegalArgumentException("필수 입력 누락 (userName/birthDate/phoneNo/telecom)");
        }
        String identity = input.getBirthDate();   // YYYYMMDD
        String birth6 = identity.length() >= 6 ? identity.substring(identity.length() - 6) : identity;

        LocalDate today = LocalDate.now();
        String startDate = input.getStartDate() != null && !input.getStartDate().isBlank()
                ? input.getStartDate()
                : today.minusYears(1).format(YMD);
        String endDate = input.getEndDate() != null && !input.getEndDate().isBlank()
                ? input.getEndDate()
                : today.format(YMD);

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
        p.put("startDate", startDate);
        p.put("endDate", endDate);
        p.put("type", orDefault(input.getType(), "0"));
        p.put("drugImageYN", orDefault(input.getDrugImageYN(), "0"));
        p.put("medicationDirectionYN", orDefault(input.getMedicationDirectionYN(), "0"));
        p.put("detailYN", orDefault(input.getDetailYN(), "0"));
        if (input.getId() != null && !input.getId().isBlank()) p.put("id", input.getId());
        return p;
    }

    private static String orDefault(String v, String def) {
        return v == null || v.isBlank() ? def : v;
    }
}
