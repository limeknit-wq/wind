package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskEducationCourseCompletionStatus2Detail;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskEducationCourseCompletionStatus2DetailRepository
        extends JpaRepository<RiskEducationCourseCompletionStatus2Detail, RiskEducationCourseCompletionStatus2Detail.Id> {

    List<RiskEducationCourseCompletionStatus2Detail> findByMasterSerialNumber(Integer masterSerialNumber);

    List<RiskEducationCourseCompletionStatus2Detail> findByStoreCode(String storeCode);

    List<RiskEducationCourseCompletionStatus2Detail> findByMasterSerialNumberIn(List<Integer> masterSerialNumbers);
}
