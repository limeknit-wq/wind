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
 * FC 1:1 문의 본문 (테이블: FC_문의).
 *
 * 권한 모델:
 * - 일반 FC: 본인이 작성한 문의만 조회/작성/수정/삭제 가능 (다른 FC의 문의는 일절 안 보임)
 * - FC 관리자(fc-admin): 모든 문의 조회 + 답변 작성/수정/삭제
 *
 * '비밀글'/'공개글' 구분 없음 — 어차피 작성자와 관리자만 보이는 구조이므로 무의미.
 * DB의 비밀글여부 컬럼은 레거시로 남아있으나 코드에서는 사용 안 함 (DEFAULT 'F').
 *
 * 소프트 삭제: 삭제여부 'T'/'F'.
 */
@Entity
@Table(name = "FC_문의")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcInquiry {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    /** 유형: '서비스' / '계정 관리' / 'DB' / '주문/결제' / '기타' */
    @Nationalized
    @Column(name = "유형", nullable = false, length = 20)
    private String category;

    @Nationalized
    @Column(name = "제목", nullable = false, length = 300)
    private String title;

    @Nationalized
    @Column(name = "내용", nullable = false)
    private String content;

    /** 작성자 사원코드 */
    @Column(name = "작성자코드", nullable = false, length = 10)
    private String authorEmployeeCode;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    @Column(name = "조회수", nullable = false)
    private Integer viewCount;

    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn;

    public void incrementViewCount() {
        this.viewCount = (this.viewCount == null ? 0 : this.viewCount) + 1;
    }

    public static FcInquiry create(String category, String title, String content,
                                   String authorEmployeeCode) {
        FcInquiry x = new FcInquiry();
        x.category = category;
        x.title = title;
        x.content = content;
        x.authorEmployeeCode = authorEmployeeCode;
        LocalDateTime now = LocalDateTime.now();
        x.registeredAt = now;
        x.modifiedAt = now;
        x.viewCount = 0;
        x.deletedYn = "F";
        return x;
    }

    public void updateBody(String category, String title, String content) {
        this.category = category;
        this.title = title;
        this.content = content;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markDeleted() {
        this.deletedYn = "T";
        this.modifiedAt = LocalDateTime.now();
    }
}
