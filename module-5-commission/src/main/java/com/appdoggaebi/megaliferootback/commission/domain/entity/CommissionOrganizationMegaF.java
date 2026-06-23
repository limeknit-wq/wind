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
@Table(name = "수수료조직_메가에프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionOrganizationMegaF.Id.class)
public class CommissionOrganizationMegaF {

    @jakarta.persistence.Id
    @Column(name = "마감월", length = 6)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 10)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 10)
    private String endDate;

    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "생보관리자코드1", length = 20)
    private String ManagerCode1;

    @Column(name = "생보관리자코드2", length = 20)
    private String ManagerCode2;

    @Column(name = "생보관리자코드3", length = 20)
    private String ManagerCode3;

    @Column(name = "생보관리자코드4", length = 20)
    private String ManagerCode4;

    @Column(name = "생보관리자코드5", length = 20)
    private String ManagerCode5;

    @Column(name = "생보관리자코드6", length = 20)
    private String ManagerCode6;

    @Column(name = "생보관리자코드7", length = 20)
    private String ManagerCode7;

    @Column(name = "손보관리자코드1", length = 20)
    private String ManagerCode12;

    @Column(name = "손보관리자코드2", length = 20)
    private String ManagerCode22;

    @Column(name = "손보관리자코드3", length = 20)
    private String ManagerCode32;

    @Column(name = "손보관리자코드4", length = 20)
    private String ManagerCode42;

    @Column(name = "손보관리자코드5", length = 20)
    private String ManagerCode52;

    @Column(name = "손보관리자코드6", length = 20)
    private String ManagerCode62;

    @Column(name = "손보관리자코드7", length = 20)
    private String ManagerCode72;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록사원코드", length = 15)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 15)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closing;
        private String employeeCode;
        private String startDate;
        private String endDate;
    }
}