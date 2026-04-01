package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "FS_OFFSITE_SURVEILLANCE_T01")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FsOFFSITESURVEILLANCET01.Id.class)
public class FsOFFSITESURVEILLANCET01 {

    @jakarta.persistence.Id
    @Column(name = "년도", length = 4)
    private String year;

    @jakarta.persistence.Id
    @Column(name = "분기", length = 1)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "개설월", length = 6)
    private String colUnnamed2;

    @Column(name = "점포구분", length = 10)
    private String storeType;

    @Column(name = "개설차월")
    private Integer colUnnamed3;

    @Column(name = "직전분기신계약건수1")
    private Long NewContractCount1;

    @Column(name = "직전분기신계약건수2")
    private Long NewContractCount2;

    @Column(name = "직전분기신계약건수3")
    private Long NewContractCount3;

    @Column(name = "직전분기신계약건수계")
    private Long NewContractCount;

    @Column(name = "조기해지건수1")
    private Long Count1;

    @Column(name = "조기해지건수2")
    private Long Count2;

    @Column(name = "조기해지건수3")
    private Long Count3;

    @Column(name = "조기해지건수계")
    private Long Count;

    @Column(name = "조기해지율", precision = 10, scale = 4)
    private BigDecimal Rate;

    @Column(name = "청약철회건수1")
    private Long Count12;

    @Column(name = "청약철회건수2")
    private Long Count22;

    @Column(name = "청약철회건수3")
    private Long Count32;

    @Column(name = "청약철회건수계")
    private Long Count4;

    @Column(name = "청약철회율", precision = 10, scale = 4)
    private BigDecimal Rate2;

    @Column(name = "직전24개월평균신계약건수")
    private Long col24NewContractCount;

    @Column(name = "모집관련민원건수1")
    private Long RelatedComplaintCount1;

    @Column(name = "모집관련민원건수2")
    private Long RelatedComplaintCount2;

    @Column(name = "모집관련민원건수3")
    private Long RelatedComplaintCount3;

    @Column(name = "모집관련민원건수계")
    private Long RelatedComplaintCount;

    @Column(name = "모집민원발생율", precision = 10, scale = 4)
    private BigDecimal ComplaintRate;

    @Column(name = "14개월전신계약건수1")
    private Long col14NewContractCount1;

    @Column(name = "14개월전신계약건수2")
    private Long col14NewContractCount2;

    @Column(name = "14개월전신계약건수3")
    private Long col14NewContractCount3;

    @Column(name = "14개월전신계약건수계")
    private Long col14NewContractCount;

    @Column(name = "14회차해지계약건수1")
    private Long col14InstallmentContractCount1;

    @Column(name = "14회차해지계약건수2")
    private Long col14InstallmentContractCount2;

    @Column(name = "14회차해지계약건수3")
    private Long col14InstallmentContractCount3;

    @Column(name = "14회차해지계약건수계")
    private Long col14InstallmentContractCount;

    @Column(name = "14회차계약해지율", precision = 10, scale = 4)
    private BigDecimal col14InstallmentContractRate;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String year;
        private String colUnnamed;
        private String storeCode;
    }
}