package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_BRANCH_ACCITEM")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiBRANCHACCITEM.Id.class)
public class FiBRANCHACCITEM {

    @jakarta.persistence.Id
    @Column(name = "CD_BLGDEPT", length = 10)
    private String cdBlgdept;

    @jakarta.persistence.Id
    @Column(name = "CD_ACCITEM", length = 10)
    private String cdAccitem;

    @Column(name = "NM_ACCITEM", length = 50)
    private String nmAccitem;

    @Column(name = "ETC_BIGO", length = 50)
    private String etcBigo;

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
        private String cdBlgdept;
        private String cdAccitem;
    }
}