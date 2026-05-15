package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QStoreMaster.storeMaster;

/**
 * 점포마스터 QueryDSL Repository
 * — MSSQL 2100 파라미터 제한 대응: 청크 분할 (CHUNK_SIZE=2000)
 * — StoreMasterRepository(JPA) 동일 시그니처 유지 + search 검색 메서드 추가
 */
@Slf4j
@Repository
public class StoreMasterQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public StoreMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    // ======================== JPA Repository 호환 메서드 ========================

    /** 단건 조회 (PK: storeCode) */
    public Optional<StoreMaster> findById(String storeCode) {
        StoreMaster found = em.find(StoreMaster.class, storeCode);
        return Optional.ofNullable(found);
    }

    /** 전체 조회 */
    public List<StoreMaster> findAll() {
        return queryFactory.selectFrom(storeMaster).fetch();
    }

    /** 점포코드 IN — 청크 분할 */
    public List<StoreMaster> findAllById(Collection<String> codes) {
        if (codes == null || codes.isEmpty()) return Collections.emptyList();
        List<String> codeList = new ArrayList<>(codes);
        List<StoreMaster> result = new ArrayList<>();
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(queryFactory.selectFrom(storeMaster)
                    .where(storeMaster.storeCode.in(chunk))
                    .fetch());
        }
        return result;
    }

    /** 직상점포코드 eq */
    public List<StoreMaster> findByDirectStoreCode(String code) {
        return queryFactory.selectFrom(storeMaster)
                .where(checkDirectStoreCode(code))
                .fetch();
    }

    /** 점포분류 eq */
    public List<StoreMaster> findByStoreClassification(String code) {
        return queryFactory.selectFrom(storeMaster)
                .where(checkStoreClassification(code))
                .fetch();
    }

    /** 사용여부 eq */
    public List<StoreMaster> findByUseYn(String useYn) {
        return queryFactory.selectFrom(storeMaster)
                .where(checkUseYn(useYn))
                .fetch();
    }

    // ======================== 검색 메서드 (Specification 대체) ========================

    /**
     * 점포 목록 검색 (다중 필터) — null/빈값 파라미터는 조건에서 제외
     */
    public List<StoreMaster> search(String storeCode, String storeName,
                                        String storeClassification, String companyCode,
                                        String channel, String headquartersCode,
                                        String businessUnitCode, String branchCode,
                                        String useYn) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder builder = new BooleanBuilder()
                .and(checkStoreCode(storeCode))
                .and(checkStoreName(storeName))
                .and(checkStoreClassification(storeClassification))
                .and(checkCompanyCode(companyCode))
                .and(checkChannel(channel))
                .and(checkHeadquartersCode(headquartersCode))
                .and(checkBusinessUnitCode(businessUnitCode))
                .and(checkBranchCode(branchCode))
                .and(checkUseYn(useYn));

        List<StoreMaster> result = queryFactory.selectFrom(storeMaster)
                .where(builder)
                .fetch();

        log.info("[PERF-STORE-QDsl] search: {}ms, {}건",
                System.currentTimeMillis() - t0, result.size());
        return result;
    }

    // ======================== BooleanExpression (private, null -> skip) ========================

    private BooleanExpression checkStoreCode(String code) {
        return StringUtils.hasText(code)
                ? storeMaster.storeCode.eq(code) : null;
    }

    private BooleanExpression checkStoreName(String name) {
        return StringUtils.hasText(name)
                ? storeMaster.storeName.contains(name) : null;
    }

    private BooleanExpression checkStoreClassification(String classification) {
        return StringUtils.hasText(classification)
                ? storeMaster.storeClassification.eq(classification) : null;
    }

    private BooleanExpression checkCompanyCode(String code) {
        return StringUtils.hasText(code)
                ? storeMaster.companyCode.eq(code) : null;
    }

    private BooleanExpression checkChannel(String channel) {
        return StringUtils.hasText(channel)
                ? storeMaster.channel.eq(channel) : null;
    }

    private BooleanExpression checkHeadquartersCode(String code) {
        return StringUtils.hasText(code)
                ? storeMaster.headquartersCode.eq(code) : null;
    }

    private BooleanExpression checkBusinessUnitCode(String code) {
        return StringUtils.hasText(code)
                ? storeMaster.businessUnitCode.eq(code) : null;
    }

    private BooleanExpression checkBranchCode(String code) {
        return StringUtils.hasText(code)
                ? storeMaster.branchCode.eq(code) : null;
    }

    private BooleanExpression checkUseYn(String useYn) {
        return StringUtils.hasText(useYn)
                ? storeMaster.useYn.eq(useYn) : null;
    }

    private BooleanExpression checkDirectStoreCode(String code) {
        return StringUtils.hasText(code)
                ? storeMaster.directStoreCode.eq(code) : null;
    }
}
