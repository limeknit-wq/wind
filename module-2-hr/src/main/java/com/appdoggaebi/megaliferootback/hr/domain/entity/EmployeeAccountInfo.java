package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_계좌정보$$")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeAccountInfo {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "계좌구분", length = 10)
    private String accountCategory;

    @Column(name = "관계", length = 8)
    private String colUnnamed;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "은행코드", length = 10)
    private String bankCode;

    @Column(name = "계좌번호", length = 20)
    private String accountNumber;

    @Column(name = "계좌번호$$", columnDefinition = "varbinary(100)")
    private byte[] accountNumberEncrypted;

    @Column(name = "예금주", length = 50)
    private String accountHolder;

    @Column(name = "마감아이디")
    private Integer closingId;

    @Column(name = "비고", length = 500)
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