package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.common.FcS3CommonService;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcFaxClaim;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcFaxClaimAttachment;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcInsurerNumber;
import com.appdoggaebi.megaliferootback.fc.external.PdfMergeService;
import com.appdoggaebi.megaliferootback.fc.external.PopbillFaxClient;
import com.appdoggaebi.megaliferootback.fc.repository.FcFaxClaimQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcFaxSenderNumberQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcInsurerNumberQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;
import jakarta.annotation.PostConstruct;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;
import software.amazon.awssdk.core.sync.RequestBody;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;

import java.io.IOException;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import org.springframework.beans.factory.annotation.Qualifier;

/**
 * 팩스 전송 흐름 — 동기 부분(원본 업로드 + 이력 INSERT)은 트랜잭션, 외부 팩스 호출은 비동기.
 *
 * 1. 검증 (수신처/고객명/파일 1개 이상)
 * 2. FC_보험사번호 에서 수신팩스번호 조회 (담당자 본인 소유)
 * 3. 이력 INSERT (status=대기) → 첨부 INSERT → S3 원본 업로드
 * 4. PDF 병합 (이미지/PDF 합쳐 단일 PDF) → S3 업로드 → 이력 mergedPdfPath 갱신
 * 5. (비동기) 팝빌 호출 → 성공/실패 상태 갱신
 *
 * 응답: 즉시 이력 ID 반환 — 프론트는 GET /{id} 로 상태 확인.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FcFaxClaimService {

    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private final FcFaxClaimQdslRepository repository;
    private final FcInsurerNumberQdslRepository insurerNumberRepository;
    private final FcFaxSenderNumberQdslRepository senderNumberRepository;
    private final FcS3CommonService s3CommonService;
    private final PdfMergeService pdfMergeService;
    private final PopbillFaxClient popbillFaxClient;
    private final PlatformTransactionManager transactionManager;
    private TransactionTemplate txTemplate;

    @PostConstruct
    void initTx() { this.txTemplate = new TransactionTemplate(transactionManager); }

    @Qualifier("fcS3Client")
    private final S3Client s3Client;

    @Value("${cloud.aws.s3.bucket}")
    private String bucket;

    private final ExecutorService asyncExecutor = Executors.newFixedThreadPool(2, r -> {
        Thread t = new Thread(r, "fax-claim-send");
        t.setDaemon(true);
        return t;
    });

    /**
     * 팩스 전송 요청 — 동기 부분 처리 후 이력 ID 반환. 발송 자체는 백그라운드.
     */
    @Transactional
    public Long create(String managerEmployeeCode,
                       String recipientInsurer, String senderNumber,
                       String customerName, Long customerId,
                       List<MultipartFile> files) {
        if (recipientInsurer == null || recipientInsurer.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "수신처를 선택해 주세요.");
        }
        if (senderNumber == null || senderNumber.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "발신번호를 선택해 주세요.");
        }
        if (customerName == null || customerName.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "고객명을 입력해 주세요.");
        }
        if (files == null || files.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "전송할 자료를 1개 이상 첨부해 주세요.");
        }

        // 수신팩스번호 조회 (담당자 본인 소유)
        String faxNumber = lookupFaxNumber(managerEmployeeCode, recipientInsurer);

        // 발신번호 본인 소유 검증 — 다른 FC 등록 번호로 위조 발송 차단
        String senderDigits = senderNumber.replaceAll("\\D", "");
        senderNumberRepository.findOwnedBySenderNumber(managerEmployeeCode, senderDigits)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.BAD_REQUEST, "본인 소유 발신번호가 아닙니다. 발신번호 등록 후 다시 시도해 주세요."));

        // 이력 INSERT (대기 상태)
        FcFaxClaim claim = repository.save(
                FcFaxClaim.create(managerEmployeeCode, recipientInsurer, faxNumber, senderDigits, customerName.trim(), customerId)
        );

        // 첨부 파일 S3 업로드 + 첨부 INSERT
        String prefix = "fax-claim/" + claim.getId() + "/원본";
        int order = 0;
        for (MultipartFile f : files) {
            FcS3CommonService.UploadResult ur = s3CommonService.upload(f, prefix);
            repository.saveAttachment(
                    FcFaxClaimAttachment.create(
                            claim.getId(),
                            f.getOriginalFilename() == null ? "file" : f.getOriginalFilename(),
                            ur.storedName(), ur.key(), ur.size(), f.getContentType(), order++)
            );
        }

        // 비동기 — PDF 병합 + 팩스 발송
        final Long claimId = claim.getId();
        final List<PdfMergeService.Input> mergeInputs = new ArrayList<>();
        for (MultipartFile f : files) {
            try {
                mergeInputs.add(new PdfMergeService.Input(f.getBytes(), f.getContentType(), f.getOriginalFilename()));
            } catch (IOException e) {
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "파일 읽기 실패: " + f.getOriginalFilename());
            }
        }
        CompletableFuture.runAsync(() -> processSendAsync(claimId, senderDigits, customerName.trim(), faxNumber, mergeInputs), asyncExecutor);
        return claimId;
    }

    /** 비동기 — PDF 병합 + S3 저장 + 팝빌 호출 + 상태 갱신. 별도 트랜잭션. */
    private void processSendAsync(Long claimId, String senderNumber, String recipientName, String faxNumber, List<PdfMergeService.Input> inputs) {
        try {
            // 1) PDF 병합
            PdfMergeService.Result merged = pdfMergeService.merge(inputs);

            // 2) 병합 PDF S3 업로드
            String mergedKey = "fax-claim/" + claimId + "/merged/" + UUID.randomUUID() + ".pdf";
            PutObjectRequest put = PutObjectRequest.builder()
                    .bucket(bucket).key(mergedKey)
                    .contentType("application/pdf")
                    .contentLength((long) merged.mergedPdfBytes.length)
                    .build();
            s3Client.putObject(put, RequestBody.fromBytes(merged.mergedPdfBytes));

            // 3) 이력에 병합 PDF 정보 저장
            applyAsync(claimId, c -> c.attachMergedPdf(mergedKey, (long) merged.mergedPdfBytes.length));

            // 4) 팝빌 호출
            String receiptNum;
            try {
                receiptNum = popbillFaxClient.send(senderNumber, recipientName, faxNumber, merged.mergedPdfBytes, "claim.pdf");
            } catch (Exception e) {
                applyAsync(claimId, c -> c.markFailed(e.getMessage()));
                log.warn("[fax-claim async] 팝빌 발송 실패 claimId={} reason={}", claimId, e.getMessage());
                return;
            }
            applyAsync(claimId, c -> c.markSending(receiptNum));

            // 5) 결과 확인 — 단순 폴링 (3회). 운영은 webhook 으로 대체.
            PopbillFaxClient.Status status = PopbillFaxClient.Status.PENDING;
            for (int i = 0; i < 3 && status == PopbillFaxClient.Status.PENDING; i++) {
                try { Thread.sleep(2000L); } catch (InterruptedException ignored) { Thread.currentThread().interrupt(); }
                status = popbillFaxClient.getResult(receiptNum);
            }
            final PopbillFaxClient.Status finalStatus = status;
            final int pages = merged.totalPages;
            applyAsync(claimId, c -> {
                switch (finalStatus) {
                    case SUCCESS -> c.markSuccess(pages);
                    case FAILED  -> c.markFailed("팝빌 응답 실패");
                    default -> { /* PENDING — 추후 별도 폴링 endpoint 에서 마무리 */ }
                }
            });
        } catch (Exception e) {
            log.error("[fax-claim async] 발송 실패 claimId={} : {}", claimId, e.toString(), e);
            applyAsync(claimId, c -> c.markFailed(e.getMessage()));
        }
    }

    /** 별도 트랜잭션으로 이력 row 단위 update. 담당자 검증 우회 — system 권한. */
    private void applyAsync(Long claimId, java.util.function.Consumer<FcFaxClaim> mutator) {
        txTemplate.executeWithoutResult(s -> {
            FcFaxClaim c = repository.findByIdSystem(claimId).orElse(null);
            if (c == null) {
                log.warn("[fax-claim async] not found id={}", claimId);
                return;
            }
            mutator.accept(c);
            repository.save(c);
        });
    }

    @Transactional(readOnly = true)
    public Page<FaxClaimItem> search(String managerEmployeeCode, String keyword, String status, Pageable pageable) {
        return repository.search(managerEmployeeCode, keyword, status, pageable)
                .map(c -> toItem(c, repository.countAttachments(c.getId())));
    }

    /** 엑셀 export — 본인 소유 전체 (페이지 없이). */
    @Transactional(readOnly = true)
    public List<FaxClaimItem> searchAll(String managerEmployeeCode, String keyword, String status) {
        return repository.searchAll(managerEmployeeCode, keyword, status).stream()
                .map(c -> toItem(c, repository.countAttachments(c.getId())))
                .toList();
    }

    /** 엑셀 바이너리 생성 — 본인 소유 + (옵션) keyword/status 필터링 적용. */
    @Transactional(readOnly = true)
    public byte[] buildExcelBytes(String managerEmployeeCode, String keyword, String status) {
        List<FaxClaimItem> rows = searchAll(managerEmployeeCode, keyword, status);
        String[] headers = {
                "등록일시", "고객명", "수신처", "수신팩스번호", "상태", "페이지수", "첨부수", "완료일시", "실패사유"
        };
        try (org.apache.poi.xssf.streaming.SXSSFWorkbook wb = new org.apache.poi.xssf.streaming.SXSSFWorkbook(500)) {
            org.apache.poi.ss.usermodel.Sheet sheet = wb.createSheet("팩스전송이력");
            org.apache.poi.ss.usermodel.CellStyle headerStyle = wb.createCellStyle();
            org.apache.poi.ss.usermodel.Font headerFont = wb.createFont();
            headerFont.setBold(true);
            headerStyle.setFont(headerFont);
            headerStyle.setAlignment(org.apache.poi.ss.usermodel.HorizontalAlignment.CENTER);

            org.apache.poi.ss.usermodel.Row headerRow = sheet.createRow(0);
            for (int i = 0; i < headers.length; i++) {
                org.apache.poi.ss.usermodel.Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
            }

            int rowIdx = 1;
            for (FaxClaimItem r : rows) {
                org.apache.poi.ss.usermodel.Row row = sheet.createRow(rowIdx++);
                row.createCell(0).setCellValue(r.registeredAt() == null ? "" : r.registeredAt());
                row.createCell(1).setCellValue(r.customerName() == null ? "" : r.customerName());
                row.createCell(2).setCellValue(r.recipient() == null ? "" : r.recipient());
                row.createCell(3).setCellValue(r.faxNumber() == null ? "" : r.faxNumber());
                row.createCell(4).setCellValue(r.status() == null ? "" : r.status());
                row.createCell(5).setCellValue(r.pageCount() == null ? 0 : r.pageCount());
                row.createCell(6).setCellValue(r.attachmentCount());
                row.createCell(7).setCellValue(r.completedAt() == null ? "" : r.completedAt());
                row.createCell(8).setCellValue(r.failureReason() == null ? "" : r.failureReason());
            }

            // SXSSF 는 column width 자동 계산 안 함 — 첫 row 기준으로 trackAllColumnsForAutoSizing 호출 필요하지만,
            // 비용 부담 큼. 합리적인 고정 폭으로 설정.
            int[] widths = { 4400, 3200, 4800, 4000, 1800, 1800, 1800, 4400, 6000 };
            for (int i = 0; i < widths.length; i++) sheet.setColumnWidth(i, widths[i]);

            java.io.ByteArrayOutputStream out = new java.io.ByteArrayOutputStream();
            wb.write(out);
            wb.dispose();
            return out.toByteArray();
        } catch (java.io.IOException e) {
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "엑셀 생성 실패: " + e.getMessage());
        }
    }

    @Transactional(readOnly = true)
    public FaxClaimItem getOne(Long id, String managerEmployeeCode) {
        FcFaxClaim c = repository.findOwnedById(id, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        return toItem(c, repository.countAttachments(c.getId()));
    }

    /** 상세 모달용 — 발신번호/외부ID/첨부 리스트 포함. */
    @Transactional(readOnly = true)
    public FaxClaimDetail getDetail(Long id, String managerEmployeeCode) {
        FcFaxClaim c = repository.findOwnedById(id, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        var attachments = repository.findAttachments(c.getId()).stream()
                .map(a -> new FaxAttachmentItem(
                        a.getId(),
                        a.getFileName(),
                        a.getFileSize(),
                        a.getMime()
                ))
                .toList();
        return new FaxClaimDetail(
                c.getId(),
                DATETIME_FMT.format(c.getRegisteredAt()),
                c.getCustomerName(),
                c.getCustomerId(),
                c.getRecipient(),
                c.getFaxNumber(),
                c.getSenderNumber(),
                c.getStatusKor(),
                c.getPageCount(),
                c.getExternalId(),
                c.getFailureReason(),
                c.getCompletedAt() == null ? null : DATETIME_FMT.format(c.getCompletedAt()),
                attachments,
                c.getMergedPdfPath() != null && !c.getMergedPdfPath().isBlank()
        );
    }

    /** 병합 PDF (실제 발송본) presigned URL — Content-Disposition=attachment. 본인 소유 검증. */
    public String presignedMergedPdfUrl(Long faxClaimId, String managerEmployeeCode) {
        FcFaxClaim c = repository.findOwnedById(faxClaimId, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        if (c.getMergedPdfPath() == null || c.getMergedPdfPath().isBlank()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "병합본이 아직 준비되지 않았습니다");
        }
        String fileName = c.getCustomerName() + "_" + c.getRecipient() + ".pdf";
        return s3CommonService.presignedGetUrl(c.getMergedPdfPath(), fileName);
    }

    /** 병합 PDF 미리보기(inline) presigned URL — 새 탭에서 직접 렌더. */
    public String presignedMergedPdfInlineUrl(Long faxClaimId, String managerEmployeeCode) {
        FcFaxClaim c = repository.findOwnedById(faxClaimId, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        if (c.getMergedPdfPath() == null || c.getMergedPdfPath().isBlank()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "병합본이 아직 준비되지 않았습니다");
        }
        return s3CommonService.presignedInlineUrl(c.getMergedPdfPath());
    }

    /** 팩스 첨부 다운로드 presigned URL — 본인 소유 검증. */
    public String presignedAttachmentUrl(Long attachmentId, String managerEmployeeCode) {
        var att = repository.findOwnedAttachment(attachmentId, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "첨부를 찾을 수 없습니다"));
        return s3CommonService.presignedGetUrl(att.getFilePath(), att.getFileName());
    }

    /** 팩스 첨부 미리보기(inline) presigned URL — 새 탭에서 PDF/이미지 직접 렌더. */
    public String presignedAttachmentInlineUrl(Long attachmentId, String managerEmployeeCode) {
        var att = repository.findOwnedAttachment(attachmentId, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "첨부를 찾을 수 없습니다"));
        return s3CommonService.presignedInlineUrl(att.getFilePath());
    }

    @Transactional
    public void delete(Long id, String managerEmployeeCode) {
        FcFaxClaim c = repository.findOwnedById(id, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        c.markDeleted();
        repository.save(c);
    }

    private String lookupFaxNumber(String managerEmployeeCode, String insurer) {
        // FC_보험사번호 에서 동일 insurer 첫 행의 팩스번호 사용.
        // Pageable.unpaged() 는 search() 내부의 getOffset() 에서 UnsupportedOperationException — PageRequest 로 일반 페이지 전달.
        List<FcInsurerNumber> matches = insurerNumberRepository.search(managerEmployeeCode, insurer,
                PageRequest.of(0, 1000)).getContent();
        FcInsurerNumber matched = matches.stream().filter(r -> r.getInsurer().equals(insurer)).findFirst().orElse(null);
        if (matched == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "수신처 '" + insurer + "' 가 등록되어 있지 않습니다. 보험사 번호 메뉴에서 먼저 등록해 주세요.");
        }
        return matched.getFax();
    }

    private FaxClaimItem toItem(FcFaxClaim c, int attachmentCount) {
        return new FaxClaimItem(
                c.getId(),
                DATETIME_FMT.format(c.getRegisteredAt()),
                c.getCustomerName(),
                c.getCustomerId(),
                c.getRecipient(),
                c.getFaxNumber(),
                c.getStatusKor(),
                c.getPageCount(),
                attachmentCount,
                c.getFailureReason(),
                c.getCompletedAt() == null ? null : DATETIME_FMT.format(c.getCompletedAt())
        );
    }

    public record FaxClaimItem(
            Long id,
            String registeredAt,
            String customerName,
            Long customerId,
            String recipient,
            String faxNumber,
            String status,           // 대기/전송중/성공/실패
            Integer pageCount,
            int attachmentCount,
            String failureReason,
            String completedAt
    ) {}

    /** 상세 모달용 — getDetail() 응답. */
    public record FaxClaimDetail(
            Long id,
            String registeredAt,
            String customerName,
            Long customerId,
            String recipient,
            String faxNumber,
            String senderNumber,
            String status,
            Integer pageCount,
            String externalId,
            String failureReason,
            String completedAt,
            List<FaxAttachmentItem> attachments,
            boolean mergedPdfReady           // 발송본 PDF S3 보관 여부
    ) {}

    public record FaxAttachmentItem(
            Long id,
            String fileName,
            Long fileSize,
            String mime
    ) {}
}
