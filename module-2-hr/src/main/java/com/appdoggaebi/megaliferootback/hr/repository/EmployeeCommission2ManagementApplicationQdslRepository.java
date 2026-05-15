package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeCommission2ManagementApplication;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeCommission2ManagementApplication.employeeCommission2ManagementApplication;

@Slf4j
@Repository
public class EmployeeCommission2ManagementApplicationQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeCommission2ManagementApplicationQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * 접수일련번호 IN 조회 (CHUNK 대응)
     */
    public List<EmployeeCommission2ManagementApplication> findBySerialNumberIn(
            Collection<Integer> serialNumbers) {

        if (serialNumbers == null || serialNumbers.isEmpty()) return Collections.emptyList();

        List<Integer> snList = new ArrayList<>(serialNumbers);

        if (snList.size() <= CHUNK_SIZE) {
            return queryFactory.selectFrom(employeeCommission2ManagementApplication)
                    .where(employeeCommission2ManagementApplication.SerialNumber.in(snList))
                    .fetch();
        }

        List<EmployeeCommission2ManagementApplication> result = new ArrayList<>();
        for (int i = 0; i < snList.size(); i += CHUNK_SIZE) {
            List<Integer> chunk = snList.subList(i, Math.min(i + CHUNK_SIZE, snList.size()));
            result.addAll(
                    queryFactory.selectFrom(employeeCommission2ManagementApplication)
                            .where(employeeCommission2ManagementApplication.SerialNumber.in(chunk))
                            .fetch()
            );
        }
        return result;
    }

    /**
     * 사원코드로 조회
     */
    public List<EmployeeCommission2ManagementApplication> findByEmployeeCode(String employeeCode) {
        if (employeeCode == null || employeeCode.isBlank()) return Collections.emptyList();
        return queryFactory.selectFrom(employeeCommission2ManagementApplication)
                .where(checkEmployeeCode(employeeCode))
                .fetch();
    }

    /**
     * 신청일련번호 IN 조회 (CHUNK 대응)
     */
    public List<EmployeeCommission2ManagementApplication> findByApplicationSerialNumberIn(
            Collection<Integer> applicationSerialNumbers) {

        if (applicationSerialNumbers == null || applicationSerialNumbers.isEmpty()) return Collections.emptyList();

        List<Integer> snList = new ArrayList<>(applicationSerialNumbers);

        if (snList.size() <= CHUNK_SIZE) {
            return queryFactory.selectFrom(employeeCommission2ManagementApplication)
                    .where(employeeCommission2ManagementApplication.applicationSerialNumber.in(snList))
                    .fetch();
        }

        List<EmployeeCommission2ManagementApplication> result = new ArrayList<>();
        for (int i = 0; i < snList.size(); i += CHUNK_SIZE) {
            List<Integer> chunk = snList.subList(i, Math.min(i + CHUNK_SIZE, snList.size()));
            result.addAll(
                    queryFactory.selectFrom(employeeCommission2ManagementApplication)
                            .where(employeeCommission2ManagementApplication.applicationSerialNumber.in(chunk))
                            .fetch()
            );
        }
        return result;
    }

    /**
     * 신청일련번호 IN + 사원코드 필터 조회
     */
    public List<EmployeeCommission2ManagementApplication> findByApplicationSerialNumberInAndEmployeeCode(
            Collection<Integer> applicationSerialNumbers, String employeeCode) {

        if (applicationSerialNumbers == null || applicationSerialNumbers.isEmpty()) return Collections.emptyList();

        BooleanBuilder builder = new BooleanBuilder();
        builder.and(checkApplicationSerialNumberIn(applicationSerialNumbers));
        builder.and(checkEmployeeCode(employeeCode));

        return queryFactory.selectFrom(employeeCommission2ManagementApplication)
                .where(builder)
                .fetch();
    }

    // --- private helpers ---

    private BooleanExpression checkEmployeeCode(String value) {
        return StringUtils.hasText(value) ? employeeCommission2ManagementApplication.employeeCode.eq(value) : null;
    }

    private BooleanExpression checkApplicationSerialNumberIn(Collection<Integer> values) {
        return (values != null && !values.isEmpty()) ? employeeCommission2ManagementApplication.applicationSerialNumber.in(values) : null;
    }
}
