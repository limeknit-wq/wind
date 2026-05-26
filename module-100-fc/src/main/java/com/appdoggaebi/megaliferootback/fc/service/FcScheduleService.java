package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.FcScheduleWriteRequest;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcSchedule;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcScheduleItem;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcScheduleQdslRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * FC 일정 서비스.
 *
 * 격리(JWT noEmp = FC사원코드) 검증을 모든 진입점에서 수행.
 * 권한 없는 ID는 404로 은닉.
 */
@Service
@RequiredArgsConstructor
public class FcScheduleService {

    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd");
    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
    private static final DateTimeFormatter TIME_FMT = DateTimeFormatter.ofPattern("HH:mm");

    private static final Set<String> ALLOWED_TYPES = Set.of(
            "개인 일정", "고객 미팅", "교육", "내부 일정", "기타"
    );

    private final FcScheduleQdslRepository scheduleRepository;
    private final FcCustomerQdslRepository customerRepository;

    @Transactional(readOnly = true)
    public List<FcScheduleItem> listByRange(String employeeCode, LocalDate from, LocalDate to) {
        if (from == null || to == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "from, to 파라미터가 필요합니다");
        }
        if (to.isBefore(from)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "to는 from 이후여야 합니다");
        }
        List<FcSchedule> rows = scheduleRepository.findByOwnerAndDateRange(employeeCode, from, to);
        return mapWithCustomerNames(rows, employeeCode);
    }

    @Transactional(readOnly = true)
    public List<FcScheduleItem> listByDate(String employeeCode, LocalDate date) {
        LocalDate target = (date != null) ? date : LocalDate.now();
        List<FcSchedule> rows = scheduleRepository.findByOwnerAndDate(employeeCode, target);
        return mapWithCustomerNames(rows, employeeCode);
    }

    @Transactional(readOnly = true)
    public FcScheduleItem getDetail(Long id, String employeeCode) {
        FcSchedule s = requireOwned(id, employeeCode);
        return toItem(s, customerNameOf(s, employeeCode));
    }

    @Transactional
    public Long create(String employeeCode, FcScheduleWriteRequest req) {
        validateWrite(req, employeeCode);
        Boolean allDay = req.allDay() != null && req.allDay();
        FcSchedule entity = FcSchedule.create(
                employeeCode,
                req.title().trim(),
                req.scheduleType(),
                req.customerId(),
                req.scheduleDate(),
                req.startTime(),
                req.endTime(),
                allDay,
                blankToNull(req.memo())
        );
        scheduleRepository.save(entity);
        return entity.getId();
    }

    @Transactional
    public void update(Long id, String employeeCode, FcScheduleWriteRequest req) {
        validateWrite(req, employeeCode);
        FcSchedule s = requireOwned(id, employeeCode);
        Boolean allDay = req.allDay() != null && req.allDay();
        s.updateBasic(
                req.title().trim(),
                req.scheduleType(),
                req.customerId(),
                req.scheduleDate(),
                req.startTime(),
                req.endTime(),
                allDay,
                blankToNull(req.memo())
        );
    }

    @Transactional
    public void delete(Long id, String employeeCode) {
        FcSchedule s = requireOwned(id, employeeCode);
        s.markDeleted();
    }

    // ───── 내부 ─────

    private FcSchedule requireOwned(Long id, String employeeCode) {
        FcSchedule s = scheduleRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "일정을 찾을 수 없습니다"));
        if (!s.isOwnedBy(employeeCode)) {
            // 다른 FC의 일정 → 존재 자체 은닉
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "일정을 찾을 수 없습니다");
        }
        return s;
    }

    private void validateWrite(FcScheduleWriteRequest req, String employeeCode) {
        if (req == null || req.title() == null || req.title().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "제목을 입력해주세요");
        }
        if (req.title().length() > 200) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "제목은 200자 이하여야 합니다");
        }
        if (req.scheduleType() == null || !ALLOWED_TYPES.contains(req.scheduleType())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "유효하지 않은 일정 유형");
        }
        if (req.scheduleDate() == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "일정 날짜를 선택해주세요");
        }
        Boolean allDay = req.allDay() != null && req.allDay();
        if (!allDay) {
            if (req.startTime() == null || req.endTime() == null) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "시작/종료 시간을 입력해주세요");
            }
            // 같은 시각은 허용 (즉시 일정 같은 케이스 대비), 종료가 시작보다 빠르면 오류
            if (req.endTime().isBefore(req.startTime())) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "종료 시간이 시작 시간보다 빠를 수 없습니다");
            }
        }
        if ("고객 미팅".equals(req.scheduleType())) {
            if (req.customerId() == null) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "고객 미팅은 고객을 선택해주세요");
            }
            // 본인 소유 고객인지 검증 (남의 고객 ID 주입 차단)
            FcCustomer owned = customerRepository.findOwnedById(req.customerId(), employeeCode)
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "선택한 고객을 찾을 수 없습니다"));
            // owned 사용해 컴파일러 unused 경고 회피
            if (owned == null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "선택한 고객을 찾을 수 없습니다");
        }
    }

    private List<FcScheduleItem> mapWithCustomerNames(List<FcSchedule> rows, String employeeCode) {
        // customerId 모아서 한 번에 이름 조회 (N+1 회피)
        List<Long> customerIds = rows.stream()
                .map(FcSchedule::getCustomerId)
                .filter(java.util.Objects::nonNull)
                .distinct()
                .toList();
        Map<Long, String> nameMap = new HashMap<>();
        for (Long cid : customerIds) {
            customerRepository.findOwnedById(cid, employeeCode)
                    .ifPresent(c -> nameMap.put(c.getId(), c.getName()));
        }
        return rows.stream()
                .map(s -> toItem(s, s.getCustomerId() == null ? null : nameMap.get(s.getCustomerId())))
                .toList();
    }

    private String customerNameOf(FcSchedule s, String employeeCode) {
        if (s.getCustomerId() == null) return null;
        return customerRepository.findOwnedById(s.getCustomerId(), employeeCode)
                .map(FcCustomer::getName)
                .orElse(null);
    }

    private static FcScheduleItem toItem(FcSchedule s, String customerName) {
        return new FcScheduleItem(
                s.getId(),
                s.getTitle(),
                s.getScheduleType(),
                s.getCustomerId(),
                customerName,
                DATE_FMT.format(s.getScheduleDate()),
                formatTime(s.getStartTime()),
                formatTime(s.getEndTime()),
                s.isAllDay(),
                s.getMemo(),
                DATETIME_FMT.format(s.getRegisteredAt()),
                DATETIME_FMT.format(s.getModifiedAt())
        );
    }

    private static String formatTime(LocalTime t) {
        return t == null ? null : TIME_FMT.format(t);
    }

    private static String blankToNull(String s) {
        return (s == null || s.isBlank()) ? null : s;
    }
}
