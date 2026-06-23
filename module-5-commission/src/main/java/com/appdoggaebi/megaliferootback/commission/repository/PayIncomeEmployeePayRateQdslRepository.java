package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayIncomeEmployeePayRate;
import com.appdoggaebi.megaliferootback.commission.domain.entity.QAutoGrade;
import com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionDG;
import com.appdoggaebi.megaliferootback.commission.domain.entity.QGeneralGrade;
import com.appdoggaebi.megaliferootback.commission.domain.entity.QMaintenanceGrade;
import com.appdoggaebi.megaliferootback.commission.domain.entity.QReserveGrade;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 사원지급율등록(A) Repository
 * SP: P_사원지급율등록A_조회 — 사원마스터V 직접 조회 (33개 등급 컬럼)
 * SP: P_사원지급율등록A_등급_조회 — 등급 테이블 조회 (QueryDSL)
 */
@Slf4j
@Repository
public class PayIncomeEmployeePayRateQdslRepository {

    private final JdbcTemplate jdbcTemplate;
    private final JPAQueryFactory queryFactory;

    private static final Set<String> VALID_GRADE_TABLES = Set.of(
            "수수료등급", "유지등급", "일반등급", "자동차등급", "적립등급"
    );

    public PayIncomeEmployeePayRateQdslRepository(JdbcTemplate jdbcTemplate, EntityManager em) {
        this.jdbcTemplate = jdbcTemplate;
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * SP P_사원지급율등록A_조회 재현 — 사원마스터V 직접 조회
     * 33개 등급 컬럼 전부 반환
     */
    public List<Map<String, Object>> search(
            String headquartersCode, String branchCode, String subBranchCode, String teamCode,
            String employeeCode, String resignedStatus) {

        long t0 = System.currentTimeMillis();

        StringBuilder sql = new StringBuilder(
                "SELECT 사원명, 사원코드, 직책코드, 직책 AS 직책명, 재직여부 AS 재직구분"
                + ", 수수료등급, 수수료등급명, 수수료지급율, 수수료지급기준"
                + ", 유지등급, 유지등급명, 유지지급율, 유지지급기준"
                + ", 손보등급, 손보등급명, 손보지급율, 손보지급기준"
                + ", 손보유지등급, 손보유지등급명, 손보유지지급율, 손보유지지급기준"
                + ", 자동차등급, 자동차등급명, 자동차지급율, 자동차지급기준"
                + ", 일반등급, 일반등급명, 일반지급율, 일반지급기준"
                + ", 적립등급, 적립등급명, 적립율, 적립기준"
                + " FROM 사원마스터V WITH(NOLOCK)"
                + " WHERE 1=1"
        );

        List<Object> params = new ArrayList<>();

        if (employeeCode != null && !employeeCode.isBlank()) {
            sql.append(" AND 사원코드 LIKE ? + '%'");
            params.add(employeeCode);
        }

        if (headquartersCode != null && !headquartersCode.isBlank()) {
            sql.append(" AND 사업단 = ?");
            params.add(headquartersCode);
        }

        if (branchCode != null && !branchCode.isBlank()) {
            sql.append(" AND 본부 LIKE ? + '%'");
            params.add(branchCode);
        }

        if (subBranchCode != null && !subBranchCode.isBlank()) {
            sql.append(" AND 지점 LIKE ? + '%'");
            params.add(subBranchCode);
        }

        if (teamCode != null && !teamCode.isBlank()) {
            sql.append(" AND 센터 LIKE ? + '%'");
            params.add(teamCode);
        }

        if (resignedStatus != null && !resignedStatus.isBlank()) {
            sql.append(" AND 재직여부 LIKE ? + '%'");
            params.add(resignedStatus);
        }

        sql.append(" ORDER BY 사원명");

        List<Map<String, Object>> result = new ArrayList<>();
        jdbcTemplate.query(sql.toString(), params.toArray(), rs -> {
            var meta = rs.getMetaData();
            int colCount = meta.getColumnCount();
            Map<String, Object> row = new LinkedHashMap<>();
            for (int i = 1; i <= colCount; i++) {
                row.put(meta.getColumnLabel(i), rs.getObject(i));
            }
            result.add(row);
        });

        log.info("[PERF] PayIncomeEmployeePayRate search: {}ms, {}건", System.currentTimeMillis() - t0, result.size());
        return result;
    }

    /**
     * SP P_사원지급율등록A_등급_조회 재현 — QueryDSL로 등급 테이블 조회
     */
    public List<Map<String, Object>> searchGrades(String gradeTable) {
        if (!VALID_GRADE_TABLES.contains(gradeTable)) {
            throw new IllegalArgumentException("유효하지 않은 등급 테이블: " + gradeTable
                    + ". 허용: " + VALID_GRADE_TABLES);
        }

        long t0 = System.currentTimeMillis();
        List<Map<String, Object>> result;

        switch (gradeTable) {
            case "수수료등급" -> {
                var q = QCommissionDG.commissionDG;
                result = queryFactory.selectFrom(q).orderBy(q.paymentRate.asc()).fetch().stream()
                        .map(e -> toGradeMap(e.getCommissionGrade(), e.getGradeName(), e.getGradeType(), e.getPaymentBasis(), e.getPaymentRate()))
                        .toList();
            }
            case "유지등급" -> {
                var q = QMaintenanceGrade.maintenanceGrade1;
                result = queryFactory.selectFrom(q).orderBy(q.paymentRate.asc()).fetch().stream()
                        .map(e -> toGradeMap(e.getMaintenanceGrade(), e.getGradeName(), e.getGradeType(), e.getPaymentBasis(), e.getPaymentRate()))
                        .toList();
            }
            case "일반등급" -> {
                var q = QGeneralGrade.generalGrade1;
                result = queryFactory.selectFrom(q).orderBy(q.paymentRate.asc()).fetch().stream()
                        .map(e -> toGradeMap(e.getGeneralGrade(), e.getGradeName(), e.getGradeType(), e.getPaymentBasis(), e.getPaymentRate()))
                        .toList();
            }
            case "자동차등급" -> {
                var q = QAutoGrade.autoGrade1;
                result = queryFactory.selectFrom(q).orderBy(q.paymentRate.asc()).fetch().stream()
                        .map(e -> toGradeMap(e.getAutoGrade(), e.getGradeName(), e.getGradeType(), e.getPaymentBasis(), e.getPaymentRate()))
                        .toList();
            }
            case "적립등급" -> {
                var q = QReserveGrade.reserveGrade1;
                result = queryFactory.selectFrom(q).orderBy(q.reserveRate.asc()).fetch().stream()
                        .map(e -> toGradeMap(e.getReserveGrade(), e.getGradeName(), e.getGradeType(), e.getPaymentBasis(), e.getReserveRate()))
                        .toList();
            }
            default -> result = List.of();
        }

        log.info("[PERF] PayIncomeEmployeePayRate searchGrades({}): {}ms, {}건",
                gradeTable, System.currentTimeMillis() - t0, result.size());
        return result;
    }

    private Map<String, Object> toGradeMap(Integer grade, String gradeName, String gradeType, String paymentBasis, BigDecimal rate) {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("등급", grade);
        row.put("등급명", gradeName);
        row.put("등급구분", gradeType);
        row.put("지급기준", paymentBasis);
        row.put("지급율", rate);
        return row;
    }
}
