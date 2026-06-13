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
 * 청구 검토 첨부 파일 (S3 보관). 분석 후에도 FC 가 모달에서 다시 확인/다운로드 가능.
 * kind: medical (진료내역서) / policy (가입 약관/보장).
 */
@Entity
@Table(name = "FC_청구검토_첨부")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcClaimReviewAttachment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "청구검토일련번호", nullable = false)
    private Long claimReviewId;

    /** medical / policy. */
    @Column(name = "구분", nullable = false, length = 20)
    private String kind;

    @Nationalized
    @Column(name = "파일명", nullable = false, length = 500)
    private String fileName;

    @Column(name = "저장파일명", nullable = false, length = 500)
    private String storedFileName;

    @Column(name = "파일경로", nullable = false, length = 1000)
    private String filePath;

    @Column(name = "파일크기", nullable = false)
    private Long fileSize;

    @Column(name = "MIME", length = 100)
    private String mime;

    @Column(name = "순서", nullable = false)
    private Integer orderNo;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    public static FcClaimReviewAttachment create(Long claimReviewId, String kind,
                                                 String fileName, String storedFileName,
                                                 String filePath, long fileSize, String mime, int orderNo) {
        FcClaimReviewAttachment e = new FcClaimReviewAttachment();
        e.claimReviewId = claimReviewId;
        e.kind = kind;
        e.fileName = fileName;
        e.storedFileName = storedFileName;
        e.filePath = filePath;
        e.fileSize = fileSize;
        e.mime = mime;
        e.orderNo = orderNo;
        e.registeredAt = LocalDateTime.now();
        return e;
    }
}
