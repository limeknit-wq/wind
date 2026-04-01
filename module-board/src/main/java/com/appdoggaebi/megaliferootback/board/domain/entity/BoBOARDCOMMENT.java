package com.appdoggaebi.megaliferootback.board.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "BO_BOARD_COMMENT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class BoBOARDCOMMENT {

    @Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "BOARD_ID", length = 5)
    private String boardId;

    @Column(name = "IDX")
    private Long idx;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "IP_REG", length = 100)
    private String ipReg;

    @Column(name = "REGDATE")
    private LocalDateTime regdate;

    @Column(name = "COMMENT", columnDefinition = "text")
    private String comment;

}