package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskInsuranceCompanyVOCComplaint;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskInsuranceCompanyVOCComplaintRepository extends JpaRepository<RiskInsuranceCompanyVOCComplaint, Integer> {

    List<RiskInsuranceCompanyVOCComplaint> findByInsuranceCompanyCode(String insuranceCompanyCode);

    List<RiskInsuranceCompanyVOCComplaint> findByComplaintCategory(String complaintCategory);

    List<RiskInsuranceCompanyVOCComplaint> findByRelatedEmployeeCode(String relatedEmployeeCode);
}
