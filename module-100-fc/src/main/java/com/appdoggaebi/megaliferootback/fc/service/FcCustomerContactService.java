package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.common.FcS3CommonService;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCustomerContactWriteRequest;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerContact;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerContactItem;
import com.appdoggaebi.megaliferootback.fc.external.GeminiClient;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerContactQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerQdslRepository;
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
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 고객 접촉이력 서비스 (Phase 2).
 *
 * 보안: 모든 메서드에서 부모 FC_고객의 담당자코드(JWT noEmp) 일치 검증.
 * 부모 변경 효과: INSERT/DELETE 시 FcCustomer.invalidateTodayRecommendation() → 추천 캐시 무효화.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FcCustomerContactService {

    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private static final Set<String> ALLOWED_CONTACT_TYPES = Set.of("전화", "문자", "방문", "일정", "기타");

    // 음성 transcribe 전용 (저장 X, 일회성 분석)
    private static final long VOICE_MAX_BYTES = 20L * 1024 * 1024; // 20MB
    private static final Set<String> VOICE_ALLOWED_MIMES = Set.of(
            "audio/mpeg", "audio/mp3", "audio/wav", "audio/x-wav",
            "audio/mp4", "audio/x-m4a", "audio/m4a", "audio/aac"
    );

    private final FcCustomerQdslRepository customerRepository;
    private final FcCustomerContactQdslRepository contactRepository;
    private final FcS3CommonService s3Service;
    private final GeminiClient geminiClient;
    private final ObjectMapper mapper = new ObjectMapper();

    @Transactional(readOnly = true)
    public List<FcCustomerContactItem> list(Long customerId, String managerCode) {
        requireOwnedCustomer(customerId, managerCode);
        return contactRepository.findByCustomerIdAsc(customerId).stream()
                .map(FcCustomerContactService::toItem)
                .toList();
    }

    @Transactional
    public Long create(Long customerId, String managerCode,
                       FcCustomerContactWriteRequest req, MultipartFile file) {
        FcCustomer parent = requireOwnedCustomer(customerId, managerCode);
        if (req == null || req.content() == null || req.content().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "내용을 입력해주세요");
        }
        validateContactType(req.contactType());

        String fileName = null, storedName = null, key = null;
        Long size = null;
        if (file != null && !file.isEmpty()) {
            String prefix = "customer-contact/" + customerId;
            FcS3CommonService.UploadResult up = s3Service.upload(file, prefix);
            fileName = up.originalName();
            storedName = up.storedName();
            key = up.key();
            size = up.size();
        }

        LocalDateTime contactedAt = (req.contactedAt() != null) ? req.contactedAt() : LocalDateTime.now();

        FcCustomerContact contact = FcCustomerContact.create(
                customerId,
                blankToNull(req.contactType()),
                req.content().trim(),
                contactedAt,
                fileName, storedName, key, size,
                managerCode
        );
        contactRepository.save(contact);

        // 부모 추천 캐시 무효화
        parent.invalidateTodayRecommendation();

        return contact.getId();
    }

    @Transactional
    public void delete(Long customerId, Long contactId, String managerCode) {
        FcCustomer parent = requireOwnedCustomer(customerId, managerCode);
        FcCustomerContact contact = contactRepository.findById(contactId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "접촉이력을 찾을 수 없습니다"));
        if (!contact.getCustomerId().equals(customerId)) {
            // 다른 고객의 row를 path 조작으로 지우려는 시도 → 존재 은닉(404)
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "접촉이력을 찾을 수 없습니다");
        }
        // 첨부 S3 삭제 (best-effort)
        if (contact.getFilePath() != null && !contact.getFilePath().isBlank()) {
            s3Service.delete(contact.getFilePath());
        }
        contact.markDeleted();
        parent.invalidateTodayRecommendation();
    }

    /** 첨부 다운로드 URL 발급. */
    @Transactional(readOnly = true)
    public String presignAttachmentDownload(Long customerId, Long contactId, String managerCode) {
        requireOwnedCustomer(customerId, managerCode);
        FcCustomerContact contact = contactRepository.findById(contactId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "접촉이력을 찾을 수 없습니다"));
        if (!contact.getCustomerId().equals(customerId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "접촉이력을 찾을 수 없습니다");
        }
        if (contact.getFilePath() == null || contact.getFilePath().isBlank()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "첨부파일이 없습니다");
        }
        return s3Service.presignedGetUrl(contact.getFilePath(), contact.getFileName());
    }

    /**
     * 음성을 1회성으로 Gemini에 보내 통화 요약(transcript)을 받아 접촉이력 1줄로 저장.
     * 음성 파일은 S3/DB 모두 보관하지 않음. 접촉 타임라인 입력 옆 버튼에서 사용.
     */
    @Transactional
    public FcCustomerContactItem transcribeVoice(Long customerId, String managerCode, MultipartFile file) {
        FcCustomer parent = requireOwnedCustomer(customerId, managerCode);
        if (file == null || file.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "음성 파일을 선택해주세요");
        }
        if (file.getSize() > VOICE_MAX_BYTES) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "파일 크기는 최대 20MB까지 허용됩니다");
        }
        String mime = file.getContentType();
        if (mime == null || !VOICE_ALLOWED_MIMES.contains(mime.toLowerCase())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "지원하지 않는 형식입니다 (mp3/wav/m4a). 받은: " + mime);
        }

        byte[] audio;
        try {
            audio = file.getBytes();
        } catch (IOException e) {
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "음성 로드 실패");
        }

        String prompt = """
                당신은 보험 설계사를 돕는 어시스턴트입니다.
                첨부된 음성(고객 통화/상담 녹음)을 듣고 통화 핵심을 한국어로 2~3문장 요약하세요.
                고객 발화의 사실/니즈/우려/약속 위주로 객관적으로. 인사말·잡담은 제외.

                출력 JSON: {"transcript": "..."}
                """;

        GeminiClient.Result result = geminiClient.generateWithMedia(prompt, audio, mime);
        if (result == null) {
            throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE, "AI 분석 호출 실패");
        }
        String transcript = extractTranscript(result.text);
        if (transcript == null || transcript.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "AI가 요약을 생성하지 못했습니다. 다시 시도해주세요.");
        }

        FcCustomerContact contact = FcCustomerContact.create(
                customerId, "전화", transcript.trim(),
                LocalDateTime.now(), null, null, null, null,
                managerCode
        );
        contactRepository.save(contact);
        parent.invalidateTodayRecommendation();
        log.info("[voice-transcribe] customerId={} contactId={} transcriptLen={}",
                customerId, contact.getId(), transcript.length());
        return toItem(contact);
    }

    private String extractTranscript(String text) {
        if (text == null || text.isBlank()) return null;
        String trimmed = text.trim();
        if (trimmed.startsWith("```")) {
            trimmed = trimmed.replaceAll("^```(?:json)?\\s*", "").replaceAll("\\s*```$", "");
        }
        try {
            Map<String, Object> obj = mapper.readValue(trimmed, new TypeReference<Map<String, Object>>() {});
            Object t = obj.get("transcript");
            if (t == null) t = obj.get("summary");
            return t == null ? trimmed : t.toString();
        } catch (Exception e) {
            log.warn("[voice-transcribe] 응답 파싱 실패 — raw 텍스트 그대로 사용: {}", e.getMessage());
            return trimmed;
        }
    }

    // ───── helpers ─────

    private FcCustomer requireOwnedCustomer(Long customerId, String managerCode) {
        return customerRepository.findOwnedById(customerId, managerCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "고객을 찾을 수 없습니다"));
    }

    private static void validateContactType(String type) {
        if (type == null || type.isBlank()) return;
        if (!ALLOWED_CONTACT_TYPES.contains(type)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "유효하지 않은 접촉유형");
        }
    }

    private static String blankToNull(String s) {
        return (s == null || s.isBlank()) ? null : s;
    }

    static FcCustomerContactItem toItem(FcCustomerContact c) {
        FcCustomerContactItem.Attachment att =
                (c.getFilePath() == null || c.getFilePath().isBlank())
                        ? null
                        : new FcCustomerContactItem.Attachment(c.getFileName(), c.getFileSize());
        return new FcCustomerContactItem(
                c.getId(),
                c.getContactType(),
                c.getContent(),
                DATETIME_FMT.format(c.getContactedAt()),
                att
        );
    }
}
