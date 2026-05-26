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
 * FC 공지사항 첨부파일 엔티티 (테이블: FC_공지사항_첨부).
 *
 * 한 공지에 여러 파일 가능. 파일 형식 제한 없음 (확장자/MIME 검증 X).
 * Phase 1: 파일명/메타데이터만 표시. Phase 5에서 실제 업로드 처리.
 */
@Entity
@Table(name = "FC_공지사항_첨부")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcNoticeFile {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    /** 부모 공지 ID (FC_공지사항.일련번호) */
    @Column(name = "공지일련번호", nullable = false)
    private Long noticeId;

    /** 원본 파일명 (UI 표시용) */
    @Nationalized
    @Column(name = "파일명", nullable = false, length = 500)
    private String fileName;

    /** 서버 저장명 (Phase 5에서 UUID 등으로 채움) */
    @Column(name = "저장파일명", length = 500)
    private String storedFileName;

    /** S3 키 또는 로컬 경로 (Phase 5) */
    @Column(name = "파일경로", length = 1000)
    private String filePath;

    /** 파일 크기 (bytes). NULL 허용 — 크기 제한 없음 */
    @Column(name = "파일크기")
    private Long fileSize;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    /** Phase 5: 실제 업로드된 파일 메타로 생성. */
    public static FcNoticeFile create(Long noticeId, String fileName, String storedFileName, String filePath, Long fileSize) {
        FcNoticeFile f = new FcNoticeFile();
        f.noticeId = noticeId;
        f.fileName = fileName;
        f.storedFileName = storedFileName;
        f.filePath = filePath;
        f.fileSize = fileSize;
        f.registeredAt = LocalDateTime.now();
        return f;
    }
}
