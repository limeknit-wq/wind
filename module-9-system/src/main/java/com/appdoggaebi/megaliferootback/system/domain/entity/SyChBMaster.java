package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_채번마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyChBMaster.Id.class)
public class SyChBMaster {

    @jakarta.persistence.Id
    @Column(name = "업무구분", length = 50)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "년월", length = 4)
    private String colUnnamed;

    @Column(name = "번호", length = 20)
    private String number;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String Category;
        private String colUnnamed;
    }
}