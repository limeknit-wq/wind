package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskInsuranceCompanyComplaint;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskInsuranceCompanyComplaintRepository extends JpaRepository<RiskInsuranceCompanyComplaint, RiskInsuranceCompanyComplaint.Id> {

    List<RiskInsuranceCompanyComplaint> findByInsuranceCompanyCode(String insuranceCompanyCode);

    List<RiskInsuranceCompanyComplaint> findByComplaintCategory(String complaintCategory);

    List<RiskInsuranceCompanyComplaint> findByReceptionDateBetween(String startDate, String endDate);
}
