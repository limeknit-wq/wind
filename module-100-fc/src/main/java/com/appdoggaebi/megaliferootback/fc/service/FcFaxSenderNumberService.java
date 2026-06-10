package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcFaxSenderNumber;
import com.appdoggaebi.megaliferootback.fc.external.PopbillFaxClient;
import com.appdoggaebi.megaliferootback.fc.repository.FcFaxSenderNumberQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

/**
 * FC 본인 팩스 발신번호 관리.
 *
 * <p>등록 흐름:
 * <ol>
 *   <li>프론트가 팝빌 발신번호 관리 페이지를 새 창으로 열어 사용자가 본인 인증 + 발신번호 등록</li>
 *   <li>등록 완료 후 사용자가 우리 페이지에서 등록된 번호 + 별칭 입력 → POST</li>
 *   <li>이 서비스가 `PopbillFaxClient.checkSenderNumber()` 로 팝빌에 진짜 등록됐는지 검증</li>
 *   <li>통과하면 본 FC 의 발신번호 풀에 INSERT</li>
 * </ol>
 *
 * <p>발송 시점에 `FcFaxClaimService` 가 본인 소유 풀에서 찾아 검증하므로,
 * 다른 FC 가 등록한 번호로는 발송 불가.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FcFaxSenderNumberService {

    private final FcFaxSenderNumberQdslRepository repository;
    private final PopbillFaxClient popbillFaxClient;

    public List<FcFaxSenderNumber> listMine(String managerEmployeeCode) {
        return repository.listMine(managerEmployeeCode);
    }

    /**
     * 발신번호 등록. 팝빌 측 등록 여부 확인 후 본 시스템 풀에 INSERT.
     */
    @Transactional
    public FcFaxSenderNumber register(String managerEmployeeCode, String senderNumber, String alias) {
        if (senderNumber == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "발신번호를 입력해 주세요.");
        }
        String digits = senderNumber.replaceAll("\\D", "");
        if (digits.length() < 9 || digits.length() > 11) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "발신번호 형식이 올바르지 않습니다.");
        }

        // 중복 등록 차단
        repository.findOwnedBySenderNumber(managerEmployeeCode, digits).ifPresent(e -> {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "이미 등록된 발신번호입니다.");
        });

        // 팝빌에 진짜 등록된 번호인지 확인
        boolean valid;
        try {
            valid = popbillFaxClient.checkSenderNumber(digits);
        } catch (Exception e) {
            log.warn("[fax-sender] 팝빌 검증 호출 실패 num={} : {}", mask(digits), e.toString());
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY,
                    "팝빌 발신번호 검증에 실패했습니다. 잠시 후 다시 시도해 주세요.");
        }
        if (!valid) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "팝빌에 등록되지 않은 발신번호입니다. 팝빌 포털에서 먼저 등록해 주세요.");
        }

        String aliasTrim = (alias == null || alias.isBlank()) ? null : alias.trim();
        return repository.save(FcFaxSenderNumber.create(managerEmployeeCode, digits, aliasTrim));
    }

    @Transactional
    public void delete(String managerEmployeeCode, Long id) {
        FcFaxSenderNumber e = repository.findOwnedById(id, managerEmployeeCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "발신번호를 찾을 수 없습니다."));
        e.markDeleted();
        repository.save(e);
    }

    /**
     * 팝빌 포털의 발신번호 관리 페이지 URL (새 창으로 열어 본인 인증 + 등록 진행).
     *
     * <p>팝빌 회원 아이디는 `fc.popbill.user-id` 설정값 사용 — 메가라이프 공통.
     */
    public String getManagementUrl() {
        return popbillFaxClient.getSenderManagementUrl();
    }

    private static String mask(String num) {
        if (num == null || num.length() < 4) return "****";
        return num.substring(0, num.length() - 4) + "****";
    }
}
