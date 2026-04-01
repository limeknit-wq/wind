package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_BGNTWEEKLYREPORT_FILE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyBGNTWEEKLYREPORTFile {

    @Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "BGNT_SEQ")
    private Long bgntSeq;

    @Column(name = "BGNT_GBN")
    private Integer bgntGbn;

    @Column(name = "FILE_NAME", length = 200)
    private String fileName;

    @Column(name = "FILE_URL", length = 200)
    private String fileUrl;

    @Column(name = "FILE_SIZE")
    private Integer fileSize;

    @Column(name = "BINFILE", columnDefinition = "varbinary(max)")
    private byte[] binfile;

    @Column(name = "REGDATE")
    private LocalDateTime regdate;

}