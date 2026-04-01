package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "SY_신구메뉴매칭")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SySGMNMCh.Id.class)
public class SySGMNMCh {

    @jakarta.persistence.Id
    @Column(name = "신시스템_메뉴아이디", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "신시스템_메뉴명", length = 200)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "구시스템_메뉴아이디", length = 25)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "구시스템_메뉴명", length = 200)
    private String Name2;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 10)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "비고", length = 50)
    private String remarks;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private String Name;
        private String colUnnamed2;
        private String Name2;
        private String category;
        private String remarks;
    }
}