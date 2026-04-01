package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "TEST_DATA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(TestData.Id.class)
public class TestData {

    @jakarta.persistence.Id
    @Column(name = "snd_board", length = 100)
    private String sndBoard;

    @jakarta.persistence.Id
    @Column(name = "old_snd_board", length = 100)
    private String oldSndBoard;

    @jakarta.persistence.Id
    @Column(name = "regdate")
    private LocalDateTime regdate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String sndBoard;
        private String oldSndBoard;
        private LocalDateTime regdate;
    }
}