package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.FcMonthlyGoalWriteRequest;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcMonthlyGoal;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcMonthlyGoalDetail;
import com.appdoggaebi.megaliferootback.fc.repository.FcMonthlyGoalQdslRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.regex.Pattern;

/**
 * FC 월간 목표 — 본인 데이터만 CRU (D 없음).
 * <p>월도 표기: URL/응답 = {@code yyyy-MM}, DB 저장 = {@code yyyyMM}.
 */
@Service
@RequiredArgsConstructor
public class FcMonthlyGoalService {

    private static final DateTimeFormatter DT_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
    private static final Pattern MONTH_PATH_PATTERN = Pattern.compile("^\\d{4}-(0[1-9]|1[0-2])$");
    private static final long MAX_GOAL_AMOUNT = 999_999_999_999L;  // 1조 미만 (비현실 차단)
    private static final int MAX_GOAL_CONTRACTS = 9_999;

    private final FcMonthlyGoalQdslRepository repository;

    // ── 조회 ───────────────────────────────────────────────

    /** path 의 yyyy-MM (또는 'current') 를 yyyyMM 으로 정규화. */
    public String normalizeMonth(String input) {
        if (input == null || input.isBlank() || "current".equalsIgnoreCase(input)) {
            return LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMM"));
        }
        if (!MONTH_PATH_PATTERN.matcher(input).matches()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "월도 포맷이 yyyy-MM 이어야 합니다 (예: 2026-05)");
        }
        return input.replace("-", "");
    }

    @Transactional(readOnly = true)
    public FcMonthlyGoalDetail getGoal(String employeeCode, String month) {
        String yyyymm = normalizeMonth(month);
        return repository.findByEmployeeAndMonth(employeeCode, yyyymm)
                .map(this::toDetail)
                .orElse(null);  // 없으면 null 응답 (404 X)
    }

    // ── 등록/수정 (upsert) ─────────────────────────────────

    @Transactional
    public FcMonthlyGoalDetail upsert(String employeeCode, String month, FcMonthlyGoalWriteRequest req) {
        validate(req);
        String yyyymm = normalizeMonth(month);
        FcMonthlyGoal goal = repository.findByEmployeeAndMonth(employeeCode, yyyymm)
                .orElse(null);
        if (goal == null) {
            goal = FcMonthlyGoal.create(employeeCode, yyyymm, req.goalAmount(), req.goalContracts());
            repository.save(goal);
        } else {
            goal.update(req.goalAmount(), req.goalContracts());
        }
        return toDetail(goal);
    }

    // ── 헬퍼 ─────────────────────────────────────────────

    private void validate(FcMonthlyGoalWriteRequest req) {
        if (req == null || req.goalAmount() == null || req.goalContracts() == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "goalAmount/goalContracts 필수");
        }
        if (req.goalAmount() < 0 || req.goalAmount() > MAX_GOAL_AMOUNT) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "goalAmount 는 0 이상 " + MAX_GOAL_AMOUNT + " 이하여야 합니다");
        }
        if (req.goalContracts() < 0 || req.goalContracts() > MAX_GOAL_CONTRACTS) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "goalContracts 는 0 이상 " + MAX_GOAL_CONTRACTS + " 이하여야 합니다");
        }
    }

    private FcMonthlyGoalDetail toDetail(FcMonthlyGoal g) {
        return new FcMonthlyGoalDetail(
                g.getId(),
                g.getEmployeeCode(),
                g.getTargetMonth().substring(0, 4) + "-" + g.getTargetMonth().substring(4),  // yyyyMM → yyyy-MM
                g.getGoalAmount(),
                g.getGoalContracts(),
                DT_FMT.format(g.getRegisteredAt()),
                DT_FMT.format(g.getModifiedAt())
        );
    }
}
