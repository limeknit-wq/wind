package com.appdoggaebi.megaliferootback.common.testEntity;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

@Repository
public interface TestCommissionContractUploadSORepository
        extends JpaRepository<TestCommissionContractUploadSO, String> {

    @Transactional
    void deleteByColUnnamed(String colUnnamed);
}
