package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "ET_DOCUMENT_CODE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EtDOCUMENTCode.Id.class)
public class EtDOCUMENTCode {

    @jakarta.persistence.Id
    @Column(name = "CD_DOC1", length = 10)
    private String cdDoc1;

    @jakarta.persistence.Id
    @Column(name = "CD_DOC2", length = 10)
    private String cdDoc2;

    @jakarta.persistence.Id
    @Column(name = "CD_DOC3", length = 10)
    private String cdDoc3;

    @Column(name = "NM_DOC1", length = 100)
    private String nmDoc1;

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
        private String cdDoc1;
        private String cdDoc2;
        private String cdDoc3;
    }
}