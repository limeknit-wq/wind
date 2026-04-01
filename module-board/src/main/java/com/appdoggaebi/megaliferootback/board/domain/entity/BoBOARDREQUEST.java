package com.appdoggaebi.megaliferootback.board.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BO_BOARD_REQUEST")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BoBOARDREQUEST.Id.class)
public class BoBOARDREQUEST {

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Long seq;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "BOARD_ID", length = 5)
    private String boardId;

    @jakarta.persistence.Id
    @Column(name = "IDX")
    private Long idx;

    @Column(name = "CONTENTS", columnDefinition = "text")
    private String contents;

    @Column(name = "STATUS", length = 10)
    private String status;

    @Column(name = "DATETIME")
    private LocalDateTime datetime;

    @Column(name = "NM_KORNAME", length = 50)
    private String nmKorname;

    @Column(name = "EDITTIME")
    private LocalDateTime edittime;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long seq;
        private String noEmp;
        private String boardId;
        private Long idx;
    }
}