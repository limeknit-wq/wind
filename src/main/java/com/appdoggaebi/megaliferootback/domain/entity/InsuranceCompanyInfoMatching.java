package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "원수사정보매칭")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class InsuranceCompanyInfoMatching {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "업무구분", length = 20)
    private String businessType;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "제휴사코드")
    private InsuranceCompanyCode insuranceCompany;

    @Column(name = "파일명", length = 80)
    private String fileName;

    @Column(name = "시트갯수")
    private Integer sheetCount;

    @Column(name = "시트명", length = 80)
    private String sheetName;

    @Column(name = "프로시져", length = 80)
    private String procedure;

    @Column(name = "자체용어", length = 100)
    private String internalTerm;

    @Column(name = "제휴사용어", length = 100)
    private String partnerTerm;

    @Column(name = "상단제외행갯수")
    private Integer topExcludeRowCount;

    @Column(name = "하단제외행갯수")
    private Integer bottomExcludeRowCount;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "최종마감처리일", length = 8)
    private String lastClosingDate;

    @Column(name = "선택", columnDefinition = "char(1)")
    private String selection;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;
}
