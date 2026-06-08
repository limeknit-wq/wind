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
 * 보험 청구·팩스 전송에 사용하는 보험사별 팩스/담당자 번호.
 * 격리키: 담당자코드 = JWT noEmp. 본인 데이터만 조회/수정.
 *
 * 전화번호 컬럼은 숫자만 저장(서버에서 normalize), 표시는 프론트 formatPhoneNumber.
 */
@Entity
@Table(name = "FC_보험사번호")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcInsurerNumber {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "담당자코드", nullable = false, length = 10)
    private String managerEmployeeCode;

    @Nationalized
    @Column(name = "보험사", nullable = false, length = 100)
    private String insurer;

    /** 팩스 번호 — 숫자만 저장 (예: "0212345678") */
    @Column(name = "팩스번호", nullable = false, length = 20)
    private String fax;

    /** 담당자 전화번호 — 숫자만 저장. null 허용 */
    @Column(name = "담당자번호", length = 20)
    private String managerPhone;

    @Nationalized
    @Column(name = "비고")
    private String memo;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn;

    public static FcInsurerNumber create(String managerEmployeeCode,
                                          String insurer, String fax,
                                          String managerPhone, String memo) {
        FcInsurerNumber e = new FcInsurerNumber();
        e.managerEmployeeCode = managerEmployeeCode;
        e.insurer = insurer;
        e.fax = fax;
        e.managerPhone = managerPhone;
        e.memo = memo;
        LocalDateTime now = LocalDateTime.now();
        e.registeredAt = now;
        e.modifiedAt = now;
        e.deletedYn = "F";
        return e;
    }

    public void update(String insurer, String fax, String managerPhone, String memo) {
        this.insurer = insurer;
        this.fax = fax;
        this.managerPhone = managerPhone;
        this.memo = memo;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markDeleted() {
        this.deletedYn = "T";
        this.modifiedAt = LocalDateTime.now();
    }
}
