package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskOChRateDetail;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RiskOChRateDetailRepository extends JpaRepository<RiskOChRateDetail, RiskOChRateDetail.Id>, JpaSpecificationExecutor<RiskOChRateDetail> {}
