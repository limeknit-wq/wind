package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "TempTableToKeep")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(TempTableToKeep.Id.class)
public class TempTableToKeep {

    @jakarta.persistence.Id
    @Column(name = "TempTable", length = 100)
    private String tempTable;

    @jakarta.persistence.Id
    @Column(name = "DateToDelete")
    private LocalDateTime dateToDelete;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String tempTable;
        private LocalDateTime dateToDelete;
    }
}