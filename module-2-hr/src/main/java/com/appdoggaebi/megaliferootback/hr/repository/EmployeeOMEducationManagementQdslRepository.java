package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeOMEducationManagement;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeOMEducationManagement.employeeOMEducationManagement;

@Slf4j
@Repository
public class EmployeeOMEducationManagementQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeOMEducationManagementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeOMEducationManagement> findAll() {
        return queryFactory.selectFrom(employeeOMEducationManagement)
            .fetch();
    }

    /**
     * Find by employeeCode IN (chunk-aware).
     */
    public List<EmployeeOMEducationManagement> findByEmployeeCodeIn(Set<String> empCodes) {
        if (empCodes == null || empCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(empCodes);
        List<EmployeeOMEducationManagement> result = new ArrayList<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(
                queryFactory.selectFrom(employeeOMEducationManagement)
                    .where(employeeOMEducationManagement.EmployeeCode.in(chunk))
                    .fetch()
            );
        }
        return result;
    }
}
