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

@Entity
@Table(name = "RAW2_DB생명_환수추가")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DbLifeRefundChG.Id.class)
public class Raw2DbLifeRefundChG {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약월", length = 50)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "모집코드", length = 30)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @jakarta.persistence.Id
    @Column(name = "환수성적")
    private Long refund;

    @jakarta.persistence.Id
    @Column(name = "환수금")
    private Long refund2;

    @jakarta.persistence.Id
    @Column(name = "일시납환수")
    private Long refundAlt;

    @jakarta.persistence.Id
    @Column(name = "모집기존")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 50)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "환수코드", length = 30)
    private String refundCode;

    @jakarta.persistence.Id
    @Column(name = "판촉")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "성과")
    private Long performance;

    @jakarta.persistence.Id
    @Column(name = "제휴_효율_임차")
    private Long Rate;

    @jakarta.persistence.Id
    @Column(name = "합계")
    private Long total;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String contract;
        private String Code;
        private Long premium;
        private Integer installment;
        private Long refund;
        private Long refund2;
        private Long refundAlt;
        private Long colUnnamed;
        private String branchCode;
        private String refundCode;
        private Long colUnnamed2;
        private Long performance;
        private Long Rate;
        private Long total;
    }
}