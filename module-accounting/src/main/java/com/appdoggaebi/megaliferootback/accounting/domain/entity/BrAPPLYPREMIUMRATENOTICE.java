package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_APPLY_PREMIUMRATE_NOTICE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrAPPLYPREMIUMRATENOTICE.Id.class)
public class BrAPPLYPREMIUMRATENOTICE {

    @jakarta.persistence.Id
    @Column(name = "NSEQNO")
    private Long nseqno;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @Column(name = "CON_TITLE", length = 100)
    private String conTitle;

    @Column(name = "CON_HTML", columnDefinition = "nvarchar(max)")
    private String conHtml;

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
        private Long nseqno;
        private String isrcorpcd;
        private String accyymm;
    }
}