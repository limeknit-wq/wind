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
@Table(name = "FAV5_PREMIUM_PERSON_TOTAL")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5PREMIUMPERSONTOTAL.Id.class)
public class Fav5PREMIUMPERSONTOTAL {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "PAY_TOTAL")
    private Long payTotal;

    @Column(name = "ADD_TOTAL")
    private Long addTotal;

    @Column(name = "ASSESSMENT")
    private Long assessment;

    @Column(name = "TAX_AMOUNT")
    private Long taxAmount;

    @Column(name = "FREE_TOTAL")
    private Long freeTotal;

    @Column(name = "FORWARD_AMOUNT")
    private Long forwardAmount;

    @Column(name = "REALPAY_AMOUNT")
    private Long realpayAmount;

    @Column(name = "SENTENCE", length = 500)
    private String sentence;

    @Column(name = "BIGODESC", length = 100)
    private String bigodesc;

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
        private String cdBranch;
        private String noEmp;
    }
}