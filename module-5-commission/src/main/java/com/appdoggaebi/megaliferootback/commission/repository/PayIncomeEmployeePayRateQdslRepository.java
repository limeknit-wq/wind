package com.appdoggaebi.megaliferootback.commission.repository;

import lombok.extern.slf4j.Slf4j;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.*;

/**
 * 사원지급율등록(A) Repository
 * SP: P_사원지급율등록A_조회 — 사원마스터V 직접 조회 (33개 등급 컬럼)
 * SP: P_사원지급율등록A_등급_조회 — 등급 테이블 조회
 */
@Slf4j
@Repository
public class PayIncomeEmployeePayRateQdslRepository {

    private final JdbcTemplate jdbcTemplate;

    /** 등급 테이블 화이트리스트 — 동적 SQL 인젝션 방지 */
    private static final Map<String, String> GRADE_TABLE_MAP = Map.of(
            "수수료등급", "지급율",
            "유지등급", "지급율",
            "일반등급", "지급율",
            "자동차등급", "지급율",
            "적립등급", "적립율"
    );

    public PayIncomeEmployeePayRateQdslRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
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
     * SP P_사원지급율등록A_등급_조회 재현 — 등급 테이블 조회
     * 화이트리스트로 테이블명/지급율컬럼 검증
     */
    public List<Map<String, Object>> searchGrades(String gradeTable) {
        String rateField = GRADE_TABLE_MAP.get(gradeTable);
        if (rateField == null) {
            throw new IllegalArgumentException("유효하지 않은 등급 테이블: " + gradeTable
                    + ". 허용: " + GRADE_TABLE_MAP.keySet());
        }

        String sql = "SELECT " + gradeTable + " AS 등급, 등급명, 등급구분, 지급기준, "
                + rateField + " AS 지급율"
                + " FROM " + gradeTable
                + " ORDER BY " + rateField;

        List<Map<String, Object>> result = new ArrayList<>();
        jdbcTemplate.query(sql, rs -> {
            var meta = rs.getMetaData();
            int colCount = meta.getColumnCount();
            Map<String, Object> row = new LinkedHashMap<>();
            for (int i = 1; i <= colCount; i++) {
                row.put(meta.getColumnLabel(i), rs.getObject(i));
            }
            result.add(row);
        });

        log.info("[PERF] PayIncomeEmployeePayRate searchGrades({}): {}건", gradeTable, result.size());
        return result;
    }
}
