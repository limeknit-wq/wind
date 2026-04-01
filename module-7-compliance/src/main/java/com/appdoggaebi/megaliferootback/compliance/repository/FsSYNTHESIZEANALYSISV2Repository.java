package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.FsSYNTHESIZEANALYSISV2;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface FsSYNTHESIZEANALYSISV2Repository extends JpaRepository<FsSYNTHESIZEANALYSISV2, FsSYNTHESIZEANALYSISV2.Id> {

    List<FsSYNTHESIZEANALYSISV2> findByAccyymm(String accyymm);

    List<FsSYNTHESIZEANALYSISV2> findByCdBranch(String cdBranch);

    List<FsSYNTHESIZEANALYSISV2> findByAccyymmAndCdBranch(String accyymm, String cdBranch);
}
