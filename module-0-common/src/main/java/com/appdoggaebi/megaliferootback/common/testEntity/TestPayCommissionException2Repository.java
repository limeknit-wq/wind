package com.appdoggaebi.megaliferootback.common.testEntity;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

@Repository
public interface TestPayCommissionException2Repository
        extends JpaRepository<TestPayCommissionException2, TestPayCommissionException2.Id> {

    @Transactional
    void deleteByPerformanceMonth(String performanceMonth);
}
