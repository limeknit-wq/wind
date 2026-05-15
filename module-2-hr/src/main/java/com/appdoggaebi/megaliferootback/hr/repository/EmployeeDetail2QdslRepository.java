package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeDetail2;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeDetail2.employeeDetail2;

@Slf4j
@Repository
public class EmployeeDetail2QdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeDetail2QdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeDetail2> findByEmployeeCodeIn(Collection<String> codes) {
        if (codes == null || codes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(codes);
        List<EmployeeDetail2> result = new ArrayList<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(
                queryFactory.selectFrom(employeeDetail2)
                    .where(employeeDetail2.employeeCode.in(chunk))
                    .fetch()
            );
        }
        return result;
    }
}
