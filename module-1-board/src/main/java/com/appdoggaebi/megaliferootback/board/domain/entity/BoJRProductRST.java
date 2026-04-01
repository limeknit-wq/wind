package com.appdoggaebi.megaliferootback.board.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "BO_주력상품리스트")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class BoJRProductRST {

    @Id
    @Column(name = "상품분류코드", length = 10)
    private String productClassificationCode;

    @Column(name = "상품분류명", length = 100)
    private String productClassificationName;

    @Column(name = "상위분류코드", length = 10)
    private String classificationCode;

    @Column(name = "표시순서")
    private Long sortOrder;

    @Column(name = "트리레벨")
    private Integer colUnnamed;

    @Column(name = "폴더구분", length = 1)
    private String category;

    @Column(name = "상품특징", columnDefinition = "nvarchar(max)")
    private String product;

    @Column(name = "사용유무", length = 1)
    private String colUnnamed2;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}