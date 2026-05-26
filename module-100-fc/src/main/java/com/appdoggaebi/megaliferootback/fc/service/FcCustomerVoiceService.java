package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.common.FcS3CommonService;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerContact;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerVoice;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerVoiceItem;
import com.appdoggaebi.megaliferootback.fc.external.GeminiClient;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerContactQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerVoiceQdslRepository;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.io.InputStream;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 고객 음성 파일 + AI 분석 서비스.
 *
 * 정책:
 * - 업로드: 최대 20MB, mp3/wav/m4a/mp4 허용
 * - 보관: S3 (`customer-voice/{고객id}/...`)
 * - 분석: Gemini multimodal — 음성 inlineData(base64) + 영업 컨텍스트 프롬프트 → 추천 스크립트
 * - 재분석: 같은 파일에 force 호출 → 결과 덮어쓰기
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FcCustomerVoiceService {

    private static final long MAX_BYTES = 20L * 1024 * 1024; // 20MB
    private static final Set<String> ALLOWED_MIMES = Set.of(
            "audio/mpeg", "audio/mp3", "audio/wav", "audio/x-wav",
            "audio/mp4", "audio/x-m4a", "audio/m4a", "audio/aac"
    );
    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
    private static final int CONTACT_CONTEXT_LIMIT = 5;

    private final FcCustomerQdslRepository customerRepository;
    private final FcCustomerContactQdslRepository contactRepository;
    private final FcCustomerVoiceQdslRepository voiceRepository;
    private final FcS3CommonService s3Service;
    private final GeminiClient geminiClient;
    private final ObjectMapper mapper = new ObjectMapper();

    @Transactional(readOnly = true)
    public List<FcCustomerVoiceItem> list(Long customerId, String managerCode) {
        requireOwnedCustomer(customerId, managerCode);
        return voiceRepository.findByCustomerIdDesc(customerId).stream()
                .map(FcCustomerVoiceService::toItem)
                .toList();
    }

    @Transactional
    public Long upload(Long customerId, String managerCode, MultipartFile file, Integer durationSeconds) {
        requireOwnedCustomer(customerId, managerCode);
        if (file == null || file.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "파일을 선택해주세요");
        }
        if (file.getSize() > MAX_BYTES) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "파일 크기는 최대 20MB까지 허용됩니다");
        }
        String mime = file.getContentType();
        if (mime == null || !ALLOWED_MIMES.contains(mime.toLowerCase())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "지원하지 않는 형식입니다 (mp3/wav/m4a). 받은: " + mime);
        }

        String prefix = "customer-voice/" + customerId;
        FcS3CommonService.UploadResult up = s3Service.upload(file, prefix);

        FcCustomerVoice voice = FcCustomerVoice.create(
                customerId, up.originalName(), up.storedName(), up.key(), up.size(),
                durationSeconds, managerCode);
        voiceRepository.save(voice);
        return voice.getId();
    }

    @Transactional
    public FcCustomerVoiceItem analyze(Long customerId, Long voiceId, String managerCode) {
        FcCustomer customer = requireOwnedCustomer(customerId, managerCode);
        FcCustomerVoice voice = voiceRepository.findById(voiceId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "음성 파일을 찾을 수 없습니다"));
        if (!voice.getCustomerId().equals(customerId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "음성 파일을 찾을 수 없습니다");
        }
        if (voice.getFilePath() == null || voice.getFilePath().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "S3 파일이 없습니다");
        }

        // S3에서 raw 바이너리 로드
        byte[] audio;
        try (var stream = s3Service.openStream(voice.getFilePath())) {
            audio = stream.readAllBytes();
        } catch (IOException e) {
            log.warn("음성 파일 다운로드 실패: {}", e.getMessage());
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "음성 로드 실패");
        }
        String mime = guessMimeFromName(voice.getFileName());

        // Gemini 호출용 프롬프트 — 고객 컨텍스트 + 분석 지시
        String prompt = buildPrompt(customer);
        log.info("[voice-analyze] customerId={} voiceId={} bytes={} mime={}",
                customerId, voiceId, audio.length, mime);

        boolean firstAnalysis = voice.getAnalyzedAt() == null;

        GeminiClient.Result result = geminiClient.generateWithMedia(prompt, audio, mime);
        if (result == null) {
            throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE, "AI 분석 호출 실패");
        }

        // 응답 파싱 — { transcript, recommendedScript }
        Analysis parsed = extractAnalysis(result.text);
        voice.applyAnalysis(parsed.script());

        // 첫 분석 시에만 통화 요약(transcript)을 접촉이력에 자동 1줄 추가.
        // 재분석은 추천 스크립트만 갱신하고 접촉이력은 손대지 않음(중복 방지).
        if (firstAnalysis && parsed.transcript() != null && !parsed.transcript().isBlank()) {
            FcCustomerContact auto = FcCustomerContact.create(
                    customerId, "전화", parsed.transcript().trim(),
                    LocalDateTime.now(), null, null, null, null,
                    managerCode);
            contactRepository.save(auto);
        }
        return toItem(voice);
    }

    private record Analysis(String script, String transcript) {}

    @Transactional
    public void delete(Long customerId, Long voiceId, String managerCode) {
        requireOwnedCustomer(customerId, managerCode);
        FcCustomerVoice voice = voiceRepository.findById(voiceId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "음성 파일을 찾을 수 없습니다"));
        if (!voice.getCustomerId().equals(customerId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "음성 파일을 찾을 수 없습니다");
        }
        if (voice.getFilePath() != null && !voice.getFilePath().isBlank()) {
            s3Service.delete(voice.getFilePath());
        }
        voice.markDeleted();
    }

    // ───── 내부 ─────

    private FcCustomer requireOwnedCustomer(Long customerId, String managerCode) {
        return customerRepository.findOwnedById(customerId, managerCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "고객을 찾을 수 없습니다"));
    }

    private String buildPrompt(FcCustomer c) {
        StringBuilder sb = new StringBuilder();
        sb.append("당신은 보험 설계사를 돕는 어시스턴트입니다.\n");
        sb.append("첨부된 음성(고객 통화/상담 녹음)을 듣고 다음 정보를 종합해 ");
        sb.append("FC가 다음 통화/방문에서 사용할 ").append("\"추천 스크립트\"")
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
            log.warn("[voice-analyze] 응답 파싱 실패 — raw 텍스트 그대로 저장: {}", e.getMessage());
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

    static FcCustomerVoiceItem toItem(FcCustomerVoice v) {
        return new FcCustomerVoiceItem(
                v.getId(),
                v.getFileName(),
                v.getFileSize(),
                v.getDurationSeconds(),
                v.getAiAnalysisResult(),
                v.getAnalyzedAt() == null ? null : DATETIME_FMT.format(v.getAnalyzedAt()),
                DATETIME_FMT.format(v.getRegisteredAt())
        );
    }

    // unused — placeholder for future expand
    @SuppressWarnings("unused")
    private static final Map<String, Object> _RESERVED = new LinkedHashMap<>();
}
