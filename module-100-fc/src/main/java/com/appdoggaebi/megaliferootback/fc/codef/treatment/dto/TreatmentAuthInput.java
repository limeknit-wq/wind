package com.appdoggaebi.megaliferootback.fc.codef.treatment.dto;

/**
 * CODEF 진료 및 투약정보 API 요청 입력 (간편인증).
 *
 * 백엔드 호출: POST /v1/kr/public/pp/nhis-treatment/information
 * 프론트 src/api/codef.ts TreatmentAuthInput 미러.
 */
public class TreatmentAuthInput {

    private String userName;
    /** YYYYMMDD 8자리 (백엔드에서 identity=8자리, birthDate=뒤 6자리로 분리) */
    private String birthDate;
    private String phoneNo;
    /** 0:SKT, 1:KT, 2:LGU+ */
    private String telecom;
    /** 1:카카오 3:삼성 4:KB 5:PASS 6:네이버 7:신한 8:toss 10:NH (default 1) */
    private String loginTypeLevel;
    /** 식별 ID (다건 처리용). null 가능 */
    private String id;
    /** yyyyMMdd. null이면 백엔드가 1년 전 자동 세팅 */
    private String startDate;
    /** yyyyMMdd. null이면 백엔드가 당일 자동 세팅 */
    private String endDate;
    /** 0:전체, 1:본인, 2:영유아 (default 0) */
    private String type;
    /** 약품이미지 포함 여부 "1":포함, "0":미포함 (default 0) */
    private String drugImageYN;
    /** 복약지도 포함 여부 "1":포함, "0":미포함 (default 0) */
    private String medicationDirectionYN;
    /** 의약품 상세 포함 여부 "1":포함, "0":미포함 (default 0) */
    private String detailYN;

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

    public String getStartDate() { return startDate; }
    public void setStartDate(String startDate) { this.startDate = startDate; }

    public String getEndDate() { return endDate; }
    public void setEndDate(String endDate) { this.endDate = endDate; }

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public String getDrugImageYN() { return drugImageYN; }
    public void setDrugImageYN(String drugImageYN) { this.drugImageYN = drugImageYN; }

    public String getMedicationDirectionYN() { return medicationDirectionYN; }
    public void setMedicationDirectionYN(String medicationDirectionYN) { this.medicationDirectionYN = medicationDirectionYN; }

    public String getDetailYN() { return detailYN; }
    public void setDetailYN(String detailYN) { this.detailYN = detailYN; }
}
