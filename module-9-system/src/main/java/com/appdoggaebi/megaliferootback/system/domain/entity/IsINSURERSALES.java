package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_INSURER_SALES")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsINSURERSALES.Id.class)
public class IsINSURERSALES {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "AUTHORITY_ID", length = 15)
    private String authorityId;

    @Column(name = "STORE_NAME", length = 30)
    private String storeName;

    @Column(name = "MANAGER_NAME", length = 30)
    private String managerName;

    @Column(name = "MANAGER_HP", length = 15)
    private String managerHp;

    @Column(name = "MANAGER_NATE", length = 50)
    private String managerNate;

    @Column(name = "CHARGE_NAME", length = 30)
    private String chargeName;

    @Column(name = "CHARGE_HP", length = 15)
    private String chargeHp;

    @Column(name = "CHARGE_TEL", length = 15)
    private String chargeTel;

    @Column(name = "CHARGE_NATE", length = 50)
    private String chargeNate;

    @Column(name = "STORE_FAX", length = 15)
    private String storeFax;

    @Column(name = "STORE_POST", length = 6)
    private String storePost;

    @Column(name = "STORE_ADD1", length = 50)
    private String storeAdd1;

    @Column(name = "STORE_ADD2", length = 60)
    private String storeAdd2;

    @Column(name = "STORE_GUBUN", length = 10)
    private String storeGubun;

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
        private Long seqno;
        private String cdBranch;
        private String isrcorpcd;
    }
}