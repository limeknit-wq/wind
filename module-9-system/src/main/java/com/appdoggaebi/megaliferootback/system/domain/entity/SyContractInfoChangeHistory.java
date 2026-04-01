package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_계약정보변경이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyContractInfoChangeHistory.Id.class)
public class SyContractInfoChangeHistory {

    @jakarta.persistence.Id
    @Column(name = "변경년월", length = 6)
    private String change;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 30)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "원수사코드", length = 10)
    private String Code;

    @Column(name = "변경전_모집인사번", length = 10)
    private String change2;

    @Column(name = "변경전_모집인성명", length = 30)
    private String change_Name;

    @Column(name = "변경전_수금인사번", length = 10)
    private String change3;

    @Column(name = "변경전_수금인성명", length = 30)
    private String change_Name2;

    @Column(name = "변경전_계약관리사번", length = 10)
    private String change_ContractManagement;

    @Column(name = "변경전_계야관리성명", length = 30)
    private String change_ManagementName;

    @Column(name = "변경후_모집인사번", length = 10)
    private String change4;

    @Column(name = "변경후_모집인성명", length = 30)
    private String change_Name3;

    @Column(name = "변경후_수금인사번", length = 10)
    private String change5;

    @Column(name = "변경후_수금인성명", length = 30)
    private String change_Name4;

    @Column(name = "변경후_계약관리사번", length = 10)
    private String change_ContractManagement2;

    @Column(name = "변경후_계약관리성명", length = 30)
    private String change_ContractManagementName;

    @Column(name = "비고", length = 50)
    private String remarks;

    @Column(name = "등록자ID", length = 10)
    private String registrarID;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자ID", length = 10)
    private String modifierID;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String change;
        private String policyNumber;
        private Long serialNumber;
    }
}