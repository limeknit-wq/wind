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
 * 고객 접촉 이력 (테이블: FC_고객_접촉이력).
 *
 * 상세 페이지 "접촉 타임라인" 1건 = 1 row. 단일 파일 첨부 가능 (S3).
 * INSERT/UPDATE/DELETE 시 부모 FcCustomer.invalidateTodayRecommendation() 호출 필수.
 */
@Entity
@Table(name = "FC_고객_접촉이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcCustomerContact {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "고객일련번호", nullable = false)
    private Long customerId;

    /** '전화'/'문자'/'방문'/'일정'/'기타' */
    @Nationalized
    @Column(name = "접촉유형", length = 10)
    private String contactType;

    @Nationalized
    @Column(name = "내용", nullable = false)
    private String content;

    @Column(name = "접촉일시", nullable = false)
    private LocalDateTime contactedAt;

    @Nationalized
    @Column(name = "첨부파일명", length = 500)
    private String fileName;

    @Column(name = "저장파일명", length = 500)
    private String storedFileName;

    /** S3 key: customer-contact/{고객ID}/... */
    @Column(name = "파일경로", length = 1000)
    private String filePath;

    @Column(name = "파일크기")
    private Long fileSize;

    @Column(name = "작성자코드", nullable = false, length = 10)
    private String authorEmployeeCode;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn;

    public static FcCustomerContact create(Long customerId, String contactType, String content,
                                           LocalDateTime contactedAt,
                                           String fileName, String storedFileName,
                                           String filePath, Long fileSize,
                                           String authorEmployeeCode) {
        FcCustomerContact c = new FcCustomerContact();
        c.customerId = customerId;
        c.contactType = contactType;
        c.content = content;
        c.contactedAt = contactedAt;
        c.fileName = fileName;
        c.storedFileName = storedFileName;
        c.filePath = filePath;
        c.fileSize = fileSize;
        c.authorEmployeeCode = authorEmployeeCode;
        c.registeredAt = LocalDateTime.now();
        c.deletedYn = "F";
        return c;
    }

    public void markDeleted() {
        this.deletedYn = "T";
    }
}
