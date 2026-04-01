package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "OG_사원마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OgEmployeeMaster.Id.class)
public class OgEmployeeMaster {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "사원명", length = 40)
    private String employeeName;

    @jakarta.persistence.Id
    @Column(name = "퇴직여부", length = 1)
    private String resignedYn;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @jakarta.persistence.Id
    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "주민번호", columnDefinition = "varbinary(128)")
    private byte[] residentNumber;

    @Column(name = "사원명_한자", length = 40)
    private String employeeNameChinese;

    @Column(name = "사원명_영문", length = 60)
    private String employeeNameEnglish;

    @Column(name = "성별", length = 10)
    private String gender;

    @Column(name = "사진", length = 100)
    private String photo;

    @Column(name = "출신회사", length = 10)
    private String previousCompany;

    @Column(name = "입사일자", length = 8)
    private String joinDate;

    @Column(name = "입사구분", length = 10)
    private String joinType;

    @Column(name = "사대보험가입일", length = 8)
    private String socialInsuranceJoinDate;

    @Column(name = "이메일", length = 60)
    private String email;

    @Column(name = "주민등록지주소1", length = 60)
    private String registeredAddress1;

    @Column(name = "주민등록지주소2", length = 60)
    private String registeredAddress2;

    @Column(name = "주민등록지우편번호", length = 6)
    private String registeredZipCode;

    @Column(name = "현주소1", length = 60)
    private String currentAddress1;

    @Column(name = "현주소2", length = 60)
    private String currentAddress2;

    @Column(name = "현주소우편번호", length = 6)
    private String currentZipCode;

    @Column(name = "전화번호", length = 20)
    private String phoneNumber;

    @Column(name = "휴대폰", length = 20)
    private String mobile;

    @Column(name = "직상점포", length = 10)
    private String directStore;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "직위코드", length = 10)
    private String rankCode;

    @Column(name = "직책코드", length = 10)
    private String positionCode;

    @Column(name = "직무코드", length = 10)
    private String dutyCode;

    @Column(name = "직군코드", length = 10)
    private String jobGroupCode;

    @Column(name = "계좌번호", length = 20)
    private String accountNumber;

    @Column(name = "은행", length = 30)
    private String bank;

    @Column(name = "예금주", length = 30)
    private String accountHolder;

    @Column(name = "퇴직일자", length = 8)
    private String resignDate;

    @Column(name = "계약시작일자", length = 8)
    private String contractStartDate;

    @Column(name = "계약종료일자", length = 8)
    private String contractEndDate;

    @Column(name = "외국인여부", length = 1)
    private String foreignerYn;

    @Column(name = "국적", length = 30)
    private String nationality;

    @Column(name = "정산대상", length = 1)
    private String settlementTarget;

    @Column(name = "분급대상여부", length = 1)
    private String installmentPaymentYn;

    @Column(name = "활동여부", length = 1)
    private String activeYn;

    @Column(name = "협회등록상태", length = 10)
    private String associationRegistrationStatus;

    @Column(name = "협회고유번호", length = 20)
    private String associationUniqueNumber;

    @Column(name = "교육이수여부", length = 1)
    private String trainingCompletedYn;

    @Column(name = "생보모집정지대상", length = 1)
    private String lifeInsuranceSuspensionTarget;

    @Column(name = "손보모집정지대상", length = 1)
    private String nonLifeInsuranceSuspensionTarget;

    @Column(name = "회사코드", length = 10)
    private String companyCode;

    @Column(name = "채널", length = 10)
    private String channel;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "사업단", length = 10)
    private String businessUnitCode;

    @Column(name = "지사", length = 10)
    private String branchCode;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "팀", length = 10)
    private String teamCode;

    @Column(name = "점포코드01", length = 10)
    private String storeCode01;

    @Column(name = "점포코드02", length = 10)
    private String storeCode02;

    @Column(name = "점포코드03", length = 10)
    private String storeCode03;

    @Column(name = "점포코드04", length = 10)
    private String storeCode04;

    @Column(name = "최종조직변경일", length = 8)
    private String lastOrganizationChangeDate;

    @Column(name = "도입자사원코드", length = 10)
    private String introducerEmployeeCode;

    @Column(name = "도입자수수료지급여부", length = 1)
    private String introducerCommissionPaymentYn;

    @Column(name = "수수료대상여부", length = 1)
    private String commissionTargetYn;

    @Column(name = "고유번호", length = 20)
    private String uniqueNumber;

    @Column(name = "논리삭제여부", length = 1)
    private String logicalDeleteYn;

    @Column(name = "삭제사유", length = 100)
    private String deleteReason;

    @Column(name = "과거조직코드", length = 10)
    private String previousOrganizationCode;

    @Column(name = "과거점포코드", length = 10)
    private String previousStoreCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private String employeeName;
        private String resignedYn;
        private String registerEmployeeCode;
        private LocalDateTime registerDate;
        private String modifyEmployeeCode;
        private LocalDateTime modifyDate;
    }
}