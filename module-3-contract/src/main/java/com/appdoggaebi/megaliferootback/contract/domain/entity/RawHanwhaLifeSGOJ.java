package com.appdoggaebi.megaliferootback.contract.domain.entity;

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
@Table(name = "RAW_한화생명_수금업적")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawHanwhaLifeSGOJ.Id.class)
public class RawHanwhaLifeSGOJ {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "계약관리자", length = 10)
    private String contractManager;

    @Column(name = "모집사원코드_검증", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "모집사원명_검증", length = 40)
    private String recruitEmployeeName;

    @Column(name = "모집사원점포코드_검증", length = 10)
    private String recruitEmployeeStoreCode;

    @Column(name = "모집사원점포명_검증", length = 100)
    private String recruitEmployeeStoreName;

    @Column(name = "수금사원코드_검증", length = 10)
    private String collectionEmployeeCode;

    @Column(name = "수금사원명_검증", length = 40)
    private String collectionEmployeeName;

    @Column(name = "수금사원점포코드_검증", length = 10)
    private String collectionEmployeeStoreCode;

    @Column(name = "수금사원점포명_검증", length = 100)
    private String collectionEmployeeStoreName;

    @Column(name = "계약구분정보", length = 20)
    private String contractTypeInfo;

    @Column(name = "계약상세정보", length = 100)
    private String contractDetailInfo;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "기간명", length = 30)
    private String Name;

    @Column(name = "기간코드", length = 20)
    private String Code;

    @Column(name = "모집FP명", length = 20)
    private String FPName;

    @Column(name = "모집FP고유번호", length = 20)
    private String FPUniqueNumber;

    @Column(name = "수금FP명", length = 20)
    private String FPName2;

    @Column(name = "수금FP고유번호", length = 20)
    private String FPUniqueNumber2;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "회차", length = 10)
    private String installment;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "LAST_RECP_DATE", length = 10)
    private String lastRecpDate;

    @Column(name = "최종납월", length = 10)
    private String colUnnamed;

    @Column(name = "LAST_PAYM_CNT", length = 10)
    private String lastPaymCnt;

    @Column(name = "PAYM_CYCL_CODE", length = 10)
    private String paymCyclCode;

    @Column(name = "COLL_METD_CODE", length = 10)
    private String collMetdCode;

    @Column(name = "PAYM_STAT_CODE", length = 10)
    private String paymStatCode;

    @Column(name = "EXTN_DATE", length = 10)
    private String extnDate;

    @Column(name = "보험료1")
    private Long premium1;

    @Column(name = "보험료2")
    private Long premium2;

    @Column(name = "FSTI_CVMF")
    private Long fstiCvmf;

    @Column(name = "T13_CVMF")
    private Long t13Cvmf;

    @Column(name = "T25_CVMF")
    private Long t25Cvmf;

    @Column(name = "총환산월초")
    private Long totalConvertedMonthStart;

    @Column(name = "NC_AFYC")
    private Long ncAfyc;

    @Column(name = "ALLW_AMT")
    private Long allwAmt;

    @Column(name = "FYC")
    private Long fyc;

    @Column(name = "RC2")
    private Long rc2;

    @Column(name = "GOOD_CLSF_CODE", length = 20)
    private String goodClsfCode;

    @Column(name = "PPAY_POSS_YN", length = 10)
    private String ppayPossYn;

    @Column(name = "PPAY_MNTH_CNT", length = 10)
    private String ppayMnthCnt;

    @Column(name = "계약자명", length = 10)
    private String contractorName;

    @Column(name = "LAST_PAYM_ORDR", length = 10)
    private String lastPaymOrdr;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String storeCode;
        private Long serialNumber;
    }
}