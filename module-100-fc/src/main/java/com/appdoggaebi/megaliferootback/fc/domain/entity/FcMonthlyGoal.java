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

import java.time.LocalDateTime;

/**
 * FC 사원의 월간 목표 — UNIQUE(사원, 월). 같은 월 재등록은 service upsert.
 * 소프트삭제 없음 (실사용 X). 실 달성치 카운트는 별도 도메인.
 */
@Entity
@Table(name = "FC_월간목표")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcMonthlyGoal {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "사원코드", nullable = false, length = 10)
    private String employeeCode;

    /** yyyyMM (예: "202605"). */
    @Column(name = "목표월도", nullable = false, length = 6)
    private String targetMonth;

    @Column(name = "목표수수료", nullable = false)
    private Long goalAmount;

    @Column(name = "목표계약건수", nullable = false)
    private Integer goalContracts;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    public static FcMonthlyGoal create(String employeeCode, String targetMonth,
                                       long goalAmount, int goalContracts) {
        FcMonthlyGoal g = new FcMonthlyGoal();
        g.employeeCode = employeeCode;
        g.targetMonth = targetMonth;
        g.goalAmount = goalAmount;
        g.goalContracts = goalContracts;
        LocalDateTime now = LocalDateTime.now();
        g.registeredAt = now;
        g.modifiedAt = now;
        return g;
    }

    public void update(long goalAmount, int goalContracts) {
        this.goalAmount = goalAmount;
        this.goalContracts = goalContracts;
        this.modifiedAt = LocalDateTime.now();
    }

    public boolean isOwnedBy(String employeeCode) {
        return this.employeeCode != null && this.employeeCode.equals(employeeCode);
    }
}
