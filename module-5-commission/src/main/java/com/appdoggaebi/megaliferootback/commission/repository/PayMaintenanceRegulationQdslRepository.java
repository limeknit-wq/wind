package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayMaintenanceRegulation;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayMaintenanceRegulation.payMaintenanceRegulation;

/**
 * 지급_유지규정 QueryDSL Repository
 * SP: P_수수료규정조회('유지') 재현
 * — 수수료규정등록(MCB) 화면 + 수수료규정(수입기준) 유지탭
 */
@Slf4j
@Repository
public class PayMaintenanceRegulationQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayMaintenanceRegulationQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 유지규정 조회 — SP P_수수료규정조회('유지') 재현
     * 보험사명/본부명/지사명/지점명/수수료직급명은 서비스에서 캐시 enrichment
     */
    public List<PayMaintenanceRegulation> search(
            String headquartersCode, String branchCode, String subBranchCode,
            String insuranceCompanyCode, String commissionPosition, boolean includeEnded) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder base = new BooleanBuilder()
                .and(eqHeadquarters(headquartersCode))
                .and(likeBranch(branchCode))
                .and(likeSubBranch(subBranchCode))
                .and(eqInsuranceCompany(insuranceCompanyCode))
                .and(likeCommissionPosition(commissionPosition));

        // SP 로직: includeEnded=true면 전체, false면 종료구분 필터 없음 (기본=전체)
        // 프론트에서 "현재규정"을 선택하면 includeEnded=false → 필터 없이 전체 보여줌
        // "전체규정"을 선택하면 includeEnded=true → 역시 전체
        // 종료된 규정 제외가 필요하면 별도 파라미터 추가

        List<PayMaintenanceRegulation> result = queryFactory
                .selectFrom(payMaintenanceRegulation)
                .where(base)
                .orderBy(payMaintenanceRegulation.seq.asc())
                .fetch();

        log.info("[PERF] PayMaintenanceRegulation search: {}ms, {}건",
                System.currentTimeMillis() - t0, result.size());
        return result;
    }

    private BooleanExpression eqHeadquarters(String code) {
        return (code != null && !code.isBlank()) ? payMaintenanceRegulation.headquartersCode.eq(code) : null;
    }

    private BooleanExpression likeBranch(String code) {
        return (code != null && !code.isBlank()) ? payMaintenanceRegulation.branchCode.contains(code) : null;
    }

    private BooleanExpression likeSubBranch(String code) {
        return (code != null && !code.isBlank()) ? payMaintenanceRegulation.subBranchCode.contains(code) : null;
    }

    private BooleanExpression eqInsuranceCompany(String code) {
        return (code != null && !code.isBlank()) ? payMaintenanceRegulation.insuranceCompanyCode.eq(code) : null;
    }

    private BooleanExpression likeCommissionPosition(String position) {
        return (position != null && !position.isBlank()) ? payMaintenanceRegulation.commissionPosition.contains(position) : null;
    }
}
