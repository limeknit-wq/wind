package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskComplaintManagement;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto2_Complaint {

    private Integer number;
    private String receptionDate;
    private String progressStatus;
    private String submissionDate;
    private String complaintCategory;
    private String complaintTypeMajor;
    private String complaintTypeMinor;
    private String complaint;
    private String content;
    private String relatedEmployeeCode;
    private String policyNumber;
    private String employeeCode;
    private String receptionName;
    private String receptionPath;
    private String processingResult;
    private String closingDate;
    private String remarks;
    private String complaintTypeDetail;
    private String receptionManager;
    private String documentAttachmentFile;
    private String processingContent;
    private String processingRequestAttachmentFile;
    private String answerAttachmentFile;
    private LocalDateTime answerRegisterDate;
    private String documentAttachmentFilePath;
    private String processingAttachmentFilePath;
    private String answerAttachmentFilePath;

    public Dto2_Complaint(RiskComplaintManagement entity) {
        this.number = entity.getNumber();
        this.receptionDate = entity.getReceptionDate();
        this.progressStatus = entity.getProgressStatus();
        this.submissionDate = entity.getSubmissionDate();
        this.complaintCategory = entity.getComplaintCategory();
        this.complaintTypeMajor = entity.getComplaintTypeMajor();
        this.complaintTypeMinor = entity.getComplaintTypeMinor();
        this.complaint = entity.getComplaint();
        this.content = entity.getContent();
        this.relatedEmployeeCode = entity.getRelatedEmployeeCode();
        this.policyNumber = entity.getPolicyNumber();
        this.employeeCode = entity.getEmployeeCode();
        this.receptionName = entity.getReceptionName();
        this.receptionPath = entity.getReceptionPath();
        this.processingResult = entity.getProcessingResult();
        this.closingDate = entity.getClosingDate();
        this.remarks = entity.getRemarks();
        this.complaintTypeDetail = entity.getComplaintTypeDetail();
        this.receptionManager = entity.getReceptionManager();
        this.documentAttachmentFile = entity.getDocumentAttachmentFile();
        this.processingContent = entity.getProcessingContent();
        this.processingRequestAttachmentFile = entity.getProcessingRequestAttachmentFile();
        this.answerAttachmentFile = entity.getAnswerAttachmentFile();
        this.answerRegisterDate = entity.getAnswerRegisterDate();
        this.documentAttachmentFilePath = entity.getDocumentAttachmentFilePath();
        this.processingAttachmentFilePath = entity.getProcessingAttachmentFilePath();
        this.answerAttachmentFilePath = entity.getAnswerAttachmentFilePath();
    }
}
