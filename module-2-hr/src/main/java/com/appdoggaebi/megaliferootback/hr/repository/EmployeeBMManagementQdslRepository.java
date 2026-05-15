package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeBMManagement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeBMManagement.employeeBMManagement;

@Slf4j
@Repository
public class EmployeeBMManagementQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeBMManagementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeBMManagement> searchAll(
            String startDate, String endDate,
            String category,
            String searchCondition, String searchKeyword,
            Set<String> descendantCodes) {

        BooleanBuilder builder = new BooleanBuilder();
        builder.and(receptionDateGoe(startDate));
        builder.and(receptionDateLoe(endDate));
        builder.and(categoryEq(category));
        builder.and(buildSearchCondition(searchCondition, searchKeyword));

        if (descendantCodes != null && !descendantCodes.isEmpty()) {
            if (descendantCodes.size() > CHUNK_SIZE) {
                // chunk for large descendant code sets
                List<EmployeeBMManagement> allResults = new ArrayList<>();
                List<String> codeList = new ArrayList<>(descendantCodes);
                for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                    List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                    BooleanBuilder chunkBuilder = new BooleanBuilder(builder);
                    chunkBuilder.and(employeeBMManagement.businessUnitCode2.in(chunk));
                    allResults.addAll(
                            queryFactory.selectFrom(employeeBMManagement)
                                    .where(chunkBuilder)
                                    .fetch()
                    );
                }
                // dedup by serialNumber (single PK)
                Set<Integer> seen = new HashSet<>();
                allResults.removeIf(r -> !seen.add(r.getSerialNumber()));
                return allResults;
            }
            builder.and(employeeBMManagement.businessUnitCode2.in(descendantCodes));
        }

        return queryFactory.selectFrom(employeeBMManagement)
                .where(builder)
                .fetch();
    }

    // ── private helpers ──

    private BooleanExpression receptionDateGoe(String value) {
        return StringUtils.hasText(value) ? employeeBMManagement.colUnnamed.goe(value) : null;
    }

    private BooleanExpression receptionDateLoe(String value) {
        return StringUtils.hasText(value) ? employeeBMManagement.colUnnamed.loe(value) : null;
    }

    private BooleanExpression categoryEq(String value) {
        return StringUtils.hasText(value) ? employeeBMManagement.category.eq(value) : null;
    }

    /**
     * searchCondition switch:
     * "1" -> caseNumber contains keyword
     * "2" -> bond contains keyword
     * "3" -> colUnnamed3 (채무자) contains keyword
     */
    private BooleanExpression buildSearchCondition(String searchCondition, String searchKeyword) {
        if (!StringUtils.hasText(searchCondition) || !StringUtils.hasText(searchKeyword)) {
            return null;
        }
        return switch (searchCondition) {
            case "1" -> employeeBMManagement.caseNumber.contains(searchKeyword);
            case "2" -> employeeBMManagement.bond.contains(searchKeyword);
            case "3" -> employeeBMManagement.colUnnamed3.contains(searchKeyword);
            default -> null;
        };
    }
}
