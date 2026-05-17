package com.appdoggaebi.megaliferootback.fc.domain.dto;

/**
 * CODEF 2-way (간편인증/SMS/PASS) 1차 응답에서 받아 2차 호출에 동봉하는 컨텍스트.
 * Health/Contract 양쪽이 동일 형태로 사용 — codef.dto 공용.
 * stateless: 프론트가 받았다가 다시 보내는 패턴.
 */
public class TwoWayContext {

    private Long jobIndex;
    private Long threadIndex;
    private String jti;
    private Long twoWayTimestamp;

    public Long getJobIndex() { return jobIndex; }
    public void setJobIndex(Long jobIndex) { this.jobIndex = jobIndex; }

    public Long getThreadIndex() { return threadIndex; }
    public void setThreadIndex(Long threadIndex) { this.threadIndex = threadIndex; }

    public String getJti() { return jti; }
    public void setJti(String jti) { this.jti = jti; }

    public Long getTwoWayTimestamp() { return twoWayTimestamp; }
    public void setTwoWayTimestamp(Long twoWayTimestamp) { this.twoWayTimestamp = twoWayTimestamp; }
}
