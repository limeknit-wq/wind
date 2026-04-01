package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "점포_통신기기")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class StoreTSGG {

    @Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "보험사지원여부", length = 1)
    private String insuranceCompanyYn;

    @Column(name = "명의", length = 10)
    private String name;

    @Column(name = "인터넷계약통신사", length = 10)
    private String Contract;

    @Column(name = "인터넷약정기간", length = 10)
    private String colUnnamed;

    @Column(name = "인터넷잔여기간", length = 10)
    private String colUnnamed2;

    @Column(name = "인터넷월약정금액")
    private Long Amount;

    @Column(name = "유선총회선수")
    private Integer colUnnamed3;

    @Column(name = "유선전화번호", length = 15)
    private String PhoneNumber;

    @Column(name = "유선팩스번호", length = 15)
    private String FaxNumber;

    @Column(name = "유선계약통신사", length = 10)
    private String Contract2;

    @Column(name = "유선월평균사용료")
    private Long colUnnamed4;

    @Column(name = "인터넷총회선수")
    private Integer colUnnamed5;

    @Column(name = "인터넷전화번호", length = 15)
    private String PhoneNumber2;

    @Column(name = "인터넷팩스번호", length = 15)
    private String FaxNumber2;

    @Column(name = "인터넷전화계약통신사", length = 10)
    private String TelephoneContract;

    @Column(name = "인터넷전화월평균사용료")
    private Long Telephone;

    @Column(name = "비고", length = 50)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}