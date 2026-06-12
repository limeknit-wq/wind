package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.common.FcS3CommonService;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerContact;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerVoice;
import com.appdoggaebi.megaliferootback.fc.external.GeminiClient;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerContactQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerVoiceQdslRepository;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.persistence.EntityManager;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.io.InputStream;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

/**
 * 고객 음성 AI 분석 — 비동기 Gemini 호출 + DB 업데이트.
 *
 * <p>{@link FcCustomerVoiceService#analyze} 가 {@code CompletableFuture.runAsync()} 로 호출.
 * Spring proxy 통해야 @Transactional 적용되므로 별도 빈으로 분리.
 * REQUIRES_NEW 로 자체 트랜잭션 — 호출자(POST 요청) 트랜잭션과 격리.
 *
 * <p>예외는 컨트롤러로 전파되지 않게 try/catch 로 감싸고 row 를 FAILED 마킹.
 */
@Component
@RequiredArgsConstructor
public class FcCustomerVoiceAsyncProcessor {

    private static final Logger log = LoggerFactory.getLogger(FcCustomerVoiceAsyncProcessor.class);
    private static final int CONTACT_CONTEXT_LIMIT = 5;

    private final FcCustomerVoiceQdslRepository voiceRepository;
    private final FcCustomerContactQdslRepository contactRepository;
    private final FcS3CommonService s3Service;
    private final GeminiClient geminiClient;
    private final EntityManager em;
    private final ObjectMapper mapper = new ObjectMapper();

    /**
     * 비동기 분석 진입점.
     * @param voiceId FC_고객_음성.일련번호 (이미 PROCESSING 으로 마킹된 상태)
     * @param firstAnalysis true 면 transcript 를 접촉이력에 자동 1줄 추가 (재분석은 false)
     */
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void processGemini(Long voiceId, boolean firstAnalysis) {
        FcCustomerVoice voice = voiceRepository.findById(voiceId).orElse(null);
        if (voice == null) {
            log.warn("[voice-async] row not found id={}", voiceId);
            return;
        }
        FcCustomer customer = em.find(FcCustomer.class, voice.getCustomerId());
        if (customer == null) {
            voice.markFailed("고객 정보 로드 실패");
            log.warn("[voice-async] customer not found voiceId={} customerId={}", voiceId, voice.getCustomerId());
            return;
        }
        if (voice.getFilePath() == null || voice.getFilePath().isBlank()) {
            voice.markFailed("S3 파일 경로가 없습니다");
            return;
        }

        log.info("[voice-async] start voiceId={} customerId={} firstAnalysis={}",
                voiceId, customer.getId(), firstAnalysis);
        try {
            byte[] audio;
            try (InputStream stream = s3Service.openStream(voice.getFilePath())) {
                audio = stream.readAllBytes();
            }
            String mime = guessMimeFromName(voice.getFileName());
            String prompt = buildPrompt(customer);

            GeminiClient.Result result = geminiClient.generateWithMedia(prompt, audio, mime);
            if (result == null || result.text == null || result.text.isBlank()) {
                voice.markFailed("AI 응답이 비어있습니다");
                log.warn("[voice-async] empty Gemini result voiceId={}", voiceId);
                return;
            }
            Analysis parsed = extractAnalysis(result.text);
            String script = parsed.script() == null ? result.text : parsed.script();
            voice.markReady(script);

            // 첫 분석에서만 transcript → 접촉이력 자동 1줄 (재분석은 추천 스크립트만 갱신)
            if (firstAnalysis && parsed.transcript() != null && !parsed.transcript().isBlank()) {
                FcCustomerContact auto = FcCustomerContact.create(
                        customer.getId(), "전화", parsed.transcript().trim(),
                        LocalDateTime.now(), null, null, null, null,
                        voice.getAuthorEmployeeCode());
                contactRepository.save(auto);
            }
            log.info("[voice-async] ready voiceId={} model={} scriptLen={}",
                    voiceId, result.modelUsed, script.length());
        } catch (Exception e) {
            voice.markFailed(e.getMessage() == null ? e.getClass().getSimpleName() : e.getMessage());
            log.error("[voice-async] failure voiceId={} : {}", voiceId, e.toString());
        }
    }

    private record Analysis(String script, String transcript) {}

    // ── 프롬프트 (기존 FcCustomerVoiceService.buildPrompt 이식) ────────────

    private String buildPrompt(FcCustomer c) {
        StringBuilder sb = new StringBuilder();
        sb.append("당신은 보험 설계사를 돕는 어시스턴트입니다.\n");
        sb.append("첨부된 음성(고객 통화/상담 녹음)을 듣고 다음 정보를 종합해 ");
        sb.append("FC가 다음 통화/방문에서 사용할 \"추천 스크립트\"")
                .append("를 한국어로 작성하세요. 3~6문장.\n\n");
        sb.append("규칙:\n");
        sb.append("  - 화자는 'FC 본인'입니다. 1인칭(저/제가)으로 작성하고, 본인을 '전문가'·'담당자' 등 3인칭으로 지칭하지 마세요.\n");
        sb.append("  - 고객 호명은 '고객님' 또는 '○○ 고객님'으로. 다른 사람이 전화한다는 표현 금지.\n");
        sb.append("  - 고객이 말한 핵심 니즈/우려/관심사를 짚어줄 것.\n");
        sb.append("  - 다음 액션(설명할 보장, 제안할 옵션, 클로징 시점 등)을 명확히 제시.\n");
        sb.append("  - '~드리겠습니다 / ~안내드릴게요 / 받아주세요' 어투. 친근하지만 전문적.\n\n");
        sb.append("출력 JSON (양쪽 모두 필수):\n");
        sb.append("  - transcript: 통화 핵심 요약 2~3줄. 고객 발화의 사실/니즈/우려/약속 위주. 다음 분석 때 컨텍스트로 사용되므로 객관적 사실 위주로.\n");
        sb.append("  - recommendedScript: FC가 다음 통화/방문에서 그대로 읽을 멘트. 3~6문장.\n");
        sb.append("  {\"transcript\": \"...\", \"recommendedScript\": \"...\"}\n\n");

        sb.append("[고객 정보]\n");
        sb.append("  이름: ").append(c.getName()).append("\n");
        if (c.getBirthDate() != null) sb.append("  생년월일: ").append(c.getBirthDate()).append("\n");
        if (c.getGender() != null) sb.append("  성별: ").append(c.getGender()).append("\n");
        if (c.getOccupation() != null) sb.append("  직업: ").append(c.getOccupation()).append("\n");
        sb.append("  DB유형: ").append(c.getDbTypeCode()).append("\n");
        sb.append("  진행상태: ").append(c.getProgressStatus()).append("\n");
        if (c.getMemo() != null && !c.getMemo().isBlank()) sb.append("  메모: ").append(c.getMemo()).append("\n");

        List<FcCustomerContact> contacts = contactRepository.findByCustomerIdAsc(c.getId());
        if (!contacts.isEmpty()) {
            int from = Math.max(0, contacts.size() - CONTACT_CONTEXT_LIMIT);
            sb.append("\n[최근 접촉이력]\n");
            for (FcCustomerContact ct : contacts.subList(from, contacts.size())) {
                sb.append("  - ").append(ct.getContactedAt())
                        .append(" [").append(ct.getContactType() == null ? "-" : ct.getContactType()).append("] ")
                        .append(ct.getContent() == null ? "" : ct.getContent()).append("\n");
            }
        }
        return sb.toString();
    }

    private Analysis extractAnalysis(String text) {
        if (text == null || text.isBlank()) return new Analysis(null, null);
        String trimmed = text.trim();
        if (trimmed.startsWith("```")) {
            trimmed = trimmed.replaceAll("^```(?:json)?\\s*", "").replaceAll("\\s*```$", "");
        }
        try {
            Map<String, Object> obj = mapper.readValue(trimmed, new TypeReference<Map<String, Object>>() {});
            Object script = obj.get("recommendedScript");
            if (script == null) script = obj.get("script");
            Object transcript = obj.get("transcript");
            return new Analysis(
                    script == null ? trimmed : script.toString(),
                    transcript == null ? null : transcript.toString()
            );
        } catch (Exception e) {
            log.warn("[voice-async] 응답 파싱 실패 — raw 텍스트 저장: {}", e.getMessage());
            return new Analysis(trimmed, null);
        }
    }

    private static String guessMimeFromName(String name) {
        if (name == null) return "audio/mpeg";
        String lower = name.toLowerCase();
        if (lower.endsWith(".mp3")) return "audio/mpeg";
        if (lower.endsWith(".wav")) return "audio/wav";
        if (lower.endsWith(".m4a")) return "audio/mp4";
        if (lower.endsWith(".mp4")) return "audio/mp4";
        if (lower.endsWith(".aac")) return "audio/aac";
        return "audio/mpeg";
    }
}
