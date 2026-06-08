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
import org.hibernate.annotations.Nationalized;

import java.time.LocalDateTime;

/**
 * 발급된 보고서 PDF 의 S3 보관 이력. 고객 상세 페이지에서 본인 보고서 목록을 조회할 때 데이터 소스.
 *
 * 격리: 담당자코드 = JWT noEmp.
 * 매칭: 자동완성 선택 시 customerId FK 저장 (우선),
 *       직접 입력은 customerId=null + 이름/휴대전화 스냅샷으로 보조 매칭.
 */
@Entity
@Table(name = "FC_보고서이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcReportArchive {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "담당자코드", nullable = false, length = 10)
    private String managerEmployeeCode;

    /** FC_고객 FK — 자동완성 선택 시. 직접 입력은 null. */
    @Column(name = "고객일련번호")
    private Long customerId;

    @Nationalized
    @Column(name = "고객명", nullable = false, length = 50)
    private String customerName;

    /** 숫자만 스냅샷 — 매칭 fallback */
    @Column(name = "휴대전화", nullable = false, length = 20)
    private String customerPhone;

    /** 'AI보험분석' 등 보고서 카테고리 */
    @Nationalized
    @Column(name = "보고서종류", nullable = false, length = 20)
    private String reportType;

    @Column(name = "S3경로", nullable = false, length = 1000)
    private String s3Path;

    @Column(name = "파일크기", nullable = false)
    private Long fileSize;

    @Column(name = "페이지수")
    private Integer pageCount;

    @Column(name = "발급일시", nullable = false)
    private LocalDateTime issuedAt;

    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn;

    public static FcReportArchive create(String managerEmployeeCode, Long customerId,
                                          String customerName, String customerPhone,
                                          String reportType, String s3Path, long fileSize,
                                          Integer pageCount) {
        FcReportArchive e = new FcReportArchive();
        e.managerEmployeeCode = managerEmployeeCode;
        e.customerId = customerId;
        e.customerName = customerName;
        e.customerPhone = customerPhone;
        e.reportType = reportType;
        e.s3Path = s3Path;
        e.fileSize = fileSize;
        e.pageCount = pageCount;
        e.issuedAt = LocalDateTime.now();
        e.deletedYn = "F";
        return e;
    }

    public void markDeleted() {
        this.deletedYn = "T";
    }
}
