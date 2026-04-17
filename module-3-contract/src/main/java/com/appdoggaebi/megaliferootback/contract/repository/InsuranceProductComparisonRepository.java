package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.common.domain.entity.InsuranceProductBGSNameHOSMR;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

public interface InsuranceProductComparisonRepository
        extends JpaRepository<InsuranceProductBGSNameHOSMR, InsuranceProductBGSNameHOSMR.Id>,
                JpaSpecificationExecutor<InsuranceProductBGSNameHOSMR> {
}
