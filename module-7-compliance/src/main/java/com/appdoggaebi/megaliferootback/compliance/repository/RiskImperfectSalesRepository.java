package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskImperfectSales;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskImperfectSalesRepository extends JpaRepository<RiskImperfectSales, RiskImperfectSales.Id> {

    List<RiskImperfectSales> findByRelatedEmployeeCode(String relatedEmployeeCode);

    List<RiskImperfectSales> findByInsuranceCompanyCode(String insuranceCompanyCode);

    List<RiskImperfectSales> findByProcessDateBetween(String startDate, String endDate);
}
