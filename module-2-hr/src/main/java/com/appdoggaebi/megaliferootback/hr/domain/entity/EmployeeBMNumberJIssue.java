package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_비밀번호재발급")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeBMNumberJIssue {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "본사승인", length = 10)
    private String colUnnamed;

    @Column(name = "신청자_사원코드", length = 10)
    private String application_EmployeeCode;

    @Column(name = "신청자_점포코드", length = 10)
    private String application_StoreCode;

    @Column(name = "분실자_사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "분실자_사원명", length = 30)
    private String EmployeeName;

    @Column(name = "분실자_점포코드", length = 10)
    private String StoreCode;

    @Column(name = "분실자_재직여부", length = 1)
    private String Yn;

    @Column(name = "회신연락처", length = 20)
    private String colUnnamed2;

    @Column(name = "회신이메일", length = 80)
    private String Email;

    @Column(name = "처리상태", length = 10)
    private String processingStatus;

    @Column(name = "처리사원코드", length = 10)
    private String processingEmployeeCode;

    @Column(name = "처리일자", length = 8)
    private String processDate;

    @Column(name = "처리거부사유", length = 100)
    private String processing;

    @Column(name = "문자발송여부", length = 1)
    private String smsYn;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}