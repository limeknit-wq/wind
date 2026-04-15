package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskJSDGSGS;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RiskJSDGSGSRepository extends JpaRepository<RiskJSDGSGS, RiskJSDGSGS.Id>, JpaSpecificationExecutor<RiskJSDGSGS> {}
