package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Entity
@Table(name = "CP_MAIN_INSURANCE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class CpMainINSURANCE {

    @Id
    @Column(name = "CD_PRODUCT", length = 10)
    private String cdProduct;

    @Column(name = "NM_PRODUCT", length = 100)
    private String nmProduct;

    @Column(name = "NO_SORT")
    private Long noSort;

    @Column(name = "NO_TREELVL")
    private Integer noTreelvl;

    @Column(name = "GB_FOLDER", length = 1)
    private String gbFolder;

    @Column(name = "FEATURE", columnDefinition = "nvarchar(max)")
    private String feature;

    @Column(name = "YN_USE", length = 1)
    private String ynUse;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}