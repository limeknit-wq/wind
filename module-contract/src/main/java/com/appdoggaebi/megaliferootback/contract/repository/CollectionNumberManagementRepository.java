package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionNumberManagement;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface CollectionNumberManagementRepository
        extends JpaRepository<CollectionNumberManagement, CollectionNumberManagement.Id> {

    List<CollectionNumberManagement> findByPerformanceMonth(String performanceMonth);

    List<CollectionNumberManagement> findByInsuranceCompanyCode(String insuranceCompanyCode);

    List<CollectionNumberManagement> findByBusinessUnitCode2(String businessUnitCode);

    List<CollectionNumberManagement> findByAgentCode(String agentCode);
}
