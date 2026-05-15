package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeDetail1;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeDetail1.employeeDetail1;

@Slf4j
@Repository
public class EmployeeDetail1QdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeDetail1QdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeDetail1> findByEmployeeCodeIn(Collection<String> codes) {
        if (codes == null || codes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(codes);
        List<EmployeeDetail1> result = new ArrayList<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(
                queryFactory.selectFrom(employeeDetail1)
                    .where(employeeDetail1.employeeCode.in(chunk))
                    .fetch()
            );
        }
        return result;
    }
}
