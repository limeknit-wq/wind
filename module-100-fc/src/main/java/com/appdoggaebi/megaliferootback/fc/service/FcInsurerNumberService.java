package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.FcInsurerNumberWriteRequest;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcInsurerNumber;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcInsurerNumberListItem;
import com.appdoggaebi.megaliferootback.fc.repository.FcInsurerNumberQdslRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.format.DateTimeFormatter;

/**
 * 보험사 번호 관리 서비스. 격리: 모든 메서드에서 managerEmployeeCode 로 본인 데이터만 접근.
 * 본인 소유 아닌 ID 는 404 로 은닉.
 *
 * 전화번호 정책: 입력 형식 무관하게 숫자만 추출해 DB 저장. 표시는 프론트 formatPhoneNumber.
 */
@Service
@RequiredArgsConstructor
public class FcInsurerNumberService {

    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private final FcInsurerNumberQdslRepository repository;

    @Transactional(readOnly = true)
    public Page<FcInsurerNumberListItem> search(String managerEmployeeCode, String keyword, Pageable pageable) {
        return repository.search(managerEmployeeCode, keyword, pageable).map(this::toItem);
    }

    @Transactional
    public Long create(String managerEmployeeCode, FcInsurerNumberWriteRequest req) {
        String insurer = trim(req.insurer());
        String fax = digits(req.fax());
        String managerPhone = digits(req.managerPhone());
        String memo = trim(req.memo());
        if (insurer == null || insurer.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "보험사를 입력해 주세요.");
        }
        if (fax == null || fax.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "팩스번호를 입력해 주세요.");
        }
        FcInsurerNumber saved = repository.save(
                FcInsurerNumber.create(managerEmployeeCode, insurer, fax,
                        nullIfBlank(managerPhone), nullIfBlank(memo))
        );
        return saved.getId();
    }

    @Transactional
    public void update(Long id, String managerEmployeeCode, FcInsurerNumberWriteRequest req) {
        FcInsurerNumber e = repository.findOwnedById(id, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        String insurer = trim(req.insurer());
        String fax = digits(req.fax());
        if (insurer == null || insurer.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "보험사를 입력해 주세요.");
        }
        if (fax == null || fax.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "팩스번호를 입력해 주세요.");
        }
        e.update(insurer, fax,
                nullIfBlank(digits(req.managerPhone())),
                nullIfBlank(trim(req.memo())));
        repository.save(e);
    }

    @Transactional
    public void delete(Long id, String managerEmployeeCode) {
        FcInsurerNumber e = repository.findOwnedById(id, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        e.markDeleted();
        repository.save(e);
    }

    private FcInsurerNumberListItem toItem(FcInsurerNumber e) {
        return new FcInsurerNumberListItem(
                e.getId(),
                e.getInsurer(),
                e.getFax(),
                e.getManagerPhone(),
                e.getMemo(),
                DATETIME_FMT.format(e.getRegisteredAt()),
                DATETIME_FMT.format(e.getModifiedAt())
        );
    }

    private static String trim(String s) { return s == null ? null : s.trim(); }
    private static String digits(String s) { return s == null ? null : s.replaceAll("\\D", ""); }
    private static String nullIfBlank(String s) { return s == null || s.isBlank() ? null : s; }
}
