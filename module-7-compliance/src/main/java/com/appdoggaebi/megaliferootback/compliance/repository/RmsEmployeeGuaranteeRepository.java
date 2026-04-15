package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RmsEmployeeGuarantee;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RmsEmployeeGuaranteeRepository extends JpaRepository<RmsEmployeeGuarantee, RmsEmployeeGuarantee.Id>, JpaSpecificationExecutor<RmsEmployeeGuarantee> {}
