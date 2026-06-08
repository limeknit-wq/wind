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
 * 팩스 전송 원본 첨부 파일 (이미지·PDF). 병합 전 원본 보관 — 재발송/이력 다운로드용.
 */
@Entity
@Table(name = "FC_팩스전송_첨부")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcFaxClaimAttachment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "팩스전송일련번호", nullable = false)
    private Long faxClaimId;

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

    @Column(name = "페이지순서", nullable = false)
    private Integer orderNo;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    public static FcFaxClaimAttachment create(Long faxClaimId, String fileName, String storedFileName,
                                               String filePath, long fileSize, String mime, int orderNo) {
        FcFaxClaimAttachment e = new FcFaxClaimAttachment();
        e.faxClaimId = faxClaimId;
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
