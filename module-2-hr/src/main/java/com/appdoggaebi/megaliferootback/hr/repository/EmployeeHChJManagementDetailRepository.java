package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeHChJManagementDetail;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface EmployeeHChJManagementDetailRepository
        extends JpaRepository<EmployeeHChJManagementDetail, EmployeeHChJManagementDetail.Id>,
                JpaSpecificationExecutor<EmployeeHChJManagementDetail> {

    List<EmployeeHChJManagementDetail> findBySerialNumber(Integer serialNumber);
}
