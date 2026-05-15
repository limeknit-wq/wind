package com.appdoggaebi.megaliferootback.fc.codef.bundle.dto;

/**
 * NHIS 묶음(진료/투약 + 건강검진 + 건강나이) 통합 요청 입력.
 *
 * 같은 본인정보 + 같은 id 로 3개 API 를 순차 호출 → 사용자는 PASS 인증 1번.
 * 각 API 별 옵셔널 파라미터는 default 로 처리.
 */
public class NhisBundleAuthInput {

    // 공통 본인정보 (3개 API 모두 사용)
    private String userName;
    /** YYYYMMDD */
    private String birthDate;
    private String phoneNo;
    /** 0:SKT, 1:KT, 2:LGU+ */
    private String telecom;
    /** 1:카카오 3:삼성 4:KB 5:PASS 6:네이버 7:신한 8:toss 10:NH */
    private String loginTypeLevel;

    // 진료/투약 옵션 (default: 최근 1년, 본인+영유아, 상세 포함)
    /** yyyyMMdd. 미입력 시 1년 전 */
    private String treatmentStartDate;
    /** yyyyMMdd. 미입력 시 당일 */
    private String treatmentEndDate;

    // 건강검진 옵션 (default: 최근 10년, 본인검진, 1+4 형식)
    private String healthSearchStartYear;
    private String healthSearchEndYear;

    // 건강나이 옵션 (default: 신규사용자)
    private String healthAgeDate;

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

    public String getTreatmentStartDate() { return treatmentStartDate; }
    public void setTreatmentStartDate(String treatmentStartDate) { this.treatmentStartDate = treatmentStartDate; }

    public String getTreatmentEndDate() { return treatmentEndDate; }
    public void setTreatmentEndDate(String treatmentEndDate) { this.treatmentEndDate = treatmentEndDate; }

    public String getHealthSearchStartYear() { return healthSearchStartYear; }
    public void setHealthSearchStartYear(String healthSearchStartYear) { this.healthSearchStartYear = healthSearchStartYear; }

    public String getHealthSearchEndYear() { return healthSearchEndYear; }
    public void setHealthSearchEndYear(String healthSearchEndYear) { this.healthSearchEndYear = healthSearchEndYear; }

    public String getHealthAgeDate() { return healthAgeDate; }
    public void setHealthAgeDate(String healthAgeDate) { this.healthAgeDate = healthAgeDate; }
}
