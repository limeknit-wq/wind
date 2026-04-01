package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "IS_CONGRATULATIONSCONDOLENCESBLF")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsCONGRATULATIONSCONDOLENCESBLF.Id.class)
public class IsCONGRATULATIONSCONDOLENCESBLF {

    @jakarta.persistence.Id
    @Column(name = "NSEQNO")
    private Long nseqno;

    @jakarta.persistence.Id
    @Column(name = "BLFSEQNO")
    private Integer blfseqno;

    @Column(name = "FILENM", length = 100)
    private String filenm;

    @Column(name = "FILESIZE")
    private Integer filesize;

    @Column(name = "BLFCON", columnDefinition = "varbinary(max)")
    private byte[] blfcon;

    @Column(name = "FILEPATH", length = 500)
    private String filepath;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long nseqno;
        private Integer blfseqno;
    }
}