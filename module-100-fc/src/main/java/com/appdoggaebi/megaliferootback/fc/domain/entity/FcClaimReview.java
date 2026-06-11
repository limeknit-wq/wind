package com.appdoggaebi.megaliferootback.fc.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.Nationalized;

import java.time.LocalDateTime;

/**
 * FC 청구 검토 — AI 보험금 청구 가능성 분석 (약관·판례·의학적 근거).
 *
 * <p>진료내역서 + 가입 약관을 Gemini multimodal 에 보내 분석한 결과만 영구 저장.
 * 파일 자체는 휘발성 (분석 후 보관 X).
 */
@Entity
@Table(name = "FC_청구검토")
@Getter
@Setter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcClaimReview {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "담당자코드", nullable = false, length = 10)
    private String managerEmployeeCode;

    @Nationalized
    @Column(name = "청구상황", nullable = false, columnDefinition = "NVARCHAR(MAX)")
    private String situation;

    /** 응답 JSON 전체 (verdict / probability / summary / grounds / recommendations). */
    @Nationalized
    @Column(name = "분석결과JSON", columnDefinition = "NVARCHAR(MAX)")
    private String resultJson;

    /** likely / risky / unlikely. */
    @Column(name = "판정", length = 20)
    private String verdict;

    /** 0-100. */
    @Column(name = "확률")
    private Integer probabilityPercent;

    @Nationalized
    @Column(name = "요약", length = 500)
    private String summary;

    @Column(name = "첨부파일수_진료", nullable = false)
    private Integer medicalFileCount = 0;

    @Column(name = "첨부파일수_약관", nullable = false)
    private Integer policyFileCount = 0;

    @Column(name = "모델사용", length = 50)
    private String modelUsed;

    @Nationalized
    @Column(name = "오류메시지", length = 1000)
    private String errorMessage;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn = "F";

    public static FcClaimReview create(String managerEmployeeCode, String situation,
                                       int medicalFileCount, int policyFileCount) {
        FcClaimReview r = new FcClaimReview();
        r.managerEmployeeCode = managerEmployeeCode;
        r.situation = situation;
        r.medicalFileCount = medicalFileCount;
        r.policyFileCount = policyFileCount;
        LocalDateTime now = LocalDateTime.now();
        r.registeredAt = now;
        r.modifiedAt = now;
        r.deletedYn = "F";
        return r;
    }

    public void applyResult(String resultJson, String verdict, Integer probability,
                            String summary, String modelUsed) {
        this.resultJson = resultJson;
        this.verdict = verdict;
        this.probabilityPercent = probability;
        this.summary = summary;
        this.modelUsed = modelUsed;
        this.errorMessage = null;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markFailed(String errorMessage) {
        this.errorMessage = errorMessage;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markDeleted() {
        this.deletedYn = "T";
        this.modifiedAt = LocalDateTime.now();
    }

    public boolean isOwnedBy(String employeeCode) {
        return this.managerEmployeeCode != null && this.managerEmployeeCode.equals(employeeCode);
    }
}
