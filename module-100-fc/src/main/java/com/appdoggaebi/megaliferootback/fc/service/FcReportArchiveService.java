package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.common.FcS3CommonService;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcReportArchive;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcReportArchiveItem;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcReportArchiveQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.time.format.DateTimeFormatter;
import java.util.List;

/**
 * 발급된 PDF 보고서 보관 + 고객 상세 조회 + presigned 다운로드.
 *
 * 매칭 정책 (메모리 `reference_fc_fax_claim_flow.md` 와 일관):
 *  - 저장 시 customerId 있으면 FK 저장, 없으면 null + 이름/휴대전화(숫자만) 스냅샷
 *  - 조회 시 (customerId 일치) OR (이름+휴대전화 일치) 둘 다 합산
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FcReportArchiveService {

    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private final FcReportArchiveQdslRepository repository;
    private final FcCustomerQdslRepository customerRepository;
    private final FcS3CommonService s3CommonService;

    @Transactional
    public Long upload(String managerEmployeeCode, MultipartFile file,
                       Long customerId, String customerName, String customerPhone,
                       String reportType, Integer pageCount) {
        if (file == null || file.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "PDF 파일이 필요합니다.");
        }
        if (customerName == null || customerName.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "고객명이 필요합니다.");
        }
        if (customerPhone == null || customerPhone.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "고객 휴대전화가 필요합니다.");
        }
        String phoneDigits = customerPhone.replaceAll("\\D", "");
        if (phoneDigits.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "고객 휴대전화 형식이 올바르지 않습니다.");
        }
        String type = (reportType == null || reportType.isBlank()) ? "AI보험분석" : reportType.trim();

        // customerId 가 본인 소유 아니면 무시 (보안)
        Long safeCustomerId = null;
        if (customerId != null) {
            customerRepository.findOwnedById(customerId, managerEmployeeCode)
                    .ifPresent(c -> { /* 본인 소유 확인됨 */ });
            // 본인 소유 아니면 null 처리 — 이름/전화 매칭으로 폴백
            safeCustomerId = customerRepository.findOwnedById(customerId, managerEmployeeCode)
                    .map(FcCustomer::getId).orElse(null);
        }

        // S3 업로드 — prefix: report/{managerCode}/
        String prefix = "report/" + managerEmployeeCode;
        FcS3CommonService.UploadResult ur = s3CommonService.upload(file, prefix);

        FcReportArchive saved = repository.save(
                FcReportArchive.create(managerEmployeeCode, safeCustomerId,
                        customerName.trim(), phoneDigits, type, ur.key(), ur.size(), pageCount)
        );
        log.info("[report-archive] uploaded id={} customer={} type={}", saved.getId(), customerName, type);
        return saved.getId();
    }

    @Transactional(readOnly = true)
    public List<FcReportArchiveItem> listByCustomer(String managerEmployeeCode, Long customerId) {
        FcCustomer c = customerRepository.findOwnedById(customerId, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        String phoneDigits = c.getPhone() == null ? "" : c.getPhone().replaceAll("\\D", "");
        return repository.findByCustomer(managerEmployeeCode, c.getId(), c.getName(), phoneDigits).stream()
                .map(r -> new FcReportArchiveItem(
                        r.getId(),
                        r.getReportType(),
                        DATETIME_FMT.format(r.getIssuedAt()),
                        r.getFileSize(),
                        r.getPageCount(),
                        r.getCustomerId() != null && r.getCustomerId().equals(c.getId())
                ))
                .toList();
    }

    @Transactional(readOnly = true)
    public String downloadUrl(Long id, String managerEmployeeCode, boolean inline) {
        FcReportArchive r = repository.findOwnedById(id, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        if (inline) return s3CommonService.presignedInlineUrl(r.getS3Path());
        String fileName = String.format("%s_%s.pdf", r.getReportType(), r.getCustomerName());
        return s3CommonService.presignedGetUrl(r.getS3Path(), fileName);
    }

    @Transactional
    public void delete(Long id, String managerEmployeeCode) {
        FcReportArchive r = repository.findOwnedById(id, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        r.markDeleted();
        repository.save(r);
    }
}
