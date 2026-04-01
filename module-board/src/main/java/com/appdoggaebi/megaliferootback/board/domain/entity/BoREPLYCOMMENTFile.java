package com.appdoggaebi.megaliferootback.board.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "BO_REPLY_COMMENT_FILE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class BoREPLYCOMMENTFile {

    @Id
    @Column(name = "REPLY_SEQ")
    private Long replySeq;

    @Column(name = "SEQ")
    private Long seq;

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

    @Column(name = "IDX")
    private Long idx;

    @Column(name = "BOARD_ID", columnDefinition = "nvarchar(max)")
    private String boardId;

    @Column(name = "FileSize_Byte", columnDefinition = "float")
    private Double filesizeByte;

    @Column(name = "FileIco", columnDefinition = "nvarchar(max)")
    private String fileIco;

    @Column(name = "FileSizeGbn", columnDefinition = "nvarchar(max)")
    private String fileSizeGbn;

    @Column(name = "CHK")
    private Integer chk;

}