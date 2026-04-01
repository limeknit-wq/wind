package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "메인이미지관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class MOOMJManagement {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "제목", length = 200)
    private String title;

    @Column(name = "순서")
    private Integer sortOrder;

    @Column(name = "게시시작일자", length = 10)
    private String StartDate;

    @Column(name = "게시종료일자", length = 10)
    private String EndDate;

    @Column(name = "이미지경로", length = 200)
    private String colUnnamed;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

}