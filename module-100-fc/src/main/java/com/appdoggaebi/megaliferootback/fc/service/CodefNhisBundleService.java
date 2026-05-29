package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.NhisBundleAuthInput;
import com.appdoggaebi.megaliferootback.fc.domain.response.NhisBundleResponse;
import com.appdoggaebi.megaliferootback.fc.domain.dto.TwoWayContext;
import com.appdoggaebi.megaliferootback.fc.domain.dto.HealthCheckupAuthInput;
import com.appdoggaebi.megaliferootback.fc.domain.dto.TreatmentAuthInput;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import io.codef.api.EasyCodef;
import io.codef.api.EasyCodefServiceType;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * NHIS 다건요청 — 진료/투약(treatment) + 건강검진(healthCheckup) 한 사이클.
 *
 * <p>구현은 CODEF 공식 예제(JS) 패턴을 따른다:
 * <ul>
 *   <li>두 1차 요청을 동시에 비동기 송신 (사이에 0.5초 갭)
 *   <li>{@code CompletableFuture.anyOf} 로 먼저 도착한 CF-03002 응답을 잡음
 *   <li>그 응답의 twoWayInfo 로 <b>한 번만</b> resume 송신
 *   <li>나머지 endpoint 의 1차 응답이 자동 완료될 것을 기대 — 동일 id 다건 묶음 세션 공유
 *   <li>두 번째 응답도 CF-03002 면 별도 resume 폴백 (이종 endpoint 동작 미보장 안전망)
 * </ul>
 *
 * <p>중요한 운영 노트:
 * <ul>
 *   <li>{@code id} 는 순수 UUID 사용 — 공식 예제와 동일. prefix 추가 시 PASS 푸시 미수신 보고됨.
 *   <li>토큰을 사전에 warm up 해야 두 송신이 같은 ms 에 발사되지 않음.
 *   <li>송신 갭은 0.5초 (가이드 0.5~1초 범위 내).
 * </ul>
 */
@Service
public class CodefNhisBundleService {

    private static final Logger log = LoggerFactory.getLogger(CodefNhisBundleService.class);
    private static final long SEND_GAP_MS = 500L;

    // resume polling — CF-03002(추가인증 대기 중) 응답 시 재시도
    private static final long RESUME_INITIAL_DELAY_MS = 5_000L;   // 첫 resume 전 대기 (사용자 폰 잠금해제·앱 진입 시간)
    private static final long RESUME_RETRY_INTERVAL_MS = 5_000L;  // CF-03002 이면 다음 시도까지 대기
    private static final long RESUME_TIMEOUT_MS = 120_000L;       // 전체 timeout (사용자 인증 완료 한계)
    private static final String CODE_PENDING = "CF-03002";

    // CODEF NHIS endpoint — SDK 호출 경로에서 사용
    private static final String TREATMENT_PATH = "/v1/kr/public/pp/nhis-treatment/information";
    private static final String HEALTH_PATH = "/v1/kr/public/pp/nhis-health-checkup/result";

    private final CodefTreatmentService treatmentService;
    private final CodefHealthService healthService;
    private final EasyCodef easyCodef;
    private final ObjectMapper mapper = new ObjectMapper();
    private final ExecutorService bundleExecutor = Executors.newFixedThreadPool(4, r -> {
        Thread t = new Thread(r, "nhis-bundle-codef");
        t.setDaemon(true);
        return t;
    });

    public CodefNhisBundleService(CodefTreatmentService treatmentService,
                                  CodefHealthService healthService,
                                  EasyCodef easyCodef) {
        this.treatmentService = treatmentService;
        this.healthService = healthService;
        this.easyCodef = easyCodef;
    }

    public NhisBundleResponse process(String employeeCode, NhisBundleAuthInput input) {
        validate(input);
        String id = UUID.randomUUID().toString();
        Map<String, String> errors = new LinkedHashMap<>();

        log.info("[Bundle] start id={} (employeeCode={}) [SDK 경유]", id, employeeCode);

        // SDK 토큰 warmup — 두 송신이 같은 ms 에 발사되지 않도록 사전 발급
        try {
            easyCodef.requestToken(EasyCodefServiceType.DEMO);
        } catch (Exception e) {
            log.warn("[Bundle] SDK 토큰 warmup 실패 (계속 진행): {}", e.toString());
        }
        sleep(SEND_GAP_MS, "토큰 warmup 직후");

        TreatmentAuthInput treatmentInput = toTreatmentInput(input, id);
        HealthCheckupAuthInput healthInput = toHealthInput(input, id);

        // 1차 송신 payload 미리 생성 (서비스의 payload 빌더 재사용 — 로직 일치 보장)
        Map<String, Object> tStartPayload = treatmentService.buildStartPayload(treatmentInput);
        Map<String, Object> hStartPayload = healthService.buildStartPayload(healthInput);

        long t1SentAt = System.currentTimeMillis();
        log.info("[Bundle] treatment 1차 송신 시작 sentAt={} id={}", t1SentAt, id);
        CompletableFuture<Map<String, Object>> tFirstFuture = CompletableFuture.supplyAsync(
                () -> sdkRequestProduct(TREATMENT_PATH, tStartPayload),
                bundleExecutor);

        sleep(SEND_GAP_MS, "treatment/healthCheckup 송신 사이");

        long h1SentAt = System.currentTimeMillis();
        log.info("[Bundle] healthCheckup 1차 송신 시작 sentAt={} id={}", h1SentAt, id);
        CompletableFuture<Map<String, Object>> hFirstFuture = CompletableFuture.supplyAsync(
                () -> sdkRequestProduct(HEALTH_PATH, hStartPayload),
                bundleExecutor);

        // 첫 응답 대기 (CF-03002 = 추가인증 요청 트리거)
        try {
            CompletableFuture.anyOf(tFirstFuture, hFirstFuture).get();
        } catch (InterruptedException ie) {
            Thread.currentThread().interrupt();
            errors.put("system", "인터럽트(첫 응답 대기)");
            tFirstFuture.cancel(true);
            hFirstFuture.cancel(true);
            return new NhisBundleResponse(id, null, null, errors);
        } catch (ExecutionException ee) {
            Throwable cause = ee.getCause() != null ? ee.getCause() : ee;
            log.warn("[Bundle] 첫 응답 대기 실패: {}", cause.toString());
            // 어느 한쪽이 실패해도 다른 쪽은 계속 대기 — 아래에서 처리
        }

        boolean firstIsTreatment;
        Map<String, Object> firstResp;
        CompletableFuture<Map<String, Object>> remainingFuture;
        if (tFirstFuture.isDone() && !tFirstFuture.isCompletedExceptionally()) {
            firstIsTreatment = true;
            firstResp = safeGet(tFirstFuture);
            remainingFuture = hFirstFuture;
        } else if (hFirstFuture.isDone() && !hFirstFuture.isCompletedExceptionally()) {
            firstIsTreatment = false;
            firstResp = safeGet(hFirstFuture);
            remainingFuture = tFirstFuture;
        } else {
            // 둘 다 예외 종료 — 양쪽 다 실패
            errors.put("treatment", causeMessage(tFirstFuture));
            errors.put("healthCheckup", causeMessage(hFirstFuture));
            return new NhisBundleResponse(id, null, null, errors);
        }

        String firstLabel = firstIsTreatment ? "treatment" : "healthCheckup";
        String firstCode = extractCode(firstResp);
        log.info("[Bundle] 첫 응답 도착 — {} code={} elapsedFromT1={}ms",
                firstLabel, firstCode, System.currentTimeMillis() - t1SentAt);

        if (!CODE_PENDING.equals(firstCode)) {
            // 첫 응답이 인증 요청이 아님 (성공이거나 에러)
            errors.put(firstLabel, "예상치 못한 첫 응답 code=" + firstCode);
            // 나머지 future 도 대기해서 결과 묶음
            Map<String, Object> secondResp = waitForResult(remainingFuture,
                    firstIsTreatment ? "healthCheckup" : "treatment", errors);
            Map<String, Object> treatmentResult = firstIsTreatment ? firstResp : secondResp;
            Map<String, Object> healthResult = firstIsTreatment ? secondResp : firstResp;
            return new NhisBundleResponse(id, treatmentResult, healthResult, errors);
        }

        TwoWayContext firstTwoWay = extractTwoWay(firstResp);
        if (firstTwoWay == null) {
            errors.put(firstLabel, "twoWay 컨텍스트 추출 실패");
            remainingFuture.cancel(true);
            return new NhisBundleResponse(id, null, null, errors);
        }
        log.info("[Bundle] {} twoWay jobIndex={} threadIndex={} jti={} twoWayTs={}",
                firstLabel, firstTwoWay.getJobIndex(), firstTwoWay.getThreadIndex(),
                firstTwoWay.getJti(), firstTwoWay.getTwoWayTimestamp());

        // === resume #1 — polling (사용자가 PASS 인증 완료할 때까지 재시도) ===
        Map<String, Object> firstResume;
        try {
            firstResume = resumeWithPolling(firstLabel, firstIsTreatment, firstTwoWay,
                    treatmentInput, healthInput);
        } catch (Exception e) {
            log.warn("[Bundle] {} resume polling 실패: {}", firstLabel, e.toString());
            errors.put(firstLabel, e.getMessage());
            remainingFuture.cancel(true);
            return new NhisBundleResponse(id, null, null, errors);
        }

        // === 나머지 endpoint 응답 대기 — CODEF 가이드상 동일 id 묶음은 자동 완료 기대 ===
        String secondLabel = firstIsTreatment ? "healthCheckup" : "treatment";
        Map<String, Object> secondResp = waitForResult(remainingFuture, secondLabel + " 1차", errors);

        Map<String, Object> secondFinal = secondResp;
        if (secondResp != null) {
            String secondCode = extractCode(secondResp);
            log.info("[Bundle] {} 1차 응답 code={}", secondLabel, secondCode);

            // 안전망: 두 번째도 CF-03002 면 별도 resume polling (이종 endpoint 다건요청 동작 미보장)
            if (CODE_PENDING.equals(secondCode)) {
                TwoWayContext secondTwoWay = extractTwoWay(secondResp);
                if (secondTwoWay != null) {
                    log.warn("[Bundle] {} 도 CF-03002 — 폴백 resume polling (이종 endpoint 동작)",
                            secondLabel);
                    try {
                        secondFinal = resumeWithPolling(secondLabel, !firstIsTreatment, secondTwoWay,
                                treatmentInput, healthInput);
                    } catch (Exception e) {
                        log.warn("[Bundle] {} resume polling 실패: {}", secondLabel, e.toString());
                        errors.put(secondLabel, e.getMessage());
                    }
                }
            }
        }

        Map<String, Object> treatmentResult = firstIsTreatment ? firstResume : secondFinal;
        Map<String, Object> healthResult = firstIsTreatment ? secondFinal : firstResume;

        log.info("[Bundle] 완료 id={} treatment={} health={}",
                id, extractCode(treatmentResult), extractCode(healthResult));
        return new NhisBundleResponse(id, treatmentResult, healthResult,
                errors.isEmpty() ? null : errors);
    }

    // ── 헬퍼 ────────────────────────────────────────────────────────────

    /**
     * SDK requestProduct 호출 (1차 송신).
     * SDK 가 URL 인코딩 + 토큰 관리 + 응답 파싱 모두 처리. NHIS 다건요청 묶음을 보장한다.
     */
    private Map<String, Object> sdkRequestProduct(String path, Map<String, Object> payload) {
        try {
            HashMap<String, Object> p = new HashMap<>(payload);
            String json = easyCodef.requestProduct(path, EasyCodefServiceType.DEMO, p);
            return mapper.readValue(json, new TypeReference<Map<String, Object>>() {});
        } catch (Exception e) {
            throw new RuntimeException("SDK requestProduct 실패 [" + path + "]: " + e.getMessage(), e);
        }
    }

    /**
     * SDK requestCertification 호출 (2차 resume).
     * payload 에는 is2Way=true, simpleAuth, twoWayInfo 가 포함되어야 한다.
     */
    private Map<String, Object> sdkRequestCertification(String path, Map<String, Object> payload) {
        try {
            HashMap<String, Object> p = new HashMap<>(payload);
            String json = easyCodef.requestCertification(path, EasyCodefServiceType.DEMO, p);
            return mapper.readValue(json, new TypeReference<Map<String, Object>>() {});
        } catch (Exception e) {
            throw new RuntimeException("SDK requestCertification 실패 [" + path + "]: " + e.getMessage(), e);
        }
    }

    /**
     * CODEF resume 호출을 polling 방식으로 시도. CF-03002(추가인증 대기) 응답이면
     * RESUME_RETRY_INTERVAL_MS 후 재시도. 최대 RESUME_TIMEOUT_MS 까지.
     *
     * <p>CODEF resume API 는 long-poll 이 아니라 즉시 응답 → 사용자 PASS 인증 완료 전
     * 송신하면 CF-03002 반복. polling 으로 인증 완료 시점까지 대기.
     *
     * @return 최종 응답 (CF-00000 성공, 또는 비-CF-03002 에러, 또는 timeout 시 마지막 응답)
     */
    private Map<String, Object> resumeWithPolling(String label, boolean isTreatment,
                                                  TwoWayContext twoWay,
                                                  TreatmentAuthInput treatmentInput,
                                                  HealthCheckupAuthInput healthInput) {
        log.info("[Bundle] {} resume polling 시작 — 초기대기 {}ms, 재시도간격 {}ms, timeout {}ms",
                label, RESUME_INITIAL_DELAY_MS, RESUME_RETRY_INTERVAL_MS, RESUME_TIMEOUT_MS);
        log.info("[Bundle] {} twoWay jobIndex={} threadIndex={} jti={} twoWayTs={}",
                label, twoWay.getJobIndex(), twoWay.getThreadIndex(),
                twoWay.getJti(), twoWay.getTwoWayTimestamp());

        sleep(RESUME_INITIAL_DELAY_MS, label + " resume 초기 대기");

        long deadline = System.currentTimeMillis() + RESUME_TIMEOUT_MS;
        int attempt = 0;
        Map<String, Object> lastResp = null;
        String lastCode = null;
        while (System.currentTimeMillis() < deadline) {
            attempt++;
            long sentAt = System.currentTimeMillis();
            log.info("[Bundle] {} resume 시도 #{} sentAt={}", label, attempt, sentAt);
            Map<String, Object> resumePayload = isTreatment
                    ? treatmentService.buildResumePayload(treatmentInput, twoWay)
                    : healthService.buildResumePayload(healthInput, twoWay);
            String resumePath = isTreatment ? TREATMENT_PATH : HEALTH_PATH;
            Map<String, Object> resp = sdkRequestCertification(resumePath, resumePayload);
            String code = extractCode(resp);
            long elapsed = System.currentTimeMillis() - sentAt;
            log.info("[Bundle] {} resume 시도 #{} 응답 code={} elapsed={}ms", label, attempt, code, elapsed);
            lastResp = resp;
            lastCode = code;
            if (!CODE_PENDING.equals(code)) {
                log.info("[Bundle] {} resume polling 종료 — 최종 code={} (시도 {}회, 총 {}ms)",
                        label, code, attempt, System.currentTimeMillis() - (deadline - RESUME_TIMEOUT_MS));
                return resp;
            }
            // 여전히 인증 대기 — 다음 시도까지 sleep (deadline 넘으면 종료)
            if (System.currentTimeMillis() + RESUME_RETRY_INTERVAL_MS >= deadline) break;
            sleep(RESUME_RETRY_INTERVAL_MS, label + " resume 재시도 대기");
        }
        log.warn("[Bundle] {} resume polling timeout — 마지막 code={} (시도 {}회)", label, lastCode, attempt);
        return lastResp;
    }

    private void sleep(long ms, String reason) {
        try {
            Thread.sleep(ms);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            log.warn("[Bundle] sleep 인터럽트 ({}ms, {})", ms, reason);
        }
    }

    private Map<String, Object> safeGet(CompletableFuture<Map<String, Object>> f) {
        try {
            return f.get();
        } catch (Exception e) {
            return null;
        }
    }

    private static String causeMessage(CompletableFuture<?> f) {
        try {
            f.get();
            return "(no error)";
        } catch (InterruptedException ie) {
            Thread.currentThread().interrupt();
            return "인터럽트";
        } catch (ExecutionException ee) {
            Throwable c = ee.getCause() != null ? ee.getCause() : ee;
            return c.getMessage();
        }
    }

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
