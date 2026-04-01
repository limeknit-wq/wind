package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "더조은_환수율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(DJORefundRate.Id.class)
public class DJORefundRate {

    @jakarta.persistence.Id
    @Column(name = "No", columnDefinition = "float")
    private Double no;

    @jakarta.persistence.Id
    @Column(name = "정산단위소속", length = 255)
    private String settlement;

    @jakarta.persistence.Id
    @Column(name = "타입설명", length = 255)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "보험사", length = 255)
    private String insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 255)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "필터", length = 255)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "K율개편년월")
    private LocalDateTime kRate;

    @jakarta.persistence.Id
    @Column(name = "1회", columnDefinition = "float")
    private Double col1;

    @jakarta.persistence.Id
    @Column(name = "2회", columnDefinition = "float")
    private Double col2;

    @jakarta.persistence.Id
    @Column(name = "3회", columnDefinition = "float")
    private Double col3;

    @jakarta.persistence.Id
    @Column(name = "4회", columnDefinition = "float")
    private Double col4;

    @jakarta.persistence.Id
    @Column(name = "5회", columnDefinition = "float")
    private Double col5;

    @jakarta.persistence.Id
    @Column(name = "6회", columnDefinition = "float")
    private Double col6;

    @jakarta.persistence.Id
    @Column(name = "7회", columnDefinition = "float")
    private Double col7;

    @jakarta.persistence.Id
    @Column(name = "8회", columnDefinition = "float")
    private Double col8;

    @jakarta.persistence.Id
    @Column(name = "9회", columnDefinition = "float")
    private Double col9;

    @jakarta.persistence.Id
    @Column(name = "10회", columnDefinition = "float")
    private Double col10;

    @jakarta.persistence.Id
    @Column(name = "11회", columnDefinition = "float")
    private Double col11;

    @jakarta.persistence.Id
    @Column(name = "12회", columnDefinition = "float")
    private Double col12;

    @jakarta.persistence.Id
    @Column(name = "13회", columnDefinition = "float")
    private Double col13;

    @jakarta.persistence.Id
    @Column(name = "14회", columnDefinition = "float")
    private Double col14;

    @jakarta.persistence.Id
    @Column(name = "15회", columnDefinition = "float")
    private Double col15;

    @jakarta.persistence.Id
    @Column(name = "16회", columnDefinition = "float")
    private Double col16;

    @jakarta.persistence.Id
    @Column(name = "17회", columnDefinition = "float")
    private Double col17;

    @jakarta.persistence.Id
    @Column(name = "18회", columnDefinition = "float")
    private Double col18;

    @jakarta.persistence.Id
    @Column(name = "19회", columnDefinition = "float")
    private Double col19;

    @jakarta.persistence.Id
    @Column(name = "20회", columnDefinition = "float")
    private Double col20;

    @jakarta.persistence.Id
    @Column(name = "21회", columnDefinition = "float")
    private Double col21;

    @jakarta.persistence.Id
    @Column(name = "22회", columnDefinition = "float")
    private Double col22;

    @jakarta.persistence.Id
    @Column(name = "23회", columnDefinition = "float")
    private Double col23;

    @jakarta.persistence.Id
    @Column(name = "24회", columnDefinition = "float")
    private Double col24;

    @jakarta.persistence.Id
    @Column(name = "25회", columnDefinition = "float")
    private Double col25;

    @jakarta.persistence.Id
    @Column(name = "26회", columnDefinition = "float")
    private Double col26;

    @jakarta.persistence.Id
    @Column(name = "27회", columnDefinition = "float")
    private Double col27;

    @jakarta.persistence.Id
    @Column(name = "28회", columnDefinition = "float")
    private Double col28;

    @jakarta.persistence.Id
    @Column(name = "29회", columnDefinition = "float")
    private Double col29;

    @jakarta.persistence.Id
    @Column(name = "30회", columnDefinition = "float")
    private Double col30;

    @jakarta.persistence.Id
    @Column(name = "31회", columnDefinition = "float")
    private Double col31;

    @jakarta.persistence.Id
    @Column(name = "32회", columnDefinition = "float")
    private Double col32;

    @jakarta.persistence.Id
    @Column(name = "33회", columnDefinition = "float")
    private Double col33;

    @jakarta.persistence.Id
    @Column(name = "34회", columnDefinition = "float")
    private Double col34;

    @jakarta.persistence.Id
    @Column(name = "35회", columnDefinition = "float")
    private Double col35;

    @jakarta.persistence.Id
    @Column(name = "36회", columnDefinition = "float")
    private Double col36;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Double no;
        private String settlement;
        private String Name;
        private String insuranceCompany;
        private String insuranceType;
        private String colUnnamed;
        private LocalDateTime kRate;
        private Double col1;
        private Double col2;
        private Double col3;
        private Double col4;
        private Double col5;
        private Double col6;
        private Double col7;
        private Double col8;
        private Double col9;
        private Double col10;
        private Double col11;
        private Double col12;
        private Double col13;
        private Double col14;
        private Double col15;
        private Double col16;
        private Double col17;
        private Double col18;
        private Double col19;
        private Double col20;
        private Double col21;
        private Double col22;
        private Double col23;
        private Double col24;
        private Double col25;
        private Double col26;
        private Double col27;
        private Double col28;
        private Double col29;
        private Double col30;
        private Double col31;
        private Double col32;
        private Double col33;
        private Double col34;
        private Double col35;
        private Double col36;
    }
}