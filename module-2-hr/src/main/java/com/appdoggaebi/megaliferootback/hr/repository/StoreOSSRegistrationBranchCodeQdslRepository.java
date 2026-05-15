package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreOSSRegistrationBranchCode;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;
import java.util.stream.Collectors;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QStoreOSSRegistrationBranchCode.storeOSSRegistrationBranchCode;

@Slf4j
@Repository
public class StoreOSSRegistrationBranchCodeQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public StoreOSSRegistrationBranchCodeQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<StoreOSSRegistrationBranchCode> findByStoreCodeIn(Collection<String> storeCodes) {
        if (storeCodes == null || storeCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(storeCodes);
        List<StoreOSSRegistrationBranchCode> result = new ArrayList<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(
                queryFactory.selectFrom(storeOSSRegistrationBranchCode)
                    .where(storeOSSRegistrationBranchCode.storeCode.in(chunk))
                    .fetch()
            );
        }
        return result;
    }

    public List<StoreOSSRegistrationBranchCode> findByStoreCodeInAndInsuranceCompanyCode(
            Collection<String> storeCodes, String insuranceCompanyCode) {
        if (storeCodes == null || storeCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(storeCodes);
        List<StoreOSSRegistrationBranchCode> result = new ArrayList<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder builder = new BooleanBuilder();
            builder.and(storeOSSRegistrationBranchCode.storeCode.in(chunk));
            builder.and(checkInsuranceCompanyCode(insuranceCompanyCode));
            result.addAll(
                queryFactory.selectFrom(storeOSSRegistrationBranchCode)
                    .where(builder)
                    .fetch()
            );
        }
        return result;
    }

    // ── private helpers ──

    private BooleanExpression checkInsuranceCompanyCode(String value) {
        return StringUtils.hasText(value) ? storeOSSRegistrationBranchCode.insuranceCompanyCode.eq(value) : null;
    }
}
