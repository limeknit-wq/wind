package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "PersonInfoList")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PersonInfoList.Id.class)
public class PersonInfoList {

    @jakarta.persistence.Id
    @Column(name = "본부명", length = 255)
    private String headquartersName;

    @jakarta.persistence.Id
    @Column(name = "지점연동코드", length = 255)
    private String subBranchCodeCode;

    @jakarta.persistence.Id
    @Column(name = "지점명", length = 255)
    private String subBranchName;

    @jakarta.persistence.Id
    @Column(name = "팀명", length = 255)
    private String teamName;

    @jakarta.persistence.Id
    @Column(name = "신사번", length = 255)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "이름", length = 255)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "중복체크", length = 255)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "직급", length = 255)
    private String positionGrade;

    @jakarta.persistence.Id
    @Column(name = "직책", length = 255)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "재직구분", length = 255)
    private String employmentType;

    @jakarta.persistence.Id
    @Column(name = "스텝여부", length = 255)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "소득구분", length = 255)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "영업형태", length = 255)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "주민번호", length = 255)
    private String residentNumber;

    @jakarta.persistence.Id
    @Column(name = "입사일")
    private LocalDateTime colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "위촉일")
    private LocalDateTime commission2;

    @jakarta.persistence.Id
    @Column(name = "퇴사일", length = 255)
    private String colUnnamed7;

    @jakarta.persistence.Id
    @Column(name = "해촉일")
    private LocalDateTime colUnnamed8;

    @jakarta.persistence.Id
    @Column(name = "해촉신청일", length = 255)
    private String Application;

    @jakarta.persistence.Id
    @Column(name = "재위촉일", length = 255)
    private String commission2Alt;

    @jakarta.persistence.Id
    @Column(name = "활성화여부", length = 255)
    private String Yn2;

    @jakarta.persistence.Id
    @Column(name = "성별", length = 255)
    private String gender;

    @jakarta.persistence.Id
    @Column(name = "연령", length = 255)
    private String colUnnamed9;

    @jakarta.persistence.Id
    @Column(name = "입사차월", length = 255)
    private String colUnnamed10;

    @jakarta.persistence.Id
    @Column(name = "위촉차월", length = 255)
    private String commission22;

    @jakarta.persistence.Id
    @Column(name = "추천인이름", length = 255)
    private String colUnnamed11;

    @jakarta.persistence.Id
    @Column(name = "추천인사번", length = 255)
    private String colUnnamed12;

    @jakarta.persistence.Id
    @Column(name = "도입자구사번", length = 255)
    private String colUnnamed13;

    @jakarta.persistence.Id
    @Column(name = "도입자신사번", length = 255)
    private String colUnnamed14;

    @jakarta.persistence.Id
    @Column(name = "도입자", length = 255)
    private String colUnnamed15;

    @jakarta.persistence.Id
    @Column(name = "모지점", length = 255)
    private String parentSubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "지점분할신사번", length = 255)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "지점분할")
    private LocalDateTime subBranchCode2;

    @jakarta.persistence.Id
    @Column(name = "지점분할일")
    private LocalDateTime subBranchCode3;

    @jakarta.persistence.Id
    @Column(name = "본부분할구사번", length = 255)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "본부분할신사번")
    private LocalDateTime headquartersCode2;

    @jakarta.persistence.Id
    @Column(name = "본부분할", length = 255)
    private String headquartersCode3;

    @jakarta.persistence.Id
    @Column(name = "본부분할일", length = 255)
    private String headquartersCode4;

    @jakarta.persistence.Id
    @Column(name = "로그인ID", length = 255)
    private String ID;

    @jakarta.persistence.Id
    @Column(name = "회사E메일", length = 255)
    private String E;

    @jakarta.persistence.Id
    @Column(name = "개인E메일", length = 255)
    private String E2;

    @jakarta.persistence.Id
    @Column(name = "생일음양구분", length = 255)
    private String Category2;

    @jakarta.persistence.Id
    @Column(name = "생일")
    private LocalDateTime colUnnamed16;

    @jakarta.persistence.Id
    @Column(name = "은행", length = 255)
    private String bank;

    @jakarta.persistence.Id
    @Column(name = "계좌번호", length = 255)
    private String accountNumber;

    @jakarta.persistence.Id
    @Column(name = "예금주", length = 255)
    private String accountHolder;

    @jakarta.persistence.Id
    @Column(name = "코어/비코어", length = 255)
    private String colUnnamed17;

    @jakarta.persistence.Id
    @Column(name = "신인/경력", length = 255)
    private String Career;

    @jakarta.persistence.Id
    @Column(name = "생보위촉일")
    private LocalDateTime commission22Alt;

    @jakarta.persistence.Id
    @Column(name = "생보원수사", length = 255)
    private String colUnnamed18;

    @jakarta.persistence.Id
    @Column(name = "생보종사구분", length = 255)
    private String InsuranceTypeCategory;

    @jakarta.persistence.Id
    @Column(name = "제3(생보)종사구분", length = 255)
    private String col3Category;

    @jakarta.persistence.Id
    @Column(name = "손보위촉일")
    private LocalDateTime Commission23;

    @jakarta.persistence.Id
    @Column(name = "손보원수사", length = 255)
    private String colUnnamed19;

    @jakarta.persistence.Id
    @Column(name = "손보종사구분", length = 255)
    private String InsuranceTypeCategory2;

    @jakarta.persistence.Id
    @Column(name = "제3(손보)종사구분", length = 255)
    private String col3Category2;

    @jakarta.persistence.Id
    @Column(name = "입과여부", length = 255)
    private String Yn3;

    @jakarta.persistence.Id
    @Column(name = "신인정착구분", length = 255)
    private String Category3;

    @jakarta.persistence.Id
    @Column(name = "MP위촉월", length = 255)
    private String mPCommission2;

    @jakarta.persistence.Id
    @Column(name = "Mentor위촉월", length = 255)
    private String mentorCommission2;

    @jakarta.persistence.Id
    @Column(name = "독립FP위촉월")
    private LocalDateTime FPCommission2;

    @jakarta.persistence.Id
    @Column(name = "직책변경일", length = 255)
    private String Change;

    @jakarta.persistence.Id
    @Column(name = "Seed구분", length = 255)
    private String seedCategory;

    @jakarta.persistence.Id
    @Column(name = "전년도소득", length = 255)
    private String Year;

    @jakarta.persistence.Id
    @Column(name = "자격정지", length = 255)
    private String qualification;

    @jakarta.persistence.Id
    @Column(name = "SpecialSubsidy지급액", length = 255)
    private String specialSubsidyPaymentAmount;

    @jakarta.persistence.Id
    @Column(name = "MentorAA지급액")
    private LocalDateTime mentorAAPaymentAmount;

    @jakarta.persistence.Id
    @Column(name = "FP정착지원지급액", length = 255)
    private String fPPaymentAmount;

    @jakarta.persistence.Id
    @Column(name = "SS Plus Promotion", length = 255)
    private String sSPlusPromotion;

    @jakarta.persistence.Id
    @Column(name = "최초직급", length = 255)
    private String positionGradeAlt;

    @jakarta.persistence.Id
    @Column(name = "직급발령일_1차")
    private LocalDateTime positionGrade_1;

    @jakarta.persistence.Id
    @Column(name = "직급_1차", length = 255)
    private String positionGrade_12;

    @jakarta.persistence.Id
    @Column(name = "직급발령일_2차")
    private LocalDateTime positionGrade_2;

    @jakarta.persistence.Id
    @Column(name = "직급_2차", length = 255)
    private String positionGrade_22;

    @jakarta.persistence.Id
    @Column(name = "직급발령일_3차", length = 255)
    private String positionGrade_3;

    @jakarta.persistence.Id
    @Column(name = "직급_3차", length = 255)
    private String positionGrade_32;

    @jakarta.persistence.Id
    @Column(name = "직급발령일_4차", length = 255)
    private String positionGrade_4;

    @jakarta.persistence.Id
    @Column(name = "직급_4차", length = 255)
    private String positionGrade_42;

    @jakarta.persistence.Id
    @Column(name = "직급발령일_5차", length = 255)
    private String positionGrade_5;

    @jakarta.persistence.Id
    @Column(name = "직급_5차", length = 255)
    private String positionGrade_52;

    @jakarta.persistence.Id
    @Column(name = "최초소속", length = 255)
    private String colUnnamed20;

    @jakarta.persistence.Id
    @Column(name = "소속변경일_1차")
    private LocalDateTime Change_1;

    @jakarta.persistence.Id
    @Column(name = "소속_1차", length = 255)
    private String col1;

    @jakarta.persistence.Id
    @Column(name = "소속변경일_2차")
    private LocalDateTime Change_2;

    @jakarta.persistence.Id
    @Column(name = "소속_2차", length = 255)
    private String col2;

    @jakarta.persistence.Id
    @Column(name = "소속변경일_3차")
    private LocalDateTime Change_3;

    @jakarta.persistence.Id
    @Column(name = "소속_3차", length = 255)
    private String col3;

    @jakarta.persistence.Id
    @Column(name = "소속변경일_4차")
    private LocalDateTime Change_4;

    @jakarta.persistence.Id
    @Column(name = "소속_4차", length = 255)
    private String col4;

    @jakarta.persistence.Id
    @Column(name = "소속변경일_5차", length = 255)
    private String Change_5;

    @jakarta.persistence.Id
    @Column(name = "소속_5차", length = 255)
    private String col5;

    @jakarta.persistence.Id
    @Column(name = "소속변경일_6차", length = 255)
    private String Change_6;

    @jakarta.persistence.Id
    @Column(name = "소속_6차", length = 255)
    private String col6;

    @jakarta.persistence.Id
    @Column(name = "소속변경일_7차", length = 255)
    private String Change_7;

    @jakarta.persistence.Id
    @Column(name = "소속_7차", length = 255)
    private String col7;

    @jakarta.persistence.Id
    @Column(name = "소속변경일_8차", length = 255)
    private String Change_8;

    @jakarta.persistence.Id
    @Column(name = "소속_8차", length = 255)
    private String col8;

    @jakarta.persistence.Id
    @Column(name = "소속변경일_9차", length = 255)
    private String Change_9;

    @jakarta.persistence.Id
    @Column(name = "소속_9차", length = 255)
    private String col9;

    @jakarta.persistence.Id
    @Column(name = "소속변경일_10차")
    private LocalDateTime Change_10;

    @jakarta.persistence.Id
    @Column(name = "소속_10차", length = 255)
    private String col10;

    @jakarta.persistence.Id
    @Column(name = "소속변경일_11차", length = 255)
    private String Change_11;

    @jakarta.persistence.Id
    @Column(name = "소속_11차", length = 255)
    private String col11;

    @jakarta.persistence.Id
    @Column(name = "소속변경일_12차", length = 255)
    private String Change_12;

    @jakarta.persistence.Id
    @Column(name = "소속_12차", length = 255)
    private String col12;

    @jakarta.persistence.Id
    @Column(name = "변액판매자격 자격번호", length = 255)
    private String SalesQualificationQualificationNumber;

    @jakarta.persistence.Id
    @Column(name = "변액판매자격 취득일")
    private LocalDateTime SalesQualificationAcquisition;

    @jakarta.persistence.Id
    @Column(name = "손보판매자격 자격번호", length = 255)
    private String SalesQualificationQualificationNumber2;

    @jakarta.persistence.Id
    @Column(name = "손보판매자격 취득일", length = 255)
    private String SalesQualificationAcquisition2;

    @jakarta.persistence.Id
    @Column(name = "MDRT종신 자격번호", length = 255)
    private String mDRTQualificationNumber;

    @jakarta.persistence.Id
    @Column(name = "MDRT종신 취득일", length = 255)
    private String mDRTAcquisition;

    @jakarta.persistence.Id
    @Column(name = "MDRT 자격번호", length = 255)
    private String mDRTQualificationNumber2;

    @jakarta.persistence.Id
    @Column(name = "MDRT 취득일", length = 255)
    private String mDRTAcquisition2;

    @jakarta.persistence.Id
    @Column(name = "COT 자격번호", length = 255)
    private String cOTQualificationNumber;

    @jakarta.persistence.Id
    @Column(name = "COT 취득일", length = 255)
    private String cOTAcquisition;

    @jakarta.persistence.Id
    @Column(name = "CFP 자격번호", length = 255)
    private String cFPQualificationNumber;

    @jakarta.persistence.Id
    @Column(name = "CFP 취득일", length = 255)
    private String cFPAcquisition;

    @jakarta.persistence.Id
    @Column(name = "AFPK 자격번호", length = 255)
    private String aFPKQualificationNumber;

    @jakarta.persistence.Id
    @Column(name = "AFPK 취득일", length = 255)
    private String aFPKAcquisition;

    @jakarta.persistence.Id
    @Column(name = "TOT 자격번호", length = 255)
    private String tOTQualificationNumber;

    @jakarta.persistence.Id
    @Column(name = "TOT 취득일", length = 255)
    private String tOTAcquisition;

    @jakarta.persistence.Id
    @Column(name = "상벌일자", length = 255)
    private String rewardPenaltyDateValue;

    @jakarta.persistence.Id
    @Column(name = "상#벌", length = 255)
    private String colUnnamed21;

    @jakarta.persistence.Id
    @Column(name = "상벌종류", length = 255)
    private String rewardPenaltyKind;

    @jakarta.persistence.Id
    @Column(name = "적요")
    private LocalDateTime colUnnamed22;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String headquartersName;
        private String subBranchCodeCode;
        private String subBranchName;
        private String teamName;
        private String colUnnamed;
        private String colUnnamed2;
        private String colUnnamed3;
        private String positionGrade;
        private String colUnnamed4;
        private String employmentType;
        private String Yn;
        private String Category;
        private String colUnnamed5;
        private String residentNumber;
        private LocalDateTime colUnnamed6;
        private LocalDateTime commission2;
        private String colUnnamed7;
        private LocalDateTime colUnnamed8;
        private String Application;
        private String commission2Alt;
        private String Yn2;
        private String gender;
        private String colUnnamed9;
        private String colUnnamed10;
        private String commission22;
        private String colUnnamed11;
        private String colUnnamed12;
        private String colUnnamed13;
        private String colUnnamed14;
        private String colUnnamed15;
        private String parentSubBranchCode;
        private String subBranchCode;
        private LocalDateTime subBranchCode2;
        private LocalDateTime subBranchCode3;
        private String headquartersCode;
        private LocalDateTime headquartersCode2;
        private String headquartersCode3;
        private String headquartersCode4;
        private String ID;
        private String E;
        private String E2;
        private String Category2;
        private LocalDateTime colUnnamed16;
        private String bank;
        private String accountNumber;
        private String accountHolder;
        private String colUnnamed17;
        private String Career;
        private LocalDateTime commission22Alt;
        private String colUnnamed18;
        private String InsuranceTypeCategory;
        private String col3Category;
        private LocalDateTime Commission23;
        private String colUnnamed19;
        private String InsuranceTypeCategory2;
        private String col3Category2;
        private String Yn3;
        private String Category3;
        private String mPCommission2;
        private String mentorCommission2;
        private LocalDateTime FPCommission2;
        private String Change;
        private String seedCategory;
        private String Year;
        private String qualification;
        private String specialSubsidyPaymentAmount;
        private LocalDateTime mentorAAPaymentAmount;
        private String fPPaymentAmount;
        private String sSPlusPromotion;
        private String positionGradeAlt;
        private LocalDateTime positionGrade_1;
        private String positionGrade_12;
        private LocalDateTime positionGrade_2;
        private String positionGrade_22;
        private String positionGrade_3;
        private String positionGrade_32;
        private String positionGrade_4;
        private String positionGrade_42;
        private String positionGrade_5;
        private String positionGrade_52;
        private String colUnnamed20;
        private LocalDateTime Change_1;
        private String col1;
        private LocalDateTime Change_2;
        private String col2;
        private LocalDateTime Change_3;
        private String col3;
        private LocalDateTime Change_4;
        private String col4;
        private String Change_5;
        private String col5;
        private String Change_6;
        private String col6;
        private String Change_7;
        private String col7;
        private String Change_8;
        private String col8;
        private String Change_9;
        private String col9;
        private LocalDateTime Change_10;
        private String col10;
        private String Change_11;
        private String col11;
        private String Change_12;
        private String col12;
        private String SalesQualificationQualificationNumber;
        private LocalDateTime SalesQualificationAcquisition;
        private String SalesQualificationQualificationNumber2;
        private String SalesQualificationAcquisition2;
        private String mDRTQualificationNumber;
        private String mDRTAcquisition;
        private String mDRTQualificationNumber2;
        private String mDRTAcquisition2;
        private String cOTQualificationNumber;
        private String cOTAcquisition;
        private String cFPQualificationNumber;
        private String cFPAcquisition;
        private String aFPKQualificationNumber;
        private String aFPKAcquisition;
        private String tOTQualificationNumber;
        private String tOTAcquisition;
        private String rewardPenaltyDateValue;
        private String colUnnamed21;
        private String rewardPenaltyKind;
        private LocalDateTime colUnnamed22;
    }
}