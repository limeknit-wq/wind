package com.appdoggaebi.megaliferootback.hr.domain.dto;

import lombok.Data;

import java.util.List;

/**
 * 설계사 자가설문 등록 요청 바디.
 *
 * <p>{@code part1}/{@code part2}는 각 문항에서 선택한 보기 번호(1-base, 미응답은 null/0).
 * Part1 = 가치관 진단 6문항, Part2 = 업무 태도 진단 6문항. {@code q13}/{@code q14}는 주관식.
 */
@Data
public class EmployeeSurveyCreateRequest {

    // ── 응답자 정보 ──
    private String applicantName;       // 성명 (필수)
    private String phone;               // 연락처
    private Integer careerYears;        // 보험경력(년)
    private Integer careerMonths;       // 보험경력(개월)
    private String currentAffiliation;  // 현/전 소속
    private String desiredBranch;       // 희망지점
    private String writtenDate;         // 작성일 (YYYY-MM-DD)
    private String employeeCode;        // 사원코드 (선택 연결, 없으면 null)

    // ── 응답 ──
    private List<Integer> part1;        // Part1 객관식 선택 보기번호 (6)
    private List<Integer> part2;        // Part2 객관식 선택 보기번호 (6)
    private String q13;                 // 주관식 13
    private String q14;                 // 주관식 14

    // ── 동의 ──
    private boolean agreedPrivacy;      // 개인정보 수집·이용 동의
}
