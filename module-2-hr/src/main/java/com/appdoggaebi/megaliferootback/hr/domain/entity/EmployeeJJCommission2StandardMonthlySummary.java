package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_재적_위촉기준_월별집계")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeJJCommission2StandardMonthlySummary.Id.class)
public class EmployeeJJCommission2StandardMonthlySummary {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "특별위촉여부")
    private Integer specialCommissionYn;

    @jakarta.persistence.Id
    @Column(name = "모경동여부")
    private Integer Yn;

    @jakarta.persistence.Id
    @Column(name = "생보유자격여부")
    private Integer RetentionQualificationYn;

    @jakarta.persistence.Id
    @Column(name = "손보유자격여부")
    private Integer RetentionQualificationYn2;

    @jakarta.persistence.Id
    @Column(name = "재적수")
    private Integer colUnnamed;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "점포영업유무", length = 10)
    private String store;

    @Column(name = "접수일자", length = 8)
    private String receptionDate;

    @Column(name = "전체유자격여부")
    private Integer QualificationYn;

    @Column(name = "교보생명_인원수")
    private Integer Name;

    @Column(name = "교보생명_코드", length = 20)
    private String Name_Code;

    @Column(name = "교보생명_접수일", length = 8)
    private String Name2;

    @Column(name = "동부생명_인원수")
    private Integer Name3;

    @Column(name = "동부생명_코드", length = 20)
    private String Name_Code2;

    @Column(name = "동부생명_접수일", length = 8)
    private String Name4;

    @Column(name = "동양생명_인원수")
    private Integer Name5;

    @Column(name = "동양생명_코드", length = 20)
    private String Name_Code3;

    @Column(name = "동양생명_접수일", length = 8)
    private String Name6;

    @Column(name = "흥국생명_인원수")
    private Integer Name7;

    @Column(name = "흥국생명_코드", length = 20)
    private String Name_Code4;

    @Column(name = "흥국생명_접수일", length = 8)
    private String Name8;

    @Column(name = "KDB생명_인원수")
    private Integer kDBName;

    @Column(name = "KDB생명_코드", length = 20)
    private String kDBName_Code;

    @Column(name = "KDB생명_접수일", length = 8)
    private String kDBName2;

    @Column(name = "미래에셋_인원수")
    private Integer colUnnamed2;

    @Column(name = "미래에셋_코드", length = 20)
    private String Code;

    @Column(name = "미래에셋_접수일", length = 8)
    private String colUnnamed3;

    @Column(name = "한화생명_인원수")
    private Integer Name9;

    @Column(name = "한화생명_코드", length = 20)
    private String Name_Code5;

    @Column(name = "한화생명_접수일", length = 8)
    private String Name10;

    @Column(name = "삼성생명_인원수")
    private Integer Name11;

    @Column(name = "삼성생명_코드", length = 20)
    private String Name_Code6;

    @Column(name = "삼성생명_접수일", length = 8)
    private String Name12;

    @Column(name = "AIA생명_인원수")
    private Integer aIAName;

    @Column(name = "AIA생명_코드", length = 20)
    private String aIAName_Code;

    @Column(name = "AIA생명_접수일", length = 8)
    private String aIAName2;

    @Column(name = "알리안츠생명_인원수")
    private Integer Name13;

    @Column(name = "알리안츠생명_코드", length = 20)
    private String Name_Code7;

    @Column(name = "알리안츠생명_접수일", length = 8)
    private String Name14;

    @Column(name = "신한생명_인원수")
    private Integer Name15;

    @Column(name = "신한생명_코드", length = 20)
    private String Name_Code8;

    @Column(name = "신한생명_접수일", length = 8)
    private String Name16;

    @Column(name = "메트라이프_인원수")
    private Integer colUnnamed4;

    @Column(name = "메트라이프_코드", length = 20)
    private String Code2;

    @Column(name = "메트라이프_접수일", length = 8)
    private String colUnnamed5;

    @Column(name = "DGB생명_인원수")
    private Integer dGBName;

    @Column(name = "DGB생명_코드", length = 20)
    private String dGBName_Code;

    @Column(name = "DGB생명_접수일", length = 8)
    private String dGBName2;

    @Column(name = "라이나생명_인원수")
    private Integer Name17;

    @Column(name = "라이나생명_코드", length = 20)
    private String Name_Code9;

    @Column(name = "라이나생명_접수일", length = 8)
    private String Name18;

    @Column(name = "PCA생명_인원수")
    private Integer pCAName;

    @Column(name = "PCA생명_코드", length = 20)
    private String pCAName_Code;

    @Column(name = "PCA생명_접수일", length = 8)
    private String pCAName2;

    @Column(name = "농협생명_인원수")
    private Integer Name19;

    @Column(name = "농협생명_코드", length = 20)
    private String Name_Code10;

    @Column(name = "농협생명_접수일", length = 8)
    private String Name20;

    @Column(name = "현대라이프_인원수")
    private Integer colUnnamed6;

    @Column(name = "현대라이프_코드", length = 20)
    private String Code3;

    @Column(name = "현대라이프_접수일", length = 8)
    private String colUnnamed7;

    @Column(name = "ING생명_인원수")
    private Integer iNGName;

    @Column(name = "ING생명_코드", length = 20)
    private String iNGName_Code;

    @Column(name = "ING생명_접수일", length = 8)
    private String iNGName2;

    @Column(name = "KB생명_인원수")
    private Integer kBName;

    @Column(name = "KB생명_코드", length = 20)
    private String kBName_Code;

    @Column(name = "KB생명_접수일", length = 8)
    private String kBName2;

    @Column(name = "처브라이프_인원수")
    private Integer colUnnamed8;

    @Column(name = "처브라이프_코드", length = 20)
    private String Code4;

    @Column(name = "처브라이프_접수일", length = 8)
    private String colUnnamed9;

    @Column(name = "KB손보_인원수")
    private Integer kB;

    @Column(name = "KB손보_코드", length = 20)
    private String kB_Code;

    @Column(name = "KB손보_접수일", length = 8)
    private String kB2;

    @Column(name = "동부화재_인원수")
    private Integer colUnnamed10;

    @Column(name = "동부화재_코드", length = 20)
    private String Code5;

    @Column(name = "동부화재_접수일", length = 8)
    private String colUnnamed11;

    @Column(name = "MG손보_인원수")
    private Integer mG;

    @Column(name = "MG손보_코드", length = 20)
    private String mG_Code;

    @Column(name = "MG손보_접수일", length = 8)
    private String mG2;

    @Column(name = "AIG손보_인원수")
    private Integer aIG;

    @Column(name = "AIG손보_코드", length = 20)
    private String aIG_Code;

    @Column(name = "AIG손보_접수일", length = 8)
    private String aIG2;

    @Column(name = "메리츠화재_인원수")
    private Integer colUnnamed12;

    @Column(name = "메리츠화재_코드", length = 20)
    private String Code6;

    @Column(name = "메리츠화재_접수일", length = 8)
    private String colUnnamed13;

    @Column(name = "한화손보_인원수")
    private Integer colUnnamed14;

    @Column(name = "한화손보_코드", length = 20)
    private String Code7;

    @Column(name = "한화손보_접수일", length = 8)
    private String colUnnamed15;

    @Column(name = "현대해상_인원수")
    private Integer colUnnamed16;

    @Column(name = "현대해상_코드", length = 20)
    private String Code8;

    @Column(name = "현대해상_접수일", length = 8)
    private String colUnnamed17;

    @Column(name = "흥국화재_인원수")
    private Integer colUnnamed18;

    @Column(name = "흥국화재_코드", length = 20)
    private String Code9;

    @Column(name = "흥국화재_접수일", length = 8)
    private String colUnnamed19;

    @Column(name = "롯데손보_인원수")
    private Integer colUnnamed20;

    @Column(name = "롯데손보_코드", length = 20)
    private String Code10;

    @Column(name = "롯데손보_접수일", length = 8)
    private String colUnnamed21;

    @Column(name = "삼성화재_인원수")
    private Integer colUnnamed22;

    @Column(name = "삼성화재_코드", length = 20)
    private String Code11;

    @Column(name = "삼성화재_접수일", length = 8)
    private String colUnnamed23;

    @Column(name = "재일화재_인원수")
    private Integer colUnnamed24;

    @Column(name = "재일화재_코드", length = 20)
    private String Code12;

    @Column(name = "재일화재_접수일", length = 8)
    private String colUnnamed25;

    @Column(name = "농협손보_인원수")
    private Integer colUnnamed26;

    @Column(name = "농협손보_코드", length = 20)
    private String Code13;

    @Column(name = "농협손보_접수일", length = 8)
    private String colUnnamed27;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String baseMonth;
        private LocalDateTime registerDate;
        private String employeeCode;
        private Integer specialCommissionYn;
        private Integer Yn;
        private Integer RetentionQualificationYn;
        private Integer RetentionQualificationYn2;
        private Integer colUnnamed;
    }
}