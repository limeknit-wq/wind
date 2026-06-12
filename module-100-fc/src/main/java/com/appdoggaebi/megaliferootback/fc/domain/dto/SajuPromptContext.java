package com.appdoggaebi.megaliferootback.fc.domain.dto;

import java.util.List;

/**
 * 프론트가 보내는 사주풀이 입력 — InsuranceReport 에서 buildPrompt 가 사용하는
 * 부분만 추출한 요약본. raw 도메인 모델은 프론트에 두고, 백엔드는 텍스트 조립만 함.
 *
 * 각 필드는 nullable — 데이터 없으면 프롬프트에서 "없음"으로 표시.
 */
public class SajuPromptContext {

    private Customer customer;
    /** "BMI 24.3", "혈압 120/80", "공복혈당 95mg/dL" 같은 표현 */
    private List<String> metrics;
    /** "현재 흡연자 (5.0갑년)" / "비흡연자" */
    private String smokingDesc;
    /** 본인 진단/약물치료 질환명 한국어 */
    private List<String> ownDiseases;
    /** 가족력 질환명 한국어 */
    private List<String> familyHistory;
    /** "고혈압: 경고 (동년배 대비 +35%)" 같은 표현 */
    private List<String> topDiseases;
    /** 암 위험도 상위 */
    private List<String> topCancers;
    /** "상해입원의료비: 부족 5,000만원" 같은 표현 */
    private List<String> topGaps;
    /** "31.5세 (실제와 +0.5년 차이)" 또는 "미산출" */
    private String bioAgeDesc;

    public Customer getCustomer() { return customer; }
    public void setCustomer(Customer customer) { this.customer = customer; }

    public List<String> getMetrics() { return metrics; }
    public void setMetrics(List<String> metrics) { this.metrics = metrics; }

    public String getSmokingDesc() { return smokingDesc; }
    public void setSmokingDesc(String smokingDesc) { this.smokingDesc = smokingDesc; }

    public List<String> getOwnDiseases() { return ownDiseases; }
    public void setOwnDiseases(List<String> ownDiseases) { this.ownDiseases = ownDiseases; }

    public List<String> getFamilyHistory() { return familyHistory; }
    public void setFamilyHistory(List<String> familyHistory) { this.familyHistory = familyHistory; }

    public List<String> getTopDiseases() { return topDiseases; }
    public void setTopDiseases(List<String> topDiseases) { this.topDiseases = topDiseases; }

    public List<String> getTopCancers() { return topCancers; }
    public void setTopCancers(List<String> topCancers) { this.topCancers = topCancers; }

    public List<String> getTopGaps() { return topGaps; }
    public void setTopGaps(List<String> topGaps) { this.topGaps = topGaps; }

    public String getBioAgeDesc() { return bioAgeDesc; }
    public void setBioAgeDesc(String bioAgeDesc) { this.bioAgeDesc = bioAgeDesc; }

    public static class Customer {
        private String name;
        private String gender;        // "남" | "여" | null
        private String birthDate;     // "YYYYMMDD" 또는 null
        /** "양력" / "음력" / null — Phase A 미사용, 양력으로 가정 */
        private String calendarType;
        /** 0~23 출생 시. null 가능 (시주 미상). */
        private Integer birthHour;
        /** 0~59 출생 분. null 가능. */
        private Integer birthMinute;

        public String getName() { return name; }
        public void setName(String name) { this.name = name; }

        public String getGender() { return gender; }
        public void setGender(String gender) { this.gender = gender; }

        public String getBirthDate() { return birthDate; }
        public void setBirthDate(String birthDate) { this.birthDate = birthDate; }

        public String getCalendarType() { return calendarType; }
        public void setCalendarType(String calendarType) { this.calendarType = calendarType; }

        public Integer getBirthHour() { return birthHour; }
        public void setBirthHour(Integer birthHour) { this.birthHour = birthHour; }

        public Integer getBirthMinute() { return birthMinute; }
        public void setBirthMinute(Integer birthMinute) { this.birthMinute = birthMinute; }
    }
}
