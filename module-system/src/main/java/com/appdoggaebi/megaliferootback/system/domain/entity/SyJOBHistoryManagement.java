package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_JOB_이력관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyJOBHistoryManagement.Id.class)
public class SyJOBHistoryManagement {

    @jakarta.persistence.Id
    @Column(name = "프로시저명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "처리빈도", length = 10)
    private String processing;

    @jakarta.persistence.Id
    @Column(name = "처리내용", length = 100)
    private String processingContent;

    @jakarta.persistence.Id
    @Column(name = "처리구분", length = 1)
    private String processingCategory;

    @jakarta.persistence.Id
    @Column(name = "처리시간")
    private LocalDateTime processing2;

    @jakarta.persistence.Id
    @Column(name = "처리메시지", length = 100)
    private String processing3;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String Name;
        private String processing;
        private String processingContent;
        private String processingCategory;
        private LocalDateTime processing2;
        private String processing3;
    }
}