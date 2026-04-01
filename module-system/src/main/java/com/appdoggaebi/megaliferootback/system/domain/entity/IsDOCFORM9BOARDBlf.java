package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "IS_DOCFORM9_BOARD_BLF")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsDOCFORM9BOARDBlf.Id.class)
public class IsDOCFORM9BOARDBlf {

    @jakarta.persistence.Id
    @Column(name = "BLFSEQNO")
    private Long blfseqno;

    @jakarta.persistence.Id
    @Column(name = "NSEQNO")
    private Long nseqno;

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
        private Long blfseqno;
        private Long nseqno;
    }
}