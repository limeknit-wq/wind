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
 * FC 공지사항 본문 엔티티 (테이블: FC_공지사항).
 *
 * 컬럼 매핑은 한글 컬럼 ↔ camelCase 필드.
 * 소프트 삭제: deletedYn 'T'/'F'.
 */
@Entity
@Table(name = "FC_공지사항")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcNotice {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    /** 분류: '공지사항' / '보도자료' / '영업자료' / '이벤트' */
    @Nationalized
    @Column(name = "분류", nullable = false, length = 20)
    private String category;

    /** 중요도: '중요' / '점검' / null(일반) */
    @Nationalized
    @Column(name = "중요도", length = 10)
    private String importance;

    @Nationalized
    @Column(name = "제목", nullable = false, length = 300)
    private String title;

    @Nationalized
    @Column(name = "내용", nullable = false)
    private String content;

    /** 작성자 사원코드 (JWT noEmp) */
    @Column(name = "작성자코드", nullable = false, length = 10)
    private String authorEmployeeCode;

    /** 표시용 부서명 (예: 영업지원팀) */
    @Nationalized
    @Column(name = "작성자부서", length = 100)
    private String authorDepartment;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    @Column(name = "조회수", nullable = false)
    private Integer viewCount;

    /** 'T'=삭제, 'F'=정상 (소프트 삭제) */
    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn;

    /** 조회수 1 증가 (상세 조회 시 호출). */
    public void incrementViewCount() {
        this.viewCount = (this.viewCount == null ? 0 : this.viewCount) + 1;
    }

    /** 신규 공지 생성 팩토리 (Phase 2). */
    public static FcNotice create(String category, String importance, String title, String content,
                                  String authorEmployeeCode, String authorDepartment) {
        FcNotice n = new FcNotice();
        n.category = category;
        n.importance = importance;
        n.title = title;
        n.content = content;
        n.authorEmployeeCode = authorEmployeeCode;
        n.authorDepartment = authorDepartment;
        LocalDateTime now = LocalDateTime.now();
        n.registeredAt = now;
        n.modifiedAt = now;
        n.viewCount = 0;
        n.deletedYn = "F";
        return n;
    }

    /** 본문 수정. 수정일시 자동 갱신. */
    public void updateBody(String category, String importance, String title, String content) {
        this.category = category;
        this.importance = importance;
        this.title = title;
        this.content = content;
        this.modifiedAt = LocalDateTime.now();
    }

    /** 소프트 삭제: 삭제여부='T' 표시. */
    public void markDeleted() {
        this.deletedYn = "T";
        this.modifiedAt = LocalDateTime.now();
    }
}
