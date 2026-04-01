package com.appdoggaebi.megaliferootback.board.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "BO_BOARD_00005")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class BoBOARD00005 {

    @Id
    @Column(name = "IDX")
    private Long idx;

    @Column(name = "ParentIDX")
    private Long parentIDX;

    @Column(name = "ParentSEQ")
    private Integer parentSEQ;

    @Column(name = "ParentLVL")
    private Integer parentLVL;

    @Column(name = "CATEGORY", length = 10)
    private String category;

    @Column(name = "USENOTICE")
    private Integer usenotice;

    @Column(name = "GSEQ")
    private Integer gseq;

    @Column(name = "NOTICEFROM", length = 8)
    private String noticefrom;

    @Column(name = "NOTICETO", length = 8)
    private String noticeto;

    @Column(name = "USEIMPORTANT")
    private Integer useimportant;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "TITLE", length = 100)
    private String title;

    @Column(name = "CONTENTS", columnDefinition = "text")
    private String contents;

    @Column(name = "READLEVEL", length = 200)
    private String readlevel;

    @Column(name = "ORGREAD", length = 300)
    private String orgread;

    @Column(name = "REPLYCOUNT")
    private Integer replycount;

    @Column(name = "READCOUNT")
    private Integer readcount;

    @Column(name = "FILECOUNT")
    private Integer filecount;

    @Column(name = "VOTE")
    private Integer vote;

    @Column(name = "DELYN")
    private Integer delyn;

    @Column(name = "MOVEGBN")
    private Integer movegbn;

    @Column(name = "SND_BOARDID", length = 100)
    private String sndBoardid;

    @Column(name = "ORG_BOARDID", length = 5)
    private String orgBoardid;

    @Column(name = "ORG_IDX")
    private Long orgIdx;

    @Column(name = "MOVIEURL", length = 200)
    private String movieurl;

    @Column(name = "FILEDOWNYN")
    private Integer filedownyn;

    @Column(name = "REP_DATE", length = 8)
    private String repDate;

    @Column(name = "REP_NOEMP", length = 10)
    private String repNoemp;

    @Column(name = "REP_COMMENT", columnDefinition = "text")
    private String repComment;

    @Column(name = "REP_STATUS", length = 5)
    private String repStatus;

    @Column(name = "IP_REG", length = 100)
    private String ipReg;

    @Column(name = "REGDATE")
    private LocalDateTime regdate;

    @Column(name = "IP_EDIT", length = 100)
    private String ipEdit;

    @Column(name = "EDITDATE")
    private LocalDateTime editdate;

    @Column(name = "EDIT_NO_EMP", length = 10)
    private String editNoEmp;

    @Column(name = "REQ_DATE")
    private LocalDateTime reqDate;

    @Column(name = "REQEND_DATE")
    private LocalDateTime reqendDate;

    @Column(name = "REQ_STATUS", length = 10)
    private String reqStatus;

    @Column(name = "REQ_MENU", length = 100)
    private String reqMenu;

    @Column(name = "REQ_DEVSAWON", length = 10)
    private String reqDevsawon;

    @Column(name = "FAQ", length = 1)
    private String faq;

}