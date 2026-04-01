package com.appdoggaebi.megaliferootback.board.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "BO_REPLY_COMMENT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class BoREPLYCOMMENT {

    @Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "BOARD_ID", length = 5)
    private String boardId;

    @Column(name = "IDX")
    private Long idx;

    @Column(name = "grpNum")
    private Long grpNum;

    @Column(name = "grpDepth")
    private Long grpDepth;

    @Column(name = "grpOrdNo")
    private Integer grpOrdNo;

    @Column(name = "grpParent")
    private Long grpParent;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "COMMENT", columnDefinition = "text")
    private String comment;

    @Column(name = "Regdate")
    private LocalDateTime regdate;

    @Column(name = "Editdate")
    private LocalDateTime editdate;

    @Column(name = "NM_KORNAME", length = 20)
    private String nmKorname;

    @Column(name = "DEL_YN")
    private Integer delYn;

}