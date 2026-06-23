package com.appdoggaebi.megaliferootback.fc.domain.dto;

import java.util.List;
import java.util.Map;

/**
 * 공개 설문 페이지(/survey/:token) 제출 요청.
 *
 * 응답 구조는 10문항 + 인증/동의. 컨트롤러는 raw Map 으로 받아 그대로 응답JSON에 직렬화.
 * 필수 동의({@code consents.privacy} = true) 미체크 시 서버에서 400 거부.
 *
 * <p>스키마 예시:
 * <pre>
 * {
 *   "customer": { "name": "홍길동", "birthDate": "19850506", "phone": "01012345678" },
 *   "answers": {
 *     "q1_job":          { "options": [...], "custom": "..." },
 *     ...
 *     "q7_concern":      { "priorities": [...], "custom": "..." },
 *     "q8_interests":    { "options": [...] },
 *     "q10_recentMind":  { "options": [...], "custom": "..." }
 *   },
 *   "consents": { "mydataAuth": false, "credit4uAuth": false, "privacy": true },
 *   "credentials": { "credit4uId": "...", "credit4uPassword": "..." }  // 선택
 * }
 * </pre>
 */
public class FcSurveySubmitRequest {

    private Map<String, Object> customer;
    private Map<String, Object> answers;
    private Consents consents;
    /** 선택 — 고객이 직접 입력한 크레딧포유 자격증명. 서버가 AES 암호화 후 응답JSON에 저장. */
    private Credentials credentials;

    public Map<String, Object> getCustomer() { return customer; }
    public void setCustomer(Map<String, Object> customer) { this.customer = customer; }

    public Map<String, Object> getAnswers() { return answers; }
    public void setAnswers(Map<String, Object> answers) { this.answers = answers; }

    public Consents getConsents() { return consents; }
    public void setConsents(Consents consents) { this.consents = consents; }

    public Credentials getCredentials() { return credentials; }
    public void setCredentials(Credentials credentials) { this.credentials = credentials; }

    /** 크레딧포유 자격증명 — 둘 다 입력됐을 때만 의미 있음. 평문 수신 → 서버에서 즉시 AES 암호화. */
    public static class Credentials {
        private String credit4uId;
        private String credit4uPassword;

        public String getCredit4uId() { return credit4uId; }
        public void setCredit4uId(String credit4uId) { this.credit4uId = credit4uId; }

        public String getCredit4uPassword() { return credit4uPassword; }
        public void setCredit4uPassword(String credit4uPassword) { this.credit4uPassword = credit4uPassword; }
    }

    public static class Consents {
        private boolean mydataAuth;
        private boolean credit4uAuth;
        private boolean privacy;

        public boolean isMydataAuth() { return mydataAuth; }
        public void setMydataAuth(boolean mydataAuth) { this.mydataAuth = mydataAuth; }

        public boolean isCredit4uAuth() { return credit4uAuth; }
        public void setCredit4uAuth(boolean credit4uAuth) { this.credit4uAuth = credit4uAuth; }

        public boolean isPrivacy() { return privacy; }
        public void setPrivacy(boolean privacy) { this.privacy = privacy; }
    }
}
