package com.appdoggaebi.megaliferootback.fc.codef.health.dto;

/**
 * 프론트 src/api/codef.ts HealthCheckupAuthInput 미러.
 * 필드명·옵션값 그대로 유지.
 */
public class HealthCheckupAuthInput {

    private String userName;
    /** YYYYMMDD 8자리 */
    private String birthDate;
    private String phoneNo;
    /** 0:SKT, 1:KT, 2:LGU+ */
    private String telecom;
    /** 1:카카오 3:삼성 4:KB 5:PASS 6:네이버 7:신한 8:toss 10:NH */
    private String loginTypeLevel;
    /** 식별 ID (다건 처리용). null 가능 */
    private String id;
    private String searchStartYear;
    private String searchEndYear;
    /** 0:일반 1:상세 2:문진html 3:1+2 4:문진json 5:1+4 (기본 5) */
    private String inquiryType;
    /** 0:전체 1:본인 2:영유아 (기본 1) */
    private String type;

    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }

    public String getBirthDate() { return birthDate; }
    public void setBirthDate(String birthDate) { this.birthDate = birthDate; }

    public String getPhoneNo() { return phoneNo; }
    public void setPhoneNo(String phoneNo) { this.phoneNo = phoneNo; }

    public String getTelecom() { return telecom; }
    public void setTelecom(String telecom) { this.telecom = telecom; }

    public String getLoginTypeLevel() { return loginTypeLevel; }
    public void setLoginTypeLevel(String loginTypeLevel) { this.loginTypeLevel = loginTypeLevel; }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getSearchStartYear() { return searchStartYear; }
    public void setSearchStartYear(String searchStartYear) { this.searchStartYear = searchStartYear; }

    public String getSearchEndYear() { return searchEndYear; }
    public void setSearchEndYear(String searchEndYear) { this.searchEndYear = searchEndYear; }

    public String getInquiryType() { return inquiryType; }
    public void setInquiryType(String inquiryType) { this.inquiryType = inquiryType; }

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
}
