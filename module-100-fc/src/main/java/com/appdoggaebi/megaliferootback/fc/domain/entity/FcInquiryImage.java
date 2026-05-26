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
 * 1:1 문의 첨부 이미지 (테이블: FC_문의_이미지).
 *
 * 한 문의에 여러 이미지 가능. S3에 저장 후 메타만 DB에 보관.
 * 형식은 클라이언트에서 image/* 로 한정하나 백엔드 DB 검증 없음 (공지 첨부와 동일 정책).
 */
@Entity
@Table(name = "FC_문의_이미지")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcInquiryImage {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "문의일련번호", nullable = false)
    private Long inquiryId;

    @Nationalized
    @Column(name = "파일명", nullable = false, length = 500)
    private String fileName;

    @Column(name = "저장파일명", length = 500)
    private String storedFileName;

    @Column(name = "파일경로", length = 1000)
    private String filePath;

    @Column(name = "파일크기")
    private Long fileSize;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    public static FcInquiryImage create(Long inquiryId, String fileName, String storedFileName, String filePath, Long fileSize) {
        FcInquiryImage img = new FcInquiryImage();
        img.inquiryId = inquiryId;
        img.fileName = fileName;
        img.storedFileName = storedFileName;
        img.filePath = filePath;
        img.fileSize = fileSize;
        img.registeredAt = LocalDateTime.now();
        return img;
    }
}
