package com.appdoggaebi.megaliferootback.fc.codef.bundle.service;

import com.appdoggaebi.megaliferootback.fc.codef.bundle.dto.NhisBundleAuthInput;
import com.appdoggaebi.megaliferootback.fc.codef.bundle.dto.NhisBundleResponse;
import com.appdoggaebi.megaliferootback.fc.codef.bundle.dto.NhisBundleResumeRequest;
import com.appdoggaebi.megaliferootback.fc.codef.bundle.dto.NhisBundleStartResponse;
import com.appdoggaebi.megaliferootback.fc.codef.dto.TwoWayContext;
import com.appdoggaebi.megaliferootback.fc.codef.health.dto.HealthCheckupAuthInput;
import com.appdoggaebi.megaliferootback.fc.codef.health.service.CodefHealthService;
import com.appdoggaebi.megaliferootback.fc.codef.healthAge.dto.HealthAgeAuthInput;
import com.appdoggaebi.megaliferootback.fc.codef.healthAge.service.CodefHealthAgeService;
import com.appdoggaebi.megaliferootback.fc.codef.treatment.dto.TreatmentAuthInput;
import com.appdoggaebi.megaliferootback.fc.codef.treatment.service.CodefTreatmentService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;

/**
 * NHIS 3종 API 묶음 호출.
 *
 * CODEF "다건요청" 패턴 (같은 id 로 1차 호출 일괄 → PASS 1번 → 2차 호출 일괄):
 *
 *  start():
 *   - id UUID 생성
 *   - 같은 id 로 진료/투약 / 건강검진 / 건강나이 1차 호출 (모두 CF-03002 추가인증 응답 기대)
 *   - 3개 1차 응답 반환 (각각의 twoWay 컨텍스트 포함)
 *
 *  사용자 PASS 1번 인증 (같은 id 묶인 API 들 모두 충족)
 *
 *  resume():
 *   - 3개 twoWay 컨텍스트로 각각 2차 호출
 *   - 3개 결과 묶어 반환
 */
@Service
public class CodefNhisBundleService {

    private static final Logger log = LoggerFactory.getLogger(CodefNhisBundleService.class);

    private final CodefTreatmentService treatmentService;
    private final CodefHealthService healthService;
    private final CodefHealthAgeService healthAgeService;

    public CodefNhisBundleService(CodefTreatmentService treatmentService,
                                  CodefHealthService healthService,
                                  CodefHealthAgeService healthAgeService) {
        this.treatmentService = treatmentService;
        this.healthService = healthService;
        this.healthAgeService = healthAgeService;
    }

    // ── start ────────────────────────────────────────────────────────────

    public NhisBundleStartResponse start(NhisBundleAuthInput input) {
        validate(input);
        String id = "bundle-" + UUID.randomUUID().toString().replace("-", "");
        Map<String, String> errors = new LinkedHashMap<>();

        Map<String, Object> tFirst = null;
        try {
            tFirst = treatmentService.start(toTreatmentInput(input, id));
            log.info("[Bundle.start] treatment code={}", extractCode(tFirst));
        } catch (Exception e) {
            errors.put("treatment", e.getMessage());
            log.warn("[Bundle.start] treatment 실패: {}", e.toString());
        }

        Map<String, Object> hFirst = null;
        try {
            hFirst = healthService.start(toHealthInput(input, id));
            log.info("[Bundle.start] healthCheckup code={}", extractCode(hFirst));
        } catch (Exception e) {
            errors.put("healthCheckup", e.getMessage());
            log.warn("[Bundle.start] healthCheckup 실패: {}", e.toString());
        }

        Map<String, Object> aFirst = null;
        try {
            aFirst = healthAgeService.start(toHealthAgeInput(input, id));
            log.info("[Bundle.start] healthAge code={}", extractCode(aFirst));
        } catch (Exception e) {
            errors.put("healthAge", e.getMessage());
            log.warn("[Bundle.start] healthAge 실패: {}", e.toString());
        }

        return new NhisBundleStartResponse(id, tFirst, hFirst, aFirst,
                errors.isEmpty() ? null : errors);
    }

    // ── resume ──────────────────────────────────────────────────────────

    public NhisBundleResponse resume(NhisBundleResumeRequest req) {
        NhisBundleAuthInput input = req.getInput();
        validate(input);
        String id = req.getId();
        if (id == null || id.isBlank()) throw new IllegalArgumentException("id 누락");

        Map<String, String> errors = new LinkedHashMap<>();

        Map<String, Object> treatment = null;
        if (req.getTreatmentTwoWay() != null) {
            try {
                treatment = treatmentService.resume(toTreatmentInput(input, id), req.getTreatmentTwoWay());
                log.info("[Bundle.resume] treatment code={}", extractCode(treatment));
            } catch (Exception e) {
                errors.put("treatment", e.getMessage());
                log.warn("[Bundle.resume] treatment 실패: {}", e.toString());
            }
        } else {
            errors.put("treatment", "twoWay 컨텍스트 없음 (1차 호출 실패 또는 미응답)");
        }

        Map<String, Object> healthCheckup = null;
        if (req.getHealthCheckupTwoWay() != null) {
            try {
                healthCheckup = healthService.resume(toHealthInput(input, id), req.getHealthCheckupTwoWay());
                log.info("[Bundle.resume] healthCheckup code={}", extractCode(healthCheckup));
            } catch (Exception e) {
                errors.put("healthCheckup", e.getMessage());
                log.warn("[Bundle.resume] healthCheckup 실패: {}", e.toString());
            }
        } else {
            errors.put("healthCheckup", "twoWay 컨텍스트 없음");
        }

        Map<String, Object> healthAge = null;
        if (req.getHealthAgeTwoWay() != null) {
            try {
                healthAge = healthAgeService.resume(toHealthAgeInput(input, id), req.getHealthAgeTwoWay());
                log.info("[Bundle.resume] healthAge code={}", extractCode(healthAge));
            } catch (Exception e) {
                errors.put("healthAge", e.getMessage());
                log.warn("[Bundle.resume] healthAge 실패: {}", e.toString());
            }
        } else {
            errors.put("healthAge", "twoWay 컨텍스트 없음");
        }

        return new NhisBundleResponse(id, treatment, healthCheckup, healthAge,
                errors.isEmpty() ? null : errors);
    }

    // 단일 인자 wrapper (twoWay 없이) — 컨트롤러 호환용
    public NhisBundleResponse resume(NhisBundleAuthInput input, String id, TwoWayContext twoWay) {
        NhisBundleResumeRequest req = new NhisBundleResumeRequest();
        req.setInput(input);
        req.setId(id);
        req.setTreatmentTwoWay(twoWay);
        req.setHealthCheckupTwoWay(twoWay);
        req.setHealthAgeTwoWay(twoWay);
        return resume(req);
    }

    // ── 변환 ────────────────────────────────────────────────────────────

    private TreatmentAuthInput toTreatmentInput(NhisBundleAuthInput in, String id) {
        TreatmentAuthInput t = new TreatmentAuthInput();
        t.setUserName(in.getUserName());
        t.setBirthDate(in.getBirthDate());
        t.setPhoneNo(in.getPhoneNo());
        t.setTelecom(in.getTelecom());
        t.setLoginTypeLevel(orDefault(in.getLoginTypeLevel(), "1"));
        t.setStartDate(in.getTreatmentStartDate());
        t.setEndDate(in.getTreatmentEndDate());
        t.setType("0");
        t.setDrugImageYN("0");
        t.setMedicationDirectionYN("0");
        t.setDetailYN("1");
        t.setId(id);
        return t;
    }

    private HealthCheckupAuthInput toHealthInput(NhisBundleAuthInput in, String id) {
        HealthCheckupAuthInput h = new HealthCheckupAuthInput();
        h.setUserName(in.getUserName());
        h.setBirthDate(in.getBirthDate());
        h.setPhoneNo(in.getPhoneNo());
        h.setTelecom(in.getTelecom());
        h.setLoginTypeLevel(orDefault(in.getLoginTypeLevel(), "1"));
        h.setInquiryType("5");
        h.setType("1");
        h.setSearchStartYear(in.getHealthSearchStartYear());
        h.setSearchEndYear(in.getHealthSearchEndYear());
        h.setId(id);
        return h;
    }

    private HealthAgeAuthInput toHealthAgeInput(NhisBundleAuthInput in, String id) {
        HealthAgeAuthInput a = new HealthAgeAuthInput();
        a.setUserName(in.getUserName());
        a.setBirthDate(in.getBirthDate());
        a.setPhoneNo(in.getPhoneNo());
        a.setTelecom(in.getTelecom());
        a.setLoginTypeLevel(orDefault(in.getLoginTypeLevel(), "1"));
        a.setUserType("0");
        a.setDate(in.getHealthAgeDate());
        a.setId(id);
        return a;
    }

    // ── 유틸 ────────────────────────────────────────────────────────────

    private void validate(NhisBundleAuthInput in) {
        if (in == null || in.getUserName() == null || in.getBirthDate() == null
                || in.getPhoneNo() == null || in.getTelecom() == null) {
            throw new IllegalArgumentException("필수 입력 누락 (userName/birthDate/phoneNo/telecom)");
        }
    }

    private static String orDefault(String v, String def) {
        return v == null || v.isBlank() ? def : v;
    }

    @SuppressWarnings("unchecked")
    private static String extractCode(Map<String, Object> codefRes) {
        if (codefRes == null) return "null";
        Object r = codefRes.get("result");
        if (r instanceof Map<?, ?> rm) {
            Object code = ((Map<String, Object>) rm).get("code");
            return code == null ? "?" : code.toString();
        }
        return "?";
    }
}
