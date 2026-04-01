package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "IS_FP_ACCOUNT_CHANGE_FILE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class IsFpACCOUNTCHANGEFile {

    @Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "IDX")
    private Long idx;

    @Column(name = "FILE_NAME", length = 200)
    private String fileName;

    @Column(name = "FILE_URL", length = 200)
    private String fileUrl;

    @Column(name = "FILE_SIZE")
    private Integer fileSize;

    @Column(name = "BINFILE", columnDefinition = "varbinary(max)")
    private byte[] binfile;

    @Column(name = "REG_DATE")
    private LocalDateTime regDate;

}