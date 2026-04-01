package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_일정관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyOJManagement.Id.class)
public class SyOJManagement {

    @jakarta.persistence.Id
    @Column(name = "사원번호", length = 10)
    private String employeeNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "등록구분")
    private Integer registrationCategory;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "시작시간", length = 4)
    private String colUnnamed;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "종료시간", length = 4)
    private String colUnnamed2;

    @Column(name = "일정제목", length = 80)
    private String Title;

    @Column(name = "일정내용", columnDefinition = "text")
    private String Content;

    @Column(name = "일정순서")
    private Integer SortOrder;

    @Column(name = "순서여부")
    private Integer sortOrderYn;

    @Column(name = "종일여부")
    private Integer Yn;

    @Column(name = "장소", length = 80)
    private String colUnnamed3;

    @Column(name = "색상", length = 10)
    private String colUnnamed4;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeNumber;
        private Long serialNumber;
    }
}