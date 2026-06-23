package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.config.FcBizmsgProperties;
import com.appdoggaebi.megaliferootback.fc.config.FcSurveyProperties;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcSurveySendRequest;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcSurveySubmitRequest;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcSurvey;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcSurveyDetail;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcSurveyListItem;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcSurveyPublicMeta;
import com.appdoggaebi.megaliferootback.fc.external.NcpAlimTalkClient;
import com.appdoggaebi.megaliferootback.fc.repository.FcSurveyQdslRepository;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

/**
 * FC AI 사전 설문지 서비스.
 *
 * <p>발송({@link #send}): 토큰 발급 + INSERT → 알림톡 호출 → 결과로 update.
 * <p>공개 제출({@link #submitPublic}): 토큰으로 조회 → 만료/중복 차단 → 필수 동의 검증 → JSON 직렬화 + 상태 'C'.
 * <p>불러오기({@link #findCompletedForCustomer}): 본인 + 이름·전화 정확 일치 + 완료.
 * <p>만료({@link #expireOverdue}): 스케줄러 호출, 상태 'S' + 만료시각 < now 인 row 를 'E' 로 일괄 처리.
 */
@Service
@RequiredArgsConstructor
public class FcSurveyService {

    private static final Logger log = LoggerFactory.getLogger(FcSurveyService.class);
    private static final int EXPIRE_BATCH_LIMIT = 500;

    private final FcSurveyQdslRepository repository;
    private final FcSurveyProperties surveyProps;
    private final FcBizmsgProperties bizmsgProps;
    private final NcpAlimTalkClient alimTalkClient;
    private final ObjectMapper objectMapper;
    private final com.appdoggaebi.megaliferootback.fc.common.AesEncoder aesEncoder;

    // ========================================================================
    // FC 인증 — 발송 / 이력 조회 / 상세 / 삭제 / 불러오기
    // ========================================================================

    @Transactional
    public Map<String, Object> send(String managerEmployeeCode, FcSurveySendRequest req) {
        String name = trim(req.getCustomerName());
        String phone = digits(req.getPhone());
        String birth = normalizeBirth(req.getBirthDate());
        if (name == null || name.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "고객명을 입력해 주세요.");
        }
        if (phone == null || phone.length() < 10) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "휴대전화 번호를 확인해 주세요.");
        }

        String token = UUID.randomUUID().toString().replace("-", "");
        FcSurvey entity = FcSurvey.create(managerEmployeeCode, token, name, phone, birth,
                surveyProps.getTokenExpireDays());
        repository.save(entity);

        String surveyUrl = surveyProps.buildSurveyUrl(token);
        // 알림톡 템플릿 검수 통과 전까지는 SMS 로 동일 본문 발송 (bizmsg.primary-sms=true).
        // 검수 통과 후 false 로 바꾸면 알림톡으로 자동 복귀.
        NcpAlimTalkClient.SendResult result = bizmsgProps.isPrimarySms()
                ? alimTalkClient.sendSurveyViaSms(phone, name, surveyUrl)
                : alimTalkClient.sendSurvey(phone, name, surveyUrl);

        if (result.success()) {
            entity.markAlimtalkSent(result.requestId());
        } else {
            // 알림톡 실패 — yml 의 smsFallback 옵션은 추후 NcpSmsClient 공통화 후 연결
            boolean fallbackAttempted = false;
            entity.markAlimtalkFailed(result.reason(), fallbackAttempted);
            log.warn("[FC-Survey] 알림톡 발송 실패 id={} reason={} (SMS 폴백={})",
                    entity.getId(), result.reason(), bizmsgProps.isSmsFallback());
        }

        Map<String, Object> resp = new LinkedHashMap<>();
        resp.put("id", entity.getId());
        resp.put("token", token);
        resp.put("surveyUrl", surveyUrl);
        resp.put("alimtalkStatus", entity.getAlimtalkStatus());
        if (!result.success()) {
            resp.put("alimtalkError", result.reason());
        }
        return resp;
    }

    @Transactional(readOnly = true)
    public Page<FcSurveyListItem> searchHistory(String managerEmployeeCode,
                                                String customerName, String phone,
                                                boolean completedOnly, Pageable pageable) {
        String phoneDigits = digits(phone);
        return repository.searchHistory(managerEmployeeCode,
                        trim(customerName), nullIfBlank(phoneDigits),
                        completedOnly, pageable)
                .map(FcSurveyListItem::new);
    }

    @Transactional(readOnly = true)
    public FcSurveyDetail getOwnedDetail(String managerEmployeeCode, Long id) {
        FcSurvey e = repository.findOwnedById(id, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        return new FcSurveyDetail(e, parseResponseJson(e.getResponseJson()));
    }

    @Transactional
    public void delete(String managerEmployeeCode, Long id) {
        FcSurvey e = repository.findOwnedById(id, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        e.markDeleted();
        repository.save(e);
    }

    /** 불러오기 탭 — 좌측 고객정보 이름·전화 일치 + 본인 발송 + 완료. */
    @Transactional(readOnly = true)
    public List<FcSurveyListItem> findCompletedForCustomer(String managerEmployeeCode,
                                                          String customerName, String phone) {
        String phoneDigits = digits(phone);
        if (customerName == null || customerName.isBlank()
                || phoneDigits == null || phoneDigits.isBlank()) {
            return Collections.emptyList();
        }
        return repository.findOwnedCompletedByCustomer(managerEmployeeCode,
                        customerName.trim(), phoneDigits)
                .stream()
                .map(FcSurveyListItem::new)
                .toList();
    }

    // ========================================================================
    // 공개 — 토큰 기반 조회 / 제출
    // ========================================================================

    @Transactional(readOnly = true)
    public FcSurveyPublicMeta getPublicMeta(String token) {
        FcSurvey e = repository.findByToken(token)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        boolean editable = FcSurvey.STATUS_SENT.equals(e.getStatus())
                && !e.isOverdue(LocalDateTime.now());
        return new FcSurveyPublicMeta(e, editable);
    }

    @Transactional
    public void submitPublic(String token, FcSurveySubmitRequest req) {
        FcSurvey e = repository.findByToken(token)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));

        if (e.isCompleted()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "이미 제출된 설문지입니다.");
        }
        if (e.isExpired() || e.isOverdue(LocalDateTime.now())) {
            throw new ResponseStatusException(HttpStatus.GONE, "만료된 설문지입니다.");
        }
        if (req == null || req.getConsents() == null || !req.getConsents().isPrivacy()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "개인정보 수집·이용 및 AI 분석 활용에 동의해 주세요.");
        }

        Map<String, Object> envelope = new LinkedHashMap<>();
        envelope.put("customer", req.getCustomer());
        envelope.put("answers", req.getAnswers());
        Map<String, Object> consents = new LinkedHashMap<>();
        consents.put("mydataAuth", req.getConsents().isMydataAuth());
        consents.put("credit4uAuth", req.getConsents().isCredit4uAuth());
        consents.put("privacy", req.getConsents().isPrivacy());
        envelope.put("consents", consents);

        // 크레딧포유 자격증명(선택) — ID/비번 둘 다 있을 때만 AES 암호화하여 저장.
        // 불러오기(getOwnedDetail) 시 복호화하여 평문으로 내려줌. 우선순위(서버 저장값 우선)는 프론트에서 처리.
        FcSurveySubmitRequest.Credentials cred = req.getCredentials();
        if (cred != null) {
            String credId = trim(cred.getCredit4uId());
            String credPw = cred.getCredit4uPassword();
            if (credId != null && !credId.isBlank() && credPw != null && !credPw.isBlank()) {
                Map<String, Object> credMap = new LinkedHashMap<>();
                credMap.put("credit4uId", aesEncoder.encrypt(credId));
                credMap.put("credit4uPassword", aesEncoder.encrypt(credPw));
                envelope.put("credentials", credMap);
            }
        }

        envelope.put("submittedAt", LocalDateTime.now().toString());

        try {
            e.submit(objectMapper.writeValueAsString(envelope), true);
        } catch (Exception ex) {
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "응답 직렬화 실패");
        }
        repository.save(e);
    }

    // ========================================================================
    // 스케줄러
    // ========================================================================

    @Transactional
    public int expireOverdue() {
        List<FcSurvey> targets = repository.findOverdueCandidates(LocalDateTime.now(), EXPIRE_BATCH_LIMIT);
        for (FcSurvey e : targets) {
            e.markExpired();
            repository.save(e);
        }
        if (!targets.isEmpty()) {
            log.info("[FC-Survey] 만료 처리 {}건", targets.size());
        }
        return targets.size();
    }

    // ========================================================================
    // helpers
    // ========================================================================

    private Map<String, Object> parseResponseJson(String json) {
        if (json == null || json.isBlank()) return null;
        try {
            Map<String, Object> parsed = objectMapper.readValue(json, new TypeReference<Map<String, Object>>() {});
            decryptCredentials(parsed);
            return parsed;
        } catch (Exception e) {
            log.warn("[FC-Survey] 응답 JSON 파싱 실패: {}", e.toString());
            return null;
        }
    }

    /** envelope.credentials 의 AES 암호문을 평문으로 복호화 (불러오기 시 프론트가 폼에 채울 수 있도록). */
    @SuppressWarnings("unchecked")
    private void decryptCredentials(Map<String, Object> envelope) {
        if (envelope == null || !(envelope.get("credentials") instanceof Map)) return;
        Map<String, Object> cred = (Map<String, Object>) envelope.get("credentials");
        cred.computeIfPresent("credit4uId", (k, v) -> safeDecrypt(String.valueOf(v)));
        cred.computeIfPresent("credit4uPassword", (k, v) -> safeDecrypt(String.valueOf(v)));
    }

    private String safeDecrypt(String enc) {
        if (enc == null || enc.isBlank()) return null;
        try {
            return aesEncoder.decrypt(enc);
        } catch (Exception e) {
            log.warn("[FC-Survey] credentials 복호화 실패 — null 반환: {}", e.getMessage());
            return null;
        }
    }

    private static String trim(String s) { return s == null ? null : s.trim(); }
    private static String digits(String s) { return s == null ? null : s.replaceAll("\\D", ""); }
    private static String nullIfBlank(String s) { return s == null || s.isBlank() ? null : s; }

    /** YYYY-MM-DD 또는 YYYYMMDD 입력을 YYYYMMDD 8자리로. 빈값은 null. */
    private static String normalizeBirth(String s) {
        String d = digits(s);
        if (d == null || d.isBlank()) return null;
        return d.length() == 8 ? d : null;
    }
}
