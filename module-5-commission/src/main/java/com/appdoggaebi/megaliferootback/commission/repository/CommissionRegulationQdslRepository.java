package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.Fav5OvPAYRATE;
import com.appdoggaebi.megaliferootback.commission.domain.entity.MaintenanceCommissionRule2;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayMaintenanceRegulationStdEmployee;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionConversionRule.commissionConversionRule;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPerformanceCommissionRule.performanceCommissionRule;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QMaintenanceCommissionRule2.maintenanceCommissionRule2;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPaymentRefundRulePJ.paymentRefundRulePJ;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionRefundRule2.commissionRefundRule2;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QFav5OvPAYRATE.fav5OvPAYRATE;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayMaintenanceRegulationStdEmployee.payMaintenanceRegulationStdEmployee;

/**
 * 수수료 규정 통합 QueryDSL Repository
 * SP: P_수수료규정조회 (환산/유지/환수/환수_표준/관리자/성과)
 */
@Slf4j
@Repository
public class CommissionRegulationQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final JdbcTemplate jdbcTemplate;

    public CommissionRegulationQdslRepository(EntityManager em, JdbcTemplate jdbcTemplate) {
        this.queryFactory = new JPAQueryFactory(em);
        this.jdbcTemplate = jdbcTemplate;
    }

    // ── 환산규정 — 뷰(지급_환산규정V) 직접 조회 (SP P_수수료규정조회 '환산' 재현) ──
    public List<Map<String, Object>> searchConversion(
            String headquartersCode, String branchCode, String subBranchCode,
            String insuranceCompanyCode) {
        return searchView("지급_환산규정V", headquartersCode, branchCode, subBranchCode, insuranceCompanyCode);
    }

    // ── 성과규정 — 뷰(지급_성과규정V) 직접 조회 ──
    public List<Map<String, Object>> searchPerformance(
            String headquartersCode, String branchCode, String subBranchCode) {
        return searchView("지급_성과규정V", headquartersCode, branchCode, subBranchCode, null);
    }

    // ── 유지수수료규정2 (표준) ──
    public List<MaintenanceCommissionRule2> searchMaintenance2(
            String headquartersCode, String branchCode, String subBranchCode,
            String insuranceCompanyCode, String commissionPosition) {
        long t0 = System.currentTimeMillis();
        BooleanBuilder b = new BooleanBuilder();
        if (headquartersCode != null && !headquartersCode.isBlank())
            b.and(maintenanceCommissionRule2.headquartersCode.eq(headquartersCode));
        if (branchCode != null && !branchCode.isBlank())
            b.and(maintenanceCommissionRule2.branchCode.contains(branchCode));
        if (subBranchCode != null && !subBranchCode.isBlank())
            b.and(maintenanceCommissionRule2.subBranchCode.contains(subBranchCode));
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank())
            b.and(maintenanceCommissionRule2.insuranceCompanyCode.eq(insuranceCompanyCode));

        var result = queryFactory.selectFrom(maintenanceCommissionRule2).where(b).fetch();
        log.info("[PERF] 유지수수료규정2 search: {}ms, {}건", System.currentTimeMillis() - t0, result.size());
        return result;
    }

    // ── 환수규정 — 뷰(지급_환수규정V) 직접 조회 ──
    public List<Map<String, Object>> searchRefund(
            String headquartersCode, String branchCode, String subBranchCode,
            String insuranceCompanyCode) {
        return searchView("지급_환수규정V", headquartersCode, branchCode, subBranchCode, insuranceCompanyCode);
    }

    // ── 환수규정(표준) — 뷰(지급_환수규정_표준V) 직접 조회 ──
    public List<Map<String, Object>> searchRefundStandard(
            String headquartersCode, String branchCode, String subBranchCode,
            String insuranceCompanyCode) {
        return searchView("지급_환수규정_표준V", headquartersCode, branchCode, subBranchCode, insuranceCompanyCode);
    }

    // ── OV조직등록 (FAV5_OV_PAYRATE) ──
    public List<Fav5OvPAYRATE> searchOvPayRate(String storeCode) {
        long t0 = System.currentTimeMillis();
        BooleanBuilder b = new BooleanBuilder();
        if (storeCode != null && !storeCode.isBlank())
            b.and(fav5OvPAYRATE.storeCode.eq(storeCode));

        var result = queryFactory.selectFrom(fav5OvPAYRATE).where(b).fetch();
        log.info("[PERF] OV조직등록 search: {}ms, {}건", System.currentTimeMillis() - t0, result.size());
        return result;
    }

    // ── 공통: DB 뷰 조회 (SP P_수수료규정조회 재현) ──
    private List<Map<String, Object>> searchView(
            String viewName, String headquartersCode, String branchCode, String subBranchCode,
            String insuranceCompanyCode) {
        long t0 = System.currentTimeMillis();

        StringBuilder sql = new StringBuilder("SELECT * FROM ").append(viewName).append(" WHERE 1=1");
        List<Object> params = new ArrayList<>();

        if (headquartersCode != null && !headquartersCode.isBlank()) {
            sql.append(" AND 본부 = ?");
            params.add(headquartersCode);
        }
        if (branchCode != null && !branchCode.isBlank()) {
            sql.append(" AND 지사 LIKE '%' + ? + '%'");
            params.add(branchCode);
        }
        if (subBranchCode != null && !subBranchCode.isBlank()) {
            sql.append(" AND 지점 LIKE '%' + ? + '%'");
            params.add(subBranchCode);
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank()) {
            sql.append(" AND 보험사코드 = ?");
            params.add(insuranceCompanyCode);
        }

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

        log.info("[PERF] {} search: {}ms, {}건", viewName, System.currentTimeMillis() - t0, result.size());
        return result;
    }

    // ── 사원지급율(표준) (지급_유지규정_표준_사원) ──
    public List<PayMaintenanceRegulationStdEmployee> searchEmployeePayRateStd(
            String headquartersCode, String branchCode, String subBranchCode, String teamCode,
            String employeeCode, String insuranceCompanyType, String productType) {
        long t0 = System.currentTimeMillis();
        BooleanBuilder b = new BooleanBuilder();
        if (headquartersCode != null && !headquartersCode.isBlank())
            b.and(payMaintenanceRegulationStdEmployee.headquartersCode.eq(headquartersCode));
        if (branchCode != null && !branchCode.isBlank())
            b.and(payMaintenanceRegulationStdEmployee.branchCode.contains(branchCode));
        if (subBranchCode != null && !subBranchCode.isBlank())
            b.and(payMaintenanceRegulationStdEmployee.subBranchCode.contains(subBranchCode));
        if (teamCode != null && !teamCode.isBlank())
            b.and(payMaintenanceRegulationStdEmployee.teamCode.contains(teamCode));
        if (employeeCode != null && !employeeCode.isBlank())
            b.and(payMaintenanceRegulationStdEmployee.employeeCode.eq(employeeCode));
        if (insuranceCompanyType != null && !insuranceCompanyType.isBlank())
            b.and(payMaintenanceRegulationStdEmployee.insuranceCompanyType.eq(insuranceCompanyType));
        if (productType != null && !productType.isBlank())
            b.and(payMaintenanceRegulationStdEmployee.productType.eq(productType));

        var result = queryFactory.selectFrom(payMaintenanceRegulationStdEmployee).where(b)
                .orderBy(payMaintenanceRegulationStdEmployee.seq.asc()).fetch();
        log.info("[PERF] 사원지급율(표준) search: {}ms, {}건", System.currentTimeMillis() - t0, result.size());
        return result;
    }

    // ── TEST_OV_정률규정 전체 조회 ──
    public List<Map<String, Object>> searchOvFlatRateRules() {
        long t0 = System.currentTimeMillis();
        String sql = """
                SELECT SEQ, 규정단위, 지점코드, FC코드, 증권번호, 조직명, FC명, 보종, 보험사코드,
                       적용구분, 시작일, 종료일, OV비율, OV기준, OV산출방식,
                       OV수령자코드, OV수령자직책, OV수령자명, 비고, 사용여부, 규정타입
                FROM TEST_OV_정률규정
                ORDER BY SEQ
                """;
        var result = jdbcTemplate.queryForList(sql);
        log.info("[PERF] OV정률규정 search: {}ms, {}건", System.currentTimeMillis() - t0, result.size());
        return result;
    }
}
