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
@Table(name = "CR_CONTRACT_HISTORY")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CrCONTRACTHISTORY.Id.class)
public class CrCONTRACTHISTORY {

    @jakarta.persistence.Id
    @Column(name = "MODIFY_YYMM", length = 6)
    private String modifyYymm;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "BF_NO_EMP_M", length = 10)
    private String bfNoEmpM;

    @Column(name = "BF_NM_KORNAME_M", length = 30)
    private String bfNmKornameM;

    @Column(name = "BF_NO_EMP_S", length = 10)
    private String bfNoEmpS;

    @Column(name = "BF_NM_KORNAME_S", length = 30)
    private String bfNmKornameS;

    @Column(name = "BF_NO_EMP_O", length = 10)
    private String bfNoEmpO;

    @Column(name = "BF_NM_KORNAME_O", length = 30)
    private String bfNmKornameO;

    @Column(name = "AF_NO_EMP_M", length = 10)
    private String afNoEmpM;

    @Column(name = "AF_NM_KORNAME_M", length = 30)
    private String afNmKornameM;

    @Column(name = "AF_NO_EMP_S", length = 10)
    private String afNoEmpS;

    @Column(name = "AF_NM_KORNAME_S", length = 30)
    private String afNmKornameS;

    @Column(name = "AF_NO_EMP_O", length = 10)
    private String afNoEmpO;

    @Column(name = "AF_NM_KORNAME_O", length = 30)
    private String afNmKornameO;

    @Column(name = "MODIFY_MEMO", length = 50)
    private String modifyMemo;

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
        private String modifyYymm;
        private String contactno;
        private Long seqno;
    }
}