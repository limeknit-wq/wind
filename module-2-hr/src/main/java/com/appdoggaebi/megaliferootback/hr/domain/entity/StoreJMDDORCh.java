package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "점포_직무담당연락처")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class StoreJMDDORCh {

    @Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "직책담당업무", length = 80)
    private String colUnnamed;

    @Column(name = "성명", length = 50)
    private String Name;

    @Column(name = "휴대폰", length = 50)
    private String mobile;

    @Column(name = "전화번호", length = 50)
    private String phoneNumber;

    @Column(name = "팩스", length = 50)
    private String colUnnamed2;

    @Column(name = "이메일", length = 120)
    private String email;

    @Column(name = "비고", length = 500)
    private String remarks;

    @Column(name = "우편번호", length = 6)
    private String zipCode;

    @Column(name = "주소", length = 200)
    private String colUnnamed3;

    @Column(name = "상세주소", length = 200)
    private String detail;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}