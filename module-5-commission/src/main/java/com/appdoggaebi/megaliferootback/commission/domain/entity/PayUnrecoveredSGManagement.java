package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_미환수_사건관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayUnrecoveredSGManagement.Id.class)
public class PayUnrecoveredSGManagement {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "사건구분", length = 3)
    private String Category;

    @Column(name = "의뢰일", length = 8)
    private String colUnnamed;

    @Column(name = "법원접수일", length = 8)
    private String colUnnamed2;

    @Column(name = "회차", length = 3)
    private String installment;

    @Column(name = "심급", length = 15)
    private String colUnnamed3;

    @Column(name = "관할법원", length = 80)
    private String colUnnamed4;

    @Column(name = "사건번호", length = 100)
    private String caseNumber;

    @Column(name = "사건명", length = 100)
    private String Name;

    @Column(name = "청구금액")
    private Long claimAmount;

    @Column(name = "피고", length = 50)
    private String colUnnamed5;

    @Column(name = "판결결과", length = 50)
    private String Result;

    @Column(name = "조정결과", length = 50)
    private String Result2;

    @Column(name = "확정일", length = 8)
    private String colUnnamed6;

    @Column(name = "시효마감일", length = 8)
    private String Closing;

    @Column(name = "소취하일", length = 8)
    private String colUnnamed7;

    @Column(name = "취하이유", length = 500)
    private String colUnnamed8;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private Long serialNumber;
    }
}