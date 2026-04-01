package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "IS_DOCFORM9_BOARD")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class IsDOCFORM9BOARD {

    @Id
    @Column(name = "NSEQNO")
    private Long nseqno;

    @Column(name = "PARENTNO")
    private Long parentno;

    @Column(name = "REPLYLVL")
    private Integer replylvl;

    @Column(name = "REPLYORD")
    private Integer replyord;

    @Column(name = "TITLE_NAME", length = 100)
    private String titleName;

    @Column(name = "REG_NAME", length = 30)
    private String regName;

    @Column(name = "EMAIL_ADD", length = 50)
    private String emailAdd;

    @Column(name = "VISIT_CNT")
    private Integer visitCnt;

    @Column(name = "CONTENTS", columnDefinition = "nvarchar(max)")
    private String contents;

    @Column(name = "FILE_CNT")
    private Integer fileCnt;

    @Column(name = "PW_USER", length = 20)
    private String pwUser;

    @Column(name = "FIX_YN", length = 1)
    private String fixYn;

    @Column(name = "IMPORT_YN", length = 1)
    private String importYn;

    @Column(name = "DEL_YN", length = 1)
    private String delYn;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}