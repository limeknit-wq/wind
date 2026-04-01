package com.appdoggaebi.megaliferootback.board.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BO_BOARD_IS_READ")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BoBOARDIsRead.Id.class)
public class BoBOARDIsRead {

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Long seq;

    @jakarta.persistence.Id
    @Column(name = "BOARD_ID", length = 5)
    private String boardId;

    @jakarta.persistence.Id
    @Column(name = "BOARD_IDX")
    private Long boardIdx;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "READ_DATE")
    private LocalDateTime readDate;

    @Column(name = "READ_COUNT")
    private Long readCount;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long seq;
        private String boardId;
        private Long boardIdx;
        private String noEmp;
    }
}