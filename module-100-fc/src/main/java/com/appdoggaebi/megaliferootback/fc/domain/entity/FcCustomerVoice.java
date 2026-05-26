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
        return v;
    }

    /** AI 분석 결과 저장 (재분석 시 덮어쓰기). */
    public void applyAnalysis(String aiAnalysisResult) {
        this.aiAnalysisResult = aiAnalysisResult;
        this.analyzedAt = LocalDateTime.now();
    }

    public void markDeleted() {
        this.deletedYn = "T";
    }
}
