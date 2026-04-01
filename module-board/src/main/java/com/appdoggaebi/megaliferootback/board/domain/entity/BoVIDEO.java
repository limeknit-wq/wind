package com.appdoggaebi.megaliferootback.board.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "BO_VIDEO")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BoVIDEO.Id.class)
public class BoVIDEO {

    @jakarta.persistence.Id
    @Column(name = "VID")
    private Long vid;

    @jakarta.persistence.Id
    @Column(name = "IDX")
    private Long idx;

    @jakarta.persistence.Id
    @Column(name = "BOARDNAME", length = 50)
    private String boardname;

    @Column(name = "URL", columnDefinition = "text")
    private String url;

    @Column(name = "TITLE", columnDefinition = "text")
    private String title;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long vid;
        private Long idx;
        private String boardname;
    }
}