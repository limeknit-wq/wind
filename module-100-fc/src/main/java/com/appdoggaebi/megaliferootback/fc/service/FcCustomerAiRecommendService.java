package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerContact;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerAiRecommendation;
import com.appdoggaebi.megaliferootback.fc.external.GeminiClient;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerContactQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcScheduleQdslRepository;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.time.Period;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 고객 AI 추천 (오늘추천연락 + 오늘의액션) batch 서비스.
 *
 * 동작:
 *  1) 입력 customerIds 중 force=false면 stale인 고객(오늘추천계산일자 ≠ 오늘)만 호출 대상
 *  2) Gemini 1회 호출 (batch) — 풀 메타 + 접촉이력
 *  3) 응답 파싱 → 각 고객에 applyTodayRecommendation 저장
 *  4) 누락된 고객은 응답에서 제외 (프론트는 fallback)
 *
 * 호출 경로 통일 (C/D/새로고침 모두 이 서비스 사용).
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FcCustomerAiRecommendService {

    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd");
    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
    private static final int CONTACT_HISTORY_LIMIT = 10;  // 한 고객당 최근 N건만 프롬프트에 포함
    private static final Set<String> VALID_CONTACTS = Set.of("전화", "문자", "방문", "-");

    /** DB유형 코드 → 표시명 (프롬프트용 사용자 친화 이름). */
    private static final Map<String, String> DB_TYPE_LABELS = Map.of(
            "환급금db", "환급금",
            "지문적성db", "지문적성",
            "메가케어db", "메가케어",
            "차금차금db", "차금차금",
            "다큐상조db", "다큐상조",
            "기타db", "기타"
    );

    private final FcCustomerQdslRepository customerRepository;
    private final FcCustomerContactQdslRepository contactRepository;
    private final FcScheduleQdslRepository scheduleRepository;
    private final GeminiClient geminiClient;
    private final ObjectMapper mapper = new ObjectMapper();

    /**
     * batch 추천.
     *
     * @param managerCode 담당자 사원코드 (격리 키)
     * @param customerIds 대상 ID 목록 (최대 10명 권장)
     * @param force       true면 stale 무관 강제 호출
     * @return 호출된 고객의 추천 결과 (캐시 hit으로 호출 안 한 고객은 제외)
     */
    @Transactional
    public List<FcCustomerAiRecommendation> recommendBatch(String managerCode,
                                                            List<Long> customerIds,
                                                            boolean force) {
        if (customerIds == null || customerIds.isEmpty()) return List.of();

        // 1) 본인 고객만 필터 + 캐시·취소상태 처리
        // - 진행상태='취소'면 force=false 시 호출 자체 skip (한 번만 정형 메시지 캐시)
        // - force=false면 stale인 고객만 호출 대상에 포함
        List<FcCustomer> targets = new ArrayList<>();
        for (Long id : customerIds) {
            customerRepository.findOwnedById(id, managerCode).ifPresent(c -> {
                if (!force && "취소".equals(c.getProgressStatus())) {
                    if (FcCustomerService.isTodayRecommendationStale(c)) {
                        c.applyTodayRecommendation("-", CANCELED_ACTION_MSG);
                    }
                    return;
                }
                if (force || FcCustomerService.isTodayRecommendationStale(c)) {
                    targets.add(c);
                }
            });
        }
        if (targets.isEmpty()) {
            log.info("[ai-recommend] 모든 대상이 캐시 hit 또는 취소 상태 — 호출 skip");
            return List.of();
        }

        // 2) 접촉이력 배치 조회 (N+1 회피)
        List<Long> targetIds = targets.stream().map(FcCustomer::getId).toList();
        Map<Long, List<FcCustomerContact>> contactsByCustomer = new LinkedHashMap<>();
        for (Long id : targetIds) {
            List<FcCustomerContact> rows = contactRepository.findByCustomerIdAsc(id);
            // 최근 N건만 (오래된 → 최신 순으로 정렬되어 있음, 끝에서 N개)
            int from = Math.max(0, rows.size() - CONTACT_HISTORY_LIMIT);
            contactsByCustomer.put(id, rows.subList(from, rows.size()));
        }

        // 오늘 일정 있는 고객 ID set — 프롬프트 컨텍스트 보강
        java.util.Set<Long> withTodaySchedule = new java.util.HashSet<>(
                scheduleRepository.findCustomerIdsWithTodaySchedule(managerCode, LocalDate.now()));

        // 3) 프롬프트 빌드
        String prompt = buildPrompt(targets, contactsByCustomer, withTodaySchedule);
        log.info("[ai-recommend] batch={} chars, customers={}", prompt.length(), targets.size());

        // 4) Gemini 호출 — 실패 시 fail-cache (오늘 재시도 안 함, 새로고침 버튼으로만 강제 재시도)
        GeminiClient.Result result = geminiClient.generate(prompt);
        if (result == null) {
            log.warn("[ai-recommend] Gemini 호출 실패 → fail-cache 적용 (대상 {}명)", targets.size());
            for (FcCustomer c : targets) {
                c.applyTodayRecommendation("-", FAIL_ACTION_MSG);
            }
            return List.of();  // 200 응답으로 빈 배열 (프론트는 캐시값 그대로 표시)
        }

        // 5) 응답 파싱
        List<Map<String, Object>> parsed = parseResponse(result.text);
        Map<Long, FcCustomerAiRecommendation> byId = new LinkedHashMap<>();
        for (Map<String, Object> row : parsed) {
            Long id = toLong(row.get("id"));
            String contact = sanitizeContact(asString(row.get("recommendedContact")));
            String action = asString(row.get("todayAction"));
            if (id == null) continue;
            byId.put(id, new FcCustomerAiRecommendation(id, contact, action));
        }

        // 6) DB 저장 — 응답 누락된 고객도 fail-cache 처리
        List<FcCustomerAiRecommendation> out = new ArrayList<>();
        for (FcCustomer c : targets) {
            FcCustomerAiRecommendation r = byId.get(c.getId());
            if (r == null) {
                log.warn("[ai-recommend] 응답 누락 customerId={} → fail-cache", c.getId());
                c.applyTodayRecommendation("-", FAIL_ACTION_MSG);
                continue;
            }
            c.applyTodayRecommendation(r.recommendedContact(), r.todayAction());
            out.add(r);
        }
        return out;
    }

    /** AI 호출/응답 실패 시 캐시되는 정형 메시지. FcCustomerService.isTodayRecommendationStale 에서 만료 판정에 사용. */
    public static final String FAIL_ACTION_MSG = "AI 분석에 실패했습니다. '다시 분석' 버튼으로 재시도하거나 내일 다시 시도해주세요.";
    /** 진행상태=취소 고객 정형 메시지. */
    private static final String CANCELED_ACTION_MSG = "이미 '취소' 상태인 고객입니다. 오늘 별도 액션은 불필요합니다.";

    /** Fail-cache 만료 시간. 이 시간 지나면 stale로 인정되어 다음 자동 호출 때 재시도. */
    public static final java.time.Duration FAIL_CACHE_TTL = java.time.Duration.ofHours(1);

    // ─────────── 프롬프트 빌드 ───────────

    private String buildPrompt(List<FcCustomer> customers,
                               Map<Long, List<FcCustomerContact>> contactsByCustomer,
                               java.util.Set<Long> customersWithTodaySchedule) {
        StringBuilder sb = new StringBuilder();
        sb.append("당신은 보험 설계사를 돕는 어시스턴트입니다.\n");
        sb.append("각 고객의 신상·DB유형·태그·메모·접촉이력을 보고 오늘 어떤 액션이 좋을지 추천하세요.\n\n");
        sb.append("출력 필드:\n");
        sb.append("  - id: 입력 그대로\n");
        sb.append("  - recommendedContact: '전화' / '문자' / '방문' / '-' (오늘 액션 불필요)\n");
        sb.append("  - todayAction: 구체적 행동 가이드 (1~3문장, 시간·언급 포인트 포함)\n\n");
        sb.append("규칙:\n");
        sb.append("  - 각 고객 독립 분석. 다른 고객 정보를 절대 섞지 말 것.\n");
        sb.append("  - 접촉이력이 없으면 신상·DB유형·메모를 기반으로 첫 컨택 추천.\n");
        sb.append("  - 최근 무응답이 2회 이상이면 다른 채널 또는 잠시 대기 권장.\n");
        sb.append("  - todayAction은 한국어, '~하세요' 형식.\n\n");
        sb.append("[고객 정보]\n");

        for (FcCustomer c : customers) {
            sb.append("\n").append("id=").append(c.getId()).append("\n");
            sb.append("  이름: ").append(c.getName());
            if (c.getBirthDate() != null) {
                int age = Period.between(c.getBirthDate(), LocalDate.now()).getYears();
                sb.append(" (").append(DATE_FMT.format(c.getBirthDate())).append(", ");
                sb.append(c.getGender() == null ? "성별불명" : c.getGender());
                sb.append(", ").append(age).append("세)");
            }
            sb.append("\n");
            // 사주풀이용 — 입력된 경우만 노출 (선택 입력 필드)
            if (c.getCalendarType() != null && !c.getCalendarType().isBlank())
                sb.append("  음력/양력: ").append(c.getCalendarType()).append("\n");
            if (c.getBirthHour() != null || c.getBirthMinute() != null) {
                int h = c.getBirthHour() == null ? 0 : c.getBirthHour();
                int m = c.getBirthMinute() == null ? 0 : c.getBirthMinute();
                sb.append("  태어난 시각: ").append(String.format("%02d:%02d", h, m)).append("\n");
            }
            if (c.getOccupation() != null) sb.append("  직업: ").append(c.getOccupation()).append("\n");
            if (c.getRegion() != null) sb.append("  지역: ").append(c.getRegion()).append("\n");
            sb.append("  DB유형: ").append(DB_TYPE_LABELS.getOrDefault(c.getDbTypeCode(), c.getDbTypeCode())).append("\n");
            sb.append("  진행상태: ").append(c.getProgressStatus()).append("\n");
            List<String> tags = new ArrayList<>();
            if (c.getTag1() != null) tags.add(c.getTag1());
            if (c.getTag2() != null) tags.add(c.getTag2());
            if (c.getTag3() != null) tags.add(c.getTag3());
            if (!tags.isEmpty()) sb.append("  태그: ").append(String.join(", ", tags)).append("\n");
            if (c.getMemo() != null && !c.getMemo().isBlank())
                sb.append("  메모: ").append(c.getMemo()).append("\n");
            sb.append("  등록일: ").append(DATE_FMT.format(c.getRegisteredAt().toLocalDate())).append("\n");
            if (c.getConsultAt() != null)
                sb.append("  상담예정: ").append(DATETIME_FMT.format(c.getConsultAt())).append("\n");
            if (customersWithTodaySchedule != null && customersWithTodaySchedule.contains(c.getId()))
                sb.append("  오늘 일정: 예정됨 (캘린더에 기록됨 — 별도 추천 대신 일정 환기/사전 준비를 안내)\n");

            List<FcCustomerContact> contacts = contactsByCustomer.get(c.getId());
            if (contacts == null || contacts.isEmpty()) {
                sb.append("  접촉이력: (없음 — 신규)\n");
            } else {
                sb.append("  접촉이력 (오래된→최신):\n");
                for (FcCustomerContact ct : contacts) {
                    String type = ct.getContactType() == null ? "-" : ct.getContactType();
                    sb.append("    - ").append(DATETIME_FMT.format(ct.getContactedAt()))
                            .append(" [").append(type).append("] ")
                            .append(ct.getContent() == null ? "" : ct.getContent())
                            .append("\n");
                }
            }
        }

        sb.append("\n[응답 — JSON 배열 형식 (위 입력 순서대로)]\n");
        sb.append("[\n  {\"id\": <고객id>, \"recommendedContact\": \"전화|문자|방문|-\", \"todayAction\": \"...\"}\n]\n");
        return sb.toString();
    }

    // ─────────── 응답 파싱 ───────────

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> parseResponse(String text) {
        if (text == null || text.isBlank()) return List.of();
        try {
            // responseMimeType=application/json 강제했지만 안전하게 trim
            String trimmed = text.trim();
            if (trimmed.startsWith("```")) {
                trimmed = trimmed.replaceAll("^```(?:json)?\\s*", "").replaceAll("\\s*```$", "");
            }
            // JSON array 또는 객체 처리
            if (trimmed.startsWith("[")) {
                return mapper.readValue(trimmed, new TypeReference<List<Map<String, Object>>>() {});
            }
            // 단일 객체 응답 케이스 → 배열로 감쌈
            Map<String, Object> obj = mapper.readValue(trimmed, new TypeReference<Map<String, Object>>() {});
            // {recommendations: [...]} 형태도 처리
            Object inner = obj.get("recommendations");
            if (inner instanceof List<?> l) return (List<Map<String, Object>>) l;
            return List.of(obj);
        } catch (Exception e) {
            log.warn("[ai-recommend] 응답 파싱 실패: {}\n원문: {}", e.getMessage(),
                    text.length() > 500 ? text.substring(0, 500) + "..." : text);
            return List.of();
        }
    }

    private static String sanitizeContact(String s) {
        if (s == null) return "-";
        String t = s.trim();
        return VALID_CONTACTS.contains(t) ? t : "-";
    }

    private static Long toLong(Object o) {
        if (o == null) return null;
        if (o instanceof Number n) return n.longValue();
        try { return Long.parseLong(o.toString().trim()); } catch (Exception e) { return null; }
    }

    private static String asString(Object o) {
        return o == null ? null : o.toString();
    }
}
