package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_권한관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyGHManagement {

    @Id
    @Column(name = "권한코드", length = 5)
    private String authorityCode;

    @Column(name = "권한명", length = 50)
    private String Name;

    @Column(name = "권한분류", length = 10)
    private String Classification;

    @Column(name = "조직권한레벨", length = 10)
    private String organization;

    @Column(name = "권한조회명칭", length = 50)
    private String Name2;

    @Column(name = "사용여부", length = 1)
    private String useYn;

    @Column(name = "순서")
    private Long sortOrder;

    @Column(name = "회사구분", length = 30)
    private String Category;

    @Column(name = "직책구분", length = 10)
    private String category2Alt;

    @Column(name = "구분1", length = 50)
    private String category1;

    @Column(name = "구분1_순서")
    private Integer category1_SortOrder;

    @Column(name = "구분2", length = 50)
    private String category2;

    @Column(name = "구분2_순서")
    private Integer category2_SortOrder;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}