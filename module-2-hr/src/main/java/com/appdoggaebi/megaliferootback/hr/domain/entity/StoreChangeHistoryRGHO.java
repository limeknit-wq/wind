package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "점포변경이력_로그_하위")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class StoreChangeHistoryRGHO {

    @Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "처리구분", length = 1)
    private String processingCategory;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "직상점포코드", length = 10)
    private String directStoreCode;

    @Column(name = "직상레벨", length = 10)
    private String colUnnamed;

    @Column(name = "개편년월", length = 10)
    private String colUnnamed2;

    @Column(name = "하위순서")
    private Long SortOrder;

    @Column(name = "변경사원", length = 10)
    private String changeEmployee;

    @Column(name = "작업일자")
    private LocalDateTime workDate;

}