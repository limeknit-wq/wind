package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskMJJSGJSO;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RiskMJJSGJSORepository extends JpaRepository<RiskMJJSGJSO, RiskMJJSGJSO.Id>, JpaSpecificationExecutor<RiskMJJSGJSO> {
}
