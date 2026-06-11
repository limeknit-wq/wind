package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.common.FcS3CommonService;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcClaimReview;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcClaimReviewAttachment;
import com.appdoggaebi.megaliferootback.fc.external.GeminiClient;
import com.appdoggaebi.megaliferootback.fc.repository.FcClaimReviewQdslRepository;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * FC 청구 검토 — 진료내역서 + 가입 약관을 Gemini multimodal 에 보내
 * 약관·판례·의학적 근거 기반의 보험금 청구 가능성 분석.
 *
 * <p>파일 자체는 보관 X. 분석 결과 JSON 만 DB(FC_청구검토) 영구 저장.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FcClaimReviewService {

    private final FcClaimReviewQdslRepository repository;
    private final GeminiClient geminiClient;
    private final FcS3CommonService s3Service;
    private final ObjectMapper mapper = new ObjectMapper();

    private static final long MAX_TOTAL_BYTES = 50L * 1024 * 1024; // 50MB

    @Transactional
    public ReviewResultPayload analyze(String managerEmployeeCode,
                                       String situation,
                                       List<MultipartFile> medicalFiles,
                                       List<MultipartFile> policyFiles) {
        // 1) 입력 검증
        if (situation == null || situation.trim().length() < 10) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "청구 상황은 10자 이상 작성해 주세요.");
        }
        if (medicalFiles == null || medicalFiles.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "진료내역서를 1개 이상 첨부해 주세요.");
        }
        if (policyFiles == null || policyFiles.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "가입 약관/보장 내역을 1개 이상 첨부해 주세요.");
        }
        long totalBytes = sumSize(medicalFiles) + sumSize(policyFiles);
        if (totalBytes > MAX_TOTAL_BYTES) {
            throw new ResponseStatusException(HttpStatus.PAYLOAD_TOO_LARGE,
                    "첨부 총합 50MB 를 초과했습니다.");
        }

        // 2) DB row 생성 (분석 전 상태)
        FcClaimReview entity = FcClaimReview.create(
                managerEmployeeCode, situation.trim(),
                medicalFiles.size(), policyFiles.size());
        entity = repository.save(entity);

        // 3) Gemini 호출용 media parts 구성
        List<GeminiClient.MediaPart> media = new ArrayList<>();
        appendFiles(media, medicalFiles);
        appendFiles(media, policyFiles);

        // 4) 프롬프트 빌드 + Gemini 호출 — 청구 검토는 분석 품질 최우선이라 Pro 전용 (flash 폴백 없음)
        String prompt = buildPrompt(situation.trim(), medicalFiles.size(), policyFiles.size());
        GeminiClient.Result result = geminiClient.generateWithMultipleMediaPro(prompt, media);
        if (result == null || result.text == null || result.text.isBlank()) {
            entity.markFailed("Gemini 응답이 비어 있습니다.");
            repository.save(entity);
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY,
                    "AI 분석에 실패했습니다. 잠시 후 다시 시도해 주세요.");
        }

        // 5) JSON 파싱 + 핵심 필드 추출
        Map<String, Object> parsed = parseJson(result.text);
        if (parsed == null) {
            entity.markFailed("Gemini 응답 JSON 파싱 실패");
            repository.save(entity);
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY,
                    "AI 응답 형식이 올바르지 않습니다.");
        }
        Integer probability = asInt(parsed.get("probabilityPercent"));
        // verdict 는 LLM 응답 대신 확률 기준으로 자동 산정 (일관성 보장).
        // 보수안: 65% 이상 = likely / 35~64% = risky / 34% 이하 = unlikely.
        String verdict = deriveVerdict(probability, asString(parsed.get("verdict")));
        String summary = asString(parsed.get("summary"));

        entity.applyResult(result.text, verdict, probability, summary, result.modelUsed);
        repository.save(entity);

        // 6) S3 업로드 — 분석 후에도 모달에서 다운로드 가능하도록 보관
        uploadAndPersistAttachments(entity.getId(), medicalFiles, "medical");
        uploadAndPersistAttachments(entity.getId(), policyFiles, "policy");

        // 7) 응답 payload (프론트가 그대로 사용)
        return toPayload(entity, parsed);
    }

    private void uploadAndPersistAttachments(Long reviewId, List<MultipartFile> files, String kind) {
        if (files == null || files.isEmpty()) return;
        String keyPrefix = "fc/claim-review/" + reviewId + "/" + kind;
        int order = 0;
        for (MultipartFile f : files) {
            if (f == null || f.isEmpty()) continue;
            try {
                FcS3CommonService.UploadResult up = s3Service.upload(f, keyPrefix);
                FcClaimReviewAttachment att = FcClaimReviewAttachment.create(
                        reviewId, kind,
                        up.originalName() != null ? up.originalName() : f.getOriginalFilename(),
                        up.storedName(), up.key(), up.size(),
                        f.getContentType(), order++);
                repository.saveAttachment(att);
            } catch (Exception e) {
                // S3 업로드 실패는 분석 결과 자체에 영향 주지 않게 로그만 남김 (FC 가 다시 분석 가능)
                log.warn("[claim-review] S3 업로드 실패 reviewId={} kind={} file={}: {}",
                        reviewId, kind, f.getOriginalFilename(), e.getMessage());
            }
        }
    }

    @Transactional
    public void delete(Long id, String managerEmployeeCode) {
        FcClaimReview r = repository.findOwnedById(id, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        r.markDeleted();
        repository.save(r);
    }

    public ReviewResultPayload getOne(Long id, String managerEmployeeCode) {
        FcClaimReview r = repository.findOwnedById(id, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        Map<String, Object> parsed = r.getResultJson() != null ? parseJson(r.getResultJson()) : Map.of();
        return toPayload(r, parsed);
    }

    private ReviewResultPayload toPayload(FcClaimReview r, Map<String, Object> parsed) {
        List<AttachmentItem> attachments = repository.findAttachments(r.getId()).stream()
                .map(a -> new AttachmentItem(
                        a.getId(),
                        a.getKind(),
                        a.getFileName(),
                        a.getFileSize(),
                        a.getMime()
                ))
                .toList();
        return new ReviewResultPayload(
                r.getId(),
                r.getVerdict(),
                r.getProbabilityPercent(),
                r.getSummary(),
                parsed != null ? parsed.get("groundsByCategory") : null,
                parsed != null ? parsed.get("recommendations") : null,
                r.getModelUsed(),
                r.getSituation(),
                r.getRegisteredAt() == null ? null
                        : r.getRegisteredAt().format(java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm")),
                r.getMedicalFileCount(),
                r.getPolicyFileCount(),
                attachments
        );
    }

    /** 첨부 다운로드 presigned URL (Content-Disposition=attachment, 10분 TTL). */
    public String presignedAttachmentUrl(Long attachmentId, String managerEmployeeCode) {
        FcClaimReviewAttachment att = repository.findOwnedAttachment(attachmentId, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "첨부를 찾을 수 없습니다"));
        return s3Service.presignedGetUrl(att.getFilePath(), att.getFileName());
    }

    /** 첨부 미리보기(새 창 inline) presigned URL — PDF/이미지 브라우저 직접 렌더. 10분 TTL. */
    public String presignedAttachmentInlineUrl(Long attachmentId, String managerEmployeeCode) {
        FcClaimReviewAttachment att = repository.findOwnedAttachment(attachmentId, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "첨부를 찾을 수 없습니다"));
        return s3Service.presignedInlineUrl(att.getFilePath());
    }

    public Page<ReviewListItem> search(String managerEmployeeCode, String verdict, Pageable pageable) {
        return repository.search(managerEmployeeCode, verdict, pageable).map(this::toListItem);
    }

    private ReviewListItem toListItem(FcClaimReview r) {
        String preview = r.getSituation();
        if (preview != null && preview.length() > 60) preview = preview.substring(0, 60) + "...";
        return new ReviewListItem(
                r.getId(),
                r.getRegisteredAt() == null ? null
                        : r.getRegisteredAt().format(java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm")),
                preview,
                r.getVerdict(),
                r.getProbabilityPercent(),
                r.getSummary(),
                r.getMedicalFileCount(),
                r.getPolicyFileCount(),
                r.getModelUsed(),
                r.getErrorMessage()
        );
    }

    public record ReviewListItem(
            Long id,
            String registeredAt,
            String situationPreview,
            String verdict,
            Integer probabilityPercent,
            String summary,
            Integer medicalFileCount,
            Integer policyFileCount,
            String modelUsed,
            String errorMessage
    ) {}

    // ── 내부 ──────────────────────────────────────────────────────

    private long sumSize(List<MultipartFile> files) {
        long t = 0L;
        for (MultipartFile f : files) if (f != null) t += f.getSize();
        return t;
    }

    private void appendFiles(List<GeminiClient.MediaPart> dest, List<MultipartFile> files) {
        for (MultipartFile f : files) {
            if (f == null || f.isEmpty()) continue;
            try {
                String mime = f.getContentType() != null ? f.getContentType() : "application/octet-stream";
                dest.add(new GeminiClient.MediaPart(f.getBytes(), mime));
            } catch (IOException e) {
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR,
                        "첨부 파일 읽기 실패: " + f.getOriginalFilename());
            }
        }
    }

    private String buildPrompt(String situation, int medicalCount, int policyCount) {
        return """
                당신은 한국 보험 약관·금융감독원 분쟁조정·민사 판례에 정통한 보험 전문가입니다.

                아래 정보를 종합해 보험금 청구 가능성을 분석하고, 반드시 지정된 JSON 형식으로만 답변하세요.

                [입력 파일]
                - 진료내역서: %d 개 첨부 (PDF/이미지)
                - 가입 약관 / 보장 내역서: %d 개 첨부 (PDF/이미지)

                [청구 상황]
                %s

                [지시]
                1. 첨부된 진료내역서에서 진단명·치료 부위·치료 방법·횟수·의학적 필요성을 식별.
                2. 첨부된 약관/보장 내역에서 해당 청구 항목과 관련된 보장 조항·면책 조항·한도 등을 식별.
                3. 약관·금융감독원 분쟁조정 사례·국내 민사 판례를 종합해 청구 인용 가능성을 평가.
                4. 받기 어렵다고 판단되면 그 사유와 보완 가능성을 제시.
                5. 받을 수 있다고 판단되면 핵심 근거와 추가 보강 자료를 제시.

                [반드시 아래 JSON 형식으로만 출력]
                {
                  "verdict": "likely" | "risky" | "unlikely",
                  "probabilityPercent": 0-100 사이 정수,
                  "summary": "한 문장 요약 (60자 이내)",
                  "groundsByCategory": {
                    "contract": ["약관 근거 1", "약관 근거 2", ...],
                    "precedent": ["판례·분쟁조정 근거 1", ...],
                    "medical": ["의학적 검토 근거 1", ...],
                    "risk": ["주의·반려 가능 요소 1", ...]
                  },
                  "recommendations": ["권장 보완 액션 1", ...]
                }

                주의:
                - 각 배열은 1~5개 항목으로 간결하게.
                - 한국어로 답변.
                - JSON 외 텍스트(설명/안내) 금지.
                - 100%% 단정은 피하고 "받을 가능성이 높다 / 낮다 / 불확실하다" 식의 확률적 표현 사용.

                [문장 작성 규칙 — 반드시 준수]
                1. 이모지·이모티콘·장식 기호 일절 사용 금지 (✨🩺📜⚠️💡 등).
                2. 모호한 일반화 금지. "의학적 필요성이 인정됩니다", "보장 가능성이 있습니다" 같은 추상 표현 대신 진단명·치료 횟수·약관 조항 번호·판례 사건 번호·금감원 분쟁조정사례 번호를 구체적으로 인용하세요. FC 가 그대로 청구서에 옮겨 쓸 수 있도록.
                """.formatted(medicalCount, policyCount, situation);
    }

    private Map<String, Object> parseJson(String text) {
        try {
            String cleaned = text.trim();
            // ```json ... ``` 코드 블록 제거 (모델이 markdown 으로 감싸는 경우 방어)
            if (cleaned.startsWith("```")) {
                int firstNl = cleaned.indexOf('\n');
                if (firstNl > 0) cleaned = cleaned.substring(firstNl + 1);
                int lastFence = cleaned.lastIndexOf("```");
                if (lastFence > 0) cleaned = cleaned.substring(0, lastFence);
                cleaned = cleaned.trim();
            }
            return mapper.readValue(cleaned, new TypeReference<Map<String, Object>>() {});
        } catch (Exception e) {
            log.warn("[claim-review] JSON 파싱 실패: {}", e.getMessage());
            return null;
        }
    }

    /**
     * 확률 기반 verdict 산정 — 보수안.
     * 65% 이상 likely, 35~64% risky, 34% 이하 unlikely. probability 가 null 이면 LLM 응답 폴백.
     */
    private static String deriveVerdict(Integer probability, String llmVerdict) {
        if (probability == null) return normalizeVerdict(llmVerdict);
        if (probability >= 65) return "likely";
        if (probability >= 35) return "risky";
        return "unlikely";
    }

    private static String normalizeVerdict(String v) {
        if (v == null) return "risky";
        String s = v.trim().toLowerCase();
        if (s.equals("likely") || s.equals("risky") || s.equals("unlikely")) return s;
        // 한국어 대응
        if (s.contains("높") || s.contains("가능")) return "likely";
        if (s.contains("낮") || s.contains("어려") || s.contains("불가")) return "unlikely";
        return "risky";
    }

    private static String asString(Object v) {
        return v == null ? null : v.toString();
    }

    private static Integer asInt(Object v) {
        if (v == null) return null;
        if (v instanceof Integer i) return i;
        if (v instanceof Number n) return n.intValue();
        try { return Integer.parseInt(v.toString().trim()); }
        catch (NumberFormatException e) { return null; }
    }

    public record ReviewResultPayload(
            Long id,
            String verdict,
            Integer probabilityPercent,
            String summary,
            Object groundsByCategory,
            Object recommendations,
            String modelUsed,
            // ── 모달 메타 ──
            String situation,
            String registeredAt,
            Integer medicalFileCount,
            Integer policyFileCount,
            List<AttachmentItem> attachments
    ) {}

    public record AttachmentItem(
            Long id,
            String kind,       // medical / policy
            String fileName,
            Long fileSize,
            String mime
    ) {}
}
