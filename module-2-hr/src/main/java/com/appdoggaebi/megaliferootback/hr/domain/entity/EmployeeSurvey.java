package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;

import java.time.LocalDateTime;

/**
 * 설계사 인성·열정 자가진단 설문 (관리자 인사조직 사원관리에서 등록/조회).
 *
 * <p>전체 응답(객관식 12 + 주관식 2 + 동의)은 {@code 응답JSON}(NVARCHAR MAX)에 저장하고,
 * 목록/검색용으로 성명·연락처·보험경력·소속·희망지점·작성일만 별도 컬럼으로 추출한다.
 * 점수/모범답안은 저장하지 않는다(원본 설문 방침).
 *
 * @see com.appdoggaebi.megaliferootback.hr.service.EmployeeSurveyService
 */
@Entity
@Table(name = "사원_자가설문")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class EmployeeSurvey {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Nationalized
    @Column(name = "성명", nullable = false, length = 50)
    private String applicantName;

    @Column(name = "연락처", length = 20)
    private String phone;

    @Column(name = "보험경력년")
    private Integer careerYears;

    @Column(name = "보험경력개월")
    private Integer careerMonths;

    @Nationalized
    @Column(name = "현전소속", length = 100)
    private String currentAffiliation;

    @Nationalized
    @Column(name = "희망지점", length = 100)
    private String desiredBranch;

    @Column(name = "작성일", length = 10)
    private String writtenDate;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Nationalized
    @Column(name = "응답JSON", columnDefinition = "NVARCHAR(MAX)")
    private String responseJson;

    @Column(name = "동의여부", nullable = false, length = 1)
    private String agreedYn;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn;

    /** 신규 설문 응답 등록. */
    public static EmployeeSurvey create(String applicantName, String phone,
                                        Integer careerYears, Integer careerMonths,
                                        String currentAffiliation, String desiredBranch,
                                        String writtenDate, String employeeCode,
                                        String responseJson, boolean agreedPrivacy) {
        LocalDateTime now = LocalDateTime.now();
        EmployeeSurvey e = new EmployeeSurvey();
        e.applicantName = applicantName;
        e.phone = blankToNull(phone);
        e.careerYears = careerYears;
        e.careerMonths = careerMonths;
        e.currentAffiliation = blankToNull(currentAffiliation);
        e.desiredBranch = blankToNull(desiredBranch);
        e.writtenDate = blankToNull(writtenDate);
        e.employeeCode = blankToNull(employeeCode);
        e.responseJson = responseJson;
        e.agreedYn = agreedPrivacy ? "T" : "F";
        e.registeredAt = now;
        e.modifiedAt = now;
        e.deletedYn = "F";
        return e;
    }

    /** 소프트 삭제. */
    public void markDeleted() {
        this.deletedYn = "T";
        this.modifiedAt = LocalDateTime.now();
    }

    private static String blankToNull(String s) {
        return (s == null || s.isBlank()) ? null : s;
    }
}
