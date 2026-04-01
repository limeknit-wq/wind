package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포마스터_이관")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class StoreMasterOG {

    @Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "점포명", length = 80)
    private String storeName;

    @Column(name = "점포명_단축", length = 80)
    private String storeName2;

    @Column(name = "점포명_풀네임", length = 50)
    private String storeName3;

    @Column(name = "홈피게시명", length = 80)
    private String Name;

    @Column(name = "점포분류", length = 10)
    private String storeClassification;

    @Column(name = "점포레벨", length = 10)
    private String store;

    @Column(name = "트리레벨")
    private Integer colUnnamed;

    @Column(name = "직상점포코드", length = 10)
    private String directStoreCode;

    @Column(name = "지역코드", length = 10)
    private String Code;

    @Column(name = "레벨위치")
    private Integer colUnnamed2;

    @Column(name = "개설일자", length = 8)
    private String openDate;

    @Column(name = "폐쇄일자", length = 8)
    private String DateValue;

    @Column(name = "최종개편일", length = 8)
    private String colUnnamed3;

    @Column(name = "최종개편사유", length = 100)
    private String colUnnamed4;

    @Column(name = "해외여부", length = 1)
    private String Yn;

    @Column(name = "그룹지점코드", length = 10)
    private String groupBranchCode;

    @Column(name = "섹션코드", length = 10)
    private String Code2;

    @Column(name = "계정구분", length = 10)
    private String Category;

    @Column(name = "사용여부", length = 1)
    private String useYn;

    @Column(name = "화면표시여부", length = 1)
    private String Yn2;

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

    @Column(name = "점포구분", length = 10)
    private String storeType;

    @Column(name = "폐점여부", length = 1)
    private String Yn3;

    @Column(name = "입보확약서", length = 1)
    private String colUnnamed5;

    @Column(name = "소재지지역코드", length = 10)
    private String Code3;

    @Column(name = "주소", length = 100)
    private String colUnnamed6;

    @Column(name = "우편번호", length = 6)
    private String zipCode;

    @Column(name = "휴대폰", length = 20)
    private String mobile;

    @Column(name = "전화번호", length = 20)
    private String phoneNumber;

    @Column(name = "팩스번호", length = 20)
    private String faxNumber;

    @Column(name = "설립승인일", length = 8)
    private String colUnnamed7;

    @Column(name = "협회신고일", length = 8)
    private String Declaration;

    @Column(name = "협회폐쇄일", length = 8)
    private String colUnnamed8;

    @Column(name = "협회지점번호", length = 10)
    private String SubBranchCodeNumber;

    @Column(name = "협회등록지점장코드", length = 10)
    private String RegistrationSubBranchCodeCode;

    @Column(name = "협회등록지점장명", length = 40)
    private String RegistrationSubBranchCodeName;

    @Column(name = "사용인감번호", length = 20)
    private String agentNumber;

    @Column(name = "협회신고명", length = 50)
    private String DeclarationName;

    @Column(name = "직할점포코드", length = 10)
    private String directControlStoreCode;

    @Column(name = "직할여부", length = 10)
    private String Yn4;

    @Column(name = "지점합산여부", length = 1)
    private String subBranchCodeYn;

    @Column(name = "본지사계약", length = 1)
    private String BranchCodeContract;

    @Column(name = "수수료대상유무", length = 1)
    private String commission;

    @Column(name = "소득정산대상유무", length = 1)
    private String SettlementTarget;

    @Column(name = "점포영업유무", length = 10)
    private String store2;

    @Column(name = "심사대상유무", length = 1)
    private String colUnnamed9;

    @Column(name = "실적포함여부", length = 1)
    private String performance2Yn;

    @Column(name = "지사등급", length = 5)
    private String branchCodeGrade;

    @Column(name = "평가공제율", precision = 10, scale = 4)
    private BigDecimal DeductionRate;

    @Column(name = "도입점포코드", length = 10)
    private String StoreCode2;

    @Column(name = "ov개시년월", length = 6)
    private String ov;

    @Column(name = "점포유형", length = 10)
    private String storeType2;

    @Column(name = "배출이전계약적용", length = 1)
    private String Contract;

    @Column(name = "배출이전등급", length = 5)
    private String Grade;

    @Column(name = "지사버전정산대상", length = 1)
    private String branchCodeSettlementTarget;

    @Column(name = "승감격여부", length = 2)
    private String Yn5;

    @Column(name = "승감격일자", length = 8)
    private String DateValue2;

    @Column(name = "직할팀여부", length = 1)
    private String TeamYn;

    @Column(name = "본지사계약제출지점장", length = 50)
    private String BranchCodeContractSubBranchCode;

    @Column(name = "과거조직코드", length = 10)
    private String previousOrganizationCode;

    @Column(name = "과거점포코드", length = 10)
    private String previousStoreCode;

    @Column(name = "과거직할점포코드", length = 10)
    private String StoreCode3;

    @Column(name = "대표자명", length = 30)
    private String Name2;

    @Column(name = "순서1")
    private Long sortOrder1;

    @Column(name = "순서2")
    private Long sortOrder2;

    @Column(name = "순서3")
    private Long sortOrder3;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "순서4")
    private Long sortOrder4;

    @Column(name = "순서3_임시")
    private Long sortOrder32;

    @Column(name = "유치사원", length = 10)
    private String Employee;

    @Column(name = "관리책임자", length = 10)
    private String management;

}