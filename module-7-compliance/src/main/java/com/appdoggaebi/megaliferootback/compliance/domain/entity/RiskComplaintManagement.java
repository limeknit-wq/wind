package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_민원관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class RiskComplaintManagement {

    @Id
    @Column(name = "접수번호")
    private Integer number;

    @Column(name = "접수일", length = 8)
    private String receptionDate;

    @Column(name = "진행상태", length = 10)
    private String progressStatus;

    @Column(name = "제출기일", length = 8)
    private String submissionDate;

    @Column(name = "민원구분", length = 10)
    private String complaintCategory;

    @Column(name = "민원유형_대분류", length = 10)
    private String complaintTypeMajor;

    @Column(name = "민원유형_소분류", length = 10)
    private String complaintTypeMinor;

    @Column(name = "민원인", length = 100)
    private String complaint;

    @Column(name = "요청내용", length = 10)
    private String content;

    @Column(name = "관련사원코드", length = 10)
    private String relatedEmployeeCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "담당사원코드", length = 10)
    private String employeeCode;

    @Column(name = "접수처명", length = 100)
    private String receptionName;

    @Column(name = "접수경로", length = 10)
    private String receptionPath;

    @Column(name = "처리결과", length = 10)
    private String processingResult;

    @Column(name = "종결일자", length = 8)
    private String closingDate;

    @Column(name = "비고", length = 300)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "민원유형_상세사유", length = 100)
    private String complaintTypeDetail;

    @Column(name = "접수처담당자", length = 50)
    private String receptionManager;

    @Column(name = "접수서류첨부파일", length = 100)
    private String documentAttachmentFile;

    @Column(name = "처리내용", length = 100)
    private String processingContent;

    @Column(name = "처리요청첨부파일", length = 100)
    private String processingRequestAttachmentFile;

    @Column(name = "답변서첨부파일", length = 100)
    private String answerAttachmentFile;

    @Column(name = "답변서등록일자")
    private LocalDateTime answerRegisterDate;

    @Column(name = "접수서류첨부파일경로", length = 100)
    private String documentAttachmentFilePath;

    @Column(name = "처리요청첨부파일경로", length = 100)
    private String processingAttachmentFilePath;

    @Column(name = "답변서첨부파일경로", length = 100)
    private String answerAttachmentFilePath;

}