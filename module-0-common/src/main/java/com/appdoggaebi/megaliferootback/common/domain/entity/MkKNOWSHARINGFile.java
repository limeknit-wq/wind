package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "MK_KNOWSHARING_FILE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(MkKNOWSHARINGFile.Id.class)
public class MkKNOWSHARINGFile {

    @jakarta.persistence.Id
    @Column(name = "C_SEQ_NO")
    private Integer cSeqNo;

    @jakarta.persistence.Id
    @Column(name = "C_REL_SEQ_NO")
    private Long cRelSeqNo;

    @Column(name = "C_CONTENTS", columnDefinition = "varbinary(max)")
    private byte[] cContents;

    @Column(name = "C_FILE_NM", length = 100)
    private String cFileNm;

    @Column(name = "C_FILE_SIZE")
    private Integer cFileSize;

    @Column(name = "C_FILE_PATH", length = 500)
    private String cFilePath;

    @Column(name = "C_YN_DEL", length = 1)
    private String cYnDel;

    @Column(name = "C_REG_USER_ID", length = 10)
    private String cRegUserId;

    @Column(name = "C_REG_DT")
    private LocalDateTime cRegDt;

    @Column(name = "C_MOD_USER_ID", length = 10)
    private String cModUserId;

    @Column(name = "C_MOD_DT")
    private LocalDateTime cModDt;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer cSeqNo;
        private Long cRelSeqNo;
    }
}