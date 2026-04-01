package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "엑셀데이터검증")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OSDOTGJ.Id.class)
public class OSDOTGJ {

    @jakarta.persistence.Id
    @Column(name = "작업일자", length = 10)
    private String workDate;

    @jakarta.persistence.Id
    @Column(name = "프로그램명", length = 100)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "검증항목1", length = 50)
    private String Item1;

    @jakarta.persistence.Id
    @Column(name = "검증항목2", length = 50)
    private String Item2;

    @jakarta.persistence.Id
    @Column(name = "검증항목3", length = 50)
    private String Item3;

    @jakarta.persistence.Id
    @Column(name = "검증항목4", length = 50)
    private String Item4;

    @jakarta.persistence.Id
    @Column(name = "검증항목5", length = 50)
    private String Item5;

    @jakarta.persistence.Id
    @Column(name = "검증항목6", length = 50)
    private String Item6;

    @jakarta.persistence.Id
    @Column(name = "검증항목7", length = 50)
    private String Item7;

    @jakarta.persistence.Id
    @Column(name = "검증항목8", length = 50)
    private String Item8;

    @jakarta.persistence.Id
    @Column(name = "검증항목9", length = 50)
    private String Item9;

    @jakarta.persistence.Id
    @Column(name = "검증항목10", length = 50)
    private String Item10;

    @jakarta.persistence.Id
    @Column(name = "입력항목1", length = 200)
    private String Item12;

    @jakarta.persistence.Id
    @Column(name = "입력항목2", length = 200)
    private String Item22;

    @jakarta.persistence.Id
    @Column(name = "입력항목3", length = 200)
    private String Item32;

    @jakarta.persistence.Id
    @Column(name = "입력항목4", length = 200)
    private String Item42;

    @jakarta.persistence.Id
    @Column(name = "입력항목5", length = 200)
    private String Item52;

    @jakarta.persistence.Id
    @Column(name = "입력항목6", length = 200)
    private String Item62;

    @jakarta.persistence.Id
    @Column(name = "입력항목7", length = 200)
    private String Item72;

    @jakarta.persistence.Id
    @Column(name = "입력항목8", length = 200)
    private String Item82;

    @jakarta.persistence.Id
    @Column(name = "입력항목9", length = 200)
    private String Item92;

    @jakarta.persistence.Id
    @Column(name = "입력항목10", length = 200)
    private String Item102;

    @jakarta.persistence.Id
    @Column(name = "입력항목11", length = 200)
    private String Item11;

    @jakarta.persistence.Id
    @Column(name = "입력항목12", length = 200)
    private String Item122;

    @jakarta.persistence.Id
    @Column(name = "입력항목13", length = 200)
    private String Item13;

    @jakarta.persistence.Id
    @Column(name = "입력항목14", length = 200)
    private String Item14;

    @jakarta.persistence.Id
    @Column(name = "입력항목15", length = 200)
    private String Item15;

    @jakarta.persistence.Id
    @Column(name = "입력항목16", length = 200)
    private String Item16;

    @jakarta.persistence.Id
    @Column(name = "입력항목17", length = 200)
    private String Item17;

    @jakarta.persistence.Id
    @Column(name = "입력항목18", length = 200)
    private String Item18;

    @jakarta.persistence.Id
    @Column(name = "입력항목19", length = 200)
    private String Item19;

    @jakarta.persistence.Id
    @Column(name = "입력항목20", length = 200)
    private String Item20;

    @jakarta.persistence.Id
    @Column(name = "입력항목21", length = 200)
    private String Item21;

    @jakarta.persistence.Id
    @Column(name = "입력항목22", length = 200)
    private String Item222;

    @jakarta.persistence.Id
    @Column(name = "입력항목23", length = 200)
    private String Item23;

    @jakarta.persistence.Id
    @Column(name = "입력항목24", length = 200)
    private String Item24;

    @jakarta.persistence.Id
    @Column(name = "입력항목25", length = 200)
    private String Item25;

    @jakarta.persistence.Id
    @Column(name = "입력항목26", length = 200)
    private String Item26;

    @jakarta.persistence.Id
    @Column(name = "입력항목27", length = 200)
    private String Item27;

    @jakarta.persistence.Id
    @Column(name = "입력항목28", length = 200)
    private String Item28;

    @jakarta.persistence.Id
    @Column(name = "입력항목29", length = 200)
    private String Item29;

    @jakarta.persistence.Id
    @Column(name = "입력항목30", length = 200)
    private String Item30;

    @jakarta.persistence.Id
    @Column(name = "입력항목31", length = 200)
    private String Item31;

    @jakarta.persistence.Id
    @Column(name = "입력항목32", length = 200)
    private String Item322;

    @jakarta.persistence.Id
    @Column(name = "입력항목33", length = 200)
    private String Item33;

    @jakarta.persistence.Id
    @Column(name = "입력항목34", length = 200)
    private String Item34;

    @jakarta.persistence.Id
    @Column(name = "입력항목35", length = 200)
    private String Item35;

    @jakarta.persistence.Id
    @Column(name = "입력항목36", length = 200)
    private String Item36;

    @jakarta.persistence.Id
    @Column(name = "입력항목37", length = 200)
    private String Item37;

    @jakarta.persistence.Id
    @Column(name = "입력항목38", length = 200)
    private String Item38;

    @jakarta.persistence.Id
    @Column(name = "입력항목39", length = 200)
    private String Item39;

    @jakarta.persistence.Id
    @Column(name = "입력항목40", length = 200)
    private String Item40;

    @jakarta.persistence.Id
    @Column(name = "입력항목41", length = 200)
    private String Item41;

    @jakarta.persistence.Id
    @Column(name = "입력항목42", length = 200)
    private String Item422;

    @jakarta.persistence.Id
    @Column(name = "입력항목43", length = 200)
    private String Item43;

    @jakarta.persistence.Id
    @Column(name = "입력항목44", length = 200)
    private String Item44;

    @jakarta.persistence.Id
    @Column(name = "입력항목45", length = 200)
    private String Item45;

    @jakarta.persistence.Id
    @Column(name = "입력항목46", length = 200)
    private String Item46;

    @jakarta.persistence.Id
    @Column(name = "입력항목47", length = 200)
    private String Item47;

    @jakarta.persistence.Id
    @Column(name = "입력항목48", length = 200)
    private String Item48;

    @jakarta.persistence.Id
    @Column(name = "입력항목49", length = 200)
    private String Item49;

    @jakarta.persistence.Id
    @Column(name = "입력항목50", length = 200)
    private String Item50;

    @jakarta.persistence.Id
    @Column(name = "등록자", length = 15)
    private String registrar;

    @jakarta.persistence.Id
    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String workDate;
        private String Name;
        private String Item1;
        private String Item2;
        private String Item3;
        private String Item4;
        private String Item5;
        private String Item6;
        private String Item7;
        private String Item8;
        private String Item9;
        private String Item10;
        private String Item12;
        private String Item22;
        private String Item32;
        private String Item42;
        private String Item52;
        private String Item62;
        private String Item72;
        private String Item82;
        private String Item92;
        private String Item102;
        private String Item11;
        private String Item122;
        private String Item13;
        private String Item14;
        private String Item15;
        private String Item16;
        private String Item17;
        private String Item18;
        private String Item19;
        private String Item20;
        private String Item21;
        private String Item222;
        private String Item23;
        private String Item24;
        private String Item25;
        private String Item26;
        private String Item27;
        private String Item28;
        private String Item29;
        private String Item30;
        private String Item31;
        private String Item322;
        private String Item33;
        private String Item34;
        private String Item35;
        private String Item36;
        private String Item37;
        private String Item38;
        private String Item39;
        private String Item40;
        private String Item41;
        private String Item422;
        private String Item43;
        private String Item44;
        private String Item45;
        private String Item46;
        private String Item47;
        private String Item48;
        private String Item49;
        private String Item50;
        private String registrar;
        private LocalDateTime systemDate;
    }
}