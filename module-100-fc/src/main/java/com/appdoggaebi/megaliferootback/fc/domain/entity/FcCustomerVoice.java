package com.appdoggaebi.megaliferootback.fc.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;

import java.time.LocalDateTime;

/**
 * 고객 음성 파일 + AI 분석 결과 (테이블: FC_고객_음성).
 *
 * 상세 페이지 "음성분석" 탭에서 업로드.
 * AI분석결과/분석일시 NULL = 미분석. analyze API 호출 시 채워짐.
 */
@Entity
@Table(name = "FC_고객_음성")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcCustomerVoice {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "고객일련번호", nullable = false)
    private Long customerId;

    @Nationalized
    @Column(name = "파일명", nullable = false, length = 500)
    private String fileName;

    @Column(name = "저장파일명", length = 500)
    private String storedFileName;

    /** S3 key: customer-voice/{고객ID}/... */
    @Column(name = "파일경로", length = 1000)
    private String filePath;

    @Column(name = "파일크기")
    private Long fileSize;

    @Column(name = "재생시간초")
    private Integer durationSeconds;

    @Nationalized
    @Column(name = "AI분석결과")
    private String aiAnalysisResult;

    @Column(name = "분석일시")
    private LocalDateTime analyzedAt;

    @Column(name = "작성자코드", nullable = false, length = 10)
    private String authorEmployeeCode;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn;

    /** 분석 상태 코드 — I(IDLE)/P(PROCESSING)/R(READY)/F(FAILED). {@link FcCustomerVoiceAnalysisStatus} 참고. */
    @Column(name = "분석상태", nullable = false, length = 1)
    private String analysisStatus;

    /** PROCESSING 진입 시각. stale 판정용 (90초 초과 시 IDLE/FAILED 로 fallback). */
    @Column(name = "분석시작일시")
    private LocalDateTime analysisStartedAt;

    @Nationalized
    @Column(name = "분석실패사유", length = 500)
    private String analysisError;

    public static FcCustomerVoice create(Long customerId, String fileName, String storedFileName,
                                         String filePath, Long fileSize, Integer durationSeconds,
                                         String authorEmployeeCode) {
        FcCustomerVoice v = new FcCustomerVoice();
        v.customerId = customerId;
        v.fileName = fileName;
        v.storedFileName = storedFileName;
        v.filePath = filePath;
        v.fileSize = fileSize;
        v.durationSeconds = durationSeconds;
        v.authorEmployeeCode = authorEmployeeCode;
        v.registeredAt = LocalDateTime.now();
        v.deletedYn = "F";
        v.analysisStatus = FcCustomerVoiceAnalysisStatus.IDLE.getCode();
        return v;
    }

    public FcCustomerVoiceAnalysisStatus getAnalysisStatusEnum() {
        return analysisStatus == null
                ? FcCustomerVoiceAnalysisStatus.IDLE
                : FcCustomerVoiceAnalysisStatus.fromCode(analysisStatus);
    }

    /** 분석 시작 — analyze 동기 진입 시점에 IDLE/READY/FAILED → PROCESSING. */
    public void markProcessing() {
        this.analysisStatus = FcCustomerVoiceAnalysisStatus.PROCESSING.getCode();
        this.analysisStartedAt = LocalDateTime.now();
        this.analysisError = null;
    }

    /** 분석 완료 — async processor 에서 PROCESSING → READY. {@code aiAnalysisResult/analyzedAt} 갱신. */
    public void markReady(String aiAnalysisResult) {
        this.analysisStatus = FcCustomerVoiceAnalysisStatus.READY.getCode();
        this.aiAnalysisResult = aiAnalysisResult;
        this.analyzedAt = LocalDateTime.now();
        this.analysisError = null;
    }

    /** 분석 실패 — async processor 에서 PROCESSING → FAILED. 이전 결과(aiAnalysisResult) 유지. */
    public void markFailed(String reason) {
        this.analysisStatus = FcCustomerVoiceAnalysisStatus.FAILED.getCode();
        this.analysisError = truncate(reason, 500);
    }

    public void markDeleted() {
        this.deletedYn = "T";
    }

    private static String truncate(String s, int max) {
        if (s == null) return null;
        return s.length() <= max ? s : s.substring(0, max);
    }
}
