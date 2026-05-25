package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.NhisBundleAuthInput;
import com.appdoggaebi.megaliferootback.fc.domain.response.NhisBundleResponse;
import com.appdoggaebi.megaliferootback.fc.domain.dto.TwoWayContext;
import com.appdoggaebi.megaliferootback.fc.domain.dto.HealthCheckupAuthInput;
import com.appdoggaebi.megaliferootback.fc.domain.dto.TreatmentAuthInput;
import com.appdoggaebi.megaliferootback.fc.external.CodefClient;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * NHIS 다건요청 처리 — 진료/투약(A) + 건강검진(B), 한 번 PASS 인증으로 두 API 결과 수신.
 *
 * <p>CODEF 다건요청 가이드(https://developer.codef.io/common-guide/multiple-requests) 핵심:
 * <ul>
 *   <li>같은 id 로 묶인 요청 B/C 는 요청 A 가 처리되기 전까지 대기 상태.
 *   <li>요청 A 송신 후 0.5~1초 이내 요청 B 송신 (응답은 보류된 채로).
 *   <li>로그인 세션은 요청 A 2차 응답 성공 시점에 생성. 그 시점에 요청 B 가 대기 중이어야 함.
 *   <li>요청 A 응답 결과 후 요청 B 없으면 세션 종료 → B 도 추가인증 다시 필요.
 * </ul>
 *
 * <p>따라서 한 사이클 처리 순서:
 * <ol>
 *   <li>A 1차 송신 (비동기 시작, 응답은 사용자 PASS 인증 후 옴)
 *   <li>0.5초 대기
 *   <li>B 1차 송신 (비동기 시작, 응답은 A 2차 후 자동 처리)
 *   <li>사용자 PASS 인증 (CODEF 서버가 자동 감지)
 *   <li>A 1차 응답 수신 (CF-03002 + jobIndex 등)
 *   <li>A 2차(resume) 송신 → A 데이터 응답
 *   <li>B 1차 응답 수신 (위 단계 후 자동 처리)
 *   <li>B 2차(resume) 송신 → B 데이터 응답
 *   <li>모든 결과 묶어 반환
 * </ol>
 *
 * <p>사용자 PASS 인증 대기 시간 포함 약 30~120초 응답.
 */
@Service
public class CodefNhisBundleService {

    private static final Logger log = LoggerFactory.getLogger(CodefNhisBundleService.class);
    private static final long SEND_GAP_MS = 500L; // 가이드: 첫 송신 후 0.5~1초 이내 두 번째 송신

    private final CodefTreatmentService treatmentService;
    private final CodefHealthService healthService;
    private final CodefClient codefClient;
    /** 두 1차 송신을 동시에 띄우기 위한 ExecutorService. fixed 4 thread, daemon. */
    private final ExecutorService bundleExecutor = Executors.newFixedThreadPool(4, r -> {
        Thread t = new Thread(r, "nhis-bundle-codef");
        t.setDaemon(true);
        return t;
    });

    public CodefNhisBundleService(CodefTreatmentService treatmentService,
                                  CodefHealthService healthService,
                                  CodefClient codefClient) {
        this.treatmentService = treatmentService;
        this.healthService = healthService;
        this.codefClient = codefClient;
    }

    /**
     * 진료/투약 + 건강검진 한 번에 처리. 사용자 PASS 인증 대기 포함 한 사이클.
     *
     * @param employeeCode 호출하는 FC 사원코드 — CODEF 다건요청 id 의 prefix 로 사용
     *                     (가이드 권장: "아이디 + UUID" 형식)
     */
    public NhisBundleResponse process(String employeeCode, NhisBundleAuthInput input) {
        validate(input);
        String prefix = (employeeCode == null || employeeCode.isBlank()) ? "fc" : employeeCode;
        String id = prefix + UUID.randomUUID().toString().replace("-", "");
        Map<String, String> errors = new LinkedHashMap<>();

        // [0] OAuth 토큰 warm up — 두 비동기 호출이 동시에 토큰 인증 경합하면
        // 실제 nhis HTTP POST 가 같은 ms 에 발송돼 가이드의 0.5초 간격이 무력화됨.
        codefClient.ensureToken();

        // [1] A(treatment) 1차 송신 — 비동기. 응답은 사용자 PASS 인증 후 옴 (수십초~분 단위).
        log.info("[Bundle] treatment 1차 송신 시작 (id={})", id);
        CompletableFuture<Map<String, Object>> tFirstFuture = CompletableFuture.supplyAsync(
                () -> treatmentService.start(toTreatmentInput(input, id)),
                bundleExecutor);

        // [2] 가이드 권고 — 0.5초 후 B 1차 송신
        try {
            Thread.sleep(SEND_GAP_MS);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            errors.put("system", "인터럽트");
            tFirstFuture.cancel(true);
            return new NhisBundleResponse(id, null, null, errors);
        }

        // [3] B(healthCheckup) 1차 송신 — 비동기. CODEF 가 같은 id 로 묶어 대기 큐에 넣음.
        log.info("[Bundle] healthCheckup 1차 송신 시작 (id={})", id);
        CompletableFuture<Map<String, Object>> hFirstFuture = CompletableFuture.supplyAsync(
                () -> healthService.start(toHealthInput(input, id)),
                bundleExecutor);

        // [4-5] A 1차 응답 대기 → A twoWay 추출 → A 2차 송신
        Map<String, Object> tFirst = waitForResult(tFirstFuture, "treatment 1차", errors);
        if (tFirst == null) {
            // A 1차 실패 — B 도 의미 없으므로 cancel 후 반환
            hFirstFuture.cancel(true);
            return new NhisBundleResponse(id, null, null, errors);
        }
        TwoWayContext tTwoWay = extractTwoWay(tFirst);
        if (tTwoWay == null) {
            errors.put("treatment", "추가인증 컨텍스트 추출 실패 (code=" + extractCode(tFirst) + ")");
            hFirstFuture.cancel(true);
            return new NhisBundleResponse(id, null, null, errors);
        }

        Map<String, Object> tResume;
        try {
            log.info("[Bundle] treatment 2차 송신 (id={})", id);
            tResume = treatmentService.resume(toTreatmentInput(input, id), tTwoWay);
            log.info("[Bundle] treatment 2차 응답 code={}", extractCode(tResume));
        } catch (Exception e) {
            log.warn("[Bundle] treatment 2차 실패: {}", e.toString());
            errors.put("treatment", e.getMessage());
            hFirstFuture.cancel(true);
            return new NhisBundleResponse(id, null, null, errors);
        }

        // [6] A 2차 응답 후 B 1차 응답 대기 (CODEF 가 이 시점에 B 처리 시작)
        Map<String, Object> hFirst = waitForResult(hFirstFuture, "healthCheckup 1차", errors);
        if (hFirst == null) {
            // B 1차 실패 — A 결과는 유지하고 반환
            return new NhisBundleResponse(id, tResume, null, errors);
        }
        TwoWayContext hTwoWay = extractTwoWay(hFirst);
        if (hTwoWay == null) {
            errors.put("healthCheckup", "추가인증 컨텍스트 추출 실패 (code=" + extractCode(hFirst) + ")");
            return new NhisBundleResponse(id, tResume, null, errors);
        }

        // [7] B 2차 송신
        Map<String, Object> hResume;
        try {
            log.info("[Bundle] healthCheckup 2차 송신 (id={})", id);
            hResume = healthService.resume(toHealthInput(input, id), hTwoWay);
            log.info("[Bundle] healthCheckup 2차 응답 code={}", extractCode(hResume));
        } catch (Exception e) {
            log.warn("[Bundle] healthCheckup 2차 실패: {}", e.toString());
            errors.put("healthCheckup", e.getMessage());
            return new NhisBundleResponse(id, tResume, null, errors);
        }

        log.info("[Bundle] 완료 (id={}) t={} h={}", id, extractCode(tResume), extractCode(hResume));
        return new NhisBundleResponse(id, tResume, hResume, errors.isEmpty() ? null : errors);
    }

    // ── 헬퍼 ────────────────────────────────────────────────────────────

    private Map<String, Object> waitForResult(CompletableFuture<Map<String, Object>> future,
                                              String label, Map<String, String> errors) {
        try {
            Map<String, Object> res = future.get();
            log.info("[Bundle] {} 응답 code={}", label, extractCode(res));
            return res;
        } catch (InterruptedException ie) {
            Thread.currentThread().interrupt();
            errors.put(label, "인터럽트");
            return null;
        } catch (ExecutionException ee) {
            Throwable cause = ee.getCause() != null ? ee.getCause() : ee;
            log.warn("[Bundle] {} 실패: {}", label, cause.toString());
            errors.put(label, cause.getMessage());
            return null;
        }
    }

    /** CODEF 1차 응답의 data 객체에서 추가인증 컨텍스트 추출. jti 없으면 null. */
    @SuppressWarnings("unchecked")
    private static TwoWayContext extractTwoWay(Map<String, Object> res) {
        if (res == null) return null;
        Object data = res.get("data");
        if (!(data instanceof Map<?, ?>)) return null;
        Map<String, Object> d = (Map<String, Object>) data;
        Object jtiObj = d.get("jti");
        if (!(jtiObj instanceof String) || ((String) jtiObj).isBlank()) return null;
        TwoWayContext ctx = new TwoWayContext();
        ctx.setJti((String) jtiObj);
        ctx.setJobIndex(toLong(d.get("jobIndex")));
        ctx.setThreadIndex(toLong(d.get("threadIndex")));
        ctx.setTwoWayTimestamp(toLong(d.get("twoWayTimestamp")));
        return ctx;
    }

    private static Long toLong(Object o) {
        if (o == null) return 0L;
        if (o instanceof Number) return ((Number) o).longValue();
        try {
            return Long.parseLong(o.toString());
        } catch (NumberFormatException e) {
            return 0L;
        }
    }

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
