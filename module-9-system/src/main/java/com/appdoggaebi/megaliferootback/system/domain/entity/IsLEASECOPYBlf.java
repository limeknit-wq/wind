package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "IS_LEASECOPY_BLF")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsLEASECOPYBlf.Id.class)
public class IsLEASECOPYBlf {

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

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
        private String cdCompany;
        private Long blfseqno;
    }
}