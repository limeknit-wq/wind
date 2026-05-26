package com.appdoggaebi.megaliferootback.commission.repository;

import lombok.extern.slf4j.Slf4j;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.*;

/**
 * 사원지급율등록(A) Repository
 * SP: P_지급_수입기준사원지급율_조회
 * — 사원마스터V LEFT JOIN 지급_수입기준사원지급율
 */
@Slf4j
@Repository
public class PayIncomeEmployeePayRateQdslRepository {

    private final JdbcTemplate jdbcTemplate;

    public PayIncomeEmployeePayRateQdslRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    /**
     * SP P_지급_수입기준사원지급율_조회 재현 (네이티브 SQL)
     */
    public List<Map<String, Object>> search(
            String headquartersCode, String branchCode, String subBranchCode, String teamCode,
            String employeeCode, boolean viewAll) {

        long t0 = System.currentTimeMillis();
        String currentDate = viewAll ? "20000101" : String.format("%1$tY%1$tm%1$td", new java.util.Date());

        StringBuilder sql = new StringBuilder(
                "SELECT a.사원코드, a.사원명, a.직책 AS 직급"
                + ", ISNULL(b.시작일자, :currentDate) AS 시작일자"
                + ", ISNULL(b.종료일자, '99991231') AS 종료일자"
                + ", ISNULL(b.보험사구분, '전체') AS 보험사구분"
                + ", ISNULL(b.보험사코드, '00000') AS 보험사코드"
                + ", ISNULL(CASE WHEN b.보험사코드 = '00000' THEN '전체'"
                + "    ELSE (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS01' AND CD_CODE = b.보험사코드)"
                + "  END, '전체') AS 보험사명"
                + ", ISNULL(b.선지급개월, 0) AS 선지급개월"
                + ", ISNULL(b.상품보종, '전체') AS 상품보종"
                + ", ISNULL(b.초회지급율, 0) AS 초회수수료"
                + ", ISNULL(b.유지지급율, 0) AS 유지수수료"
                + ", ISNULL(b.일반지급율, 0) AS 일반수수료"
                + ", ISNULL(b.자동차지급율, 0) AS 자동차수수료"
                + ", ISNULL(b.수금지급율, 0) AS 수금수수료"
                + ", a.사업단 AS 본부코드, a.사업단명 AS 본부명"
                + ", ISNULL(a.본부, '') AS 지사코드, ISNULL(a.본부명, '') AS 지사명"
                + ", ISNULL(a.지점, '') AS 지점코드, ISNULL(a.지점명, '') AS 지점명"
                + ", ISNULL(a.센터, '') AS 센터코드, ISNULL(a.센터명, '') AS 센터명"
                + ", ISNULL(a.팀, '') AS 팀코드, ISNULL(a.팀명, '') AS 팀명"
                + " FROM 사원마스터V a WITH(NOLOCK)"
                + " LEFT OUTER JOIN 지급_수입기준사원지급율 b ON a.사원코드 = b.사원코드"
                + " WHERE 1=1"
        );

        List<Object> params = new ArrayList<>();

        if (employeeCode != null && !employeeCode.isBlank()) {
            sql.append(" AND a.사원코드 = ?");
            params.add(employeeCode);
        } else {
            if (headquartersCode != null && !headquartersCode.isBlank()) {
                sql.append(" AND a.사업단 = ?");
                params.add(headquartersCode);
            }
            if (branchCode != null && !branchCode.isBlank()) {
                sql.append(" AND a.본부 LIKE '%' + ? + '%'");
                params.add(branchCode);
            }
            if (subBranchCode != null && !subBranchCode.isBlank()) {
                sql.append(" AND a.지점 LIKE '%' + ? + '%'");
                params.add(subBranchCode);
            }
            if (teamCode != null && !teamCode.isBlank()) {
                sql.append(" AND a.센터 LIKE '%' + ? + '%'");
                params.add(teamCode);
            }
            sql.append(" AND a.사원코드 <> '130001'");
        }

        sql.append(" AND (? BETWEEN b.시작일자 AND b.종료일자 OR ISNULL(b.시작일자, '') = '')");
        params.add(currentDate);

        // MSSQL named parameter → positional 변환
        String finalSql = sql.toString().replace(":currentDate", "'" + currentDate + "'");

        List<Map<String, Object>> result = new ArrayList<>();
        jdbcTemplate.query(finalSql, params.toArray(), rs -> {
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
}
