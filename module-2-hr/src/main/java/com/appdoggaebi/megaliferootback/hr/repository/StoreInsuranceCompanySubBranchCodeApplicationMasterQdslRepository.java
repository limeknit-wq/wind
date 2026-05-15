package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanySubBranchCodeApplicationMaster;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QStoreInsuranceCompanySubBranchCodeApplicationMaster.storeInsuranceCompanySubBranchCodeApplicationMaster;

@Slf4j
@Repository
public class StoreInsuranceCompanySubBranchCodeApplicationMasterQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public StoreInsuranceCompanySubBranchCodeApplicationMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<StoreInsuranceCompanySubBranchCodeApplicationMaster> findByStoreCodeIn(Collection<String> storeCodes) {
        if (storeCodes == null || storeCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(storeCodes);
        List<StoreInsuranceCompanySubBranchCodeApplicationMaster> result = new ArrayList<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(
                queryFactory.selectFrom(storeInsuranceCompanySubBranchCodeApplicationMaster)
                    .where(storeInsuranceCompanySubBranchCodeApplicationMaster.storeCode.in(chunk))
                    .fetch()
            );
        }
        return result;
    }

    public List<StoreInsuranceCompanySubBranchCodeApplicationMaster> findBySerialNumberIn(Collection<Integer> serialNumbers) {
        if (serialNumbers == null || serialNumbers.isEmpty()) return Collections.emptyList();

        List<Integer> numList = new ArrayList<>(serialNumbers);
        List<StoreInsuranceCompanySubBranchCodeApplicationMaster> result = new ArrayList<>();

        for (int i = 0; i < numList.size(); i += CHUNK_SIZE) {
            List<Integer> chunk = numList.subList(i, Math.min(i + CHUNK_SIZE, numList.size()));
            result.addAll(
                queryFactory.selectFrom(storeInsuranceCompanySubBranchCodeApplicationMaster)
                    .where(storeInsuranceCompanySubBranchCodeApplicationMaster.serialNumber.in(chunk))
                    .fetch()
            );
        }
        return result;
    }

    /**
     * Simple storeCode eq filter — for insurance-branch-code-hq endpoint.
     */
    public List<StoreInsuranceCompanySubBranchCodeApplicationMaster> searchByStoreCode(String storeCode) {
        if (!StringUtils.hasText(storeCode)) {
            return queryFactory.selectFrom(storeInsuranceCompanySubBranchCodeApplicationMaster).fetch();
        }
        return queryFactory.selectFrom(storeInsuranceCompanySubBranchCodeApplicationMaster)
            .where(checkStoreCode(storeCode))
            .fetch();
    }

    public List<StoreInsuranceCompanySubBranchCodeApplicationMaster> searchByStoreDescendants(Set<String> descendantCodes) {
        if (descendantCodes == null || descendantCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(descendantCodes);
        List<StoreInsuranceCompanySubBranchCodeApplicationMaster> result = new ArrayList<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(
                queryFactory.selectFrom(storeInsuranceCompanySubBranchCodeApplicationMaster)
                    .where(storeInsuranceCompanySubBranchCodeApplicationMaster.storeCode.in(chunk))
                    .fetch()
            );
        }
        return result;
    }

    // ── private helpers ──

    private BooleanExpression checkStoreCode(String value) {
        return StringUtils.hasText(value) ? storeInsuranceCompanySubBranchCodeApplicationMaster.storeCode.eq(value) : null;
    }
}
