package com.appdoggaebi.megaliferootback.fc.codef.contract.dto;

/**
 * 프론트 src/api/codef.ts ContractInfoAuthInput 미러 (credit4u).
 * password 는 평문으로 받아 백엔드에서 RSA 암호화 (jsencrypt 대체).
 */
public class ContractInfoAuthInput {

    /** 크레딧포유 자체 ID (6~12자) */
    private String id;
    /** 크레딧포유 비번 평문 */
    private String password;
    private String userName;
    /** YYYYMMDD */
    private String birthDate;
    private String phoneNo;
    /** 0:SKT, 1:KT, 2:LGU+, 3:알뜰SKT, 4:알뜰KT, 5:알뜰LGU+ */
    private String telecom;
    /** 0:SMS, 1:PASS (기본 "0") */
    private String authMethod;

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }

    public String getBirthDate() { return birthDate; }
    public void setBirthDate(String birthDate) { this.birthDate = birthDate; }

    public String getPhoneNo() { return phoneNo; }
    public void setPhoneNo(String phoneNo) { this.phoneNo = phoneNo; }

    public String getTelecom() { return telecom; }
    public void setTelecom(String telecom) { this.telecom = telecom; }

    public String getAuthMethod() { return authMethod; }
    public void setAuthMethod(String authMethod) { this.authMethod = authMethod; }
}
