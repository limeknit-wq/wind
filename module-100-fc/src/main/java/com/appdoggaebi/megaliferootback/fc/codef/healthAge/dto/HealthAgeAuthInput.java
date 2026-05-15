package com.appdoggaebi.megaliferootback.fc.codef.healthAge.dto;

/**
 * CODEF 건강나이 알아보기 (NHIS hi-nhis-list/review-health-age) 요청 입력.
 *
 * 6f0c3d3 커밋의 프론트 직접 호출 코드를 백엔드로 이관한 버전.
 *
 * userType:
 *   "0" = 신규사용자 (기본) — 본인인증만으로 조회 가능
 *   "1" = 기존사용자 — 별도 NHIS 회원가입 ID/PW 필요 (userId/userPassword)
 */
public class HealthAgeAuthInput {

    private String userName;
    /** YYYYMMDD 8자리 */
    private String birthDate;
    private String phoneNo;
    /** 0:SKT, 1:KT, 2:LGU+ */
    private String telecom;
    /** 간편인증 제공처 1:카카오 3:삼성 4:KB 5:PASS 6:네이버 7:신한 8:toss 10:NH */
    private String loginTypeLevel;
    /** 0:신규, 1:기존 (default 0) */
    private String userType;
    /** userType="1" 일 때 NHIS 회원 ID */
    private String userId;
    /** userType="1" 일 때 NHIS 회원 비밀번호 (평문 — 백엔드에서 RSA 암호화 처리) */
    private String userPassword;
    /** 검진일자 YYYYMMDD (미입력 시 최근) */
    private String date;
    /** 다건요청용 식별값 (Bundle 호출 시 동일 id 사용) */
    private String id;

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

    public String getUserType() { return userType; }
    public void setUserType(String userType) { this.userType = userType; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public String getUserPassword() { return userPassword; }
    public void setUserPassword(String userPassword) { this.userPassword = userPassword; }

    public String getDate() { return date; }
    public void setDate(String date) { this.date = date; }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
}
