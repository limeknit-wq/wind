package com.appdoggaebi.megaliferootback.board.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "BO_BOARD_HIS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class BoBOARDHis {

    @Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "BOARD_ID", length = 5)
    private String boardId;

    @Column(name = "IDX")
    private Long idx;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "READDATE")
    private LocalDateTime readdate;

}