package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionShareHolder;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionShareHolder.commissionShareHolder;

/**
 * 수수료공유자(쉐어현황) QueryDSL Repository
 * — MSSQL 2100 파라미터 제한 대응: 500건씩 청크 분할
 */
@Slf4j
@Repository
public class CommissionShareHolderQdslRepository {

    private static final int CHUNK_SIZE = 500;

    private final JPAQueryFactory queryFactory;

    public CommissionShareHolderQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 쉐어현황 전체 조회 — null 파라미터는 조건에서 제외, orgEmployeeCodes는 자동 청크 분할
     */
    public List<CommissionShareHolder> searchAll(
            String employeeCode,
            Set<String> orgEmployeeCodes) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder base = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode));

        // 사원코드 단건 지정
        if (employeeCode != null && !employeeCode.isBlank()) {
            List<CommissionShareHolder> result = queryFactory
                    .selectFrom(commissionShareHolder)
                    .where(base)
                    .fetch();
            log.info("[PERF-SHARE-QDsl] 단건조회({}): {}ms, {}건",
                    employeeCode, System.currentTimeMillis() - t0, result.size());
            return result;
        }

        // 조직필터 없음
        if (orgEmployeeCodes == null || orgEmployeeCodes.isEmpty()) {
            return Collections.emptyList();
        }

        // IN절 청크 분할 (MSSQL 2100 제한) — 500건씩
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        LinkedHashMap<String, CommissionShareHolder> merged = new LinkedHashMap<>();
        int chunkCount = 0;

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            long ct0 = System.currentTimeMillis();
            queryFactory.selectFrom(commissionShareHolder)
                    .where(commissionShareHolder.employeeCode.in(chunk))
                    .fetch()
                    .forEach(c -> {
                        // composite key로 중복 제거
                        String key = c.getContractCode() + "|" + c.getInsuranceCompanyCode()
                                + "|" + c.getPolicyNumber() + "|" + c.getEmployeeCode();
                        merged.putIfAbsent(key, c);
                    });
            chunkCount++;
            log.info("[PERF-SHARE-QDsl] chunk#{} {}건: {}ms",
                    chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
        }

        log.info("[PERF-SHARE-QDsl] 전체: {}ms, {}청크, {}건",
                System.currentTimeMillis() - t0, chunkCount, merged.size());
        return new ArrayList<>(merged.values());
    }

    /**
     * 계약코드로 쉐어현황 조회 — null 파라미터는 조건에서 제외
     */
    public List<CommissionShareHolder> search(Integer contractCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkContractCode(contractCode));
        return queryFactory.selectFrom(commissionShareHolder).where(conditions).fetch();
    }

    // ── BooleanExpression (private, null -> skip) ──

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isBlank())
                ? commissionShareHolder.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkContractCode(Integer contractCode) {
        return contractCode != null
                ? commissionShareHolder.contractCode.eq(contractCode) : null;
    }
}
