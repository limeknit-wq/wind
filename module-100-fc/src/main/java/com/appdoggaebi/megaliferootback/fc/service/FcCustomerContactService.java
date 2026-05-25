package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.common.FcS3CommonService;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCustomerContactWriteRequest;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerContact;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerContactItem;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerContactQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerQdslRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Set;

/**
 * 고객 접촉이력 서비스 (Phase 2).
 *
 * 보안: 모든 메서드에서 부모 FC_고객의 담당자코드(JWT noEmp) 일치 검증.
 * 부모 변경 효과: INSERT/DELETE 시 FcCustomer.invalidateTodayRecommendation() → 추천 캐시 무효화.
 */
@Service
@RequiredArgsConstructor
public class FcCustomerContactService {

    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private static final Set<String> ALLOWED_CONTACT_TYPES = Set.of("전화", "문자", "방문", "일정", "기타");

    private final FcCustomerQdslRepository customerRepository;
    private final FcCustomerContactQdslRepository contactRepository;
    private final FcS3CommonService s3Service;

    @Transactional(readOnly = true)
    public List<FcCustomerContactItem> list(Long customerId, String managerCode) {
        requireOwnedCustomer(customerId, managerCode);
        return contactRepository.findByCustomerIdAsc(customerId).stream()
                .map(FcCustomerContactService::toItem)
                .toList();
    }

    @Transactional
    public Long create(Long customerId, String managerCode,
                       FcCustomerContactWriteRequest req, MultipartFile file) {
        FcCustomer parent = requireOwnedCustomer(customerId, managerCode);
        if (req == null || req.content() == null || req.content().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "내용을 입력해주세요");
        }
        validateContactType(req.contactType());

        String fileName = null, storedName = null, key = null;
        Long size = null;
        if (file != null && !file.isEmpty()) {
            String prefix = "customer-contact/" + customerId;
            FcS3CommonService.UploadResult up = s3Service.upload(file, prefix);
            fileName = up.originalName();
            storedName = up.storedName();
            key = up.key();
            size = up.size();
        }

        LocalDateTime contactedAt = (req.contactedAt() != null) ? req.contactedAt() : LocalDateTime.now();

        FcCustomerContact contact = FcCustomerContact.create(
                customerId,
                blankToNull(req.contactType()),
                req.content().trim(),
                contactedAt,
                fileName, storedName, key, size,
                managerCode
        );
        contactRepository.save(contact);

        // 부모 추천 캐시 무효화
        parent.invalidateTodayRecommendation();

        return contact.getId();
    }

    @Transactional
    public void delete(Long customerId, Long contactId, String managerCode) {
        FcCustomer parent = requireOwnedCustomer(customerId, managerCode);
        FcCustomerContact contact = contactRepository.findById(contactId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "접촉이력을 찾을 수 없습니다"));
        if (!contact.getCustomerId().equals(customerId)) {
            // 다른 고객의 row를 path 조작으로 지우려는 시도 → 존재 은닉(404)
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "접촉이력을 찾을 수 없습니다");
        }
        // 첨부 S3 삭제 (best-effort)
        if (contact.getFilePath() != null && !contact.getFilePath().isBlank()) {
            s3Service.delete(contact.getFilePath());
        }
        contact.markDeleted();
        parent.invalidateTodayRecommendation();
    }

    /** 첨부 다운로드 URL 발급. */
    @Transactional(readOnly = true)
    public String presignAttachmentDownload(Long customerId, Long contactId, String managerCode) {
        requireOwnedCustomer(customerId, managerCode);
        FcCustomerContact contact = contactRepository.findById(contactId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "접촉이력을 찾을 수 없습니다"));
        if (!contact.getCustomerId().equals(customerId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "접촉이력을 찾을 수 없습니다");
        }
        if (contact.getFilePath() == null || contact.getFilePath().isBlank()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "첨부파일이 없습니다");
        }
        return s3Service.presignedGetUrl(contact.getFilePath(), contact.getFileName());
    }

    // ───── helpers ─────

    private FcCustomer requireOwnedCustomer(Long customerId, String managerCode) {
        return customerRepository.findOwnedById(customerId, managerCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "고객을 찾을 수 없습니다"));
    }

    private static void validateContactType(String type) {
        if (type == null || type.isBlank()) return;
        if (!ALLOWED_CONTACT_TYPES.contains(type)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "유효하지 않은 접촉유형");
        }
    }

    private static String blankToNull(String s) {
        return (s == null || s.isBlank()) ? null : s;
    }

    static FcCustomerContactItem toItem(FcCustomerContact c) {
        FcCustomerContactItem.Attachment att =
                (c.getFilePath() == null || c.getFilePath().isBlank())
                        ? null
                        : new FcCustomerContactItem.Attachment(c.getFileName(), c.getFileSize());
        return new FcCustomerContactItem(
                c.getId(),
                c.getContactType(),
                c.getContent(),
                DATETIME_FMT.format(c.getContactedAt()),
                att
        );
    }
}
