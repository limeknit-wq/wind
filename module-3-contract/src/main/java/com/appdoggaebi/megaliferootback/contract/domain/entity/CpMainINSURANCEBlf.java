package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "CP_MAIN_INSURANCE_BLF")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CpMainINSURANCEBlf.Id.class)
public class CpMainINSURANCEBlf {

    @jakarta.persistence.Id
    @Column(name = "CD_PRODUCT", length = 10)
    private String cdProduct;

    @jakarta.persistence.Id
    @Column(name = "BLFSEQNO")
    private Long blfseqno;

    @Column(name = "FILENM", length = 100)
    private String filenm;

    @Column(name = "FILESIZE")
    private Integer filesize;

    @Column(name = "BLFCON", columnDefinition = "varbinary(max)")
    private byte[] blfcon;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String cdProduct;
        private Long blfseqno;
    }
}