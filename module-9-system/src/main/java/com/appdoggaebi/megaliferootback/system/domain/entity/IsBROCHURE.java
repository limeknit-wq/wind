package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_BROCHURE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsBROCHURE.Id.class)
public class IsBROCHURE {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "REQ_NO_EMP", length = 10)
    private String reqNoEmp;

    @jakarta.persistence.Id
    @Column(name = "CD_BROCHURE", length = 10)
    private String cdBrochure;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "DT_REQUEST", length = 8)
    private String dtRequest;

    @Column(name = "NO_REQUEST", length = 10)
    private String noRequest;

    @Column(name = "DT_SUBMIT", length = 8)
    private String dtSubmit;

    @Column(name = "DT_DELIVERY", length = 8)
    private String dtDelivery;

    @Column(name = "NO_DELIVERY", length = 10)
    private String noDelivery;

    @Column(name = "DT_RECEIVE", length = 8)
    private String dtReceive;

    @Column(name = "DT_ACCYYMM", length = 6)
    private String dtAccyymm;

    @Column(name = "MEMO", length = 255)
    private String memo;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String accyymm;
        private String cdCompany;
        private String reqNoEmp;
        private String cdBrochure;
        private Long seqno;
    }
}