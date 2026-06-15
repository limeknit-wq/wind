package com.appdoggaebi.megaliferootback.hr.domain.dto;

import lombok.Data;

import java.util.List;

/**
 * 설계사 자가설문 조회 응답 DTO (목록 + 상세 공용).
 *
 * <p>목록 조회 시 {@code part1}/{@code part2}/{@code q13}/{@code q14}는 채우지 않는다(null).
 * 상세 조회 시 응답JSON을 파싱해 전부 채운다.
 */
@Data
public class Dto3_EmployeeSurvey {

    private Long id;
    private String applicantName;
    private String phone;
    private Integer careerYears;
    private Integer careerMonths;
    private String careerText;          // "N년 M개월" 표시용
    private String currentAffiliation;
    private String desiredBranch;
    private String writtenDate;
    private String employeeCode;
    private String agreedYn;            // 'T'/'F'
    private String registeredAt;        // ISO-8601 문자열

    // ── 상세 조회 시에만 채움 ──
    private List<Integer> part1;
    private List<Integer> part2;
    private String q13;
    private String q14;
}
