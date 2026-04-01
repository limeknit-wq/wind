package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "보험상품비교설명확인서_첨부파일")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class InsuranceProductBGSNameHOSChBPO {

    @Id
    @Column(name = "첨부일련번호")
    private Long SerialNumber;

    @Column(name = "신청년월", length = 6)
    private String application;

    @Column(name = "신청년월일련번호")
    private Integer applicationSerialNumber;

    @Column(name = "목록일련번호")
    private Long SerialNumber2;

    @Column(name = "첨부파일명", length = 100)
    private String attachmentFileName;

    @Column(name = "첨부파일경로명", length = 100)
    private String attachmentFilePathName;

    @Column(name = "파일사이즈", precision = 18, scale = 3)
    private BigDecimal colUnnamed;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}