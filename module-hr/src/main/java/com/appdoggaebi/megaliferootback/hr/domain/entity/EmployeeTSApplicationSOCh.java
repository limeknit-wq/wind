package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_퇴사신청서요청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeTSApplicationSOCh {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "신청자사번", length = 10)
    private String application;

    @Column(name = "신청자소속지점코드", length = 10)
    private String applicationSubBranchCode;

    @Column(name = "퇴사자사번", length = 10)
    private String colUnnamed;

    @Column(name = "퇴사자주민번호", length = 13)
    private String ResidentNumber;

    @Column(name = "퇴사자소속지점코드", length = 10)
    private String SubBranchCode;

    @Column(name = "퇴사일", length = 8)
    private String colUnnamed2;

    @Column(name = "생보협회말소일", length = 8)
    private String colUnnamed3;

    @Column(name = "손보협회말소일", length = 8)
    private String colUnnamed4;

    @Column(name = "블랙리스트대상여부", length = 1)
    private String Yn;

    @Column(name = "블랙리스트대상사유", length = 500)
    private String colUnnamed5;

    @Column(name = "말소신청서확인여부", length = 1)
    private String ApplicationConfirmedYn;

    @Column(name = "해촉증명서확인여부", length = 1)
    private String NameConfirmedYn;

    @Column(name = "내용증명서확인여부", length = 1)
    private String contentNameConfirmedYn;

    @Column(name = "처리상태", length = 10)
    private String processingStatus;

    @Column(name = "승인처리사원번호", length = 10)
    private String ProcessingEmployeeNumber;

    @Column(name = "승인처리일자", length = 8)
    private String ProcessDate;

    @Column(name = "논리삭제여부", length = 1)
    private String logicalDeleteYn;

    @Column(name = "삭제자사번", length = 10)
    private String colUnnamed6;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}