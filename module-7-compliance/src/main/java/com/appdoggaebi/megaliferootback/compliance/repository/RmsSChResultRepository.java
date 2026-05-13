package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RmsSChResult;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RmsSChResultRepository extends JpaRepository<RmsSChResult, RmsSChResult.Id>, JpaSpecificationExecutor<RmsSChResult> {

    List<RmsSChResult> findByApplyMonth(String applyMonth);

    List<RmsSChResult> findByEmployeeCode(String employeeCode);

    List<RmsSChResult> findByApplyMonthAndEmployeeCode(String applyMonth, String employeeCode);
}
