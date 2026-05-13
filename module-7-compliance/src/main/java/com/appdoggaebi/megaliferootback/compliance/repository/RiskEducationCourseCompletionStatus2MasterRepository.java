package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskEducationCourseCompletionStatus2Master;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskEducationCourseCompletionStatus2MasterRepository
        extends JpaRepository<RiskEducationCourseCompletionStatus2Master, RiskEducationCourseCompletionStatus2Master.Id> {

    List<RiskEducationCourseCompletionStatus2Master> findByMasterSerialNumber(Integer masterSerialNumber);
}
