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
@Table(name = "수수료마감")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionClosing.Id.class)
public class CommissionClosing {

    @jakarta.persistence.Id
    @Column(name = "업적월", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "팀코드", length = 10)
    private String teamCode;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "파트마감", length = 10)
    private String Closing;

    @Column(name = "지사마감", length = 10)
    private String branchCodeClosing;

    @Column(name = "본사마감", length = 10)
    private String Closing2;

    @Column(name = "송금마감", length = 10)
    private String Closing3;

    @Column(name = "사업소득마감", length = 10)
    private String businessClosing;

    @Column(name = "지사마감수정자", length = 15)
    private String branchCodeClosingModifier;

    @Column(name = "지사마감수정일자")
    private LocalDateTime branchCodeClosingModifyDate;

    @Column(name = "본사마감수정자", length = 15)
    private String ClosingModifier;

    @Column(name = "본사마감수정일자")
    private LocalDateTime ClosingModifyDate;

    @Column(name = "송금마감등록자", length = 10)
    private String ClosingRegistrar;

    @Column(name = "송금마감등록일자")
    private LocalDateTime ClosingRegisterDate;

    @Column(name = "송금마감수정자", length = 10)
    private String ClosingModifier2;

    @Column(name = "송금마감수정일자")
    private LocalDateTime ClosingModifyDate2;

    @Column(name = "사업소득마감수정자", length = 10)
    private String businessClosingModifier;

    @Column(name = "사업소득마감수정일자")
    private LocalDateTime businessClosingModifyDate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private String headquartersCode;
        private String branchCode;
        private String subBranchCode;
        private String teamCode;
        private String storeCode;
    }
}