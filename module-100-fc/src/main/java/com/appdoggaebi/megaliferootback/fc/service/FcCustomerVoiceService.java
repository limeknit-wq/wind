package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.common.FcS3CommonService;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerVoice;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerVoiceAnalysisStatus;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerVoiceItem;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerVoiceQdslRepository;
import jakarta.persistence.EntityManager;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Set;
import java.util.concurrent.CompletableFuture;

/**
 * 고객 음성 파일 + AI 분석 서비스.
 *
 * 정책:
 * <ul>
 *   <li>업로드: 최대 20MB, mp3/wav/m4a/mp4 허용</li>
 *   <li>보관: S3 (`customer-voice/{고객id}/...`)</li>
 *   <li>분석 흐름: <strong>lazy async</strong> — analyze 호출 시 PROCESSING 마킹 + 백그라운드 Gemini 호출.
 *       프론트는 응답의 {@code analysisStatus} 가 "processing" 이면 3초 간격으로 list 또는 단일 GET 폴링.
 *       READY/FAILED 도착하면 폴링 종료.</li>
 *   <li>재분석: READY/FAILED 상태에서 analyze 재호출 → 다시 PROCESSING. 첫 분석 vs 재분석 구분은
 *       async processor 에서 처리 (transcript→접촉이력 자동 추가는 첫 분석만).</li>
 *   <li>Stale: PROCESSING 인 채 90초 경과 → 다음 analyze 호출 시 fallback (FAILED 로 마킹 후 재트리거)</li>
 * </ul>
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FcCustomerVoiceService {

    private static final Logger asyncLog = LoggerFactory.getLogger(FcCustomerVoiceService.class);
    private static final long MAX_BYTES = 20L * 1024 * 1024; // 20MB
    private static final Set<String> ALLOWED_MIMES = Set.of(
            "audio/mpeg", "audio/mp3", "audio/wav", "audio/x-wav",
            "audio/mp4", "audio/x-m4a", "audio/m4a", "audio/aac"
    );
    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
    private static final DateTimeFormatter DATETIME_LONG_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
    /** PROCESSING 진입 후 stale 판정 한계 (90초 — Gemini multimodal 최대 호출 시간 여유분 포함). */
    private static final long STALE_PROCESSING_SECONDS = 90;

    private final FcCustomerQdslRepository customerRepository;
    private final FcCustomerVoiceQdslRepository voiceRepository;
    private final FcS3CommonService s3Service;
    private final FcCustomerVoiceAsyncProcessor asyncProcessor;
    private final EntityManager em;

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

    /**
     * 분석 lazy trigger. 동기 부분은 검증 + PROCESSING 마킹 + flush 까지만.
     * Gemini 호출은 {@link FcCustomerVoiceAsyncProcessor#processGemini} 가 백그라운드에서 수행.
     *
     * <p>상태별 동작:
     * <ul>
     *   <li>PROCESSING (stale 아님) — 이미 진행 중. 그대로 반환 (멱등)</li>
     *   <li>PROCESSING (stale, 90초 초과) — FAILED 마킹 후 새로 PROCESSING 진입 + 재트리거</li>
     *   <li>IDLE / READY / FAILED — PROCESSING 마킹 + 트리거</li>
     * </ul>
     *
     * <p>{@code firstAnalysis} 판정: {@code analyzedAt == null} (한 번도 READY 도달 X).
     */
    @Transactional
    public FcCustomerVoiceItem analyze(Long customerId, Long voiceId, String managerCode) {
        requireOwnedCustomer(customerId, managerCode);
        FcCustomerVoice voice = voiceRepository.findById(voiceId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "음성 파일을 찾을 수 없습니다"));
        if (!voice.getCustomerId().equals(customerId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "음성 파일을 찾을 수 없습니다");
        }
        if (voice.getFilePath() == null || voice.getFilePath().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "S3 파일이 없습니다");
        }

        FcCustomerVoiceAnalysisStatus st = voice.getAnalysisStatusEnum();
        if (st == FcCustomerVoiceAnalysisStatus.PROCESSING && !isStale(voice)) {
            // 진행 중 + stale 아님 → idempotent
            asyncLog.info("[voice-analyze] already processing voiceId={}", voiceId);
            return toItem(voice);
        }

        boolean firstAnalysis = voice.getAnalyzedAt() == null;
        voice.markProcessing();
        em.flush(); // async processor 가 즉시 findById 가능하도록
        asyncLog.info("[voice-analyze] PROCESSING voiceId={} customerId={} first={}",
                voiceId, customerId, firstAnalysis);

        Long capturedId = voice.getId();
        CompletableFuture.runAsync(() -> asyncProcessor.processGemini(capturedId, firstAnalysis))
                .exceptionally(ex -> {
                    asyncLog.error("[voice-analyze] uncaught async failure voiceId={}", capturedId, ex);
                    return null;
                });
        return toItem(voice);
    }

    /** 단일 음성 조회 — 프론트 폴링용. ownership 검증 포함. */
    @Transactional(readOnly = true)
    public FcCustomerVoiceItem getOne(Long customerId, Long voiceId, String managerCode) {
        requireOwnedCustomer(customerId, managerCode);
        FcCustomerVoice voice = voiceRepository.findById(voiceId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "음성 파일을 찾을 수 없습니다"));
        if (!voice.getCustomerId().equals(customerId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "음성 파일을 찾을 수 없습니다");
        }
        return toItem(voice);
    }

    /** 원본 음성 파일 다운로드용 presigned URL (attachment). ownership 검증 포함. */
    @Transactional(readOnly = true)
    public String downloadUrl(Long customerId, Long voiceId, String managerCode) {
        requireOwnedCustomer(customerId, managerCode);
        FcCustomerVoice voice = voiceRepository.findById(voiceId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "음성 파일을 찾을 수 없습니다"));
        if (!voice.getCustomerId().equals(customerId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "음성 파일을 찾을 수 없습니다");
        }
        if (voice.getFilePath() == null || voice.getFilePath().isBlank()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "음성 파일이 없습니다");
        }
        String fileName = voice.getFileName() == null || voice.getFileName().isBlank()
                ? "voice" : voice.getFileName();
        return s3Service.presignedGetUrl(voice.getFilePath(), fileName);
    }

    private boolean isStale(FcCustomerVoice v) {
        return v.getAnalysisStartedAt() != null
                && v.getAnalysisStartedAt().isBefore(LocalDateTime.now().minusSeconds(STALE_PROCESSING_SECONDS));
    }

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

    /** ownership 검증만 필요한 경우용 — entity 자체는 반환하지 않음 (서비스가 customer entity 사용 안 함). */
    private void requireOwnedCustomer(Long customerId, String managerCode) {
        customerRepository.findOwnedById(customerId, managerCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "고객을 찾을 수 없습니다"));
    }

    static FcCustomerVoiceItem toItem(FcCustomerVoice v) {
        return new FcCustomerVoiceItem(
                v.getId(),
                v.getFileName(),
                v.getFileSize(),
                v.getDurationSeconds(),
                v.getAiAnalysisResult(),
                v.getAnalyzedAt() == null ? null : DATETIME_FMT.format(v.getAnalyzedAt()),
                DATETIME_FMT.format(v.getRegisteredAt()),
                statusLabel(v.getAnalysisStatusEnum()),
                v.getAnalysisStartedAt() == null ? null : DATETIME_LONG_FMT.format(v.getAnalysisStartedAt()),
                v.getAnalysisError()
        );
    }

    private static String statusLabel(FcCustomerVoiceAnalysisStatus s) {
        return switch (s) {
            case IDLE -> "idle";
            case PROCESSING -> "processing";
            case READY -> "ready";
            case FAILED -> "failed";
        };
    }
}
